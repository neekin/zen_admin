module ZenAdmin
  module Registerable
    extend ActiveSupport::Concern

    class_methods do
      def zen_admin(&block)
        ZenAdmin.register(self, &block)
      end
    end
  end
end
