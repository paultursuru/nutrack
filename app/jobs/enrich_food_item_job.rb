class EnrichFoodItemJob < ApplicationJob
  retry_on RubyLLM::Error, wait: 5.seconds, attempts: 3

  def perform(food_item_id)
    food_item = FoodItem.find(food_item_id)
    ciqual_results = CiqualSearchTool.new.execute(query: food_item.description)

    response = NutritionAgent.new.ask(build_prompt(food_item.description, ciqual_results))
    data = response.content

    quantity = data["quantity"].to_i
    nutrition_data = extract_nutrition(ciqual_results, data["ciqual_item_index"], quantity)

    food_item.update!(
      name: data["name"],
      quantity: quantity,
      unit: "g",
      nutrition_data: nutrition_data
    )
  end

  private

  def extract_nutrition(ciqual_results, index, quantity)
    return {} unless ciqual_results.is_a?(Array) && index&.>=(0)

    chosen = ciqual_results.dig(index, :nutrients) || ciqual_results.dig(index, "nutrients")
    return {} unless chosen

    NutrientConverter.new(ciqual_nutrients: chosen, quantity: quantity).convert
  end

  def build_prompt(description, ciqual_data)
    <<~PROMPT
      Description de l'aliment : #{description}
      Données CIQUAL (pour 100g) :
      #{ciqual_data.to_json}
    PROMPT
  end
end
