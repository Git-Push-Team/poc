module Nexum
  # Che cosa succederebbe inviando la bozza. `digest` va rimandato con l'invio.
  Preview = Data.define(:draft, :quantity, :status_on_create, :warnings, :overlaps, :digest)
end
