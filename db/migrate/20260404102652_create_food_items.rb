class CreateFoodItems < ActiveRecord::Migration[8.1]
  def change
    create_table :food_items do |t|
      t.references :user, null: false, foreign_key: true
      t.string :name
      t.integer :quantity
      t.jsonb :nutrition_data

      t.timestamps
    end
  end
end
