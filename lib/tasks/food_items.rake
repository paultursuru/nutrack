namespace :food_items do
  desc "Re-enrich all food items via EnrichFoodItemJob (queued asynchronously)"
  task refresh: :environment do
    food_items = FoodItem.where.not(description: [nil, ""])
    total = food_items.count

    abort "No food items to refresh." if total.zero?

    puts "Enqueuing #{total} food item(s) for re-enrichment..."

    food_items.find_each do |food_item|
      EnrichFoodItemJob.perform_later(food_item.id)
    end

    puts "Done. #{total} job(s) enqueued."
  end
end
