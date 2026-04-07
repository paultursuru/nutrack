class PagesController < ApplicationController
  def home
    @food_items = Current.user.food_items.order(consumation_date: :desc)
    @nutrition_summary = NutritionSummary.new(food_items: @food_items)
    @daily_caloric_needs = Current.user.daily_caloric_needs
  end

  def edit_caloric_profile
    @user = Current.user
  end

  def update_caloric_profile
    @user = Current.user
    if @user.update(caloric_profile_params)
      @food_items = Current.user.food_items.order(consumation_date: :desc)
      @nutrition_summary = NutritionSummary.new(food_items: @food_items)
      respond_to do |format|
        format.turbo_stream { render "shared/refresh_main" }
        format.html { redirect_to root_path, notice: "Caloric profile updated successfully" }
      end
    else
      render :edit_caloric_profile, status: :unprocessable_entity
    end
  end

  private
    def caloric_profile_params
      params.require(:user).permit(:weight, :height, :birth_date, :activity_level, :gender, :goal)
    end
end
