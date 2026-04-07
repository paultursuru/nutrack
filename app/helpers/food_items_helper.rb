module FoodItemsHelper
  MICRO_NUTRIENTS = %w[
    iron calcium magnesium phosphorus potassium copper zinc selenium iodine
    retinol beta_carotene vitamin_d2 vitamin_d3 alpha_tocopherol vitamin_k1
    vitamin_c vitamin_b1 vitamin_b2 vitamin_b3 vitamin_b5
    vitamin_b6 vitamin_b7 vitamin_b9 vitamin_b12
    cholesterol sodium manganese folic_acid
  ].to_set.freeze

  def adapt_unit(key, value_in_mg)
    return "#{value_in_mg.round(1)} kcal" if key.to_s.dasherize == "calories"

    if MICRO_NUTRIENTS.include?(key.to_s.dasherize)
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
