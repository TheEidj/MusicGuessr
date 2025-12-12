# app/services/discogs_import_genres_styles.rb
require 'discogs-wrapper'

class DiscogsImportGenresStyles
  DEFAULT_PAGES = 5     # nombre de pages à scanner par genre (per_page=100) => ~500 releases/genre
  PER_PAGE      = 100

  def initialize(logger: Rails.logger)
    ua    = ENV.fetch("DISCOGS_USER_AGENT", "DiscogsGenreStyleImport")
    token = ENV["DISCOGS_USER_TOKEN"]
    @wrapper = token.present? ? Discogs::Wrapper.new(ua, user_token: token) : Discogs::Wrapper.new(ua)
    @logger  = logger
  end

  def call(pages: DEFAULT_PAGES)
    Genre.order(:name).find_each do |genre|
      import_for_genre(genre, pages: pages)
    end
  end

  private

  def import_for_genre(genre, pages:)
    @logger.info "→ Genre: #{genre.name}"
    seen = Set.new

    (1..pages).each do |page|
      search = @wrapper.search(nil,
                               type: :release,
                               genre: genre.name,
                               per_page: PER_PAGE,
                               page: page
      )
      results = Array(search.results)
      break if results.empty?

      results.each do |r|
        styles = styles_from_result(r)
        # fallback : aller chercher la release pour obtenir .styles si absent
        if styles.empty?
          rid = (r.respond_to?(:type) && r.type == 'master') ? r.main_release : r.id
          begin
            rel = @wrapper.release(rid)
            styles = Array(rel&.styles).map(&:to_s)
          rescue => e
            @logger.debug "release #{rid} fetch failed: #{e.class} #{e.message}"
          end
        end

        styles.each do |style_name|
          next if style_name.blank?

          slug = style_name.parameterize

          style = Style.find_or_initialize_by(genre_id: genre.id, slug: slug)
          style.name  ||= style_name
          style.genre ||= genre
          style.save!
        end
      end

      # petit throttle pour respecter l’API
      sleep 0.6
    end

    @logger.info "   Styles liés à #{genre.name}: #{genre.styles.count}"
  end

  def styles_from_result(r)
    # Discogs::Search::Result peut exposer style/styles selon la version
    if r.respond_to?(:style) && r.style
      Array(r.style).map(&:to_s)
    elsif r.respond_to?(:styles) && r.styles
      Array(r.styles).map(&:to_s)
    else
      []
    end
  end
end
