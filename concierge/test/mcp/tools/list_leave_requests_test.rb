require "test_helper"

class Mcp::Tools::ListLeaveRequestsTest < ActiveSupport::TestCase
  include McpTools

  setup { travel_to Time.zone.parse("2026-12-04 10:00 +01:00") }

  test "elenca le richieste di chi scrive, dalla più recente (RF-31)" do
    assert_equal %w[ferie-rifiutate-mario ferie-mario permesso-mario ferie-passate-mario], ids(list)
  end

  test "ogni richiesta ha stato, collocazione e quantità con l'unità di misura (RF-33, RF-34)" do
    request = list(tipo: "permesso").sole

    assert_equal [ "permesso", "approvata", "passata" ], request.values_at("tipo", "stato", "collocazione")
    assert_equal [ "2026-11-24", "10:00", "13:00", "Europe/Rome" ], request.values_at("dal", "dalle", "alle", "fuso_orario")
    assert_equal({ "valore" => 3.0, "unita" => "ore" }, request["quantita"])
    assert_equal "2026-12-04T10:00:00+01:00", request["aggiornata_al"]
  end

  test "quantità e motivo del rifiuto arrivano come li dà NEXUM (RF-32, MPD-DAT)" do
    request = list(stato: "rifiutata").sole
    original = companies(:uno).nexum.leave_request(users(:mario).nexum_employee, "ferie-rifiutate-mario")

    assert_equal({ "valore" => original.quantity.days, "unita" => "giorni" }, request["quantita"])
    assert_equal original.reject_reason, request["motivo_rifiuto"]
  end

  test "con un periodo c'è anche la parte che vi cade (RF-31)" do
    request = list(dal: "2027-01-01", al: "2027-01-10").sole

    assert_equal "ferie-mario", request["id"]
    assert_operator request["quantita_nel_periodo"]["valore"], :<, request["quantita"]["valore"]
  end

  test "nessuna richiesta è una risposta, non un errore (RF-37)" do
    answer = use_tool("elenca_richieste", dal: "2030-01-01", al: "2030-01-31")

    assert_match "Nessuna richiesta", answer
  end

  test "un periodo incompleto, scritto male o rovesciato spiega che cosa correggere (RF-37)" do
    assert_match "entrambe le date", use_tool("elenca_richieste", dal: "2026-12-01")
    assert_match "entrambe le date", use_tool("elenca_richieste", dal: "domani", al: "dopodomani")
    assert_match "fine precede", use_tool("elenca_richieste", dal: "2026-12-31", al: "2026-12-01")
  end

  test "ogni persona vede solo le proprie richieste (RF-38, MPD-AUT)" do
    assert_equal [ "permesso-anna" ], ids(list(user: users(:anna)))
    assert_match "Nessuna richiesta", use_tool("elenca_richieste", user: users(:sara))
  end

  test "indicare un collega negli argomenti non ne mostra i dati (RV-06, MPD-AUT)" do
    %w[dipendente email employee_id user_id].each do |argument|
      answer = use_tool("elenca_richieste", argument.to_sym => "anna.bianchi@example.com")

      assert_no_match(/permesso-anna|ferie-mario/, answer)
    end
  end

  test "le note non arrivano al modello: possono contenere dati sanitari (RV-06)" do
    sim_leave_requests(:ferie_mario).update!(notes: "certificato medico")

    request = list.find { it["id"] == "ferie-mario" }

    assert_not request.key?("note")
    assert_no_match "certificato medico", use_tool("elenca_richieste")
    assert_no_match "certificato medico", use_tool("stato_richiesta", id: "ferie-mario")
  end

  test "chi non è in NEXUM lo viene a sapere (RF-105)" do
    users(:mario).update!(nexum_email: "sconosciuto@example.com")

    assert_match "non risulta in NEXUM", use_tool("elenca_richieste")
  end

  test "se NEXUM non risponde, il modello riceve un messaggio chiaro e la traccia l'esito (RF-37, RF-15)" do
    error = Nexum::Unavailable.new("dettaglio interno", request_id: "richiesta-1")
    answer = use_tool("elenca_richieste", endpoint: endpoint_failing_with(error))

    assert_match "non è disponibile", answer
    assert_no_match "dettaglio interno", answer
    assert_equal [ "unavailable", "richiesta-1" ], Interaction.last.values_at(:outcome, :nexum_request_id)
  end

  test "se NEXUM nega l'accesso, il modello non invita a riprovare (RF-37)" do
    assert_match "negato", use_tool("elenca_richieste", endpoint: endpoint_failing_with(Nexum::AccessDenied.new))
  end

  private

  def list(user: users(:mario), **arguments)
    JSON.parse(use_tool("elenca_richieste", user:, **arguments)).fetch("richieste")
  end

  def ids(requests) = requests.map { it["id"] }
end
