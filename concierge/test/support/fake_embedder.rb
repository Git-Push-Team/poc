require "zlib"

module Llm
  # Vettori calcolati dalle parole: uguali per lo stesso testo, vicini per testi simili.
  class FakeEmbedder < Embedder
    attr_reader :dimensions

    def initialize(dimensions: 1024)
      @dimensions = dimensions
    end

    def embed(texts) = texts.map { vector(it) }

    private

    def vector(text)
      counts = Array.new(dimensions, 0.0)
      text.downcase.scan(/[[:alnum:]]+/) { |word| counts[Zlib.crc32(word) % dimensions] += 1 }
      length = Math.sqrt(counts.sum { it**2 })
      length.zero? ? counts : counts.map { it / length }
    end
  end
end
