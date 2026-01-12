class CreateDatasetsAndMessages < ActiveRecord::Migration[8.0]
  def change
    create_table :datasets do |t| # Removed id: :uuid
      t.references :project, null: false, foreign_key: { on_delete: :cascade } # Removed type: :uuid
      t.string :filename, null: false
      t.string :firebase_url, null: false
      t.string :gemini_file_uri
      t.datetime :gemini_upload_timestamp
      t.integer :size_mb

      t.timestamps
    end

    create_table :messages do |t| # Removed id: :uuid
      t.references :project, null: false, foreign_key: { on_delete: :cascade } # Removed type: :uuid
      t.string :role, null: false # user or assistant
      t.text :content, null: false
      t.boolean :is_report_trigger, default: false
      t.string :model_used

      t.timestamps
    end
  end
end
