module Nexum
  # Giorni di calendario nel fuso della sede, estremi compresi.
  Period = Data.define(:from, :to) do
    def initialize(from:, to:)
      raise Rejected.new("La fine precede l'inizio.", code: "validation_failed") if to < from

      super
    end

    def single_day? = from == to
    def overlaps?(other) = from <= other.to && other.from <= to
  end
end
