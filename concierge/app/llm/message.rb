module Llm
  # `role` è :system, :user o :assistant. Una risposta porta anche gli strumenti usati per
  # arrivarci: senza, il modello crederebbe di aver inventato i dati.
  Message = Data.define(:role, :text, :tool_calls) do
    def initialize(role:, text:, tool_calls: []) = super
  end
end
