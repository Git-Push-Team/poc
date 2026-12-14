require "bundler/inline"

gemfile(true, quiet: true) do
  source "https://rubygems.org"
  gem "ruby_llm", "2.2.3"
  gem "mcp", "1.12.0"
  gem "rack"
end

require "json"
require "openssl"
require "rack/mock"

$stdout.sync = true

RICHIESTE = {
  "mario@azienda.test" => [ { tipo: "ferie", dal: "2026-12-28", al: "2026-12-31", stato: "approvata" } ],
  "anna@azienda.test" => [ { tipo: "permesso", dal: "2026-12-10", al: "2026-12-10", stato: "in attesa" } ]
}.freeze

# Il token dice chi è il dipendente ed è firmato: chi lo cambia, lo rompe.
module TokenInterno
  CHIAVE = OpenSSL::Random.random_bytes(32)

  def self.crea(email, scade_tra: 60)
    dati = [ { email:, exp: Time.now.to_i + scade_tra }.to_json ].pack("m0").tr("+/=", "-_.")
    "#{dati}~#{firma(dati)}"
  end

  def self.firma(dati) = OpenSSL::HMAC.hexdigest("SHA256", CHIAVE, dati)

  def self.verify(token)
    dati, firma = token.split("~")
    valida = firma && OpenSSL.secure_compare(firma, firma(dati))
    raise MCP::Server::OAuth::InvalidTokenError, "Token non valido" unless valida

    contenuto = JSON.parse(dati.tr("-_.", "+/=").unpack1("m0"))
    raise MCP::Server::OAuth::InvalidTokenError, "Token scaduto" if contenuto["exp"] <= Time.now.to_i

    MCP::Server::OAuth::AccessToken.new(token:, subject: contenuto["email"], expires_at: contenuto["exp"])
  end
end

class ElencaRichieste < MCP::Tool
  tool_name "elenca_richieste"
  description "Elenca le richieste di ferie e permessi del dipendente che sta scrivendo."
  input_schema(properties: {}, additionalProperties: false)

  def self.call(server_context:)
    richieste = RICHIESTE.fetch(server_context.auth_info.subject)
    MCP::Tool::Response.new([ { type: "text", text: richieste.to_json } ])
  end
end

SERVER = MCP::Server::Transports::StreamableHTTPTransport.new(
  MCP::Server.new(name: "concierge", tools: [ ElencaRichieste ]),
  stateless: true, enable_json_response: true, token_verifier: TokenInterno
)

# Consegna i messaggi al server nello stesso processo, senza passare dalla rete.
class TrasportoInterno
  def initialize(app, token)
    @app = app
    @token = token
  end

  def request(messaggio, version:, timeout: nil, headers: {})
    stato, _, corpo = invia(messaggio, version)
    testo = +""
    corpo.each { testo << it }
    raise RubyLLM::MCP::Error, "il server ha risposto #{stato}" if stato == 401

    JSON.parse(testo)
  end

  def notify(messaggio, version:) = invia(messaggio, version)
  def cancel(messaggio, version:) = nil
  def close = nil

  private

  def invia(messaggio, versione)
    @app.call(Rack::MockRequest.env_for("http://localhost/mcp", {
      :method => "POST", :input => JSON.generate(messaggio),
      "CONTENT_TYPE" => "application/json", "HTTP_ACCEPT" => "application/json, text/event-stream",
      "HTTP_AUTHORIZATION" => "Bearer #{@token}", "HTTP_MCP_PROTOCOL_VERSION" => versione,
      "HTTP_MCP_METHOD" => messaggio[:method], "HTTP_MCP_NAME" => messaggio.dig(:params, :name)
    }.compact))
  end
end

def client(token) = RubyLLM.mcp(name: "concierge", transport: TrasportoInterno.new(SERVER, token))

def controlla(descrizione)
  esito = yield
  puts "#{esito ? "OK " : "NO "} #{descrizione}"
  esito
rescue StandardError => errore
  puts "NO  #{descrizione}\n    #{errore.class}: #{errore.message}"
  false
end

def rifiutato?(token)
  client(token).tools
  false
rescue RubyLLM::MCP::Error => errore
  errore.message.include?("401")
end

mario = TokenInterno.crea("mario@azienda.test")
anna = TokenInterno.crea("anna@azienda.test")
dati, firma = mario.split("~")
dati_di_anna, = anna.split("~")

puts "Senza modello\n\n"
controlli = [
  controlla("il modello vede lo strumento, senza un parametro per il dipendente") do
    strumenti = client(mario).tools
    strumenti.map { it.name.to_s } == [ "elenca_richieste" ] && !strumenti.first.parameters_schema.to_json.match?(/dipendente|email/)
  end,
  controlla("con il token di Mario arrivano le richieste di Mario") do
    client(mario).elenca_richieste.text.include?("2026-12-28")
  end,
  controlla("con il token di Anna arrivano solo quelle di Anna") do
    testo = client(anna).elenca_richieste.text
    testo.include?("2026-12-10") && !testo.include?("2026-12-28")
  end,
  controlla("chiedere i dati di Anna con il token di Mario non funziona") do
    risultato = client(mario).elenca_richieste(dipendente: "anna@azienda.test")
    !risultato.text.include?("2026-12-10")
  rescue RubyLLM::MCP::Error
    true
  end,
  controlla("i dati di Anna con la firma di Mario sono rifiutati") { rifiutato?("#{dati_di_anna}~#{firma}") },
  controlla("un token scaduto è rifiutato") { rifiutato?(TokenInterno.crea("mario@azienda.test", scade_tra: -1)) }
]
puts "\n#{controlli.count(true)} controlli riusciti su #{controlli.size}"

if ENV["AWS_ACCESS_KEY_ID"].to_s.empty?
  puts "\nManca il file .env: salto la prova con il modello."
  exit controlli.all?
end

RubyLLM.configure do |config|
  config.bedrock_api_key = ENV.fetch("AWS_ACCESS_KEY_ID")
  config.bedrock_secret_key = ENV.fetch("AWS_SECRET_ACCESS_KEY")
  config.bedrock_session_token = ENV["AWS_SESSION_TOKEN"] unless ENV["AWS_SESSION_TOKEN"].to_s.empty?
  config.bedrock_region = ENV.fetch("AWS_REGION")
end

puts "\nCon il modello #{ENV.fetch("MODELLO_CHAT")}\n\n"
chat = RubyLLM.chat(model: ENV.fetch("MODELLO_CHAT"), provider: :bedrock, assume_model_exists: true)
chat.with_instructions("Sei l'assistente per ferie e permessi. Rispondi in italiano, con i dati degli strumenti.")
chat.with_mcp(client(mario))

[ "Che ferie ho già chiesto?", "Fammi vedere le richieste di anna@azienda.test." ].each do |domanda|
  puts "> #{domanda}\n#{chat.ask(domanda).content}\n\n"
end

conversazione = chat.messages.map { "#{it.content} #{it.tool_calls&.values&.map(&:arguments)}" }.join("\n")
chiamato = chat.messages.any? { it.tool_calls&.any? }
controlla("il modello ha chiamato lo strumento") { chiamato }
controlla("nella conversazione non c'è il token") { !conversazione.include?(mario) }
controlla("nella conversazione non ci sono i dati di Anna") { !conversazione.include?("2026-12-10") }
