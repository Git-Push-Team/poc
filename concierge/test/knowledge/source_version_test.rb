require "test_helper"

class Knowledge::SourceVersionTest < ActiveSupport::TestCase
  # Tutti i passaggi tranne i quattro previsti: in attesa → in elaborazione → attiva → ritirata,
  # e in elaborazione → errore.
  NOT_ALLOWED = {
    "pending" => %w[active failed retired],
    "processing" => %w[pending retired],
    "active" => %w[pending processing failed],
    "failed" => %w[pending processing active retired],
    "retired" => %w[pending processing active failed]
  }.freeze

  setup { @source = Knowledge::Source.create!(company: companies(:uno), title: "Regolamento ferie e permessi") }

  test "una versione nuova aspetta di essere elaborata (RF-71)" do
    assert_equal "pending", @source.versions.create!(label: "2026").state
  end

  test "una versione non si può creare in uno stato diverso da in attesa (RF-71)" do
    %w[processing active failed retired].each do |state|
      version = @source.versions.build(label: "2026", state:, failure_reason: "motivo")

      assert_not version.save, state
    end
  end

  test "una versione passa da in attesa a in elaborazione, poi ad attiva e infine a ritirata (RF-71)" do
    version = @source.versions.create!(label: "2026")

    states = %i[start_processing! activate! retire!].map do |transition|
      version.public_send(transition)
      version.reload.state
    end

    assert_equal %w[processing active retired], states
  end

  test "un'elaborazione non riuscita lascia lo stato di errore con il motivo (RF-71, RF-83)" do
    version = processing_version("2026")
    version.mark_failed!("Il PDF non contiene testo")

    assert_equal [ "failed", "Il PDF non contiene testo" ], [ version.reload.state, version.failure_reason ]
  end

  test "lo stato di errore senza motivo non è ammesso (RF-83)" do
    version = processing_version("2026")

    assert_raises(ActiveRecord::RecordInvalid) { version.mark_failed!(" ") }
    assert_equal "processing", version.reload.state
  end

  test "i passaggi non previsti sono rifiutati e lo stato resta com'era (RF-71)" do
    NOT_ALLOWED.each do |from, targets|
      targets.each do |to|
        version = version_in(from)

        assert_not version.update(state: to, failure_reason: "motivo"), "#{from} → #{to}"
        assert_equal from, version.reload.state, "#{from} → #{to}"
      end
    end
  end

  test "la nuova versione attiva sostituisce la precedente, che resta nello storico con le sue porzioni (RF-84, RF-85)" do
    previous = active_version("2026")
    previous.portions.create!(position: 1, page: 1, title: "Art. 1 – Ferie", text: "Le ferie si chiedono dieci giorni prima.")

    current = processing_version("2027")
    current.activate!

    assert_equal current, @source.reload.active_version
    assert_equal "retired", previous.reload.state
    assert_equal [ "Art. 1 – Ferie" ], previous.portions.map(&:title)
    assert_equal [ previous, current ], @source.versions.to_a
  end

  test "se la nuova versione non può diventare attiva, resta attiva la precedente (RF-85)" do
    previous = active_version("2026")
    unprocessed = @source.versions.create!(label: "2027")

    assert_raises(ActiveRecord::RecordInvalid) { unprocessed.activate! }
    assert_equal previous, @source.reload.active_version
    assert_equal "active", previous.reload.state
  end

  test "il database rifiuta una seconda versione attiva della stessa fonte (RF-85)" do
    active_version("2026")

    assert_raises(ActiveRecord::RecordNotUnique) { @source.versions.create!(label: "2027").update_columns(state: "active") }
  end

  test "il database rifiuta uno stato non previsto (RF-71)" do
    assert_raises(ActiveRecord::StatementInvalid) { @source.versions.create!(label: "2026").update_columns(state: "sconosciuto") }
  end

  private

  def processing_version(label) = @source.versions.create!(label:).tap(&:start_processing!)
  def active_version(label) = processing_version(label).tap(&:activate!)

  # Una fonte per versione: altrimenti le versioni attive si sostituirebbero a vicenda.
  def version_in(state)
    source = Knowledge::Source.create!(company: companies(:uno), title: "Regolamento #{state}")
    source.versions.create!(label: "2026").tap do |version|
      version.update_columns(state:, failure_reason: ("PDF illeggibile" if state == "failed"))
    end
  end
end
