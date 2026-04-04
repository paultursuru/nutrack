module FoodItemsHelper
  def adapt_unit(key, value)
    return "#{value} kcal" if key == :calories || key == "calories"

    value > 1_000 ? "#{value / 1_000.0} g" : "#{value} mg"
  end
end
