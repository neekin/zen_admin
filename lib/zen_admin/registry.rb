require "singleton"

module ZenAdmin
  class Registry
    include Singleton

    def initialize
      @resources = {}
      @links = []
    end

    def register(resource)
      @resources[resource.model_name] = resource
    end
    
    def register_link(label, path, icon:, visible:, position: 10)
      # Remove existing link with same label or path to allow updates/reloading
      @links.reject! { |l| l[:label] == label || l[:path] == path }
      @links << { label: label, path: path, icon: icon, visible: visible, position: position }
    end

    def menu_items
      items = []
      
      # Add Resources
      all.each do |r|
        next unless r.respond_to?(:menu_options) && r.menu_options[:visible]
        items << { type: :resource, object: r, position: r.menu_options[:position] || 10 }
      end
      
      # Add Links
      @links.each do |l|
        next unless l[:visible]
        items << { type: :link, object: l, position: l[:position] || 10 }
      end
      
      items.sort_by { |i| i[:position] }
    end

    def [](model)
      @resources[model.to_s]
    end

    def all
      @resources.values
    end
    
    def links
      @links
    end
  end
end
