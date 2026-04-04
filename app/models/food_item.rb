class FoodItem < ApplicationRecord
  belongs_to :user
  validates :name, presence: true
  validates :quantity, presence: true
end
