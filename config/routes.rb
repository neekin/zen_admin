ZenAdmin::Engine.routes.draw do
  next unless ZenAdmin.configuration.enable_ui

  root to: "dashboard#index"

  namespace :api do
    resources :resources, param: :resource_name
    get "schema/:resource", to: "schema#show"
  end

  namespace :ui do
    # Collection routes (Index, Create)
    get "resources/:resource_name", to: "resources#index", as: :resources
    post "resources/:resource_name", to: "resources#create"

    # Member/New routes
    scope "resources/:resource_name", as: :resource do
      get "new", to: "resources#new", as: :new
      get ":id/edit", to: "resources#edit", as: :edit
      get ":id", to: "resources#show", as: :detail
      match ":id", to: "resources#update", via: [:patch, :put], as: :show
      delete ":id", to: "resources#destroy"
    end
  end
end
