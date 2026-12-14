module Nexum
  # `replayed` è vero se la richiesta esisteva già per un invio precedente con la stessa chiave.
  Submission = Data.define(:request, :replayed)
end
