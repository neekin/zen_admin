module ZenAdmin
  module Core
    class Resource
      attr_accessor :name, :list_fields, :form_fields, :show_fields, :search_fields, :filters, :actions, :menu_options, :includes_list, :batch_actions, :member_actions, :resource_label_singular, :resource_label_plural, :soft_delete, :model_name, :scopes_list, :scopes_proc, :exportable

      def initialize(model)
        @model_name = model.to_s
        if model.respond_to?(:name)
          @name = model.name.underscore.pluralize
        else
          @name = model.to_s.underscore.pluralize
        end
        
        begin
          @resource_label_singular = model.model_name.human
          @resource_label_plural = model.model_name.human.pluralize
        rescue
          @resource_label_singular = model.to_s.humanize
          @resource_label_plural = @resource_label_singular.pluralize
        end

        @list_fields = []
        @form_fields = []
        @show_fields = []
        @search_fields = []
        @filters = []
        @actions = [:index, :new, :create, :edit, :update, :show, :destroy]
        @menu_options = { visible: true, label: nil, icon: nil, position: 10 }
        @includes_list = []
        @batch_actions = {}
        @member_actions = {}
        @scopes_list = []
        @scopes_proc = nil
        @soft_delete = true
        @exportable = false
      end

      def label(singular = nil, plural = nil)
        if singular
          @resource_label_singular = singular
          @resource_label_plural = plural || singular
        else
          translate_if_symbol(@resource_label_singular)
        end
      end

      def label_plural
        translate_if_symbol(@resource_label_plural)
      end

      def translate_if_symbol(val)
        if val.is_a?(Symbol)
          I18n.t(val, default: [model.model_name.human, val.to_s.split('.').last.humanize])
        else
          val
        end
      end

      def exportable!
        @exportable = true
      end

      def scope(name_or_proc = nil, label: nil, query: {}, default: false, &block)
        if block_given?
          @scopes_proc = block
        elsif name_or_proc.is_a?(Proc)
          @scopes_proc = name_or_proc
        else
          @scopes_list << { name: name_or_proc.to_sym, label: label, query: query, default: default }
        end
      end

      def computed_scopes(context = nil)
        results = @scopes_list.dup
        if @scopes_proc
          dynamic_results = context ? context.instance_exec(&@scopes_proc) : @scopes_proc.call
          results += Array(dynamic_results)
        end
        results
      end

      def batch_actions; @batch_actions || {}; end
      def member_actions; @member_actions || {}; end

      def member_action(name_or_array, label: nil, type: :default, icon: nil, confirm: nil, method: nil, url: nil, handler: nil, &block)
        if name_or_array.is_a?(Array)
          name_or_array.each do |config|
            name = config[:name]
            @member_actions[name.to_sym] = {
              name: name.to_sym,
              label: config[:label],
              icon: config[:icon],
              type: config[:type] || :default,
              confirm: config[:confirm],
              method: config[:method],
              url: config[:url],
              handler: config[:handler]
            }
          end
        else
          @member_actions[name_or_array.to_sym] = {
            name: name_or_array.to_sym,
            label: label,
            icon: icon,
            type: type,
            confirm: confirm,
            method: method,
            url: url,
            handler: handler || block
          }
        end
      end

      def enable_batch_actions(enabled = true)
        @batch_actions = {} if enabled && (@batch_actions.nil? || @batch_actions == false)
      end

      def batch_action(name_or_array, label: nil, type: :default, confirm: nil, method: nil, url: nil, handler: nil, &block)
        if name_or_array.is_a?(Array)
          name_or_array.each do |config|
            name = config[:name]
            @batch_actions[name.to_sym] = {
              name: name.to_sym,
              label: config[:label],
              type: config[:type] || :default,
              confirm: config[:confirm],
              method: config[:method],
              url: config[:url],
              handler: config[:handler]
            }
          end
        else
          @batch_actions[name_or_array.to_sym] = {
            name: name_or_array.to_sym,
            label: label,
            type: type,
            confirm: confirm,
            method: method,
            url: url,
            handler: handler || block
          }
        end
      end

      def search(&block); end
      def includes(*args); @includes_list.concat(args); end
      
      def menu(visible: true, label: nil, icon: nil, position: 10, group: nil)
        @menu_options = { visible: visible, label: label, icon: icon, position: position, group: group }
      end

      def model; @model_name.constantize; end
      def show(&block); dsl = FieldDSL.new(self, :show_fields); dsl.instance_eval(&block); end
      def list(&block); dsl = FieldDSL.new(self, :list_fields); dsl.instance_eval(&block); end
      def form(&block); dsl = FieldDSL.new(self, :form_fields); dsl.instance_eval(&block); end
      def filters(&block)
        if block_given?
          dsl = FieldDSL.new(self, :filters); dsl.instance_eval(&block)
        else
          @filters || []
        end
      end
      def filter_fields; @filters || []; end

      class FieldDSL
        def initialize(resource, target_attr); @resource = resource; @target = target_attr; end
        def field(name, type: :string, required: false, condition: nil, **options, &block)
          field_obj = ZenAdmin::Core::Field.new(name, type: type, options: options, required: required, condition: condition)
          field_obj.options[:formatter] = block if block_given?
          @resource.send(@target) << field_obj
        end
      end
    end
  end
end
