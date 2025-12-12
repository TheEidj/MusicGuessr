# app/services/chosic_genre_titles_scraper.rb
require "httpx"
require "nokogiri"

class ChosicGenreTitlesScraper
  BASE = "https://www.chosic.com/genre-chart".freeze

  def initialize(genre_slug:)
    @slug = genre_slug
  end

  def call
    Rails.logger.info("[Chosic] fetch slug=#{@slug} url=#{url}")
    html = fetch_html!
    titles = extract_titles(html)
    Rails.logger.info("[Chosic] parsed titles=#{titles.size} first=#{titles.first.inspect}")
    titles
  rescue => e
    Rails.logger.warn("[Chosic] #{e.class}: #{e.message}")
    []
  end

  private

  def url = "#{BASE}/#{@slug}/albums/"

  def fetch_html!
    headers = {
      "User-Agent" => ENV.fetch("DISCOGS_USER_AGENT", "DiscogsGuessr/1.0 (+rails)"),
      "Accept" => "text/html,application/xhtml+xml",
      "Accept-Language" => "en-US,en;q=0.9,fr;q=0.8"
    }

    attempts = 0
    begin
      attempts += 1
      resp = HTTPX.with(timeout: { connect_timeout: 5, operation_timeout: 10 })
                  .get(url, headers: headers)
      Rails.logger.info("[Chosic] HTTP status=#{resp.status} attempt=#{attempts}")
      raise "HTTP #{resp.status}" unless resp.status == 200
      resp.to_s
    rescue => e
      raise if attempts >= 3
      sleep(0.4 * attempts)
      retry
    end
  end

  def extract_titles(html)
    doc = Nokogiri::HTML(html)
    titles = []

    # 1) Structure spécifique que tu as décrite
    doc.css('.wrapper-item-info').each do |wrap|
      title = wrap.xpath('text()[normalize-space()]').map(&:text).join(' ').squeeze(' ').strip
      artist = wrap.at_xpath('./div[1]')&.text&.strip
      next if title.empty?
      titles << { 'title' => title, 'artist' => artist }
    end
    titles.uniq { |h| [h['title']&.downcase, h['artist']&.downcase] }
  end
end
