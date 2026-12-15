module Llm
  # Uno strumento usato dal modello. `result` è il testo che ha ricevuto.
  ToolCall = Data.define(:name, :arguments, :result) do
    def initialize(name:, arguments:, result: nil) = super
  end
end
