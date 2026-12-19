module Knowledge
  # Tutte le porzioni, qualunque sia la domanda: il modello legge il regolamento intero.
  class FullStrategy
    def name = "full"

    def search(company:, **)
      Portion.searchable_by(company).order(Source.arel_table[:id], :position)
    end
  end
end
