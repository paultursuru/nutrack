class AddConsomationDateToFoodItem < ActiveRecord::Migration[8.1]
  def change
    add_column :food_items, :consumation_date, :datetime
  end
end
