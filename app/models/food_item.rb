class FoodItem < ApplicationRecord
  MACRO_NUTRIENTS = %w[calories proteins carbohydrates fat saturated_fat fiber sugar salt].to_set.freeze

  MICRO_NUTRIENTS = %w[
    iron calcium magnesium phosphorus potassium copper zinc selenium iodine
    retinol beta_carotene vitamin_d2 vitamin_d3 alpha_tocopherol vitamin_k1
    vitamin_c vitamin_b1 vitamin_b2 vitamin_b3 vitamin_b5
    vitamin_b6 vitamin_b7 vitamin_b9 vitamin_b12
    cholesterol sodium manganese folic_acid
  ].to_set.freeze

  NUTRITION_KEYS = (MACRO_NUTRIENTS + MICRO_NUTRIENTS).freeze


  belongs_to :user
  # validates :name, presence: true
  # validates :quantity, presence: true
  validates :description, presence: true

  after_save :enrich_from_description_later, if: :description_previously_changed?
  before_save :set_consumation_date, if: :consumation_date_nil?

  broadcasts_refreshes_to ->(food_item) { [ food_item.user, "food_items" ] }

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

  def enrich_from_description_later
    EnrichFoodItemJob.perform_later(id)
  end

  def enrichment_fields_changed?
    description_previously_changed? || nutrition_label_previously_changed?
  end

  def validate_description_or_nutrition_label
    if description.blank? && nutrition_label.blank?
      errors.add(:base, "Description or nutrition label is required")
    end
  end

  def set_consumation_date
    self.consumation_date = Time.current
  end

  def consumation_date_nil?
    consumation_date.nil?
  end
end
