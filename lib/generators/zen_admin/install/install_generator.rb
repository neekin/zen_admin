require "rails/generators/active_record"

module ZenAdmin
  module Generators
    class InstallGenerator < Rails::Generators::Base
      include ActiveRecord::Generators::Migration
      source_root File.expand_path("templates", __dir__)

      desc "安装 ZenAdmin 基础配置（硬编码登录模式）"

      def copy_initializer
        template "zen_admin.rb", "config/initializers/zen_admin.rb"
      end

      def copy_migrations
        migration_template "create_zen_admin_assets.rb.erb", "db/migrate/create_zen_admin_assets.rb"
        migration_template "create_zen_admin_audit_logs.rb.erb", "db/migrate/create_zen_admin_audit_logs.rb"
        migration_template "create_zen_admin_trash_items.rb.erb", "db/migrate/create_zen_admin_trash_items.rb"
      end

      def copy_models
        template "asset.rb", "app/models/zen_admin/asset.rb"
      end

      def copy_locales
        template "zh-CN.yml", "config/locales/zen_admin.zh-CN.yml"
      end

      def install_dependencies
        say "正在安装 Action Text 和 Active Storage 依赖...", :yellow
        rails_command "action_text:install"
        # 注意: action_text:install 也会顺带安装 active_storage:install
      end

      def add_routes
        route 'mount ZenAdmin::Engine => "/admin"'
      end

      def show_readme
        say "\nZenAdmin 基础配置安装成功！", :green
        say "你可以通过 config/initializers/zen_admin.rb 修改默认账号密码。", :yellow
        say "接下来请运行: ", :yellow
        say "  bin/rails db:migrate", :white
        say "直接访问 /admin 使用硬编码方式登录。", :white
        say "\n如果你需要基于数据库的角色权限管理，请运行：", :yellow
        say "  bin/rails g zen_admin:rbac_install", :white
      end
    end
  end
end