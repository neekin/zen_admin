ZenAdmin::Engine.routes.draw do
  next unless ZenAdmin.configuration.enable_ui

  # 1. 静态路由优先级最高 (防止被作为资源名匹配)
  get    "login",  to: "sessions#new",     as: :login
  post   "login",  to: "sessions#create"
  delete "logout", to: "sessions#destroy", as: :logout
  root to: "dashboard#index"

  # 2. 动态资源路由 (直接挂载在 / 下)
  # /admin/posts, /admin/posts/5, etc.
  scope ":resource_name", module: "ui" do
    post "bulk_action", to: "resources#bulk_action", as: :ui_resource_bulk_action
    post ":id/member_action", to: "resources#member_action", as: :ui_resource_member_action
    post ":id/restore", to: "resources#restore", as: :ui_resource_restore
    delete "empty_trash", to: "resources#empty_trash", as: :ui_resource_empty_trash
    
    resources :resources, 
              as: :ui_resource, 
              path: "", 
              only: [:index, :new, :create, :edit, :update, :show, :destroy],
              param: :id
  end
end