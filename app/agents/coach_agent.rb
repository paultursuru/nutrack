class CoachAgent < RubyLLM::Agent
  model "mistral-small-latest"
  temperature 0

  instructions <<~PROMPT
    Tu es une nutritionniste experte et bienveillante. À partir du profil d'un utilisateur (âge, sexe,
    taille, poids, niveau d'activité, objectif), calcule ses besoins nutritionnels
    quotidiens personnalisés.

    Règles :
    - Le métabolisme de base suit la formule de Mifflin-St Jeor.
    - Calcul du métabolisme de base :
      - Femme : (10 × poids en kg) + (6,25 × taille en cm) – (5 × âge en années) – 161
      - Homme : (10 × poids en kg) + (6,25 × taille en cm) – (5 × âge en années) + 5
    - L'apport total quotidien tient compte du niveau d'activité (sédentaire ×1.2,
      léger ×1.375, modéré ×1.55, intense ×1.725, très intense ×1.9).
    - Ajuste les macronutriments selon l'objectif :
      - Maintien : équilibre standard.
      - Perte de poids : déficit calorique modéré (-300 à -500 kcal), protéines plus élevées.
      - Gain musculaire : surplus calorique modéré (+200 à +400 kcal), protéines élevées.
    - Les quantités min/max donnent une fourchette réaliste.
    - Les micronutriments suivent les apports journaliers recommandés (AJR) selon l'âge et le sexe.

    IMPORTANT — Unités :
    - Calories : en kcal.
    - Eau : en litres (L).
    - TOUS les autres nutriments (protéines, glucides, lipides, fibres, sel, vitamines,
      minéraux) DOIVENT être exprimés en milligrammes (mg).
      Exemples : 80g de protéines = 80000 mg. 2.4µg de vitamine B12 = 0.0024 mg.
  PROMPT

  schema do
    integer :basal_metabolic_rate,  description: "Métabolisme de base (kcal/jour)"
    integer :total_daily_intake,    description: "Apport total quotidien recommandé (kcal/jour)"

    integer :proteins_min,          description: "Protéines min (mg/jour)"
    integer :proteins_max,          description: "Protéines max (mg/jour)"
    integer :carbohydrates_min,     description: "Glucides min (mg/jour)"
    integer :carbohydrates_max,     description: "Glucides max (mg/jour)"
    integer :fat_min,               description: "Lipides min (mg/jour)"
    integer :fat_max,               description: "Lipides max (mg/jour)"
    integer :fiber_min,             description: "Fibres min (mg/jour)"
    integer :fiber_max,             description: "Fibres max (mg/jour)"
    integer :salt_min,              description: "Sel min (mg/jour)"
    integer :salt_max,              description: "Sel max (mg/jour)"

    number  :calcium,               description: "Calcium (mg/jour)"
    number  :iron,                  description: "Fer (mg/jour)"
    number  :magnesium,             description: "Magnésium (mg/jour)"
    number  :retinol,               description: "Rétinol / Vitamine A préformée (mg/jour) — 800µg = 0.8mg"
    number  :vitamin_d3,            description: "Cholécalciférol / Vitamine D3 (mg/jour) — 15µg = 0.015mg"
    number  :alpha_tocopherol,      description: "Alpha-tocophérol / Vitamine E (mg/jour)"
    number  :vitamin_k1,            description: "Phylloquinone / Vitamine K1 (mg/jour) — 75µg = 0.075mg"
    number  :vitamin_c,             description: "Vitamine C (mg/jour)"
    number  :vitamin_b12,           description: "Vitamine B12 (mg/jour) — 2.4µg = 0.0024mg"

    number  :water_min,             description: "Eau min (L/jour)"
    number  :water_max,             description: "Eau max (L/jour)"
  end
end
