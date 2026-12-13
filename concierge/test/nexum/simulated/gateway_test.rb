require "test_helper"

class Nexum::Simulated::GatewayTest < ActiveSupport::TestCase
  include Nexum::GatewayContract

  # L'istante degli esempi di Eggon.
  setup { travel_to Time.utc(2026, 11, 24, 10, 35) }

  test "l'email si trova anche con maiuscole diverse" do
    assert_equal employee, gateway.find_employee("Mario.Rossi@Example.com")
  end

  test "un dipendente di un'altra azienda non esiste (RF-38)" do
    assert_raises(Nexum::EmployeeNotFound) { gateway.find_employee("sara.verdi@example.org") }
  end

  test "la richiesta di un collega non esiste (RF-38)" do
    assert_raises(Nexum::RequestNotFound) { gateway.leave_request(employee, "permesso-anna") }
  end

  test "le richieste di un collega non sono nell'elenco (RF-38)" do
    ids = gateway.leave_requests(employee).map(&:id)

    assert_equal %w[ferie-mario ferie-passate-mario ferie-rifiutate-mario permesso-mario], ids.sort
  end

  test "l'elenco si filtra per tipologia e stato" do
    assert_equal %w[ferie-mario], gateway.leave_requests(employee, type: "vacation", status: "approved", period: busy_period).map(&:id)
    assert_equal %w[permesso-mario], gateway.leave_requests(employee, type: "time_off").map(&:id)
  end

  test "la collocazione nel tempo non dipende dallo stato (RF-33)" do
    states = gateway.leave_requests(employee).to_h { |request| [ request.id, request.temporal_state ] }

    assert_equal "future", states["ferie-mario"]
    assert_equal "ongoing", states["permesso-mario"]
    assert_equal "past", states["ferie-passate-mario"]
  end

  test "di una richiesta a cavallo del periodo dice quanta parte vi cade (RF-34)" do
    request = gateway.leave_requests(employee, period: period("2026-12-01", "2026-12-31")).sole

    assert_equal 6, request.quantity.days
    assert_equal 4, request.quantity_in_period.days
  end

  test "la richiesta inserita si rilegge dopo (RV-14, RF-39)" do
    id = submit(draft).request.id

    assert_equal "pending", Nexum::Simulated::Gateway.new("azienda-uno").leave_request(employee, id).status
  end

  test "con l'approvazione automatica nasce già approvata, come dice l'anteprima (5)" do
    sim_employees(:mario).update!(auto_approve: true)

    assert_equal "approved", gateway.preview(employee, draft).status_on_create
    assert_equal "approved", submit(draft).request.status
  end

  test "una sovrapposizione parziale si segnala ma non blocca (RF-104, 5.2)" do
    overlapping = draft(from: "2027-01-04", to: "2027-01-08")
    preview = gateway.preview(employee, overlapping)

    assert_equal %w[overlapping_approved], preview.warnings
    assert_equal %w[ferie-mario], preview.overlaps.map(&:id)
    assert submit(overlapping).request.id
  end

  test "due permessi lo stesso giorno in orari diversi non si sovrappongono" do
    submit(draft(from: "2027-03-04", to: "2027-03-04", type: "time_off", start_time: "09:00", end_time: "11:00"))
    later = draft(from: "2027-03-04", to: "2027-03-04", type: "time_off", start_time: "11:00", end_time: "12:00")

    assert_empty gateway.preview(employee, later).overlaps
  end

  test "le richieste rifiutate non contano come sovrapposizioni (5.2)" do
    assert_empty gateway.preview(employee, draft(from: "2027-01-18", to: "2027-01-22")).overlaps
  end

  test "la malattia si può inserire e la nota non cambia l'impronta (RF-46, 5.5)" do
    sick = draft(type: "sick_leave", notes: "Certificato inviato")
    other_note = draft(type: "sick_leave", notes: "Certificato in arrivo")

    assert_equal gateway.preview(employee, sick).digest, gateway.preview(employee, other_note).digest
    assert_equal "Certificato inviato", submit(sick).request.notes
  end

  test "una richiesta in soli giorni di riposo ha quantità zero, con un avviso (5.2)" do
    preview = gateway.preview(employee, draft(from: "2027-03-06", to: "2027-03-07"))

    assert_equal [ 0, %w[zero_quantity] ], [ preview.quantity.hours, preview.warnings ]
  end

  test "un'anteprima di un doppione è già rifiutata (5.4)" do
    submit(draft)

    assert_equal "duplicate_request", assert_raises(Nexum::Rejected) { gateway.preview(employee, draft) }.code
  end

  test "se arriva una sovrapposizione dopo l'anteprima serve una nuova conferma (RF-50)" do
    digest = gateway.preview(employee, draft).digest
    submit(draft(from: "2027-03-11", to: "2027-03-15"))

    assert_raises(Nexum::PreviewChanged) { gateway.submit(employee, draft, key: SecureRandom.uuid, digest:) }
  end

  test "la ripetizione mostra la richiesta com'era alla creazione (5.1)" do
    key = SecureRandom.uuid
    digest = gateway.preview(employee, draft).digest
    id = gateway.submit(employee, draft, key:, digest:).request.id
    Nexum::Simulated::SimLeaveRequest.find_by!(external_id: id).update!(status: "approved")

    assert_equal "pending", gateway.submit(employee, draft, key:, digest:).request.status
  end

  test "la stessa chiave con altri dati è rifiutata (5.1)" do
    key = SecureRandom.uuid
    submit(draft, key:)

    error = assert_raises(Nexum::Rejected) { submit(draft(from: "2027-03-17", to: "2027-03-17"), key:) }
    assert_equal "idempotency_key_reused", error.code
  end

  test "dopo 24 ore la chiave scade e il doppione resta rifiutato (5.1)" do
    key = SecureRandom.uuid
    digest = gateway.preview(employee, draft).digest
    gateway.submit(employee, draft, key:, digest:)
    travel 25.hours

    assert_equal "duplicate_request", assert_raises(Nexum::Rejected) { gateway.submit(employee, draft, key:, digest:) }.code
  end

  test "dopo la cancellazione la stessa richiesta si può reinserire (5.2)" do
    gateway.cancel(employee, submit(draft).request.id)

    assert submit(draft).request.id
  end

  test "una richiesta già iniziata non si cancella (RF-54, 6)" do
    %w[permesso-mario ferie-passate-mario].each do |id|
      assert_equal "past_request_locked", assert_raises(Nexum::Rejected) { gateway.cancel(employee, id) }.code
    end
  end

  test "le ferie collettive non si cancellano (RF-54, 6)" do
    sim_leave_requests(:ferie_mario).update!(origin: "collective_leave")

    assert_equal "collective_leave_locked", assert_raises(Nexum::Rejected) { gateway.cancel(employee, "ferie-mario") }.code
  end

  test "la richiesta di un collega non si cancella (RF-38)" do
    assert_raises(Nexum::RequestNotFound) { gateway.cancel(employee, "permesso-anna") }
  end

  test "si può far fallire la chiamata successiva, per provare gli errori (RQ-06)" do
    gateway.fail_next_call_with(Nexum::Unavailable)

    assert_raises(Nexum::Unavailable) { gateway.leave_requests(employee) }
    assert_not_empty gateway.leave_requests(employee)
  end

  private

  def draft(from: "2027-03-10", to: "2027-03-12", type: "vacation", **attributes)
    Nexum::LeaveDraft.new(type:, period: period(from, to), **attributes)
  end

  def submit(draft, key: SecureRandom.uuid)
    gateway.submit(employee, draft, key:, digest: gateway.preview(employee, draft).digest)
  end

  def gateway = @gateway ||= Nexum::Simulated::Gateway.new("azienda-uno")
  def known_email = "mario.rossi@example.com"
  def busy_period = period("2026-12-01", "2027-01-31")
  def free_period = period("2027-03-01", "2027-03-31")
  def period(from, to) = Nexum::Period.new(from: Date.parse(from), to: Date.parse(to))
end
