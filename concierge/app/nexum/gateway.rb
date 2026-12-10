module Nexum
  # Che cosa serve al Concierge da NEXUM, senza dire come si ottiene.
  # Ogni adattatore deve superare Nexum::GatewayContract.
  class Gateway
    def find_employee(email) = raise NotImplementedError
    def leave_requests(employee, type: nil, status: nil, period: nil) = raise NotImplementedError
    def leave_request(employee, id) = raise NotImplementedError

    def preview(employee, draft) = raise NotImplementedError
    def submit(employee, draft, key:, digest:) = raise NotImplementedError
    def cancel(employee, id) = raise NotImplementedError

    def leave_summary(employee, period:) = raise NotSupported
    def leave_balances(employee, year:) = raise NotSupported
  end
end
