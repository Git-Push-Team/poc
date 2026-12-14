module Llm
  # La risposta è arrivata ma non si può leggere, per esempio perché troncata.
  class InvalidReply < Error; end
end
