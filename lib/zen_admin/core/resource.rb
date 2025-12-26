module ZenAdmin
  module Core
    class Resource
      attr_accessor :name, :list_fields, :form_fields, :show_fields, :filters, :actions, :menu_options, :includes_list
      attr_reader :model_name

      def initialize(model)
        @model_name = model.to_s
        if model.respond_to?(:name)
          @name = model.name.underscore.pluralize
        else
          @name = model.to_s.underscore.pluralize
        end
        @list_fields = []
        @form_fields = []
        @show_fields = []
        @filters = []
        @actions = []
        @menu_options = { visible: true, label: nil, icon: nil, position: 10 }
        @includes_list = []
      end

      def includes(*args)
        @includes_list.concat(args)
      end

      def menu(visible: true, label: nil, icon: nil, position: 10)
        @menu_options = { visible: visible, label: label, icon: icon, position: position }
      end

      def model
        @model_name.constantize
      end

      def show(&block)
        dsl = FieldDSL.new(self, :show_fields)
        dsl.instance_eval(&block)
      end

      def list(&block)
        dsl = FieldDSL.new(self, :list_fields)
        dsl.instance_eval(&block)
      end

      def form(&block)
        dsl = FieldDSL.new(self, :form_fields)
        dsl.instance_eval(&block)
      end

      def filters(&block)
        dsl = FilterDSL.new(self, :filters)
        dsl.instance_eval(&block)
      end

      class FieldDSL
        def initialize(resource, target_attr)
          @resource = resource
          @target = target_attr
        end

        def field(name, type: :string, required: false, condition: nil, **options)
          @resource.send(@target) << ZenAdmin::Core::Field.new(name, type: type, options: options, required: required, condition: condition)
        end
      end

      class FilterDSL
        def initialize(resource, target_attr)
          @resource = resource
          @target = target_attr
        end

        def filter(name, type: :string)
          @resource.send(@target) << ZenAdmin::Core::Filter.new(name, type: type)
        end
      end
    end
  end
end
