require "test_helper"

class Nexum::PeriodTest < ActiveSupport::TestCase
  test "un solo giorno è un periodo valido" do
    assert_predicate period("2026-12-10", "2026-12-10"), :single_day?
  end

  test "la fine non può precedere l'inizio" do
    error = assert_raises(Nexum::Rejected) { period("2026-12-10", "2026-12-09") }

    assert_equal "validation_failed", error.code
  end

  test "riconosce i periodi che si sovrappongono, estremi compresi" do
    december = period("2026-12-10", "2026-12-12")

    assert december.overlaps?(period("2026-12-12", "2026-12-15"))
    assert_not december.overlaps?(period("2026-12-13", "2026-12-15"))
  end

  private

  def period(from, to) = Nexum::Period.new(from: Date.parse(from), to: Date.parse(to))
end
