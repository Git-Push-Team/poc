namespace :llm do
  desc "Prova il modello e gli embedding con le chiavi del file .env (costa meno di un centesimo)"
  task prova: :environment do
    tool = Llm::Tool.new(
      name: "giorni_di_ferie", description: "Dice quanti giorni di ferie restano a chi scrive.",
      parameters: { type: "object", properties: {} }, handler: ->(_) { "7" }
    )
    schema = { type: "object", properties: { giorni: { type: "integer" } }, required: [ "giorni" ], additionalProperties: false }
    question = Llm::Message.new(role: :user, text: "Quanti giorni di ferie mi restano?")

    reply = Llm.chat.complete(messages: [ question ], tools: [ tool ], schema:)
    puts "Modello: #{reply.model}"
    puts "Risposta: #{reply.data["giorni"]} giorni (attesi 7), strumenti usati: #{reply.tool_calls.map(&:name).join(", ")}"
    puts "#{reply.input_tokens} token in ingresso, #{reply.output_tokens} in uscita, #{reply.latency_ms} ms"

    vector = Llm.embedder.embed([ "Le ferie si chiedono in anticipo." ]).first
    puts "Embedding: #{vector.size} numeri"
  rescue Llm::AccessDenied => error
    abort "#{error.message}.\nAggiornate le chiavi nel file .env e riprovate."
  rescue Llm::Error => error
    abort error.message
  end
end
