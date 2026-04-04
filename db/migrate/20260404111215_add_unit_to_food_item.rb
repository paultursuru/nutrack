class AddUnitToFoodItem < ActiveRecord::Migration[8.1]
  def change
    add_column :food_items, :unit, :string
  end
end
