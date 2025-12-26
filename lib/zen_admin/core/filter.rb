module ZenAdmin
  module Core
    class Filter
      attr_accessor :name, :type

      def initialize(name, type: :string)
        @name = name
        @type = type
      end

      def to_h
        { name: @name.to_s, type: @type.to_s }
      end
    end
  end
end
