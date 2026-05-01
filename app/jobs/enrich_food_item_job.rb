class EnrichFoodItemJob < ApplicationJob
  retry_on RubyLLM::RateLimitError, wait: :exponential_backoff, attempts: 5
  retry_on RubyLLM::Error, wait: 5.seconds, attempts: 3

  NUTRITION_KEYWORDS = /\b(kcal|kj|lipides|glucides|protéines|fibres|sel|calories|énergie|graisses?\s+saturées|gras\s+saturés)\b/i

  def perform(food_item_id)
    food_item = FoodItem.find(food_item_id)

    if food_item.description.match?(NUTRITION_KEYWORDS)
      enrich_from_label(food_item)
    else
      enrich_from_ciqual(food_item)
    end
  end

  def enrich_from_ciqual(food_item)
    ciqual_results = CiqualSearchTool.new.execute(query: food_item.description)

    response = NutritionAgent.new.ask(build_prompt(food_item.description, ciqual_results))
    data = response.content

    quantity = data["quantity"].to_i
    nutrition_data = extract_nutrition(ciqual_results, data["ciqual_item_index"], quantity)

    # Fallback sur NutritionLabelAgent -> texte généré par le LLM - risque d'halucinations
    if nutrition_data.empty?
      nutrition_data = estimate_nutrition(data["name"], quantity)
    end

    food_item.update!(
      name: data["name"],
      quantity: quantity,
      unit: "g",
      nutrition_data: nutrition_data
    )
  end

  def enrich_from_label(food_item)
    response = NutritionLabelAgent.new.ask(build_label_prompt(food_item))
    data = response.content

    quantity = data["quantity"].to_i
    ratio = quantity / 100.0
    nutrition_per_100g = data.except("name", "quantity")
    nutrition_data = nutrition_per_100g.transform_values { |v| (v.to_f * ratio).round(4) }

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

  def estimate_nutrition(food_name, quantity)
    response = NutritionLabelAgent.new.ask(
      "Estime les valeurs nutritionnelles de : #{food_name}, quantité : #{quantity}g"
    )
    data = response.content
    ratio = quantity / 100.0
    data.except("name", "quantity").transform_values { |v| (v.to_f * ratio).round(4) }
  end

  def build_label_prompt(food_item)
    parts = []
    parts << "Description et valeurs nutritionnelles de l'emballage : #{food_item.description}"
  end

  def build_prompt(description, ciqual_data)
    <<~PROMPT
      Description de l'aliment : #{description}
      Données CIQUAL (pour 100g) :
      #{ciqual_data.to_json}
    PROMPT
  end
end
