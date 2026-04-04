class FoodItem < ApplicationRecord
  belongs_to :user
  # validates :name, presence: true
  # validates :quantity, presence: true
  validates :description, presence: true

  after_create :enrich_from_description

  private

  def enrich_from_description
    response = NutritionAgent.new.ask(description)
    data = response.content
    update_columns(
      name: data["name"],
      quantity: data["quantity"],
      unit: data["unit"] || "g",
      nutrition_data: data.except("name", "quantity", "unit")
    )
  rescue RubyLLM::Error => e
    Rails.logger.error("NutritionAgent failed for FoodItem##{id}: #{e.message}")
  end
end
