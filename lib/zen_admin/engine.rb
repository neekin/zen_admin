module ZenAdmin
  class Engine < ::Rails::Engine
    isolate_namespace ZenAdmin

    initializer "zen_admin.assets" do |app|
      app.config.assets.paths << root.join("app/javascript")
    end

    initializer "zen_admin.importmap", before: "importmap" do |app|
      app.config.importmap.paths << root.join("config/importmap.rb")
      app.config.importmap.cache_sweepers << root.join("app/javascript")
    end

    initializer "zen_admin.auto_discover_models" do
      Rails.application.config.to_prepare do
        # Eager load all models in app/models to ensure ZenAdmin registration blocks are executed
        # This is necessary because in development, classes are lazy-loaded.
        files = Dir.glob(Rails.root.join("app/models/**/*.rb")) + Dir.glob(Rails.root.join("app/controllers/**/*.rb"))
        files.each do |file|
          next if File.directory?(file)
          begin
            require_dependency file
          rescue => e
            Rails.logger.debug "[ZenAdmin] Failed to load #{file}: #{e.message}"
          end
        end
      end
    end
  end
end
