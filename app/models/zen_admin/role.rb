module ZenAdmin
  class Role < ApplicationRecord
    self.table_name = "zen_admin_roles"
    
    has_and_belongs_to_many :users, join_table: "zen_admin_users_roles"
    has_and_belongs_to_many :permissions, join_table: "zen_admin_roles_permissions"

    validates :name, presence: true, uniqueness: true
    validates :code, presence: true, uniqueness: true

    zen_admin do |resource|
      resource.label :'zen_admin.models.role.one', :'zen_admin.models.role.other'
      resource.menu label: :'zen_admin.models.role.other', icon: "fas fa-user-shield", position: 91, visible: ZenAdmin.configuration.rbac_enable, group: "系统管理"
      resource.list do
        field :name, label: :'zen_admin.models.role.fields.name'
        field :code, label: :'zen_admin.models.role.fields.code'
        field :permissions, label: :'zen_admin.models.role.fields.permissions' do |role, label|
          if role.code == "superadmin"
            content_tag :span, "所有权限 (ALL)", class: "badge badge-danger p-2"
          else
            # label 此时已经是逗号分隔的权限名称字符串了
            content_tag :div, class: "d-flex flex-wrap", style: "gap: 4px;" do
              role.permissions.first(5).map do |p|
                content_tag :span, p.name, class: "badge badge-info"
              end.join.html_safe + (content_tag(:span, "+#{role.permissions.count - 5}", class: "text-muted small") if role.permissions.count > 5).to_s.html_safe
            end
          end
        end
      end
      resource.form do
        field :name, label: :'zen_admin.models.role.fields.name', required: true
        field :code, label: :'zen_admin.models.role.fields.code', required: true, help: "建议使用英文，如 'editor', 'superadmin'"
        field :permission_ids, label: :'zen_admin.models.role.fields.permission_ids', type: :multi_select, collection: -> { ZenAdmin::Permission.all.map { |p| [p.name, p.id] } }
      end
    end

    def zen_admin_deletable?
      code != "superadmin"
    end

    def zen_admin_editable?
      code != "superadmin"
    end
  end
end