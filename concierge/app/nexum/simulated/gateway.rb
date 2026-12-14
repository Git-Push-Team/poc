module Nexum
  module Simulated
    # Una NEXUM finta che ricorda le richieste nelle tabelle sim_ (RV-14).
    class Gateway < Nexum::Gateway
      KEY_LIFETIME = 24.hours

      def initialize(company)
        @company = company
      end

      # Per provare come reagisce il Concierge quando NEXUM fallisce (RQ-06).
      def fail_next_call_with(error) = @next_error = error

      def find_employee(email)
        fail_if_asked
        record = SimEmployee.find_by(company: @company, email: email.downcase)
        raise EmployeeNotFound unless record

        record.to_domain
      end

      def leave_requests(employee, type: nil, status: nil, period: nil)
        fail_if_asked
        requests = requests_of(employee).active.order(starts_on: :desc)
        requests = requests.where({ record_type: type, status: }.compact)
        requests = requests.touching(period) if period

        requests.map { |request| request.to_domain(within: period) }
      end

      def leave_request(employee, id)
        fail_if_asked
        request = find_request(employee, id)
        raise RequestNotFound if request.cancelled_at

        request.to_domain
      end

      def preview(employee, draft)
        fail_if_asked
        Previewer.new(record_of(employee), draft).call
      end

      def submit(employee, draft, key:, digest:)
        fail_if_asked
        record = record_of(employee)

        # Il blocco mette in fila due conferme contemporanee della stessa persona.
        record.with_lock { replay(record, draft, key) || create(record, draft, key, digest) }
      end

      def cancel(employee, id)
        fail_if_asked
        request = find_request(employee, id)
        return Cancellation.new(already_cancelled: true) if request.cancelled_at

        reject("collective_leave_locked") if request.origin == "collective_leave"
        reject("past_request_locked") unless request.temporal_state == "future"
        request.update!(cancelled_at: Time.current)

        Cancellation.new(already_cancelled: false)
      end

      private

      def replay(record, draft, key)
        request = SimLeaveRequest.joins(:sim_employee)
          .find_by(sim_employee: { company: @company }, idempotency_key: key, created_at: KEY_LIFETIME.ago..)
        return unless request

        reject("idempotency_key_reused") unless request.sim_employee == record && request.same_data?(draft)
        Submission.new(request: request.as_created, replayed: true)
      end

      def create(record, draft, key, digest)
        preview = Previewer.new(record, draft).call
        raise PreviewChanged unless preview.digest == digest

        request = record.sim_leave_requests.create!(
          external_id: SecureRandom.uuid, record_type: draft.type, starts_on: draft.period.from, ends_on: draft.period.to,
          start_time: draft.start_time, end_time: draft.end_time, notes: draft.notes, idempotency_key: key,
          status: preview.status_on_create, status_on_create: preview.status_on_create, origin: "integration"
        )
        Submission.new(request: request.as_created, replayed: false)
      end

      def reject(code) = raise Rejected.new(code:)

      def fail_if_asked
        error, @next_error = @next_error, nil
        raise error if error
      end

      def record_of(employee)
        SimEmployee.find_by(company: @company, external_id: employee.id) || raise(EmployeeNotFound)
      end

      def requests_of(employee)
        SimLeaveRequest.joins(:sim_employee).where(sim_employee: { company: @company, external_id: employee.id })
      end

      def find_request(employee, id)
        requests_of(employee).find_by(external_id: id) || raise(RequestNotFound)
      end
    end
  end
end
