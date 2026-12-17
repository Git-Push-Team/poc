require "test_helper"

class Mcp::Tools::SearchSourcesTest < ActiveSupport::TestCase
  include McpTools
  include KnowledgeData

  test "dà le porzioni delle fonti attive con id, fonte, versione, pagina e sezione (RF-21, RF-100)" do
    portion = active_source(sections: { "Ferie e permessi" => "Servono 7 giorni di preavviso." }).portions.sole

    expected = {
      "id" => "P#{portion.id}", "fonte" => "Regolamento ferie e permessi", "versione" => "2026",
      "pagina" => 1, "sezione" => "Ferie e permessi", "testo" => "Servono 7 giorni di preavviso."
    }
    assert_equal [ expected ], search("Quanto preavviso serve per le ferie?")
  end

  test "ognuno vede solo le fonti della propria azienda (RF-22, RV-06)" do
    active_source(sections: { "Ferie e permessi" => "In Azienda Uno servono 7 giorni." })
    active_source(company: companies(:due), sections: { "Ferie e permessi" => "In Azienda Due servono 3 giorni." })

    assert_equal [ "In Azienda Uno servono 7 giorni." ], search("ferie").map { it["testo"] }
    assert_equal [ "In Azienda Due servono 3 giorni." ], search("ferie", user: users(:sara)).map { it["testo"] }
  end

  test "senza fonti attive lo dice, senza errore e senza niente da citare (RF-25)" do
    assert_match "nessuna fonte attiva", use_tool("cerca_nelle_fonti", endpoint:, domanda: "Mi spettano i buoni pasto?")
  end

  test "non passa da NEXUM: funziona anche per chi non vi risulta (RF-21)" do
    active_source
    users(:mario).update!(nexum_email: "sconosciuto@example.com")

    assert_equal 3, search("ferie").size
  end

  test "chiede al modello di citare le porzioni e di dire quando le fonti non bastano (RF-23, RF-25)" do
    description = Mcp::Toolset.new(users(:mario), endpoint:).tools.find { it.name == "cerca_nelle_fonti" }.description

    assert_match "[P12]", description
    assert_match "amministrazione", description
  end

  test "se la ricerca non riesce, il modello lo sa e la traccia l'esito (RF-25)" do
    failing = Class.new { def search(**) = raise(Llm::Unavailable, "dettaglio interno") }.new

    answer = use_tool("cerca_nelle_fonti", endpoint: Mcp::Endpoint.new(knowledge: failing), domanda: "ferie")

    assert_match "non è disponibile", answer
    assert_no_match "dettaglio interno", answer
    assert_equal [ "cerca_nelle_fonti", "unavailable" ], Interaction.last.values_at(:tool, :outcome)
  end

  private

  # La strategia è dichiarata: chi lancia i test può avere KNOWLEDGE_STRATEGY nel file .env.
  def endpoint = Mcp::Endpoint.new(knowledge: Knowledge::FullStrategy.new)

  def search(question, user: users(:mario))
    JSON.parse(use_tool("cerca_nelle_fonti", user:, endpoint:, domanda: question)).fetch("porzioni")
  end
end
