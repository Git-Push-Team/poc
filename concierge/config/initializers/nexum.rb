module Nexum
  # L'unico punto che conosce i nomi degli adattatori. Una credenziale di NEXUM
  # vale per una sola azienda, quindi la porta si apre per azienda.
  def self.gateway(company)
    case adapter = ENV.fetch("NEXUM_ADAPTER", "simulated")
    when "simulated" then Simulated::Gateway.new(company)
    else raise ArgumentError, "NEXUM_ADAPTER sconosciuto: #{adapter}"
    end
  end
end
