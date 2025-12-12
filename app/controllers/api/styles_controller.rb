# app/controllers/api/styles_controller.rb
module Api
  class StylesController < ApplicationController
    protect_from_forgery with: :null_session
    before_action { request.format = :json }

    def index
      genre = Genre.find(params[:genre_id])
      styles = genre.styles.order(:name).select(:id, :name, :slug)
      render json: styles
    end
  end
end
