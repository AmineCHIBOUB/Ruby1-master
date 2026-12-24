Rails.application.routes.draw do
  devise_for :users
  root "tableaux#show"
  resources :weight_entries, path: "mesures", except: %i[show new] do
    post :importer, on: :collection
  end
  resource :objectif, only: :update
  post "demo", to: "demos#create"
  get "up", to: "rails/health#show", as: :rails_health_check
end
