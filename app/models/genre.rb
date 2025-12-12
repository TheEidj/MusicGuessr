# app/models/genre.rb
class Genre < ApplicationRecord
  has_many :styles, dependent: :destroy
end

# app/models/style.rb
class Style < ApplicationRecord
  belongs_to :genre
  validates :name, :slug, presence: true
  # (optionnel) unicité par genre :
  validates :slug, uniqueness: { scope: :genre_id }
end
