module Llm
  # Che cosa promette chi trasforma i testi in vettori. Chi lo include definisce `embedder`.
  module EmbedderContract
    extend ActiveSupport::Concern

    included do
      test "contratto: un vettore per ogni testo, tutti della dimensione dichiarata (RV-12)" do
        vectors = embedder.embed([ "ferie", "permessi" ])

        assert_equal 2, vectors.size
        assert_equal [ embedder.dimensions ], vectors.map(&:size).uniq
      end

      test "contratto: nessun testo, nessun vettore" do
        assert_equal [], embedder.embed([])
      end
    end
  end
end
