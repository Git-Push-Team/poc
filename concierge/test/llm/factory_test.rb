require "test_helper"

class Llm::FactoryTest < ActiveSupport::TestCase
  include BedrockResponses
  include EnvironmentVariables

  KEYS = {
    "AWS_ACCESS_KEY_ID" => "chiave-di-prova", "AWS_SECRET_ACCESS_KEY" => "segreto-di-prova",
    "AWS_SESSION_TOKEN" => "sessione-di-prova", "AWS_REGION" => "eu-north-1"
  }.freeze

  test "il modello di chat si cambia dalla configurazione (RV-12)" do
    stub_claude("Ciao")

    with_env(KEYS.merge("MODELLO_CHAT" => "eu.anthropic.altro")) { Llm.chat.complete(messages: [ hello ]) }

    assert_requested(:post, %r{/model/eu\.anthropic\.altro/})
  end

  test "le chiavi temporanee usano anche il token di sessione" do
    stub_claude("Ciao")

    with_env(KEYS) { Llm.chat.complete(messages: [ hello ]) }

    assert_requested(:post, HOST, headers: { "X-Amz-Security-Token" => "sessione-di-prova" })
  end

  test "un token di sessione vuoto vale come assente" do
    stub_claude("Ciao")

    with_env(KEYS.merge("AWS_SESSION_TOKEN" => "")) { Llm.chat.complete(messages: [ hello ]) }

    assert_requested(:post, HOST) { |request| !request.headers.key?("X-Amz-Security-Token") }
  end

  test "modello e dimensione degli embedding si cambiano dalla configurazione (RV-12)" do
    stub_request(:post, %r{/model/amazon.titan-embed-text-v2:1/}).to_return(json({ embedding: [ 1.0 ], inputTextTokenCount: 1 }))

    with_env(KEYS.merge("MODELLO_EMBEDDING" => "amazon.titan-embed-text-v2:1", "DIMENSIONE_EMBEDDING" => "256")) do
      Llm.embedder.embed([ "ferie" ])
    end

    assert_requested(:post, %r{/model/amazon.titan-embed-text-v2:1/}, body: /"dimensions":256/)
  end

  test "né le chiavi né i testi finiscono nei log" do
    log = StringIO.new
    stub_claude("risposta riservata")
    RubyLLM.config.logger = Logger.new(log, level: :debug)

    with_env(KEYS) { Llm.chat.complete(messages: [ hello ]) }

    assert_not_empty log.string
    [ *KEYS.values_at("AWS_ACCESS_KEY_ID", "AWS_SECRET_ACCESS_KEY", "AWS_SESSION_TOKEN"), hello.text, "riservata" ].each do |text|
      assert_not_includes log.string, text
    end
  ensure
    RubyLLM.config.logger = nil
  end

  test "il messaggio di un errore non ripete quello che Bedrock ha scritto" do
    stub_request(:post, HOST).to_return(json({ message: "testo riservato" }, status: 400))

    error = assert_raises(Llm::Error) { with_env(KEYS) { Llm.chat.complete(messages: [ hello ]) } }

    assert_not_includes error.message, "riservato"
    assert_not_includes error.cause.message, "riservato"
  end

  test "RubyLLM compare solo negli adattatori e nella fabbrica (RV-12)" do
    files = Rails.root.glob("{app,lib,config}/**/*.{rb,rake,erb}").reject do |file|
      file.relative_path_from(Rails.root).to_s.start_with?("app/llm/ruby_llm_", "config/initializers/")
    end

    assert_empty files.select { |file| file.read.match?(/RubyLLM|RubyLlm/) }
  end

  private

  def hello = Llm::Message.new(role: :user, text: "domanda personale")
end
