class PagesController < ApplicationController
  def home
    @food_items = Current.user.food_items
  end
end
