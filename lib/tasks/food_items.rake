namespace :food_items do
  desc "Re-enrich all food items via EnrichFoodItemJob (queued asynchronously)"
  task refresh: :environment do
    food_items = FoodItem.where.not(description: [ nil, "" ])
    total = food_items.count

    abort "No food items to refresh." if total.zero?

    puts "Enqueuing #{total} food item(s) for re-enrichment..."

    food_items.find_each do |food_item|
      EnrichFoodItemJob.perform_later(food_item.id)
    end

    puts "Done. #{total} job(s) enqueued."
  end

  desc "Set consumation date for all food items"
  task set_consumation_date: :environment do
    food_items = FoodItem.where(consumation_date: nil)
    total = food_items.count

    abort "No food items to set consumation date." if total.zero?

    puts "Setting consumation date for #{total} food item(s)..."

    food_items.find_each do |food_item|
      food_item.update!(consumation_date: food_item.created_at)
    end

    puts "Done. #{total} food item(s) updated."
  end
end
