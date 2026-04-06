class NutritionLabelAgent < RubyLLM::Agent
  model "mistral-small-latest"
  temperature 0

  instructions <<~PROMPT
    Tu es un expert en nutrition. À partir d'un texte copié-collé d'une étiquette
    nutritionnelle et éventuellement d'une description, extrais les valeurs pour 100g.
    Le texte peut être mal formaté (copié-collé d'un sachet).
    Normalise les unités : calories en kcal, tout le reste en mg (1g = 1000mg).
    Si une valeur est absente de l'étiquette, mets 0.
    Si une description est fournie, utilise-la pour le nom. Sinon, déduis le nom de l'étiquette.
    Estime la quantité totale consommée en grammes à partir du texte.
    Les valeurs nutritionnelles doivent rester pour 100g, la quantité sert à calculer l'apport réel.
  PROMPT

  schema do
    string  :name, description: "Nom de l'aliment"
    integer :quantity, description: "Quantité consommée en grammes"
    number  :calories, description: "Calories (kcal/100g)"
    number  :proteins, description: "Protéines (mg/100g)"
    number  :carbohydrates, description: "Glucides (mg/100g)"
    number  :fat, description: "Lipides (mg/100g)"
    number  :saturated_fat, description: "Acides gras saturés (mg/100g)"
    number  :fiber, description: "Fibres (mg/100g)"
    number  :sugar, description: "Sucres (mg/100g)"
    number  :salt, description: "Sel (mg/100g)"
    number  :iron, description: "Fer (mg/100g)"
    number  :potassium, description: "Potassium (mg/100g)"
    number  :calcium, description: "Calcium (mg/100g)"
    number  :magnesium, description: "Magnésium (mg/100g)"
    number  :zinc, description: "Zinc (mg/100g)"
    number  :vitamin_a, description: "Vitamine A (mg/100g) — 1µg = 0.001mg"
    number  :vitamin_c, description: "Vitamine C (mg/100g)"
    number  :vitamin_b1, description: "Vitamine B1 (mg/100g)"
  end
end
