module ZenAdmin
  module LinkRegisterable
    extend ActiveSupport::Concern

    class_methods do
      def zen_admin_link(label, path, icon: "fas fa-link", visible: true, position: 10, permission: nil)
        ZenAdmin.register_link(label, path, icon: icon, visible: visible, position: position, permission: permission)
      end
    end
  end
end
