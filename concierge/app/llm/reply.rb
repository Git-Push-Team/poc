module Llm
  # I token sommano tutte le chiamate fatte al modello per arrivare alla risposta (RP-04).
  Reply = Data.define(:text, :tool_calls, :model, :input_tokens, :output_tokens, :latency_ms) do
    # La risposta strutturata, quando si è chiesto uno schema.
    def data
      JSON.parse(text)
    rescue JSON::ParserError
      raise InvalidReply, "Il modello non ha rispettato il formato richiesto"
    end
  end
end
