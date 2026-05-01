class GenerateNutritionalNeedsJob < ApplicationJob
  retry_on RubyLLM::RateLimitError, wait: :exponential_backoff, attempts: 5
  retry_on RubyLLM::Error, wait: 5.seconds, attempts: 3

  GOAL_LABELS = {
    "weight_loss" => "perte de poids",
    "muscle_gain" => "gain musculaire",
    "maintenance" => "maintien"
  }.freeze

  ACTIVITY_LABELS = {
    "sedentary"  => "sédentaire",
    "light"      => "légèrement actif",
    "moderate"   => "modérément actif",
    "heavy"      => "très actif",
    "very_heavy" => "extrêmement actif"
  }.freeze

  GENDER_LABELS = {
    "male"   => "homme",
    "female" => "femme"
  }.freeze

  def perform(user_id)
    user = User.find(user_id)
    return unless profile_complete?(user)

    response = CoachAgent.new.ask(build_prompt(user))

    user.update!(nutritional_needs: response.content)
  end

  private

  def profile_complete?(user)
    user.weight.present? && user.height.present? &&
      user.birth_date.present? && user.gender.present? &&
      user.activity_level.present? && user.goal.present?
  end

  def build_prompt(user)
    <<~PROMPT
      Profil :
      - Âge : #{user.age} ans
      - Sexe : #{GENDER_LABELS[user.gender]}
      - Taille : #{user.height} cm
      - Poids : #{user.weight} kg
      - Niveau d'activité : #{ACTIVITY_LABELS[user.activity_level]}
      - Objectif : #{GOAL_LABELS[user.goal]}
    PROMPT
  end
end
