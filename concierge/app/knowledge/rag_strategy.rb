module Knowledge
  # Le porzioni più vicine alla domanda per significato, confrontando i vettori.
  class RagStrategy
    def initialize(embedder: Llm.embedder, limit: 5)
      @embedder = embedder
      @limit = limit
    end

    def name = "rag"

    def search(company:, question:)
      vector = @embedder.embed([ question ]).first

      Portion.searchable_by(company).nearest_neighbors(:embedding, vector, distance: "cosine").first(@limit)
    end
  end
end
