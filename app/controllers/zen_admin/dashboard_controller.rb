module ZenAdmin
  class DashboardController < ApplicationController
    def index
      if ZenAdmin.configuration.custom_dashboard
        render ZenAdmin.configuration.custom_dashboard
      end
    end
  end
end
