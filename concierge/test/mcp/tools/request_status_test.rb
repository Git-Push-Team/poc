require "test_helper"

class Mcp::Tools::RequestStatusTest < ActiveSupport::TestCase
  include McpTools

  test "dice lo stato effettivo di una richiesta (RF-39)" do
    request = JSON.parse(use_tool("stato_richiesta", id: "ferie-mario"))

    assert_equal [ "ferie-mario", "approvata" ], request.values_at("id", "stato")
  end

  test "la richiesta di un collega è come se non esistesse (RF-38, MPD-AUT)" do
    assert_equal use_tool("stato_richiesta", id: "inventato"), use_tool("stato_richiesta", id: "permesso-anna")
    assert_match "non ce n'è una", use_tool("stato_richiesta", id: "permesso-anna")
  end

  test "un valore nuovo di NEXUM passa così com'è (RF-33)" do
    sim_leave_requests(:ferie_mario).update!(status: "in_review")

    assert_equal "in_review", JSON.parse(use_tool("stato_richiesta", id: "ferie-mario"))["stato"]
  end
end
