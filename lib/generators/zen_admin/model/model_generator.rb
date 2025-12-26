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
          # Gather attributes for generation
          attrs = derived_attributes

          list_config = attrs.map { |a| "    field :#{a.name}" }.join("\n")
          form_config = attrs.map { |a| "    field :#{a.name}, type: :#{a.type}" }.join("\n")

          # Fallback if no attributes found
          if list_config.empty?
            list_config = "    # field :name\n    # field :created_at"
            form_config = "    # field :name, type: :string"
          end

          inject_into_class path, class_name do
            indent(<<-RUBY, 2)
zen_admin do |resource|
  resource.menu label: "#{class_name.pluralize.titleize}", visible: true

  resource.list do
#{list_config}
  end

  resource.form do
#{form_config}
  end
end
            RUBY
          end
          say "Added ZenAdmin configuration to #{class_name}", :green
        else
          say "Something went wrong. Model file #{path} still not found.", :red
        end
      end

      private

      def derived_attributes
        if attributes.any?
          attributes
        else
          # Try to introspect the existing model
          begin
            # We need to load the Rails environment to constantize
            klass = class_name.safe_constantize
            if klass && klass < ActiveRecord::Base
              # Filter out standard columns and try to be smart
              columns = klass.columns.reject { |c| %w[id created_at updated_at].include?(c.name) }
              columns.map do |c|
                Rails::Generators::GeneratedAttribute.new(c.name, c.type.to_s)
              end
            else
              []
            end
          rescue => e
            say "Could not introspect model #{class_name}: #{e.message}", :yellow
            []
          end
        end
      end
    end
  end
end
