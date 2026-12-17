require "test_helper"

class Knowledge::ImporterTest < ActiveSupport::TestCase
  include ActiveJob::TestHelper
  include BedrockResponses
  include EnvironmentVariables

  KEYS = { "AWS_ACCESS_KEY_ID" => "chiave-di-prova", "AWS_SECRET_ACCESS_KEY" => "segreto-di-prova", "AWS_REGION" => "eu-north-1" }.freeze

  ARTICLES = [
    TestPdf.bold("Art. 1 – Ferie"), "1. Le ferie si chiedono cinque giorni prima.",
    TestPdf.bold("Art. 2 – Permessi"), "1. I permessi si chiedono a ore.",
    TestPdf.bold("Art. 3 – Malattia"), "1. La malattia si comunica entro le 9."
  ].freeze

  setup do
    stub_titan
    @importer = Knowledge::Importer.new
  end

  test "un PDF importato aspetta il lavoro in sottofondo, poi diventa una versione attiva con le sue porzioni (RF-71, RF-72)" do
    version = submit(TestPdf.render(ARTICLES))

    assert_equal "pending", version.state
    assert_enqueued_with(job: Knowledge::ImportJob, args: [ version ])

    perform_enqueued_jobs

    assert_equal "active", version.reload.state
    assert_equal [ "Art. 1 – Ferie", "Art. 2 – Permessi", "Art. 3 – Malattia" ], version.portions.order(:position).map(&:title)
  end

  test "la versione conserva il documento importato (RF-84)" do
    pdf = TestPdf.render(ARTICLES)
    version = submit(pdf, filename: "regolamento-2026.pdf")

    assert_equal [ "regolamento-2026.pdf", pdf ], [ version.document.filename.to_s, version.document.download ]
  end

  test "un PDF illeggibile lascia la versione in errore, con il motivo (RF-83)" do
    version = submit(TestPdf.scan)

    perform_enqueued_jobs

    assert_equal "failed", version.reload.state
    assert_match "non contiene testo", version.failure_reason
  end

  test "un'eccezione imprevista lascia la versione in errore, con il motivo (RF-71, RF-83)" do
    broken = Class.new { def split(_) = raise(IOError, "disco pieno") }.new
    version = submit(TestPdf.render(ARTICLES))

    Knowledge::Importer.new(splitter: broken).import(version)

    assert_equal "failed", version.reload.state
    assert_match "imprevisto", version.failure_reason
    assert_empty version.portions
  end

  test "una nuova importazione della stessa fonte prende il posto della versione attiva (RF-84, RF-85)" do
    first = submit(TestPdf.render(ARTICLES), label: "2026")
    perform_enqueued_jobs
    second = submit(TestPdf.render(ARTICLES), label: "2027")
    perform_enqueued_jobs

    assert_equal first.source, second.source
    assert_equal [ "retired", "active" ], [ first.reload.state, second.reload.state ]
  end

  test "le fonti di aziende diverse restano separate, anche con lo stesso titolo (RF-22)" do
    first = submit(TestPdf.render(ARTICLES), company: companies(:uno))
    second = submit(TestPdf.render(ARTICLES), company: companies(:due))

    assert_not_equal first.source, second.source
  end

  test "ogni porzione ha il suo vettore prima che la versione diventi attiva (RP-01)" do
    version = submit(TestPdf.render(ARTICLES))

    perform_enqueued_jobs

    assert_equal [ 1024, 1024, 1024 ], version.reload.portions.map { it.embedding.size }
  end

  test "se i vettori non si possono calcolare, la versione va in errore con il motivo e la precedente resta attiva (RF-83, RF-85)" do
    previous = submit(TestPdf.render(ARTICLES), label: "2026")
    perform_enqueued_jobs
    failing = Class.new(Llm::Embedder) { def embed(_) = raise(Llm::Unavailable, "dettaglio interno") }.new
    version = submit(TestPdf.render(ARTICLES), label: "2027")

    Knowledge::Importer.new(embedder: failing).import(version)

    assert_equal [ "active", "failed" ], [ previous.reload.state, version.reload.state ]
    assert_match "embedding", version.failure_reason
    assert_no_match "dettaglio interno", version.failure_reason
    assert_empty version.portions
  end

  private

  # Il lavoro in sottofondo usa il servizio degli embedding della fabbrica, che senza chiavi rifiuta.
  def perform_enqueued_jobs(...) = with_env(KEYS) { super }

  def submit(pdf, company: companies(:uno), label: "2026", filename: "regolamento.pdf")
    @importer.submit(company:, title: "Regolamento ferie e permessi", label:, io: StringIO.new(pdf), filename:)
  end
end
