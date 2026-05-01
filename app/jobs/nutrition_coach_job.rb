class NutritionCoachJob < ApplicationJob
  retry_on RubyLLM::RateLimitError, wait: :exponential_backoff, attempts: 5
  retry_on RubyLLM::Error, wait: 5.seconds, attempts: 3

  BROADCAST_INTERVAL = 0.1 # secondes entre chaque broadcast

  def perform(user_id)
    user = User.find(user_id)
    food_items = user.food_items
                     .where(created_at: 30.days.ago..)
                     .where.not(nutrition_data: nil)
                     .order(created_at: :desc)
    stream_name = [ user, "nutrition_coach" ]
    accumulated = +""
    last_broadcast = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    markdown = Redcarpet::Markdown.new(
      Redcarpet::Render::HTML.new(hard_wrap: true),
      tables: true, fenced_code_blocks: true, autolink: true
    )
    Turbo::StreamsChannel.broadcast_update_to(stream_name, target: "mistral-recap", html: "")
    NutritionCoachAgent.new.ask(build_prompt(food_items, user)) do |chunk|
      next if chunk.content.blank?
      accumulated << chunk.content
      now = Process.clock_gettime(Process::CLOCK_MONOTONIC)
      if now - last_broadcast >= BROADCAST_INTERVAL
        broadcast_markdown(stream_name, markdown, accumulated)
        last_broadcast = now
      end
    end
    # Broadcast final avec le texte complet
    broadcast_markdown(stream_name, markdown, accumulated)
    user.update!(last_coaching: accumulated)
    user.update!(last_coaching_at: Time.current)
  end

  private

  def broadcast_markdown(stream_name, markdown, text)
    Turbo::StreamsChannel.broadcast_update_to(
      stream_name,
      target: "mistral-recap",
      html: markdown.render(text)
    )
  end

  def build_prompt(food_items, user)
    items_summary = food_items.map do |item|
      nutrients = item.nutrition_data&.map { |k, v| "#{k}: #{v}" }&.join(", ")
      "- #{item.name} (#{item.quantity}g, #{item.consumation_date.strftime("%m/%d/%Y")}) : #{nutrients}"
    end.join("\n")

    <<~PROMPT
      Profil utilisateur :
      - Besoins caloriques journaliers : #{user.daily_caloric_needs} kcal (méthode de calcul : poids x 10 + taille x 6.25 - âge x 5 + 5 pour les hommes, poids x 10 + taille x 6.25 - âge x 5 - 161 pour les femmes)
      - Facteur d'activité physique : #{user.metabolic_base_factor} (sédentaire x 1.2, léger x 1.375, modéré x 1.55, intense x 1.725, très intense x 1.9)
      - Détails : #{user.weight} kg, #{user.height} cm, #{user.age} ans, #{user.gender}, #{user.activity_level}, #{user.goal}
      - Profil nutritionnel : #{user.nutritional_needs}
      - Recapitulatif kcal par jour (les dates sont au format mm/dd/yyyy) : #{NutritionSummary.new(food_items: food_items).calories_per_day_last_30_days}#{' '}
      - Ignore les informations concernant les repas du jour en cours : #{Time.current.strftime("%m/%d/%Y")} -> propose plutôt des suggestions pour ce jour-là.
      - Repas des 30 derniers jours : #{items_summary}
    PROMPT
  end
end
