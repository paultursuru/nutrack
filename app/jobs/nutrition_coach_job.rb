class NutritionCoachJob < ApplicationJob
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
    chat = RubyLLM.chat(model: "mistral-small-latest")
    chat.ask(build_prompt(food_items, user)) do |chunk|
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
      "- #{item.name.presence || item.description.presence&.truncate(10)} (#{item.quantity}g, #{item.created_at.to_date}) : #{nutrients}"
    end.join("\n")

    <<~PROMPT
      Profil utilisateur :
      - Besoins caloriques journaliers : #{user.daily_caloric_needs} kcal
      - Recapitulatif kcal par jour (les dates sont au format mm/dd/yyyy) : #{NutritionSummary.new(food_items: food_items).calories_per_day_last_30_days}#{' '}

      Repas des 30 derniers jours :
      #{items_summary}

      Analyse ces repas et donne un bilan nutritionnel personnalisé.
    PROMPT
  end
end
