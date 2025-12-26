module ZenAdmin
  class Configuration
    attr_accessor :enable_ui, :admin_path, :username, :password, :rbac_enable, :default_locale, :custom_dashboard, :audit_log_enable, :time_zone

    def initialize
      @enable_ui = true
      @admin_path = "/admin"
      @username = "admin"
      @password = "password"
      @rbac_enable = false
      @default_locale = :"zh-CN"
      @custom_dashboard = nil
      @audit_log_enable = true
      @time_zone = "Beijing"
    end
  end
end
