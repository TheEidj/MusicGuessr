# app/models/style.rb
class Style < ApplicationRecord
  belongs_to :genre

  validates :name, presence: true, uniqueness: { scope: :genre_id, case_sensitive: false }
  validates :slug, presence: true, uniqueness: { scope: :genre_id }

  before_validation { self.slug ||= name&.parameterize }
end
