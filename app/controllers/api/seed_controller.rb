# app/controllers/api/seed_controller.rb
class Api::SeedController < ApplicationController
  protect_from_forgery with: :null_session
  before_action { request.format = :json }

  def chosic_titles
    genre = params[:genre].presence || "rock"
    slug  = params[:slug].presence  || genre.parameterize
    count = params[:count].to_i
    count = 5  if count <= 0
    count = 50 if count > 50

    cache_key = "chosic:titles:#{slug}:v1"
    force = ActiveModel::Type::Boolean.new.cast(params[:force])

    if force
      Rails.logger.info("[Chosic] FORCE refresh #{cache_key} (genre=#{genre}, slug=#{slug})")
      titles = ChosicGenreTitlesScraper.new(genre_slug: slug).call
      Rails.cache.write(cache_key, titles, expires_in: 24.hours)
      cache_hit = false
    else
      cache_hit = true
      titles = Rails.cache.fetch(cache_key, expires_in: 24.hours) do
        cache_hit = false
        ChosicGenreTitlesScraper.new(genre_slug: slug).call
      end
    end
    pp titles
    picked = titles
    picked = picked.sample(count) if picked.size > count

    Rails.logger.info("[Chosic] cache_key=#{cache_key} hit=#{cache_hit} total=#{titles.size} picked=#{picked.size}")

    render json: {
      genre:, slug:, titles: picked,
      meta: { cache_key:, cache_hit:, total: titles.size, returned: picked.size }
    }
  end
end
