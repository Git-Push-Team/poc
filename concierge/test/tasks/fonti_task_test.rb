require "test_helper"
require "rake"

class FontiTaskTest < ActiveSupport::TestCase
  include ActiveJob::TestHelper
  include EnvironmentVariables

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

  private

  def run_task(name, variables = {}) = with_env(variables) { Rake::Task["fonti:#{name}"].execute }
end
