module ZenAdmin
  class Engine < ::Rails::Engine
    isolate_namespace ZenAdmin

    initializer "zen_admin.i18n" do |app|
      app.config.i18n.default_locale = ZenAdmin.configuration.default_locale
      # Add engine locales to host app
      app.config.i18n.load_path += Dir[root.join("config", "locales", "**", "*.{rb,yml}")]
      
      # 设置 Rails 时区
      Time.zone = ZenAdmin.configuration.time_zone
      Groupdate.time_zone = Time.zone if defined?(Groupdate)
    end

    initializer "zen_admin.active_storage_csrf_fix" do
      ActiveSupport.on_load(:active_storage_direct_uploads_controller) do
        skip_before_action :verify_authenticity_token, raise: false
      end
    end

    initializer "zen_admin.assets" do |app|
      app.config.assets.paths << root.join("app/javascript")
    end

    initializer "zen_admin.importmap", before: "importmap" do |app|
      if app.config.respond_to?(:importmap)
        app.config.importmap.paths << root.join("config/importmap.rb")
        app.config.importmap.cache_sweepers << root.join("app/javascript")
      end
    end

    initializer "zen_admin.auto_discover_models" do
      Rails.application.config.to_prepare do
        # 1. 加载内置资源逻辑
        require_dependency ZenAdmin::Engine.root.join("lib/zen_admin/builtin")
        ZenAdmin::Builtin.register_active_storage_blob rescue nil

        # 2. 显式加载所有内置模型 (确保注册到 Registry)
        require_dependency ZenAdmin::Engine.root.join("app/models/zen_admin/asset")
        require_dependency ZenAdmin::Engine.root.join("app/models/zen_admin/trash_item")
        require_dependency ZenAdmin::Engine.root.join("app/models/zen_admin/audit_log")

        if ZenAdmin.configuration.rbac_enable
          require_dependency ZenAdmin::Engine.root.join("app/models/zen_admin/user")
          require_dependency ZenAdmin::Engine.root.join("app/models/zen_admin/role")
          require_dependency ZenAdmin::Engine.root.join("app/models/zen_admin/permission")
        end

        # 3. 扫描并加载宿主应用的模型
        files = Dir.glob(Rails.root.join("app/models/**/*.rb")) + Dir.glob(Rails.root.join("app/controllers/**/*.rb"))
        files.each do |file|
          next if File.directory?(file)
          begin
            require_dependency file
          rescue => e
            Rails.logger.debug "[ZenAdmin] Failed to load #{file}: #{e.message}"
          end
        end

        # 4. 自动同步权限点到数据库
        if ZenAdmin.configuration.rbac_enable
          ZenAdmin::Permission.sync_from_registry! rescue nil
        end
      end
    end
  end
end
