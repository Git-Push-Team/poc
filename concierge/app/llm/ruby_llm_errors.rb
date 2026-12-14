module Llm
  module RubyLlmErrors
    DENIED = [ RubyLLM::UnauthorizedError, RubyLLM::ForbiddenError, RubyLLM::ConfigurationError ].freeze
    UNAVAILABLE = [
      RubyLLM::ConnectionError, RubyLLM::RateLimitError, RubyLLM::ServerError,
      RubyLLM::ServiceUnavailableError, RubyLLM::OverloadedError
    ].freeze

    private

    def translate_errors
      yield
    rescue *DENIED => error
      raise AccessDenied, "Chiavi del modello mancanti, scadute o senza permesso (#{error.class.name.demodulize})"
    rescue *UNAVAILABLE => error
      raise Unavailable, "Il modello non risponde (#{error.class.name.demodulize})"
    rescue RubyLLM::ToolRoundLimitError, RubyLLM::ToolCallParseError => error
      raise InvalidReply, "Il modello non è arrivato a una risposta (#{error.class.name.demodulize})"
    rescue RubyLLM::Error => error
      raise Error, "Il modello ha rifiutato la richiesta: #{error.message}"
    end
  end
end
