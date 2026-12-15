module Llm
  # Uno strumento offerto al modello. `parameters` è uno schema JSON; `handler`
  # riceve gli argomenti, con chiavi di testo, e restituisce il testo per il modello.
  Tool = Data.define(:name, :description, :parameters, :handler) do
    def call(arguments) = handler.call(arguments)
  end
end
