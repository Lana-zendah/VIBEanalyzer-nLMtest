class CreateReports < ActiveRecord::Migration[8.0]
  def change
    create_table :reports do |t|
      t.string :title
      t.text :content
      t.references :project, null: false, foreign_key: true

      t.timestamps
    end
  end
end
