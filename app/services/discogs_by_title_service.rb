# app/services/discogs_by_title_service.rb
require "discogs-wrapper"

class DiscogsByTitleService
  def initialize
    ua    = ENV.fetch("DISCOGS_USER_AGENT", "DiscogsGuessr")
    token = ENV["DISCOGS_USER_TOKEN"]
    @wrapper = token.present? ? Discogs::Wrapper.new(ua, user_token: token) : Discogs::Wrapper.new(ua)
  end

  def call(title:, artist:, genre: ,max_slots: 3)
    search = @wrapper.search(title, type: :release, artist: artist, per_page: 10)
    results = Array(search.results)
    raise "no_results" if results.empty?

    pick = results.first
    build_payload_from_pick(pick, genre, max_slots)
  end

  private

  def build_payload_from_pick(pick, genre, max_slots)
    release_id = pick.respond_to?(:type) && pick.type == "master" ? pick.main_release : pick.id
    release    = @wrapper.get_release(release_id)

    correct_styles_all = Array(release&.styles).map(&:to_s).reject(&:blank?).uniq
    raise "no_styles" if correct_styles_all.empty?
    slots = [correct_styles_all.length, max_slots].min
    correct_styles = correct_styles_all.first(slots)

    db_genre = ::Genre.find_by(name: genre) if genre.present?
    distractor_names =
      if db_genre
        db_genre.styles.where.not(name: correct_styles).order(Arel.sql('random()')).limit(slots * 3).pluck(:name)
      else
        []
      end

    candidates = (correct_styles + distractor_names).uniq.shuffle

    {
      album: {
        artist: extract_artists(release),
        title:  release.title,
        year:   (release.respond_to?(:year) ? release.year : nil),
        cover:  best_cover(pick, release),
        uri:    (release.respond_to?(:uri) ? release.uri : nil)
      },
      gameplay: {
        slots: slots,
        correct_styles: correct_styles,
        candidates: candidates
      }
    }
  end

  def extract_artists(release)
    if release.respond_to?(:artists) && release.artists
      release.artists.map { |a| a.respond_to?(:name) ? a.name : (a["name"] || a[:name]) }.compact
    else
      []
    end
  end

  def best_cover(pick, release)
    if release.respond_to?(:images) && release.images
      imgs = release.images
      primary = imgs.find { |i| (i.respond_to?(:type) ? i.type : i["type"]) == "primary" } || imgs.first
      uri = primary.respond_to?(:uri) ? primary.uri : primary&.dig("uri")
      return uri if uri.present?
    end
    return pick.cover_image if pick.respond_to?(:cover_image) && pick.cover_image.present?
    return pick.thumb       if pick.respond_to?(:thumb) && pick.thumb.present?
    nil
  end
end
