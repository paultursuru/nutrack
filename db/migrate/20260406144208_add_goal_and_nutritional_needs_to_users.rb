class AddGoalAndNutritionalNeedsToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :goal, :integer
    add_column :users, :nutritional_needs, :jsonb, default: {}
  end
end
