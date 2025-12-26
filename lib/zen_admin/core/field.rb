module ZenAdmin
  module Core
    class Field
      attr_accessor :name, :type, :options, :required, :condition

      def initialize(name, type: :string, options: {}, required: false, condition: nil)
        @name = name
        @type = type
        @options = options
        @required = required
        @condition = condition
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
