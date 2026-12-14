module Llm
  # Il modello che scrive le risposte, senza dire di quale fornitore (RV-12).
  # Ogni adattatore deve superare Llm::ChatModelContract.
  class ChatModel
    # Esegue da sé gli strumenti chiesti dal modello e restituisce la Reply finale.
    # `schema` è lo schema JSON che la risposta deve rispettare.
    def complete(messages:, tools: [], schema: nil) = raise NotImplementedError
  end
end
