require "singleton"

module ZenAdmin
  class Registry
    include Singleton

    def initialize
      @resources = {}
      @links = []
    end

    def register(resource)
      @resources[resource.model_name.to_s] = resource
    end
    
    def register_link(label, path, icon:, visible:, position: 10, permission: nil)
      @links.reject! { |l| l[:label] == label || l[:path] == path }
      @links << { label: label, path: path, icon: icon, visible: visible, position: position, permission: permission }
    end

    def menu_items
      raw_items = []
      
      # Collect resources
      all.each do |r|
        next unless r.respond_to?(:menu_options) && r.menu_options[:visible]
        raw_items << { 
          type: :resource, 
          object: r, 
          position: r.menu_options[:position] || 10,
          group: r.menu_options[:group] 
        }
      end

      # Collect links
      @links.each do |l|
        next unless l[:visible]
        raw_items << { 
          type: :link, 
          object: l, 
          position: l[:position] || 10,
          group: nil # Links currently don't support grouping in this iteration, or we can add it later
        }
      end

      # Grouping logic
      grouped_items = {}
      ungrouped_items = []

      raw_items.each do |item|
        if item[:group].present?
          group_name = item[:group]
          grouped_items[group_name] ||= { type: :group, label: group_name, items: [], position: nil }
          grouped_items[group_name][:items] << item
        else
          ungrouped_items << item
        end
      end

      # Calculate position for groups (min position of children)
      grouped_items.each do |_, group|
        group[:items].sort_by! { |i| i[:position] }
        group[:position] = group[:items].first[:position]
      end

      # Merge and sort
      final_list = ungrouped_items + grouped_items.values
      final_list.sort_by { |i| i[:position] }
    end

    def [](model_or_name)
      @resources[model_or_name.to_s]
    end

    def all
      @resources.values
    end
    
    def links
      @links
    end
  end
end
