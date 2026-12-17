class CreateKnowledge < ActiveRecord::Migration[8.1]
  def change
    create_table :sources do |t|
      t.references :company, null: false, foreign_key: true
      t.string :title, null: false
      t.timestamps
    end

    create_table :source_versions do |t|
      t.references :source, null: false, foreign_key: true
      t.string :label, null: false
      t.string :state, null: false, default: "pending"
      t.string :failure_reason
      t.timestamps

      # Anche due attivazioni contemporanee non lasciano due versioni attive.
      t.index :source_id, unique: true, where: "state = 'active'", name: "index_source_versions_one_active"
      t.check_constraint "state IN ('pending', 'processing', 'active', 'failed', 'retired')", name: "source_versions_state"
    end

    create_table :portions do |t|
      t.references :source_version, null: false, foreign_key: true
      t.integer :position, null: false
      t.integer :page, null: false
      t.string :title
      t.text :text, null: false
      t.timestamps
    end
  end
end
