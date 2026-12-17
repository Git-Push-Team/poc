require "test_helper"

class Trace::RecorderTest < ActiveSupport::TestCase
  setup { @recorder = Trace::Recorder.new }

  test "una chiamata riuscita salva persona, azienda, strumento ed esito (RF-15)" do
    result = @recorder.tool_call(user: users(:mario), tool: "elenca_richieste") { "risultato" }

    assert_equal "risultato", result
    assert_equal [ users(:mario), companies(:uno), "elenca_richieste", "ok" ],
                 [ interaction.user, interaction.company, interaction.tool, interaction.outcome ]
    assert_operator interaction.latency_ms, :>=, 0
  end

  test "un errore della porta salva il suo codice e X-Request-Id, e prosegue (RQ-06)" do
    error = Nexum::Unavailable.new(code: "internal_error", request_id: "richiesta-1")

    assert_raises(Nexum::Unavailable) { record_failure(error) }
    assert_equal [ "unavailable", "internal_error", "richiesta-1" ],
                 [ interaction.outcome, interaction.error_code, interaction.nexum_request_id ]
  end

  test "un errore imprevisto lascia comunque una traccia (RF-15)" do
    assert_raises(ZeroDivisionError) { record_failure(ZeroDivisionError.new) }

    assert_equal "zero_division_error", interaction.outcome
  end

  test "nessun campo contiene il testo dell'errore, che potrebbe avere un token (RQ-06)" do
    assert_raises(Nexum::AccessDenied) { record_failure(Nexum::AccessDenied.new("Bearer token-segreto")) }

    assert_no_match "token-segreto", interaction.attributes.to_s
  end

  private

  def interaction = Interaction.last

  def record_failure(error)
    @recorder.tool_call(user: users(:mario), tool: "elenca_richieste") { raise error }
  end
end
