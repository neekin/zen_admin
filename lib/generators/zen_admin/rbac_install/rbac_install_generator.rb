require "rails/generators/active_record"

module ZenAdmin
  module Generators
    class RbacInstallGenerator < Rails::Generators::Base
      include ActiveRecord::Generators::Migration
      source_root File.expand_path("templates", __dir__)

      desc "安装 ZenAdmin RBAC 数据库支持"

      def invoke_base_install
        invoke "zen_admin:install"
      end

      def copy_migrations
        migration_template "create_zen_admin_rbac.rb.erb", "db/migrate/create_zen_admin_rbac.rb"
      end

      def enable_rbac_config
        path = "config/initializers/zen_admin.rb"
        if File.exist?(path)
          # 如果已经存在，则更新为 true
          if File.read(path).include?("config.rbac_enable")
            gsub_file path, /config\.rbac_enable\s*=\s*.*/, "config.rbac_enable = true"
          else
            # 插入在 configure 块的下一行
            inject_into_file path, after: "ZenAdmin.configure do |config|\n" do
              <<-RUBY
  # 开启 RBAC 数据库验证模式
  config.rbac_enable = true
              RUBY
            end
          end
        end
      end

      def add_seeds
        append_to_file "db/seeds.rb" do
          ERB.new(File.read(File.expand_path("templates/seeds.rb.erb", __dir__))).result
        end
      end

      def show_readme
        say "\nZenAdmin RBAC 迁移文件已生成！", :green
        say "接下来请运行: ", :yellow
        say "  bin/rails db:migrate", :white
        say "然后创建管理员账号: ", :yellow
        say "  bin/rails g zen_admin:admin_user", :white
      end
    end
  end
end
