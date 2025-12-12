# app/services/discogs_random_album_service.rb
require 'discogs-wrapper'

class DiscogsRandomAlbumService
  def initialize
    ua    = ENV.fetch("DISCOGS_USER_AGENT", "DiscogsPriceGuessr")
    token = ENV["DISCOGS_USER_TOKEN"]
    @wrapper = token.present? ? Discogs::Wrapper.new(ua, user_token: token) : Discogs::Wrapper.new(ua)
  end

  def call(genre:, per_page: 100, max_slots: 3)
    raise "genre_required" if genre.blank?

    # 1) Recherche d’un release populaire dans le genre
    search = @wrapper.search(
      nil,
      type:     :release,
      genre:    genre,
      format:   "Vinyl",
      q:        'format:"Album" format:"LP" -Compilation -Unofficial -Promo -Single -Live',
      per_page: per_page
    )
    results = Array(search.results)
    raise "no_results" if results.empty?

    pick = results.sort_by { |r| -community_have(r) }.first(50).sample or raise "no_results"

    # 2) Release détaillée (gère master → main_release)
    release_id = pick.respond_to?(:type) && pick.type == "master" ? pick.main_release : pick.id
    release    = @wrapper.get_release(release_id)

    # 3) Styles “corrects” (ordre tel que renvoyé par l’API)
    correct_styles_all = Array(release&.styles).map(&:to_s).reject(&:blank?).uniq
    raise "no_styles" if correct_styles_all.empty?

    slots = [correct_styles_all.length, max_slots].min
    correct_styles = correct_styles_all.first(slots)

    # 4) Distracteurs depuis la BDD (même genre)
    #    On part du genre par son nom (ex: "Rock"), récupère styles BDD dans ce genre
    db_genre = ::Genre.find_by(name: genre)
    distractor_names =
      if db_genre
        db_genre.styles.where.not(name: correct_styles).order(Arel.sql('random()')).limit(slots * 3).pluck(:name)
      else
        [] # si pas en BDD (dev), on met 0 distracteurs, on ne casse pas
      end

    # 5) Liste de candidats mélangés (corrects + distracteurs)
    candidates = (correct_styles + distractor_names).uniq
    candidates.shuffle!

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
        correct_styles: correct_styles, # ordre à retrouver
        candidates: candidates
      }
    }
  end

  private

  def community_have(obj)
    c = obj.respond_to?(:community) ? obj.community : nil
    return c["have"].to_i  if c.is_a?(Hash) && c["have"]
    return c.have.to_i     if c && c.respond_to?(:have)
    0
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
