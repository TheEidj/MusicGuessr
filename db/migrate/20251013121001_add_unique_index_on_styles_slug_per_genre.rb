class AddUniqueIndexOnStylesSlugPerGenre < ActiveRecord::Migration[8.0]
  def change
    add_index :styles, [:genre_id, :slug], unique: true
  end
end
