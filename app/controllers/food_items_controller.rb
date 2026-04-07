class FoodItemsController < ApplicationController
  def index
    @food_items = Current.user.food_items.order(consumation_date: :desc)
    @nutrition_summary = NutritionSummary.new(food_items: @food_items)
  end

  def recap
    NutritionCoachJob.perform_later(Current.user.id)
    head :ok
  end

  def show
    @food_item = Current.user.food_items.find(params[:id])
  end

  def new
    @food_item = Current.user.food_items.new
  end

  def create
    @food_item = Current.user.food_items.new(food_item_params)
    if @food_item.save
      @food_items = Current.user.food_items.order(consumation_date: :desc)
      @nutrition_summary = NutritionSummary.new(food_items: @food_items)
      respond_to do |format|
        format.turbo_stream { render "shared/refresh_main" }
        format.html { redirect_to root_path }
      end
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @food_item = Current.user.food_items.find(params[:id])
  end

  def update
    @food_item = Current.user.food_items.find(params[:id])
    if @food_item.update(food_item_params)
      @food_items = Current.user.food_items.order(consumation_date: :desc)
      @nutrition_summary = NutritionSummary.new(food_items: @food_items)
      respond_to do |format|
        format.turbo_stream { render "shared/refresh_main" }
        format.html { redirect_to root_path }
      end
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @food_item = Current.user.food_items.find(params[:id])
    if @food_item.destroy
      @food_items = Current.user.food_items.order(consumation_date: :desc)
      @nutrition_summary = NutritionSummary.new(food_items: @food_items)
      respond_to do |format|
        format.turbo_stream { render "shared/refresh_main" }
        format.html { redirect_to root_path }
      end
    else
      flash.now[:alert] = "Failed to delete food item"
      render :index, status: :unprocessable_entity
    end
  end

  private
    def food_item_params
      params.require(:food_item).permit(:description, :nutrition_label, :consumation_date)
    end
end
