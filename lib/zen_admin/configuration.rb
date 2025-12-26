module ZenAdmin
  class Configuration
    attr_accessor :enable_ui, :admin_path

    def initialize
      @enable_ui = true
      @admin_path = "/admin"
    end
  end
end
