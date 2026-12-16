# Domande e risposte sono dati personali: RubyLLM le scriverebbe nei log di dettaglio e negli errori.
RubyLLM.configure do |config|
  config.log_bodies = false
  config.redact_error_messages = true
end

module Llm
  # L'unico punto che conosce fornitore e chiavi: per cambiarli si tocca solo questo file (RV-12).
  # Il modello di chat è una proposta, finché il gruppo non sceglie.
  class << self
    def chat
      RubyLlmChat.new(model: ENV.fetch("MODELLO_CHAT", "eu.anthropic.claude-haiku-5-5"), provider: :bedrock, context: bedrock)
    end

    def embedder
      RubyLlmEmbedder.new(
        model: ENV.fetch("MODELLO_EMBEDDING", "amazon.titan-embed-text-v2:0"), provider: :bedrock,
        dimensions: Integer(ENV.fetch("DIMENSIONE_EMBEDDING", "1024")), context: bedrock
      )
    end

    private

    def bedrock
      RubyLLM.context do |config|
        config.bedrock_api_key = ENV["AWS_ACCESS_KEY_ID"].presence
        config.bedrock_secret_key = ENV["AWS_SECRET_ACCESS_KEY"].presence
        config.bedrock_session_token = ENV["AWS_SESSION_TOKEN"].presence
        config.bedrock_region = ENV.fetch("AWS_REGION", "eu-north-1")
      end
    end
  end
end
