require "test_helper"

# I casi vengono dalle specifiche di Eggon.
class Nexum::Simulated::WorkCalendarTest < ActiveSupport::TestCase
  test "i giorni non lavorativi non contano (4.4)" do
    assert_quantity 2, 16, "2026-12-10", "2026-12-13"
  end

  test "le festività non contano (5.4)" do
    assert_quantity 4, 32, "2027-05-31", "2027-06-04"
  end

  test "un periodo a cavallo dell'anno salta Capodanno (4.5)" do
    assert_quantity 6, 48, "2026-12-28", "2027-01-05"
  end

  test "il lunedì dell'Angelo è festivo" do
    assert_quantity 0, 0, "2027-03-29", "2027-03-29"
  end

  test "una richiesta a ore vale la sua durata, senza giorni (4.4)" do
    quantity = Nexum::Simulated::WorkCalendar.hourly("15:00", "16:30")

    assert_equal [ 1.5, nil ], [ quantity.hours, quantity.days ]
  end

  private

  def assert_quantity(days, hours, from, to)
    quantity = Nexum::Simulated::WorkCalendar.all_day(Nexum::Period.new(from: Date.parse(from), to: Date.parse(to)))

    assert_equal [ days, hours ], [ quantity.days, quantity.hours ]
  end
end
