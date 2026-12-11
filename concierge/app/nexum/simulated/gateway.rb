module Nexum
  module Simulated
    # Una NEXUM finta che ricorda le richieste nelle tabelle sim_ (RV-14).
    class Gateway < Nexum::Gateway
      def initialize(company)
        @company = company
      end

      def find_employee(email)
        record = SimEmployee.find_by(company: @company, email: email.downcase)
        raise EmployeeNotFound unless record

        record.to_domain
      end

      def leave_requests(employee, type: nil, status: nil, period: nil)
        requests = requests_of(employee).order(starts_on: :desc)
        requests = requests.where({ record_type: type, status: }.compact)
        requests = requests.touching(period) if period

        requests.map { |request| request.to_domain(within: period) }
      end

      def leave_request(employee, id) = find_request(employee, id).to_domain

      private

      def requests_of(employee)
        SimLeaveRequest.joins(:sim_employee).where(sim_employee: { company: @company, external_id: employee.id })
      end

      def find_request(employee, id)
        requests_of(employee).find_by(external_id: id) || raise(RequestNotFound)
      end
    end
  end
end
