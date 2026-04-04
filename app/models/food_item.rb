class FoodItem < ApplicationRecord
  belongs_to :user
  # validates :name, presence: true
  # validates :quantity, presence: true
  validates :description, presence: true

  after_create :enrich_from_description

  def method_missing(method_name, *args)
    if nutrition_data&.key?(method_name.to_s)
      nutrition_data[method_name.to_s]
    else
      super
    end
  end

  def respond_to_missing?(method_name, include_private = false)
    nutrition_data&.key?(method_name.to_s) || super
  end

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
