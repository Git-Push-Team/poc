require "test_helper"
require "rake"

class McpTaskTest < ActiveSupport::TestCase
  include BedrockResponses
  include EnvironmentVariables

  KEYS = { "AWS_ACCESS_KEY_ID" => "chiave-di-prova", "AWS_SECRET_ACCESS_KEY" => "segreto-di-prova", "AWS_REGION" => "eu-north-1" }.freeze

  setup { Rails.application.load_tasks unless Rake::Task.task_defined?("mcp:prova") }

  test "mcp:prova fa rispondere il modello con i dati di chi scrive, non con quelli di Anna (RV-06, RV-15)" do
    stub_claude(Llm::ToolCall.new(name: "elenca_richieste", arguments: {}), "Hai chiesto le ferie di Natale.")

    output, = capture_io { run_task("DOMANDA" => "Che ferie ho chiesto?") }

    assert_match "Hai chiesto le ferie di Natale.", output
    assert_match "elenca_richieste", output
    assert_requested(:post, /claude/, times: 1) { it.body.include?("ferie-mario") && it.body.exclude?("permesso-anna") }
  end

  test "si può scegliere chi scrive, e vede solo i propri dati (RV-06)" do
    stub_claude(Llm::ToolCall.new(name: "elenca_richieste", arguments: {}), "Hai un permesso.")

    capture_io { run_task("EMAIL" => "anna.bianchi@example.com") }

    assert_requested(:post, /claude/, times: 1) { it.body.include?("permesso-anna") && it.body.exclude?("ferie-mario") }
  end

  test "senza i dati di prova dice come crearli (RQ-12)" do
    _, errors = capture_io { assert_raises(SystemExit) { run_task("EMAIL" => "nessuno@example.com") } }

    assert_match "db:seed", errors
  end

  test "con le chiavi scadute dice che cosa fare (RQ-06)" do
    stub_claude(Llm::AccessDenied.new)

    _, errors = capture_io { assert_raises(SystemExit) { run_task } }

    assert_match ".env", errors
  end

  private

  def run_task(variables = {}) = with_env(KEYS.merge(variables)) { Rake::Task["mcp:prova"].execute }
end
