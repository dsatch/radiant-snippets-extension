# Radiant's own schema has this table, and so does an upgraded site. This is
# for when it doesn't.
class CreateSnippets < ActiveRecord::Migration[8.0]
  def up
    return if table_exists?(:snippets)

    create_table :snippets do |t|
      t.string :name, limit: 100, default: "", null: false
      t.string :filter_id, limit: 25
      t.text :content
      t.integer :lock_version, default: 0
      t.integer :created_by_id
      t.integer :updated_by_id
      t.timestamps null: true
      t.index :name, unique: true, name: "name"
    end
  end

  # The site's snippets stay.
  def down; end
end
