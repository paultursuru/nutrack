class NutritionSummary
  def initialize(food_items:)
    @food_items = food_items
  end

  def total_calories
    @food_items.sum(&:calories)
  end

  def total_proteins
    @food_items.sum(&:proteins)
  end

  def total_carbohydrates
    @food_items.sum(&:carbohydrates)
  end

  def total_fat
    @food_items.sum(&:fat)
  end

  def total_fiber
    @food_items.sum(&:fiber)
  end

  def total_sugar
    @food_items.sum(&:sugar)
  end

  def total_salt
    @food_items.sum(&:salt)
  end

  def last_three_days_summary
    @food_items.where(created_at: 3.days.ago..Time.current).sum(&:calories)
  end

  def last_three_days_average
    last_three_days_summary / 3
  end
end
