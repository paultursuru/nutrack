class AddLastCoachingToUser < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :last_coaching, :text
    add_column :users, :last_coaching_at, :datetime
  end
end
