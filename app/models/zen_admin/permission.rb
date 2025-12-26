module ZenAdmin
  class Permission < ApplicationRecord
    self.table_name = "zen_admin_permissions"
    
    has_and_belongs_to_many :roles, join_table: "zen_admin_roles_permissions"

    def self.sync_from_registry!
      return unless table_exists?

      ZenAdmin::Registry.instance.all.each do |res|
        # 1. 基础动作
        base_actions = ["index", "show", "create", "update", "destroy"]
        
        # 2. 自定义动作 (Batch & Member)
        custom_actions = (res.batch_actions.keys + res.member_actions.keys).map(&:to_s)
        
        all_actions = (base_actions + custom_actions).uniq
        
        raw_label = res.instance_variable_get(:@resource_label_singular)
        res_label = if raw_label.is_a?(Symbol)
                      I18n.t(raw_label, locale: :'zh-CN', default: res.model.model_name.human)
                    else
                      raw_label || res.model.model_name.human
                    end
        
        all_actions.each do |action|
          code = "#{res.name}:#{action}"
          action_label = case action
                         when "index"   then "列表"
                         when "show"    then "详情"
                         when "create"  then "创建"
                         when "update"  then "编辑"
                         when "destroy" then "删除"
                         else action.humanize # 自定义动作直接显示名
                         end
          
          name = "#{res_label} - #{action_label}"
          p = find_or_initialize_by(code: code)
          p.name = name
          p.save! if p.changed?
        end
      end
    end

    zen_admin do |resource|
      resource.label :'zen_admin.models.permission.one', :'zen_admin.models.permission.other'
      resource.menu label: :'zen_admin.models.permission.other', icon: "fas fa-key", position: 92, visible: ZenAdmin.configuration.rbac_enable, group: "系统管理"
      resource.list do
        field :name, label: :'zen_admin.models.permission.fields.name'
        field :code, label: :'zen_admin.models.permission.fields.code'
      end
      resource.form do
        field :name, label: :'zen_admin.models.permission.fields.name', required: true
        
        # 动态计算可用权限建议
        help_text = lambda do
          suggestions = []
          ZenAdmin::Registry.instance.all.each do |res|
            suggestions << "#{res.name}:index"
            suggestions << "#{res.name}:show"
            suggestions << "#{res.name}:create"
            suggestions << "#{res.name}:update"
            suggestions << "#{res.name}:destroy"
          end
          
          "<div class='mt-2 p-2 bg-dark text-light rounded'><div class='small mb-1 font-weight-bold'>建议的标识符格式：</div><pre class='mb-0 text-success' style='font-size: 11px;'>#{suggestions.join("\n")}</pre></div>"
        end

        field :code, label: :'zen_admin.models.permission.fields.code', required: true, help: help_text.call
      end
    end
  end
end
