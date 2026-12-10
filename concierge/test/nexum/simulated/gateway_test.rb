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

  private

  def gateway = @gateway ||= Nexum::Simulated::Gateway.new("azienda-uno")
  def known_email = "mario.rossi@example.com"
  def busy_period = period("2026-12-01", "2027-01-31")
  def free_period = period("2027-03-01", "2027-03-31")
  def period(from, to) = Nexum::Period.new(from: Date.parse(from), to: Date.parse(to))
end
