# db/migrate/20251013121000_seed_discogs_genres.rb
class SeedDiscogsGenres < ActiveRecord::Migration[7.2]
  # petit modèle local à la migration (évite de dépendre de app/models/genre.rb)
  class Genre < ApplicationRecord
    self.table_name = "genres"
  end

  GENRES = [
    "Blues",
    "Brass & Military",
    "Children's",
    "Classical",
    "Electronic",
    "Folk, World, & Country",
    "Funk / Soul",
    "Hip-Hop",
    "Jazz",
    "Latin",
    "Non-Music",
    "Pop",
    "Reggae",
    "Rock"
  ].freeze

  def up
    rows = GENRES.map { |name|
      { name: name, slug: name.parameterize, created_at: Time.current, updated_at: Time.current }
    }
    # nécessite un index unique sur :slug (ex: index_genres_on_slug)
    Genre.insert_all(rows, unique_by: :index_genres_on_slug)
  end

  def down
    Genre.where(slug: GENRES.map(&:parameterize)).delete_all
  end
end
