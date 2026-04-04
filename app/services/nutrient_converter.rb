class NutrientConverter
  MG_PER_G  = 1_000.0
  MG_PER_UG = 0.001

  UNIT_TO_MG = { "g" => MG_PER_G, "mg" => 1.0, "µg" => MG_PER_UG }.freeze

  SKIP_KEYS = Set[
    "Energy, Regulation EU No 1169/2011 (kJ/100g)",
    "Energy, N x Jones' factor, with fibres (kJ/100g)",
    "Energy, N x Jones' factor, with fibres (kcal/100g)",
    "Protein, crude, N x 6.25 (g/100g)"
  ].freeze

  KEY_MAPPING = {
    "Energy, Regulation EU No 1169/2011 (kcal/100g)"          => "calories",
    "Water (g/100g)"                                          => "water",
    "Ash (g/100g)"                                            => "ash",
    "Salt (g/100g)"                                           => "salt",
    "Sodium (mg/100g)"                                        => "sodium",
    "Magnesium (mg/100g)"                                     => "magnesium",
    "Phosphorus (mg/100g)"                                    => "phosphorus",
    "Potassium (mg/100g)"                                     => "potassium",
    "Calcium (mg/100g)"                                       => "calcium",
    "Manganese (mg/100g)"                                     => "manganese",
    "Iron (mg/100g)"                                          => "iron",
    "Copper (mg/100g)"                                        => "copper",
    "Zinc (mg/100g)"                                          => "zinc",
    "Selenium (µg/100g)"                                      => "selenium",
    "Iodine (µg/100g)"                                        => "iodine",
    "Protein (g/100g)"                                        => "proteins",
    "Carbohydrate (g/100g)"                                   => "carbohydrates",
    "Sugars (g/100g)"                                         => "sugar",
    "Fructose (g/100g)"                                       => "fructose",
    "Galactose (g/100g)"                                      => "galactose",
    "Glucose (g/100g)"                                        => "glucose",
    "Lactose (g/100g)"                                        => "lactose",
    "Maltose (g/100g)"                                        => "maltose",
    "Sucrose (g/100g)"                                        => "sucrose",
    "Starch (g/100g)"                                         => "starch",
    "Polyols (g/100g)"                                        => "polyols",
    "Fibres (g/100g)"                                         => "fiber",
    "Fat (g/100g)"                                            => "fat",
    "FA saturated (g/100g)"                                   => "saturated_fat",
    "FA mono (g/100g)"                                        => "monounsaturated_fat",
    "FA poly (g/100g)"                                        => "polyunsaturated_fat",
    "FA 4:0 (g/100g)"                                         => "fa_4_0",
    "FA 6:0 (g/100g)"                                         => "fa_6_0",
    "FA 8:0 (g/100g)"                                         => "fa_8_0",
    "FA 10:0 (g/100g)"                                        => "fa_10_0",
    "FA 12:0 (g/100g)"                                        => "fa_12_0",
    "FA 14:0 (g/100g)"                                        => "fa_14_0",
    "FA 16:0 (g/100g)"                                        => "fa_16_0",
    "FA 18:0 (g/100g)"                                        => "fa_18_0",
    "FA 18:1 n-9 cis (g/100g)"                                => "fa_18_1_oleic",
    "FA 18:2 9c,12c (n-6) (g/100g)"                           => "fa_18_2_linoleic",
    "FA 18:3 c9,c12,c15 (n-3) (g/100g)"                       => "fa_18_3_alpha_linolenic",
    "FA 20:4 5c,8c,11c,14c (n-6) (g/100g)"                    => "arachidonic_acid",
    "FA 20:5 5c,8c,11c,14c,17c (n-3) EPA (g/100g)"            => "omega3_epa",
    "FA 22:6 4c,7c,10c,13c,16c,19c (n-3) DHA (g/100g)"        => "omega3_dha",
    "Cholesterol (mg/100g)"                                   => "cholesterol",
    "Vitamin A activity, retinol equivalent (µg/100mg)"       => "vitamin_a",
    "Retinol (µg/100g)"                                       => "retinol",
    "Beta-carotene (µg/100g)"                                 => "beta_carotene",
    "Vitamin D (µg/100g)"                                     => "vitamin_d",
    "Vitamin D2 (ergocalciferol) (µg/100g)"                   => "vitamin_d2",
    "Vitamin D3 (cholecalciferol) (µg/100g)"                  => "vitamin_d3",
    "Vitamin K1 (µg/100g)"                                    => "vitamin_k1",
    "Vitamin C (mg/100g)"                                     => "vitamin_c",
    "Vitamin B1 or Thiamin (mg/100g)"                         => "vitamin_b1",
    "Vitamin B2 or Riboflavin (mg/100g)"                      => "vitamin_b2",
    "Vitamin B3 or Niacin (mg/100g)"                          => "vitamin_b3",
    "Vitamin B5 or Pantothenic acid (mg/100g)"                => "vitamin_b5",
    "Vitamin B6 (mg/100g)"                                    => "vitamin_b6",
    "Vitamin B9 or total folates (µg/100g)"                   => "vitamin_b9",
    "Vitamin B12 (µg/100g)"                                   => "vitamin_b12",
    "Folic acid (enrichment) (µg/100g)"                       => "folic_acid",
    "Alpha-tocopherol (vitamine E)(mg/100g)"                  => "vitamin_e",
    "Alcohol (g/100g)"                                        => "alcohol",
    "Organic acids (g/100g)"                                  => "organic_acids"
  }.freeze

  def initialize(ciqual_nutrients:, quantity:)
    @nutrients = ciqual_nutrients
    @ratio = quantity / 100.0
  end

  def convert
    result = {}

    @nutrients.each do |ciqual_key, raw_value|
      next if SKIP_KEYS.include?(ciqual_key)

      key  = normalize_key(ciqual_key)
      unit = extract_unit(ciqual_key)
      next unless key && unit

      value = parse_value(raw_value)
      converted = convert_to_mg(value, unit, key)
      next unless converted

      result[key] = (converted * @ratio).round(4)
    end

    result
  end

  private

  def normalize_key(ciqual_key)
    return KEY_MAPPING[ciqual_key] if KEY_MAPPING.key?(ciqual_key)

    name = ciqual_key.sub(/\s*\([^)]*\/100[gm]?\)\s*$/, "")
    name.strip.downcase.gsub(/[^a-z0-9]+/, "_").gsub(/\A_|_\z/, "")
  end

  def extract_unit(ciqual_key)
    match = ciqual_key.match(/\((g|mg|µg|kcal|kJ)\/100[gm]?\)/)
    match&.[](1)
  end

  def parse_value(raw_value)
    str = raw_value.to_s.strip
    return 0.0 if str.start_with?("<") || str.casecmp("traces").zero? || str == "-"

    str.tr(",", ".").to_f
  end

  def convert_to_mg(value, unit, key)
    return value if key == "calories"

    UNIT_TO_MG[unit]&.*(value)
  end
end
