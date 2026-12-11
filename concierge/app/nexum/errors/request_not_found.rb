module Nexum
  # La richiesta non esiste o è di un altro: si risponde allo stesso modo (RF-38).
  class RequestNotFound < Error; end
end
