module ZenAdmin
  class AuditLog < ApplicationRecord
    self.table_name = "zen_admin_audit_logs"

    def self.record(user, resource, action, changes: nil, note: nil, request: nil)
      return unless ZenAdmin.configuration.audit_log_enable

      # 获取资源类型
      res_type = resource.is_a?(Class) ? resource.name : resource.class.name
      
      # 过滤掉回收站自身的审计
      return if res_type == "ZenAdmin::TrashItem"

      create(
        admin_user_id: user.try(:id),
        admin_username: user.try(:username),
        resource_type: res_type,
        resource_id: resource.respond_to?(:id) ? resource.id : nil,
        action: action,
        note: note,
        changes_data: changes,
        ip_address: request.try(:remote_ip),
        user_agent: request.try(:user_agent),
        created_at: Time.current
      )
    end

    def zen_admin_editable?; false; end
    def zen_admin_deletable?; false; end

    zen_admin do |resource|
      resource.label :'zen_admin.models.audit_log.one', :'zen_admin.models.audit_log.other'
      resource.menu label: :'zen_admin.models.audit_log.other', icon: "fas fa-history", position: 105
      resource.actions = [:index, :show]
      resource.soft_delete = false
      
      resource.list do
        field :admin_username, label: I18n.t('zen_admin.models.audit_log.fields.admin_username')
        field :resource_type, label: I18n.t('zen_admin.models.audit_log.fields.resource_type') do |log|
          res = ZenAdmin::Registry.instance[log.resource_type]
          res ? res.label : log.resource_type
        end
        field :action, label: I18n.t('zen_admin.models.audit_log.fields.action') do |log|
          color = case log.action
                  when 'create' then 'success'
                  when 'update' then 'info'
                  when 'destroy', 'move_to_trash', 'soft_delete' then 'danger'
                  when 'restore' then 'success'
                  else 'secondary'
                  end
          
          action_key = log.action.to_s
          clean_key = action_key.gsub(/^(bulk_|member_)/, '')
          label = I18n.t("zen_admin.actions.#{clean_key}", default: clean_key)
          label = "批量#{label}" if action_key.start_with?('bulk_')
          
          content_tag :span, label, class: "badge bg-#{color}"
        end
        field :note, label: "业务备注"
        field :created_at, label: I18n.t('zen_admin.models.audit_log.fields.created_at') do |log|
          tz = ZenAdmin.configuration.try(:time_zone) || "UTC"
          log.created_at.in_time_zone(tz).strftime("%Y-%m-%d %H:%M:%S")
        end
      end

      resource.show do
        field :admin_username, label: "操作员"
        field :action, label: "操作标识"
        field :note, label: "业务说明"
        field :resource_type, label: "资源类型" do |log|
          res = ZenAdmin::Registry.instance[log.resource_type]
          res ? "#{res.label} (#{log.resource_type})" : log.resource_type
        end
        field :resource_id, label: "主资源 ID"
        
        field :changes_data, label: "详细数据" do |log|
          if log.changes_data.present?
            content_tag :div do
              if log.changes_data["ids"].is_a?(Array)
                ids = log.changes_data["ids"]
                model_class = log.resource_type.safe_constantize
                header = content_tag(:div, "涉及资源 (共 #{ids.count} 个):", class: "small fw-bold text-muted mb-2")
                
                # 批量加载，避免 N+1
                records_map = model_class ? model_class.where(id: ids).index_by { |r| r.id.to_s } : {}

                tags = content_tag(:div, class: "d-flex flex-wrap gap-2 mb-3") do
                  ids.map do |id|
                    record = records_map[id.to_s]
                    res_name = log.resource_type.underscore.pluralize.gsub('/', '_') rescue nil
                    if record && res_name
                      display_label = record.try(:title) || record.try(:name) || record.try(:username) || "##{id}"
                      link_to display_label, ui_resource_path(res_name, id), data: { turbo_frame: "modal" }, class: "badge bg-info text-white text-decoration-none"
                    else
                      content_tag :span, "##{id} (已删除)", class: "badge bg-light text-muted border"
                    end
                  end.join.html_safe
                end
                header + tags + content_tag(:hr) + content_tag(:pre, JSON.pretty_generate(log.changes_data), class: "p-2 bg-light small rounded")
              else
                content_tag :pre, JSON.pretty_generate(log.changes_data), class: "p-3 bg-light rounded"
              end
            end
          else
            "无数据变动"
          end
        end
        field :ip_address, label: "IP"
        field :created_at, label: "时间" do |log|
          tz = ZenAdmin.configuration.try(:time_zone) || "UTC"
          log.created_at.in_time_zone(tz).strftime("%Y-%m-%d %H:%M:%S")
        end
      end
    end
  end
end