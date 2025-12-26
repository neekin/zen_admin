module ZenAdmin
  module Core
    class Field
      attr_accessor :name, :type, :options, :required, :condition

      def initialize(name, type: :string, options: {}, required: false, condition: nil, label: nil)
        @name = name
        @type = type
        @options = options
        @options[:label] = label if label
        @required = required
        @condition = condition
      end

      def label
        val = @options[:label]
        if val.is_a?(Symbol)
          I18n.t(val)
        else
          val || @name.to_s.humanize
        end
      end

      def to_h
        {
          name: @name.to_s,
          type: @type.to_s,
          required: @required,
          options: []
        }
      end
    end
  end
end
