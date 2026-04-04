# NuTrack

NuTrack is a personal nutrition tracker built with Ruby on Rails 8.1. You describe what you ate in plain text, and the app figures out the rest: it identifies the food, estimates the quantity, fetches official French nutritional data, and tracks your daily intake against your caloric profile.

## How it works

1. **You type a food description** — e.g. "un grand verre de jus d'orange" or "200g de riz basmati cuit".
2. **The app searches the CIQUAL database** — the official French food composition table maintained by ANSES — and retrieves the nutritional profile for the closest matches (up to 5 results).
3. **A Mistral LLM agent picks the best match** and estimates the quantity in grams from your description.
4. **The backend converts all nutrients to milligrams** (except calories, kept in kcal) so the frontend can display values in g, mg, or µg as needed. Around 65 nutrients are captured per food item, including macronutrients, minerals, vitamins, fatty acid breakdown, and cholesterol.
5. **Your dashboard shows a real-time nutrition summary** — daily intake vs. your personal caloric needs, a 3-day history, macro/micro totals for the day, and a 30-day calorie chart.

## Stack

| Layer | Technology |
|---|---|
| Framework | Rails 8.1, Ruby |
| Database | PostgreSQL with JSONB for nutrition data |
| Background jobs | Solid Queue |
| Real-time updates | Solid Cable + Turbo Streams |
| Frontend | Hotwire (Turbo + Stimulus), Tailwind CSS |
| Charts | Chartkick + Groupdate |
| LLM | RubyLLM with Mistral (`mistral-small-latest`) |
| Nutrition data | CIQUAL (ANSES) |
| Auth | Rails `has_secure_password` (bcrypt) |
| Asset pipeline | Propshaft + Importmap |
| Job monitoring | Mission Control Jobs (`/jobs`) |

## Architecture

### LLM integration (RubyLLM)

The app uses [RubyLLM](https://github.com/crmne/ruby_llm) to interact with Mistral. A single agent — `NutritionAgent` — is configured with a structured output schema. It receives the user's food description along with the CIQUAL search results and returns:

- The food name (in French)
- The estimated quantity in grams
- The index of the best CIQUAL match

The agent does **not** return nutritional values. All nutrient extraction and unit conversion is handled deterministically by the `NutrientConverter` service. This keeps the LLM's job focused (identification + quantity estimation) and makes the nutritional data reliable.

### CIQUAL data

`CiqualSearchTool` queries the CIQUAL Elasticsearch endpoint at `ciqual.anses.fr` with fuzzy matching. It returns raw nutritional compositions per 100g with their original units (g, mg, µg).

`NutrientConverter` then:

- Maps CIQUAL English keys (e.g. `"Vitamin B1 or Thiamin (mg/100g)"`) to clean snake_case keys (`vitamin_b1`)
- Parses the source unit from the key name
- Converts everything to milligrams (g × 1000, µg × 0.001, mg × 1) — except calories which stay in kcal
- Scales values to the actual quantity consumed (`value × quantity / 100`)
- Handles CIQUAL quirks: `"< 0.5"` and `"traces"` become `0`

### Enrichment pipeline

When a `FoodItem` is saved with a new description, an `EnrichFoodItemJob` is enqueued via Solid Queue:

```
FoodItem saved
  → EnrichFoodItemJob (async)
    → CiqualSearchTool.execute (CIQUAL API)
    → NutritionAgent.ask (Mistral LLM)
    → NutrientConverter.convert (unit normalization)
    → FoodItem.update!(name, quantity, nutrition_data)
      → Turbo Stream broadcast (real-time UI refresh)
```

### Caloric profile

Users can set their physical profile (weight, height, birth date, gender, activity level). The app calculates their daily caloric needs using the Mifflin-St Jeor equation with an activity factor:

| Activity level | Factor |
|---|---|
| Sedentary | 1.2 |
| Light | 1.375 |
| Moderate | 1.55 |
| Heavy | 1.725 |
| Very heavy | 1.9 |

### Nutrition summary

The dashboard (`NutritionSummary` service) provides:

- **Daily caloric intake** vs. daily needs and the resulting deficit/surplus
- **3-day history** — calories for today, yesterday, and two days ago with total and average
- **Macro/micro totals for the day** — proteins, carbohydrates, fat, saturated fat, fiber, sugar, salt, iron, calcium, potassium, vitamins A and C
- **30-day calorie chart** — daily calorie intake over the last month (via Chartkick)

All aggregation is done in SQL directly on the JSONB `nutrition_data` column for performance.

## Setup

```bash
git clone <repo-url> && cd nutrack
bundle install
bin/rails db:create db:migrate

# Required environment variable
export MISTRAL_API_KEY=your_key_here or add it to your .env file

bin/rails server
```

The app requires a running PostgreSQL instance. Database configuration is in `config/database.yml` (defaults to `nutrack_development`).

## Data storage

Nutritional values are stored in a single JSONB column (`food_items.nutrition_data`). All values are in **milligrams** except `calories` which is in **kcal**. Example:

```json
{
  "calories": 44.8,
  "proteins": 700.0,
  "carbohydrates": 9190.0,
  "fat": 200.0,
  "fiber": 200.0,
  "sugar": 8400.0,
  "salt": 0.0,
  "vitamin_c": 50.0,
  "vitamin_b1": 0.09,
  "iron": 0.079,
  "calcium": 10.5,
  "potassium": 200.0,
  "cholesterol": 0.0,
  "omega3_epa": 0.0,
  "omega3_dha": 0.0
}
```

This allows the frontend to display in whatever unit makes sense (g for macros, mg for minerals, µg for vitamins) by simply dividing or multiplying.

## License

Private project.
