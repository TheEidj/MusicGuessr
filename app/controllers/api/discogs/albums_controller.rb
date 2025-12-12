# app/controllers/api/discogs/albums_controller.rb
module Api
  module Discogs
    class AlbumsController < ApplicationController
      protect_from_forgery with: :null_session
      before_action { request.format = :json }

      def random
        genre    = params[:genre].presence
        per_page = (params[:per_page] || 100).to_i.clamp(10, 100)
        max_slots = (params[:max_slots] || 3).to_i.clamp(1, 5)

        payload = DiscogsRandomAlbumService.new.call(genre: genre, per_page: per_page, max_slots: max_slots)
        render json: payload
      rescue => e
        Rails.logger.error("[Discogs] #{e.class}: #{e.message}")
        render json: { error: e.class.name, message: e.message }, status: 502
      end

      # Nouveau: cherche un release à partir d’un titre (optionnellement filtré par genre)
      def by_title
        title    = params[:title].to_s.strip
        artist    = params[:artist].presence
        genre     = params[:genre].presence
        max_slots = (params[:max_slots] || 3).to_i.clamp(1, 5)
        raise "title_required" if title.blank?

        begin
          payload = DiscogsByTitleService.new.call(title: title, artist: artist, genre: genre, max_slots: max_slots)
          render json: payload
        rescue => e
          Rails.logger.warn("[Discogs/by_title] #{e.class}: #{e.message} — fallback random")
          fallback = DiscogsRandomAlbumService.new.call(genre: genre, per_page: 100, max_slots: max_slots)
          render json: fallback # <-- 200 OK avec un payload valide
        end
      rescue => e
        Rails.logger.error("[Discogs] by_title #{e.class}: #{e.message}")
        render json: { error: e.class.name, message: e.message }, status: 502
      end
    end
  end
end
