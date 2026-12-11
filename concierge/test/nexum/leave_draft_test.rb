require "test_helper"

class Nexum::LeaveDraftTest < ActiveSupport::TestCase
  test "senza orari la richiesta è a giornata intera (RF-45)" do
    assert_predicate draft(type: "vacation"), :all_day?
    assert_not_predicate draft(type: "time_off", start_time: "15:00", end_time: "17:00"), :all_day?
  end

  test "la malattia è a giornata intera e con la nota (RF-45, RF-46)" do
    assert_rejected(type: "sick_leave", start_time: "09:00", end_time: "13:00", notes: "Certificato inviato")
    assert_rejected(type: "sick_leave", notes: " ")
    assert_predicate draft(type: "sick_leave", notes: "Certificato inviato"), :all_day?
  end

  test "lo straordinario non è mai a giornata intera (RF-45)" do
    assert_rejected(type: "overtime")
  end

  test "una richiesta a ore sta in un solo giorno (RF-45)" do
    assert_rejected(type: "time_off", to: "2026-12-11", start_time: "15:00", end_time: "17:00")
  end

  test "gli orari sono due, nella forma HH:MM e in ordine (RF-46)" do
    assert_rejected(type: "time_off", start_time: "15:00")
    assert_rejected(type: "time_off", start_time: "9:00", end_time: "10:00")
    assert_rejected(type: "time_off", start_time: "25:00", end_time: "26:00")
    assert_rejected(type: "time_off", start_time: "17:00", end_time: "15:00")
  end

  test "la nota ha al più 500 caratteri (RF-46)" do
    assert draft(type: "vacation", notes: "a" * 500)
    assert_rejected(type: "vacation", notes: "a" * 501)
  end

  test "una tipologia sconosciuta non si può richiedere (RF-44)" do
    assert_rejected(type: "sabbatical")
  end

  private

  def draft(to: "2026-12-10", **attributes)
    period = Nexum::Period.new(from: Date.new(2026, 12, 10), to: Date.parse(to))
    Nexum::LeaveDraft.new(period:, **attributes)
  end

  def assert_rejected(**attributes)
    error = assert_raises(Nexum::Rejected) { draft(**attributes) }
    assert_equal "validation_failed", error.code
    assert_predicate error.message, :present?
  end
end
