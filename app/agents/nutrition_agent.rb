class NutritionAgent < RubyLLM::Agent
  model "mistral-small-latest"
  temperature 0

  instructions <<~PROMPT
    Tu es un expert en nutrition. À partir de la description d'un aliment et des données
    CIQUAL fournies, tu dois identifier l'aliment et estimer la quantité consommée.
    1. Choisis le résultat CIQUAL le plus pertinent parmi ceux fournis.
    2. Estime la quantité en grammes à partir de la description.
    Règles :
    - "name" : nom courant et clair de l'aliment (en français).
    - "quantity" : quantité en grammes (integer) estimée à partir de la description.
    - "ciqual_item_index" : index (0-based) du résultat CIQUAL le plus pertinent parmi
      la liste fournie. Mets -1 si aucun résultat CIQUAL n'est adapté.
  PROMPT

  schema do
    string  :name, description: "Nom de l'aliment"
    integer :quantity, description: "Quantité estimée en grammes"
    integer :ciqual_item_index, description: "Index (0-based) du résultat CIQUAL choisi, -1 si aucun"
  end
end
