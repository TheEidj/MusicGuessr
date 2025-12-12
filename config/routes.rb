# config/routes.rb
Rails.application.routes.draw do
  namespace :api, defaults: { format: :json } do
    # ✅ endpoints seed Chosic (deux urls possibles)
    get 'seed',               to: 'seed#chosic_titles'       # /api/seed
    get 'seed/chosic_titles', to: 'seed#chosic_titles'       # /api/seed/chosic_titles

    namespace :discogs do
      get 'random_album', to: 'albums#random'
      get 'by_title',     to: 'albums#by_title'
    end

    resources :genres, only: [:index, :show] do
      resources :styles, only: [:index]
    end
  end
end
