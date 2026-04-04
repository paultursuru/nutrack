class NutritionSummary
  def initialize(food_items:)
    @food_items = food_items
  end

  def total(key_item:, date_range: Time.current.beginning_of_day..Time.current.end_of_day)
    @food_items.where(created_at: date_range).sum(nutrition_sql(key_item)).round(2)
  end

  def last_three_days_summary
    @food_items.where(created_at: 3.days.ago..Time.current).sum(nutrition_sql("calories")).round(2)
  end

  def last_three_days_average
    return 0 if last_three_days_summary.zero?

    (last_three_days_summary / 3).round(2)
  end

  def calories_today
    total(key_item: :calories, date_range: Date.today.beginning_of_day..Date.today.end_of_day)
  end

  def calories_yesterday
    total(key_item: :calories, date_range: Date.yesterday.beginning_of_day..Date.yesterday.end_of_day)
  end

  def calories_two_days_ago
    total(key_item: :calories, date_range: 2.days.ago.beginning_of_day..2.days.ago.end_of_day)
  end

  def calories_per_day_last_30_days
    @food_items
              .unscope(:order)
              .where(created_at: 30.days.ago..Time.current)
              .group_by_day(:created_at)
              .sum(nutrition_sql("calories"))
              .transform_keys { |date| date.strftime("%d/%m/%Y") }
  end

  def total_in_grams(key_item:, date_range: Time.current.beginning_of_day..Time.current.end_of_day)
    total(key_item: key_item, date_range: date_range) / 1_000.0
  end

  private

  def nutrition_sql(key)
    Arel.sql("COALESCE((nutrition_data->>'#{key}')::numeric, 0)")
  end
end
