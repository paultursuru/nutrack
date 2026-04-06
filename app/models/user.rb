class User < ApplicationRecord
  has_secure_password
  has_many :sessions, dependent: :destroy
  has_many :food_items, dependent: :destroy

  enum :activity_level, [ :sedentary, :light, :moderate, :heavy, :very_heavy ]
  enum :gender, [ :male, :female ]
  enum :goal, [ :weight_loss, :muscle_gain, :maintenance ]

  normalizes :email_address, with: ->(e) { e.strip.downcase }

  validates :first_name, :last_name, presence: true

  PROFILE_FIELDS = %w[weight height birth_date activity_level gender goal].freeze

  after_commit :regenerate_nutritional_needs, if: :profile_changed?

  def full_name
    "#{first_name} #{last_name}"
  end

  def age
    Date.today.year - birth_date.year
  end

  def metabolic_base
    return 0 if weight.blank? || height.blank? || age.blank?

    if gender == "male"
      (10 * weight) + (6.25 * height) - (5 * age) + 5
    else
      (10 * weight) + (6.25 * height) - (5 * age) - 161
    end
  end

  def metabolic_base_factor
    case activity_level
    when "sedentary"
      1.2
    when "light"
      1.375
    when "moderate"
      1.55
    when "heavy"
      1.725
    when "very_heavy"
      1.9
    end
  end

  def daily_caloric_needs
    return 0 if metabolic_base.blank? || metabolic_base_factor.blank?

    metabolic_base * metabolic_base_factor
  end

  def daily_needs(key_item:)
    return 0 if nutritional_needs.blank?
    return daily_caloric_needs if key_item == :calories

    (nutritional_needs[key_item.to_s + "_min"] + nutritional_needs[key_item.to_s + "_max"]) / 2
  end

  private

  def profile_changed?
    PROFILE_FIELDS.any? { |field| saved_change_to_attribute?(field) }
  end

  def regenerate_nutritional_needs
    GenerateNutritionalNeedsJob.perform_later(id)
  end
end
