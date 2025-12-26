module ZenAdmin
  class ApplicationController < ActionController::Base
    include ZenAdmin::ApplicationHelper
    include ZenAdmin::Authenticatable
    include Pundit::Authorization

    def self.zen_admin_dashboard(template_path)
      ZenAdmin.configuration.custom_dashboard = template_path
    end

    rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized

    before_action :authenticate_admin!
    helper_method :current_admin_user

    def pundit_user
      current_admin_user
    end

    private

    def user_not_authorized
      flash[:alert] = "您没有执行此操作的权限。"
      redirect_back fallback_location: root_path
    end
  end
end
