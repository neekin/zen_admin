require "rails/generators/active_record"

module ZenAdmin
  module Generators
    class ModelGenerator < Rails::Generators::NamedBase
      argument :attributes, type: :array, default: [], banner: "field:type field:type"
      source_root File.expand_path("templates", __dir__)

      def create_model_if_missing
        path = File.join("app/models", class_path, "#{file_name}.rb")
        unless File.exist?(path)
          say "Model #{class_name} not found. Generating it...", :yellow
          generate "model", "#{class_name} #{attributes.map { |a| "#{a.name}:#{a.type}" }.join(' ')}"
        end
      end

      def inject_zen_admin_config
        path = File.join("app/models", class_path, "#{file_name}.rb")
        
        if File.exist?(path)
          @attrs = derived_attributes
          
          # 渲染模板
          template_path = File.expand_path("templates/zen_admin_config.rb.erb", __dir__)
          config_content = ERB.new(File.read(template_path), trim_mode: '-').result(binding)

          inject_into_class path, class_name do
            config_content
          end
          
          say "Successfully integrated ZenAdmin DSL into #{class_name}", :green
        else
          say "Error: Model file #{path} not found.", :red
        end
      end

      private

      # 获取模型属性，用于自动填充 list/form
      def derived_attributes
        if attributes.any?
          attributes
        else
          begin
            # 尝试从数据库加载（如果模型已存在）
            klass = class_name.safe_constantize
            if klass && klass < ActiveRecord::Base
              columns = klass.columns.reject { |c| %w[id created_at updated_at deleted_at].include?(c.name) }
              columns.map { |c| Rails::Generators::GeneratedAttribute.new(c.name, c.type.to_s) }
            else
              []
            end
          rescue
            []
          end
        end
      end

      # 内部绑定使用的变量
      def attrs
        @attrs || []
      end
    end
  end
end