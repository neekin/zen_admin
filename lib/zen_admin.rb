require "zen_admin/version"
require "zen_admin/engine"
require "zen_admin/configuration"
require "zen_admin/core"
require "zen_admin/registry"
require "zen_admin/schema"
require "zen_admin/registerable"
require "zen_admin/link_registerable"
require "zen_admin/authenticatable"
require "kaminari"
require "pundit"
require "ransack"

module ZenAdmin
  class << self
    def configuration
      @configuration ||= Configuration.new
    end

    def configure
      yield configuration
    end

    def register(model, &block)
      resource = Core::Resource.new(model)
      block.call(resource) if block_given?
      Registry.instance.register(resource)
    end

    def register_link(label, path, icon: "fas fa-link", visible: true, position: 10, permission: nil)
      Registry.instance.register_link(label, path, icon: icon, visible: visible, position: position, permission: permission)
    end
  end
end

# Auto-include in ActiveRecord::Base
ActiveSupport.on_load(:active_record) do
  include ZenAdmin::Registerable
end

# Auto-include in ActionController::Base

ActiveSupport.on_load(:action_controller) do

  include ZenAdmin::LinkRegisterable

  include ZenAdmin::Authenticatable
  
  helper ZenAdmin::ApplicationHelper

end
