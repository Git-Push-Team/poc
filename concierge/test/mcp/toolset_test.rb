require "test_helper"

class Mcp::ToolsetTest < ActiveSupport::TestCase
  include McpTools

  setup { @tools = Mcp::Toolset.new(users(:mario)).tools }

  test "al modello arrivano gli strumenti di lettura, con nome e descrizione (RV-15)" do
    assert_equal %w[elenca_richieste stato_richiesta cerca_nelle_fonti], @tools.map(&:name)
    assert @tools.all? { it.description.present? }
  end

  test "nessuno strumento ha un parametro per indicare la persona (RV-06)" do
    parameters = @tools.flat_map { it.parameters["properties"].keys }

    assert_equal %w[al dal domanda id stato tipo], parameters.sort
  end

  test "un errore imprevisto si ferma qui e nel log resta solo dov'è successo (RQ-06)" do
    log = StringIO.new
    broken = Mcp::Endpoint.new(nexum: ->(_) { raise ZeroDivisionError, "dato personale" }, logger: Logger.new(log))

    assert_raises(MCP::Client::ServerError) { use_tool("elenca_richieste", endpoint: broken) }
    assert_match "ZeroDivisionError", log.string
    assert_no_match "dato personale", log.string
  end
end
