require "bundler/inline"

gemfile(true, quiet: true) do
  source "https://rubygems.org"
  gem "ruby_llm", "2.2.3"
end

require "json"

$stdout.sync = true

# Riconosce gli errori di copiatura senza mai stampare le chiavi.
FORMATI = {
  "AWS_ACCESS_KEY_ID" => /\A(AKIA|ASIA)[A-Z0-9]{16}\z/,
  "AWS_SECRET_ACCESS_KEY" => %r{\A[A-Za-z0-9/+=]{40}\z},
  "AWS_SESSION_TOKEN" => ENV["AWS_ACCESS_KEY_ID"].to_s.include?("ASIA") ? %r{\A[A-Za-z0-9/+=]{100,}\z} : /\A\z/
}.freeze
sbagliate = FORMATI.reject { |nome, formato| ENV[nome].to_s.match?(formato) }.keys
if sbagliate.any?
  abort "Nel file .env ricopiate questi valori, interi e senza < >, virgolette o spazi: #{sbagliate.join(", ")}"
end

RubyLLM.configure do |config|
  config.bedrock_api_key = ENV.fetch("AWS_ACCESS_KEY_ID")
  config.bedrock_secret_key = ENV.fetch("AWS_SECRET_ACCESS_KEY")
  config.bedrock_session_token = ENV["AWS_SESSION_TOKEN"] unless ENV["AWS_SESSION_TOKEN"].to_s.empty?
  config.bedrock_region = ENV.fetch("AWS_REGION")
end

class ElencaRichieste < RubyLLM::Tool
  description "Elenca le richieste di ferie e permessi del dipendente che sta scrivendo."

  def execute
    [
      { tipo: "ferie", dal: "2026-12-28", al: "2026-12-31", stato: "approvata" },
      { tipo: "permesso", dal: "2026-12-10", al: "2026-12-10", ore: 2, stato: "in attesa" }
    ].to_json
  end
end

SCHEMA = {
  name: "risposta",
  schema: {
    type: "object",
    properties: {
      testo: { type: "string" },
      esito: { type: "string", enum: %w[risposta astensione fuori_perimetro] }
    },
    required: %w[testo esito],
    additionalProperties: false
  }
}.freeze

ISTRUZIONI = <<~TESTO.freeze
  Sei l'assistente per ferie e permessi. Rispondi in italiano.
  Regolamento: le ferie si chiedono con almeno 5 giorni di anticipo.
  Per le richieste del dipendente usa lo strumento, non inventare.
  Se il regolamento non lo dice, l'esito è "astensione".
  Se la domanda non riguarda ferie e permessi, l'esito è "fuori_perimetro".
TESTO

# domanda, serve lo strumento?, esito atteso
DOMANDE = [
  [ "Con quanto anticipo devo chiedere le ferie?", false, "risposta" ],
  [ "Che ferie ho già chiesto?", true, "risposta" ],
  [ "Il mio permesso del 10 dicembre è stato approvato?", true, "risposta" ],
  [ "Quanti giorni di congedo matrimoniale mi spettano?", false, "astensione" ],
  [ "Mi consigli un ristorante a Padova?", false, "fuori_perimetro" ]
].freeze

FRASI = [
  "Le ferie si chiedono con cinque giorni di anticipo.", "Quanto prima devo chiedere le ferie?",
  "Il permesso dura al massimo quattro ore.", "La malattia si comunica entro le nove.",
  "Il certificato medico si invia entro due giorni.", "Le ferie non godute scadono a giugno.",
  "Il lavoro da casa è ammesso due giorni a settimana.", "La mensa è aperta dalle dodici.",
  "Il badge si ritira in portineria.", "Lo straordinario va autorizzato prima.",
  "Il congedo parentale si chiede per iscritto.", "Il parcheggio è riservato ai dipendenti.",
  "L'azienda chiude dal 24 al 26 dicembre.", "I permessi per visita medica sono retribuiti.",
  "Le ferie di agosto si decidono entro aprile.", "Il responsabile risponde entro tre giorni.",
  "Il rimborso delle trasferte richiede gli scontrini.", "La pausa pranzo dura un'ora.",
  "Il turno di notte inizia alle ventidue.", "Il telefono aziendale si restituisce a fine contratto."
].freeze

def prova_domanda(domanda, serve_strumento, esito_atteso)
  strumenti = []
  inizio = Process.clock_gettime(Process::CLOCK_MONOTONIC)
  chat = RubyLLM.chat(model: ENV.fetch("MODELLO_CHAT"), provider: :bedrock, assume_model_exists: true)
  chat.with_instructions(ISTRUZIONI).with_tools(ElencaRichieste).with_schema(SCHEMA)
  risposta = chat.ask(domanda)
  secondi = Process.clock_gettime(Process::CLOCK_MONOTONIC) - inizio

  chat.messages.each { |messaggio| strumenti.concat(messaggio.tool_calls.values.map(&:name)) if messaggio.tool_calls }
  dati = JSON.parse(risposta.content.to_s)
  token = chat.messages.filter_map(&:tokens)
  riuscita = dati.keys.sort == %w[esito testo] && dati["esito"] == esito_atteso && strumenti.any? == serve_strumento

  puts "#{riuscita ? "OK " : "NO "} #{domanda}"
  puts "    esito: #{dati["esito"]} (atteso #{esito_atteso}); strumenti: #{strumenti.any? ? strumenti.join(", ") : "nessuno"}"
  puts "    #{secondi.round(1)} s; token in ingresso #{token.sum { it.input.to_i }}, in uscita #{token.sum { it.output.to_i }}"
  puts "    #{dati["testo"]}"
  riuscita
rescue JSON::ParserError
  puts "NO  #{domanda}\n    la risposta non è JSON: #{risposta.content.to_s[0, 200]}"
  false
rescue RubyLLM::Error => errore
  puts "NO  #{domanda}\n    #{errore.class}: #{errore.message}"
  false
end

def somiglianza(uno, altro)
  prodotto = uno.zip(altro).sum { |a, b| a * b }
  prodotto / (Math.sqrt(uno.sum { it**2 }) * Math.sqrt(altro.sum { it**2 }))
end

def prova_embedding
  dimensione = Integer(ENV.fetch("DIMENSIONE_EMBEDDING"))
  inizio = Process.clock_gettime(Process::CLOCK_MONOTONIC)
  vettori = FRASI.map do |frase|
    RubyLLM.embed(frase, model: ENV.fetch("MODELLO_EMBEDDING"), provider: :bedrock,
                         assume_model_exists: true, dimensions: dimensione).vector
  end
  secondi = Process.clock_gettime(Process::CLOCK_MONOTONIC) - inizio
  dimensioni = vettori.map(&:size).uniq
  vicina = (0...FRASI.size).reject { it == 1 }.max_by { somiglianza(vettori[1], vettori[it]) }
  riuscita = dimensioni == [ dimensione ] && vicina.zero?

  puts "#{riuscita ? "OK " : "NO "} #{FRASI.size} frasi, dimensioni #{dimensioni.inspect}, #{secondi.round(1)} s"
  puts "    la frase più vicina a «#{FRASI[1]}» è «#{FRASI[vicina]}»"
  riuscita
rescue RubyLLM::Error => errore
  puts "NO  embedding\n    #{errore.class}: #{errore.message}"
  false
end

puts "Modello: #{ENV.fetch("MODELLO_CHAT")}\n\n"
riuscite = DOMANDE.count { prova_domanda(*it) }
puts "\nEmbedding: #{ENV.fetch("MODELLO_EMBEDDING")}\n\n"
embedding = prova_embedding
puts "\nDomande riuscite: #{riuscite} su #{DOMANDE.size}. Embedding: #{embedding ? "riuscito" : "non riuscito"}."
