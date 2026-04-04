RubyLLM.configure do |config|
  # config.openai_api_key = ENV.fetch("OPENAI_API_KEY", Rails.application.credentials.dig(:openai_api_key))
  # config.default_model = "gpt-5-nano"
  config.mistral_api_key = ENV.fetch("MISTRAL_API_KEY", Rails.application.credentials.dig(:mistral_api_key))

  # Use the new association-based acts_as API (recommended)
  config.use_new_acts_as = true
end
