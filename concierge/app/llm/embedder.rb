module Llm
  # Trasforma i testi in vettori, per cercare le porzioni vicine a una domanda.
  # Ogni adattatore deve superare Llm::EmbedderContract.
  class Embedder
    def dimensions = raise NotImplementedError
    def embed(texts) = raise NotImplementedError
  end
end
