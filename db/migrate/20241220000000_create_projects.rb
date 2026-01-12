class CreateProjects < ActiveRecord::Migration[8.0]
  def change
    # enable_extension 'pgcrypto' - Removed for SQLite compatibility

    create_table :projects do |t| # Removed id: :uuid
      t.string :user_id, null: false # Keeping as string for Firebase UID
      t.string :name, null: false
      t.string :active_dataset_id # active_dataset_id will be a standard ID (integer)
      t.datetime :last_updated_at

      t.timestamps
    end

    add_index :projects, [:user_id, :name], unique: true
  end
end
