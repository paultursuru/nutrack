class NutritionSummary
  def initialize(food_items:)
    @food_items = food_items
  end

  def total_calories
    @food_items.sum(&:calories).round(2)
  end

  def total_proteins
    @food_items.sum(&:proteins).round(2)
  end

  def total_carbohydrates
    @food_items.sum(&:carbohydrates).round(2)
  end

  def total_fat
    @food_items.sum(&:fat).round(2)
  end

  def total_fiber
    @food_items.sum(&:fiber).round(2)
  end

  def total_sugar
    @food_items.sum(&:sugar).round(2)
  end

  def total_salt
    @food_items.sum(&:salt).round(2)
  end

  def last_three_days_summary
    @food_items.where(created_at: 3.days.ago..Time.current).sum(&:calories).round(2)
  end

  def last_three_days_average
    last_three_days_summary / 3
  end

  def calories_today
    @food_items.where(created_at: Date.today.beginning_of_day..Date.today.end_of_day).sum(&:calories).round(2)
  end

  def calories_yesterday
    @food_items.where(created_at: Date.yesterday.beginning_of_day..Date.yesterday.end_of_day).sum(&:calories).round(2)
  end

  def calories_two_days_ago
    @food_items.where(created_at: 2.days.ago.beginning_of_day..2.days.ago.end_of_day).sum(&:calories).round(2)
  end

  def calories_per_day_last_30_days
    @food_items
      .unscope(:order)
      .where(created_at: 30.days.ago..Time.current)
      .group_by_day(:created_at)
      .sum(Arel.sql("(nutrition_data->>'calories')::numeric"))
      .transform_keys { |date| date.strftime("%d/%m/%Y") }
  end
end
