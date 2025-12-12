# db/migrate/XXXXXXXXXXXX_fix_style_uniqueness_indexes.rb
class FixStyleUniquenessIndexes < ActiveRecord::Migration[7.2]
  def change
    # supprime d’anciens index si présents (safe: if_exists)
    remove_index :styles, :name, if_exists: true
    remove_index :styles, :slug, if_exists: true
    remove_index :styles, [:genre_id, :name], if_exists: true
    remove_index :styles, [:genre_id, :slug], if_exists: true

    # index unique correct
    add_index :styles, [:genre_id, :slug], unique: true, name: :index_styles_on_genre_id_and_slug

    # (optionnel) index non unique utiles
    add_index :styles, [:genre_id, :name], name: :index_styles_on_genre_id_and_name
    add_index :styles, :name unless index_exists?(:styles, :name) # non unique
  end
end
