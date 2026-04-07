class FoodItem < ApplicationRecord
  belongs_to :user
  # validates :name, presence: true
  # validates :quantity, presence: true
  validates :description, presence: true

  after_save :enrich_from_description_later, if: :description_previously_changed?
  after_create :set_consumation_date, if: :consumation_date_nil?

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
    self.update!(consumation_date: created_at)
  end

  def consumation_date_nil?
    consumation_date.nil?
  end
end
