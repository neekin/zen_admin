module ZenAdmin
  module Authenticatable
    extend ActiveSupport::Concern

    included do
      helper_method :current_admin_user if respond_to?(:helper_method)
    end

    private

    def current_admin_user
      @current_admin_user ||= if session[:zen_admin_user_id] == "config_admin"
        # 定义一个简单的类来模拟拥有 can? 方法的用户
        Class.new do
          def username; ZenAdmin.configuration.username; end
          def can?(_permission); true; end # 硬编码管理员拥有所有权限
          def super_admin?; true; end
          def id; "config_admin"; end
        end.new
      elsif session[:zen_admin_user_id]
        ZenAdmin::User.find_by(id: session[:zen_admin_user_id])
      end
    end

    def authenticate_admin!
      unless current_admin_user
        redirect_to zen_admin.login_path
      end
    end

    # 手动记录审计日志的快捷方法
    def zen_admin_audit(resource, action, note: nil, changes: nil)
      @zen_admin_audited = true # 标记已手动审计
      ZenAdmin::AuditLog.record(
        current_admin_user, 
        resource, 
        action, 
        note: note, 
        changes: changes, 
        request: request
      )
    end
  end
end
