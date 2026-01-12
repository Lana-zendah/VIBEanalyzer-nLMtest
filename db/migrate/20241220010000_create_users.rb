class CreateUsers < ActiveRecord::Migration[8.0]
  def change
    create_table :users do |t| # Removed id: :uuid
      t.string :firebase_uid, null: false
      t.string :email, null: false
      t.string :username
      t.string :profile_image_url

      t.timestamps
    end

    add_index :users, :firebase_uid, unique: true
    add_index :users, :email, unique: true
  end
end
