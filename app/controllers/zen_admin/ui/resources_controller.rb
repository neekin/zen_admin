module ZenAdmin
  module Ui
    class ResourcesController < ApplicationController
      layout -> { turbo_frame_request? ? false : "zen_admin/application" }
      before_action :set_time_zone
      before_action :find_resource

      def index
        authorize @resource.model, policy_class: ZenAdmin::ResourcePolicy
        
        # 1. 强制为当前模型注入 Ransack 权限
        if @resource.model.respond_to?(:ransack)
          @resource.model.instance_eval do
            def ransackable_attributes(auth_object = nil); column_names; end
            def ransackable_associations(auth_object = nil); reflect_on_all_associations.map { |a| a.name.to_s }; end
          end
        end

        if params[:scope] == 'trash'
          # Accessing trash requires destroy permission
          unless current_admin_user.can?("#{@resource.name}:destroy") || (current_admin_user.respond_to?(:super_admin?) && current_admin_user.super_admin?)
            raise Pundit::NotAuthorizedError, "not allowed to access trash for #{@resource.name}"
          end

          @records = ZenAdmin::TrashItem.where(resource_type: @resource.model_name)
                                       .order(created_at: :desc)
                                       .page(params[:page]).per(params[:limit] || 10)
        else
          # 2. 正常列表：构建 Ransack 搜索
          q_params = params[:q].to_unsafe_h rescue {}
          
          # 2.1 处理快捷页签 (Scopes)
          @available_scopes = @resource.computed_scopes(self)
          if @available_scopes.any?
            active_scope = if params[:scope_name].present?
                             @available_scopes.find { |s| s[:name].to_s == params[:scope_name].to_s }
                           else
                             @available_scopes.find { |s| s[:default] } || @available_scopes.first
                           end
            
            if active_scope && active_scope[:query].present?
              q_params.merge!(active_scope[:query])
              @active_scope_name = active_scope[:name]
            end
          end
          
          # 3. 处理顶栏关键字
          if params[:keyword].present?
            @search_term = params[:keyword]
            searchable_columns = @resource.model.columns.select { |c| [:string, :text].include?(c.type) }.map(&:name)
            if searchable_columns.any?
              search_key = searchable_columns.map { |name| "#{name}_cont" }.join("_or_")
              q_params[search_key] = @search_term
            end
          end

          # 4. 增强日期筛选逻辑：自动补全结束时间为 23:59:59
          q_params.each do |key, value|
            if key.to_s.end_with?("_lteq", "_lt") && value.present? && value.is_a?(String)
              # 如果值看起来像纯日期 (YYYY-MM-DD)
              if value =~ /^\d{4}-\d{2}-\d{2}$/
                begin
                  q_params[key] = Time.zone.parse(value).end_of_day
                rescue
                  # 解析失败保持原样
                end
              end
            end
          end

          @q = @resource.model.ransack(q_params)
          @q.sorts = 'created_at desc' if @q.sorts.empty? && @resource.model.column_names.include?("created_at")
          
          scope = @q.result(distinct: true)

          # 预加载
          includes_to_load = @resource.includes_list.dup
          @resource.list_fields.each do |field|
            field_name = field.name.to_sym
            includes_to_load << field_name if @resource.model.reflect_on_association(field_name)
            if @resource.model.reflect_on_association("#{field_name}_attachment".to_sym)
              includes_to_load << { "#{field_name}_attachment": :blob }
            end
          end
          scope = scope.includes(*includes_to_load.uniq) if includes_to_load.any?

          respond_to do |format|
            format.html do
              if turbo_frame_request? && turbo_frame_request_id == 'modal'
                render html: "<script>window.location.reload();</script>".html_safe, layout: false and return
              end
              @records = scope.page(params[:page]).per(params[:limit] || 10)
            end
            format.csv do
              export_count = scope.respond_to?(:count) ? scope.count : scope.size
              ZenAdmin::AuditLog.record(current_admin_user, @resource.model, 'export', note: "导出了 #{export_count} 条数据", request: request)
              send_data generate_csv(scope), 
                        filename: "#{@resource.model_name.underscore}_#{Time.current.strftime('%Y%m%d%H%M')}.csv",
                        type: 'text/csv; charset=utf-8'
            end
          end
        end
      end

      def show
        @record = @resource.model.find(params[:id])
        authorize @record, policy_class: ZenAdmin::ResourcePolicy
        render layout: false if turbo_frame_request?
      end

                      def new
                        @record = @resource.model.new
                        
                        # DEBUG LOGGING
                        permission_key = "#{@resource.name}:create"
                        has_permission = current_admin_user.can?(permission_key)
                        is_super = current_admin_user.respond_to?(:super_admin?) && current_admin_user.super_admin?
                        Rails.logger.error "🛑 SECURITY CHECK: User=#{current_admin_user.username} | Permission Key=[#{permission_key}] | Has Permission?=#{has_permission} | Is Super?=#{is_super}"
                
                        # 显式双重校验，防止 Pundit 策略推断异常
                        unless has_permission || is_super
                          raise Pundit::NotAuthorizedError, "not allowed to create? this #{@resource.name}"
                        end
                
                        authorize @record, policy_class: ZenAdmin::ResourcePolicy
                        render layout: false if turbo_frame_request?
                      end          
                def create
                  @record = @resource.model.new(permitted_params)
                  authorize @record, policy_class: ZenAdmin::ResourcePolicy
                  respond_to do |format|
                    if @record.save
                      ZenAdmin::AuditLog.record(current_admin_user, @record, 'create', changes: @record.attributes, request: request)
                      format.html { redirect_to ui_resource_index_path(@resource.name), notice: t('zen_admin.messages.created', resource: @resource.label) }
                      format.turbo_stream { flash.now[:notice] = t('zen_admin.messages.created', resource: @resource.label) }
                    else
                      format.html { render :new, status: :unprocessable_entity, layout: (false if turbo_frame_request?) }
                    end
                  end
                end
          
                def edit
                  @record = @resource.model.find(params[:id])
                  
                  # 显式双重校验
                  unless current_admin_user.can?("#{@resource.name}:update") || (current_admin_user.respond_to?(:super_admin?) && current_admin_user.super_admin?)
                    raise Pundit::NotAuthorizedError, "not allowed to update? this #{@resource.name}"
                  end
          
                  authorize @record, policy_class: ZenAdmin::ResourcePolicy
                  render layout: false if turbo_frame_request?
                end
      def update
        @record = @resource.model.find(params[:id])
        authorize @record, policy_class: ZenAdmin::ResourcePolicy
        respond_to do |format|
          if @record.update(permitted_params)
            ZenAdmin::AuditLog.record(current_admin_user, @record, 'update', changes: @record.saved_changes, request: request)
            format.html { redirect_to ui_resource_index_path(@resource.name), notice: t('zen_admin.messages.updated', resource: @resource.label) }
            format.turbo_stream { flash.now[:notice] = t('zen_admin.messages.updated', resource: @resource.label) }
          else
            format.html { render :edit, status: :unprocessable_entity, layout: (false if turbo_frame_request?) }
          end
        end
      end

      def destroy
        @record = @resource.model.find_by(id: params[:id])
        if @record
          authorize @record, policy_class: ZenAdmin::ResourcePolicy
          if params[:permanent] == 'true'
            ZenAdmin::AuditLog.record(current_admin_user, @record, 'destroy', changes: @record.attributes, request: request)
            @record.destroy
            notice_msg = "已永久删除该数据。"
          else
            ZenAdmin::TrashItem.move_to_trash(@record, current_admin_user)
            ZenAdmin::AuditLog.record(current_admin_user, @record, 'move_to_trash', note: "移至回收站", request: request)
            notice_msg = t('zen_admin.messages.moved_to_trash', resource: @resource.label)
          end
        else
          @trash_item = ZenAdmin::TrashItem.find(params[:id])
          authorize @resource.model, :destroy?, policy_class: ZenAdmin::ResourcePolicy
          @trash_item.destroy
          notice_msg = "已从回收站彻底清除。"
        end
        redirect_to ui_resource_index_path(@resource.name, scope: params[:scope]), notice: notice_msg
      end

      def restore
        @trash_item = ZenAdmin::TrashItem.find(params[:id])
        authorize @resource.model, :create?, policy_class: ZenAdmin::ResourcePolicy
        result = @trash_item.restore!
        if result[:success]
          ZenAdmin::AuditLog.record(current_admin_user, @resource.model, 'restore', note: "从回收站恢复了: #{@trash_item.resource_label}", request: request)
          redirect_to ui_resource_index_path(@resource.name), notice: t('zen_admin.messages.restored', resource: @resource.label)
        else
          redirect_to ui_resource_index_path(@resource.name, scope: 'trash'), alert: result[:message]
        end
      end

      def empty_trash
        authorize @resource.model, :destroy?, policy_class: ZenAdmin::ResourcePolicy
        items = ZenAdmin::TrashItem.where(resource_type: @resource.model_name)
        count = items.count
        items.destroy_all
        ZenAdmin::AuditLog.record(current_admin_user, @resource.model, 'empty_trash', note: "清空了 #{@resource.label} 的回收站", request: request)
        redirect_to ui_resource_index_path(@resource.name), notice: "已彻底清空回收站。"
      end

      def bulk_action
        ids = params[:ids] || []
        action_name = params[:bulk_operation].to_sym
        definition = @resource.batch_actions[action_name]
        
        if ids.any? && definition
          # 权限校验：删除操作查 destroy，自定义操作查对应权限点
          if action_name == :delete
            authorize @resource.model, :destroy?, policy_class: ZenAdmin::ResourcePolicy
          else
            # 检查自定义权限 (如 posts:publish)
            unless current_admin_user.can?("#{@resource.name}:#{action_name}") || (current_admin_user.respond_to?(:super_admin?) && current_admin_user.super_admin?)
              raise Pundit::NotAuthorizedError, "not allowed to perform #{action_name} on #{@resource.name}"
            end
          end

          records = @resource.model.where(id: ids)
          if definition[:method] && @resource.model.respond_to?(definition[:method])
            @resource.model.send(definition[:method], records)
          elsif definition[:handler]
            instance_exec(records, &definition[:handler])
          end
          ZenAdmin::AuditLog.record(current_admin_user, @resource.model, "bulk_#{action_name}", changes: { count: records.count, ids: ids }, request: request) unless @zen_admin_audited
          redirect_to ui_resource_index_path(@resource.name), notice: "操作成功。"
        else
          redirect_to ui_resource_index_path(@resource.name), alert: "操作失败。"
        end
      end

      def member_action
        @record = @resource.model.find(params[:id])
        action_name = params[:operation].to_sym
        definition = @resource.member_actions[action_name]
        
        if definition
          # 权限校验
          unless current_admin_user.can?("#{@resource.name}:#{action_name}") || (current_admin_user.respond_to?(:super_admin?) && current_admin_user.super_admin?)
            raise Pundit::NotAuthorizedError, "not allowed to perform #{action_name} on #{@resource.name}"
          end

          instance_exec(@record, &definition[:handler]) if definition[:handler]
          @record.send(definition[:method]) if definition[:method] && @record.respond_to?(definition[:method])
          ZenAdmin::AuditLog.record(current_admin_user, @record, "member_#{action_name}", request: request) unless @zen_admin_audited
          redirect_back fallback_location: ui_resource_index_path(@resource.name), notice: "操作成功。"
        else
          redirect_back fallback_location: ui_resource_index_path(@resource.name), alert: "操作未定义。"
        end
      end

      private

      def set_time_zone
        tz = ZenAdmin.configuration.try(:time_zone) || Time.zone.name
        Time.zone = tz
      end

      def generate_csv(scope)
        require 'csv'
        model_class = @resource.model
        physical_columns = model_class.column_names
        associations = model_class.reflect_on_all_associations
        multi_assoc_names = associations.select { |a| [:has_many, :has_and_belongs_to_many].include?(a.macro) }.reject { |a| a.name.to_s.start_with?('rich_text') || a.name.to_s.include?('attachment') }.map(&:name)
        rich_text_names = associations.select { |a| a.options[:class_name] == "ActionText::RichText" || a.name.to_s.start_with?("rich_text_") }.map { |a| a.name.to_s.gsub(/^rich_text_/, "").to_sym }
        attachment_names = associations.select { |a| a.options[:class_name] == "ActiveStorage::Attachment" || a.name.to_s.end_with?("_attachment") }.map { |a| a.name.to_s.gsub(/_attachment$/, "").to_sym }
        all_export_fields = (physical_columns + multi_assoc_names + rich_text_names + attachment_names).uniq
        
        CSV.generate(headers: true) do |csv|
          csv << all_export_fields.map { |f| model_class.human_attribute_name(f) }
          scope.find_each do |record|
            csv << all_export_fields.map do |field|
              value = record.send(field) rescue nil
              if value.is_a?(Time) || value.is_a?(DateTime) || value.is_a?(ActiveSupport::TimeWithZone)
                tz = ZenAdmin.configuration.try(:time_zone) || Time.zone.name
                value.in_time_zone(tz).strftime("%Y-%m-%d %H:%M")
              elsif value.respond_to?(:attached?)
                value.attached? ? Rails.application.routes.url_helpers.rails_blob_url(value, host: request.base_url) : "无"
              elsif value.class.name.include?("ActionText")
                value.to_plain_text
              elsif value.is_a?(ActiveRecord::Associations::CollectionProxy) || value.is_a?(Array)
                value.map { |i| i.try(:name) || i.try(:title) || i.try(:username) || i.to_s }.join(", ")
              elsif value.is_a?(ActiveRecord::Base)
                value.try(:name) || value.try(:title) || value.try(:username) || "##{value.id}"
              elsif field.to_s.end_with?("_id")
                assoc_name = field.to_s.gsub(/_id$/, "")
                if record.respond_to?(assoc_name) && (assoc = record.send(assoc_name))
                  assoc.try(:name) || assoc.try(:title) || value
                else
                  value
                end
              else
                value.to_s
              end
            end
          end
        end.sub(/^\n/, "\xEF\xBB\xBF")
      end

      def find_resource
        resource_name = params[:resource_name]
        begin
          model = resource_name.classify.constantize
          @resource = ZenAdmin::Registry.instance[model]
        rescue NameError
          @resource = nil
        end
        @resource = ZenAdmin::Registry.instance.all.find { |r| r.name == resource_name } unless @resource
        if @resource.nil?
          available = ZenAdmin::Registry.instance.all.map(&:name).join(", ")
          raise ActiveRecord::RecordNotFound, "资源 '#{resource_name}' 未注册。可用资源: [#{available}]"
        end
      end

      def permitted_params
        param_key = @resource.model.model_name.param_key
        permit_list = @resource.form_fields.map do |field|
          field.type == :multi_select ? { field.name => [] } : field.name
        end
        params.require(param_key).permit(permit_list)
      end
    end
  end
end