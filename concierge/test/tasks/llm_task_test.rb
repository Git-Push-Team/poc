require "test_helper"
require "rake"

class LlmTaskTest < ActiveSupport::TestCase
  include BedrockResponses
  include EnvironmentVariables

  KEYS = {
    "AWS_ACCESS_KEY_ID" => "chiave-di-prova", "AWS_SECRET_ACCESS_KEY" => "segreto-di-prova", "AWS_REGION" => "eu-north-1",
    "MODELLO_EMBEDDING" => "amazon.titan-embed-text-v2:0", "DIMENSIONE_EMBEDDING" => "2"
  }.freeze

  setup { Rails.application.load_tasks unless Rake::Task.task_defined?("llm:prova") }

  test "llm:prova usa strumento, risposta strutturata ed embedding" do
    stub_claude(Llm::ToolCall.new(name: "giorni_di_ferie", arguments: {}), '{"giorni":7}')
    stub_request(:post, /titan/).to_return(json({ embedding: [ 1.0, 0.0 ], inputTextTokenCount: 1 }))

    output, = capture_io { run_task }

    assert_match "7 giorni", output
    assert_match "giorni_di_ferie", output
    assert_match "240 token in ingresso", output
    assert_match "2 numeri", output
  end

  test "con le chiavi scadute llm:prova dice che cosa fare" do
    stub_claude(Llm::AccessDenied.new)

    _, errors = capture_io { assert_raises(SystemExit) { run_task } }

    assert_match ".env", errors
  end

  private

  def run_task = with_env(KEYS) { Rake::Task["llm:prova"].execute }
end
