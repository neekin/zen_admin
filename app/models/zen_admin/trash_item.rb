module ZenAdmin
  class TrashItem < ApplicationRecord
    self.table_name = "zen_admin_trash_items"

    def self.move_to_trash(record, admin_user)
      snapshot = record.attributes
      associations = {}
      record.class.reflect_on_all_associations(:has_and_belongs_to_many).each do |assoc|
        associations[assoc.name.to_s] = record.send("#{assoc.name.to_s.singularize}_ids")
      end
      snapshot["_zen_associations"] = associations

      create!(
        resource_type: record.class.name,
        resource_id: record.id,
        resource_label: record.try(:title) || record.try(:name) || record.try(:username) || "##{record.id}",
        data: snapshot,
        admin_username: admin_user.try(:username),
        created_at: Time.current
      )
      record.destroy!
    end

    def restore!
      klass = resource_type.constantize
      
      # 1. 检查 ID 占用冲突
      if klass.exists?(resource_id)
        return { success: false, message: "还原失败：原始 ID (##{resource_id}) 已被新数据占用。" }
      end

      snapshot = data.dup
      associations = snapshot.delete("_zen_associations") || {}
      
      # 2. 还原基础记录
      record = klass.new(snapshot)
      record.id = resource_id
      
      if record.save
        # 3. 尝试还原多对多关联
        associations.each do |name, ids|
          method_name = "#{name.to_s.singularize}_ids="
          record.send(method_name, ids) if record.respond_to?(method_name)
        rescue => e
          Rails.logger.error "[ZenAdmin] Failed to restore association #{name}: #{e.message}"
        end

        # 4. 关键：同步数据库自增序列 (针对 PostgreSQL)
        sync_db_sequence(klass)
        
        destroy
        return { success: true }
      else
        return { success: false, message: record.errors.full_messages.join(", ") }
      end
    rescue => e
      Rails.logger.error "[ZenAdmin] Restore failed: #{e.message}"
      return { success: false, message: e.message }
    end

    private

    def sync_db_sequence(klass)
      # 仅在 PostgreSQL 下需要手动重置序列，MySQL 会自动处理
      if ActiveRecord::Base.connection.respond_to?(:reset_pk_sequence!)
        ActiveRecord::Base.connection.reset_pk_sequence!(klass.table_name)
      end
    end

    # 保持原本的 method_missing 逻辑...
    def method_missing(method, *args, &block)
      if data.has_key?(method.to_s)
        data[method.to_s]
      else
        super
      end
    end

    def respond_to_missing?(method, include_private = false)
      data.has_key?(method.to_s) || super
    end

    zen_admin do |resource|
      resource.label :'zen_admin.models.trash_item.one', :'zen_admin.models.trash_item.other'
      resource.menu visible: false
      resource.actions = [:index, :show, :destroy]
      resource.list do
        field :resource_label, label: "资源名称"
        field :resource_type, label: "类型" do |item|
          res = ZenAdmin::Registry.instance[item.resource_type]
          res ? res.label : item.resource_type
        end
        field :admin_username, label: "删除者"
        field :created_at, label: "删除时间"
      end
    end
  end
end
