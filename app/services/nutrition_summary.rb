class NutritionSummary
  def initialize(food_items:)
    @food_items = food_items
  end

  def intake_today(key_item:)
    total(key_item: key_item, date_range: Date.today.beginning_of_day..Date.today.end_of_day)
  end

  def last_three_days_intake(key_item:)
    total(key_item: key_item, date_range: 3.days.ago..Time.current)
  end

  def last_30_days_intake(key_item:)
    total(key_item: key_item, date_range: 30.days.ago..Time.current)
  end

  def needs_today(key_item:)
    Current.user.daily_needs(key_item: key_item)
  end

  def difference_today(key_item:)
    intake_today(key_item: key_item) - needs_today(key_item: key_item)
  end

  def last_three_days_difference(key_item:)
    last_three_days_intake(key_item: key_item) - (needs_today(key_item: key_item) * 3)
  end

  def last_30_days_difference(key_item:)
    last_30_days_intake(key_item: key_item) - (needs_today(key_item: key_item) * 30)
  end

  def calories_per_day_last_30_days
    @food_items
      .unscope(:order)
      .where(consumation_date: 30.days.ago..Date.today.beginning_of_day)
      .group_by_day(:consumation_date)
      .sum(nutrition_sql("calories")) # The calories are stored in the nutrition_data
      .transform_keys { |date| date.strftime("%m/%d/%Y") }
  end

  private

  def total(key_item:, date_range:)
    @food_items.where(consumation_date: date_range).sum(nutrition_sql(key_item)).round(2)
  end

  def nutrition_sql(key)
    sanitized = key.to_s
    raise ArgumentError, "Invalid nutrition key: #{sanitized}" unless FoodItem::NUTRITION_KEYS.include?(sanitized)

    # Avoid SQL injection and still use Arel
    quoted = ActiveRecord::Base.connection.quote_string(sanitized)
    Arel.sql("COALESCE((nutrition_data->>'#{quoted}')::numeric, 0)")
  end
end
