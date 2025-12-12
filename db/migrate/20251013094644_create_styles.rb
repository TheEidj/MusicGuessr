class CreateStyles < ActiveRecord::Migration[8.0]
  def change
    create_table :styles do |t|
      t.string :name
      t.string :slug

      t.timestamps
      t.references :genre, null: false, foreign_key: true
    end
    add_index :styles, :name, unique: true
    add_index :styles, :slug, unique: true
  end
end
