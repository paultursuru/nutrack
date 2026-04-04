module UsersHelper
  def activity_level_label(activity_level)
    case activity_level
    when "sedentary"
      "Sedentary (low or no exercise)"
    when "light"
      "Lightly active (light exercise 1-3 days/week)"
    when "moderate"
      "Moderately active (moderate exercise 3-5 days/week)"
    when "heavy"
      "Very active (intense exercise 6-7 days/week)"
    when "very_heavy"
      "Extremely active (physical work or double training)"
    else
      activity_level
    end
  end

  def activity_level_options
    User.activity_levels.keys.map { |key| [ activity_level_label(key), key ] }
  end
end
