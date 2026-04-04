class FoodItem < ApplicationRecord
  belongs_to :user
  # validates :name, presence: true
  # validates :quantity, presence: true
  validates :description, presence: true

  after_save :enrich_from_description_later, if: :description_previously_changed?

  broadcasts_refreshes_to ->(food_item) { [ food_item.user, "food_items" ] }

  def method_missing(method_name, *args)
    if nutrition_data&.key?(method_name.to_s)
      nutrition_data[method_name.to_s]
    else
      0
    end
  end

  def respond_to_missing?(method_name, include_private = false)
    nutrition_data&.key?(method_name.to_s) || super
  end

  private

  def enrich_from_description_later
    EnrichFoodItemJob.perform_later(id)
  end
end
