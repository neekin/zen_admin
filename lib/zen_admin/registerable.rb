module ZenAdmin
  module Registerable
    extend ActiveSupport::Concern

    class_methods do
      def zen_admin(&block)
        ZenAdmin.register(self, &block)
        
        # 自动授权 Ransack 搜索权限
        if respond_to?(:ransackable_attributes)
          define_singleton_method(:ransackable_attributes) { |auth_object = nil| column_names }
          define_singleton_method(:ransackable_associations) { |auth_object = nil| reflect_on_all_associations.map { |a| a.name.to_s } }
        end
      end
    end
  end
end
