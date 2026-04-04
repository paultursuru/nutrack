class PagesController < ApplicationController
  def home
    @food_items = Current.user.food_items.order(created_at: :desc)
    @nutrition_summary = NutritionSummary.new(food_items: @food_items)
  end
end
