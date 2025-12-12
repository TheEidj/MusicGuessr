# app/controllers/api/genres_controller.rb
module Api
  class GenresController < ApplicationController
    protect_from_forgery with: :null_session
    before_action { request.format = :json }

    def index
      genres = Genre.order(:name).select(:id, :name, :slug)
      render json: genres
    end

    def show
      g = Genre.find(params[:id])
      render json: {
        id: g.id, name: g.name, slug: g.slug,
        styles: g.styles.order(:name).pluck(:id, :name, :slug).map { |id, name, slug|
          { id:, name:, slug: }
        }
      }
    end
  end
end
