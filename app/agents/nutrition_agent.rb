# app/agents/nutrition_agent.rb
class NutritionAgent < RubyLLM::Agent
  model "mistral-small-latest"
  temperature 0.9

  instructions <<~PROMPT
    Tu es un expert en nutrition. À partir de la description d'un aliment fournie par
    l'utilisateur, tu dois identifier précisément l'aliment et retourner ses informations
    nutritionnelles pour la quantité décrite.

    Règles :
    - "name" doit être le nom courant et clair de l'aliment (en français).
    - "quantity" est la quantité en grammes (integer) estimée à partir de la description.
    - "unit" est toujours "g".
    - Les valeurs nutritionnelles sont pour la quantité décrite, pas pour 100g.
    - Si tu ne peux pas déterminer une valeur, mets null.
  PROMPT

  schema do
    string  :name, description: "Nom de l'aliment"
    integer :quantity, description: "Quantité estimée en grammes"
    string  :unit, description: "Unité de mesure (toujours 'g')"
    number  :calories, description: "Calories (kcal)"
    number  :proteins, description: "Protéines (g)"
    number  :carbohydrates, description: "Glucides (g)"
    number  :fat, description: "Lipides (g)"
    number  :fiber, description: "Fibres (g)"
    number  :sugar, description: "Sucres (g)"
    number  :salt, description: "Sel (g)"
    number  :saturated_fat, description: "Acides gras saturés (g)"
    number  :vitamin_a, description: "Vitamine A (µg)"
    number  :vitamin_c, description: "Vitamine C (mg)"
    number  :calcium, description: "Calcium (mg)"
    number  :iron, description: "Fer (mg)"
    number  :potassium, description: "Potassium (mg)"
  end
end
