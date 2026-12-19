require "test_helper"
require "rake"

class FontiTaskTest < ActiveSupport::TestCase
  include ActiveJob::TestHelper
  include BedrockResponses
  include EnvironmentVariables
  include KnowledgeData

  KEYS = {
    "AWS_ACCESS_KEY_ID" => "chiave-di-prova", "AWS_SECRET_ACCESS_KEY" => "segreto-di-prova", "AWS_REGION" => "eu-north-1",
    "KNOWLEDGE_STRATEGY" => "full"
  }.freeze

  setup { Rails.application.load_tasks unless Rake::Task.task_defined?("fonti:importa") }

  test "fonti:importa crea una versione in attesa e la lascia al lavoro in sottofondo (RF-71)" do
    Tempfile.create([ "regolamento", ".pdf" ], binmode: true) do |file|
      file.write(TestPdf.render([ TestPdf.bold("Art. 1 – Ferie"), "1. Le ferie si chiedono cinque giorni prima." ]))
      file.flush

      output, = capture_io { run_task("importa", "FILE" => file.path, "TITOLO" => "Regolamento ferie e permessi", "VERSIONE" => "2026") }

      version = Knowledge::SourceVersion.last
      assert_equal [ companies(:uno), "Regolamento ferie e permessi", "2026", "pending" ],
                   [ version.source.company, version.source.title, version.label, version.state ]
      assert_enqueued_with(job: Knowledge::ImportJob, args: [ version ])
      assert_match "in attesa", output
    end
  end

  test "senza un file che esiste dice come indicarlo (RQ-12)" do
    _, errors = capture_io { assert_raises(SystemExit) { run_task("importa", "FILE" => "/non/esiste.pdf") } }

    assert_match "FILE=", errors
  end

  test "fonti:elenco mostra fonti, versioni, stato e motivo degli errori (RF-71, RF-83)" do
    source = Knowledge::Source.create!(company: companies(:uno), title: "Regolamento ferie e permessi")
    source.versions.create!(label: "2026").tap { it.start_processing! }.activate!
    source.versions.create!(label: "2027").tap { it.start_processing! }.mark_failed!("Il PDF non contiene testo")

    output, = capture_io { run_task("elenco") }

    assert_match "Azienda Uno – Regolamento ferie e permessi", output
    assert_match(/2026: attiva/, output)
    assert_match(/2027: errore, Il PDF non contiene testo/, output)
  end

  test "fonti:elenco dice quante porzioni ha una versione, da confrontare con le sezioni del PDF (RQ-07)" do
    active_source

    output, = capture_io { run_task("elenco") }

    assert_match(/2026: attiva, 3 porzioni/, output)
  end

  test "fonti:prova fa rispondere il modello citando le porzioni, con fonte, versione e pagina (RF-23, RF-100)" do
    portion = active_source.portions.find_by!(title: "Ferie e permessi")
    stub_claude(search_call, "Servono 7 giorni solari [P#{portion.id}].")

    output, = capture_io { run_task("prova", KEYS) }

    assert_match "Servono 7 giorni solari [P#{portion.id}].", output
    assert_match "cerca_nelle_fonti", output
    assert_match "[P#{portion.id}] Regolamento ferie e permessi, versione 2026, pagina 1, «Ferie e permessi»", output
  end

  test "fonti:prova segnala una citazione che non viene dalle porzioni trovate (RF-23)" do
    active_source
    stub_claude(search_call, "Servono 7 giorni [P999999].")

    output, = capture_io { run_task("prova", KEYS) }

    assert_match "[P999999] non è tra le porzioni trovate", output
  end

  test "fonti:prova manda al modello solo le fonti dell'azienda di chi scrive (RF-22)" do
    active_source(sections: { "Ferie e permessi" => "In Azienda Uno servono 7 giorni." })
    active_source(company: companies(:due), sections: { "Ferie e permessi" => "In Azienda Due servono 3 giorni." })
    stub_claude(search_call, "Servono 3 giorni.")

    capture_io { run_task("prova", KEYS.merge("EMAIL" => "sara.verdi@example.org")) }

    assert_requested(:post, /claude/, times: 1) { it.body.include?("Azienda Due servono") && it.body.exclude?("Azienda Uno servono") }
  end

  test "fonti:prova senza fonti attive dice come importarle, senza chiamare il modello (RQ-12)" do
    _, errors = capture_io { assert_raises(SystemExit) { run_task("prova", KEYS) } }

    assert_match "fonti:importa", errors
    assert_not_requested(:post, HOST)
  end

  test "fonti:prova con le chiavi scadute dice che cosa fare (RQ-06)" do
    active_source
    stub_claude(Llm::AccessDenied.new)

    _, errors = capture_io { assert_raises(SystemExit) { run_task("prova", KEYS) } }

    assert_match ".env", errors
  end

  private

  def run_task(name, variables = {}) = with_env(variables) { Rake::Task["fonti:#{name}"].execute }
  def search_call = Llm::ToolCall.new(name: "cerca_nelle_fonti", arguments: { "domanda" => "preavviso per le ferie" })
end
