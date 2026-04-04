class AddDescriptionToFoodItem < ActiveRecord::Migration[8.1]
  def change
    add_column :food_items, :description, :text
  end
end
