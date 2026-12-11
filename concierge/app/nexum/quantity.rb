module Nexum
  # Calcolata da NEXUM. I giorni mancano nelle richieste a ore: non si convertono (RF-34).
  Quantity = Data.define(:hours, :days)
end
