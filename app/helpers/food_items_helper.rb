module FoodItemsHelper
  def adapt_unit(key, value_in_mg)
    return "#{value_in_mg.round(1)} kcal" if key.to_s == "calories"
    if FoodItem::MICRO_NUTRIENTS.include?(key.to_s)
      "#{value_in_mg.round(2)} mg"
    else
      "#{(value_in_mg / 1_000.0).round(2)} g"
    end
  end

  def emoji_for_nutrient(key)
    case key
    when :calories
      "🔥"
    when :proteins
      "🍗"
    when :carbohydrates
      "🍞"
    when :fat
      "🧈"
    when :fiber
      "🥦"
    when :salt
      "🧂"
    else
      "🍎"
    end
  end
end
