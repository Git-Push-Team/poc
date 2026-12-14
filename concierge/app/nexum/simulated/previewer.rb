module Nexum
  module Simulated
    # Calcola che cosa succederebbe inserendo una bozza, senza scrivere nulla.
    class Previewer
      def initialize(record, draft)
        @record = record
        @draft = draft
      end

      def call
        raise Rejected.new(code: "duplicate_request", existing_request_id: duplicate.external_id) if duplicate

        Preview.new(draft: @draft, quantity:, status_on_create:, warnings:, overlaps:, digest:)
      end

      private

      def existing
        @existing ||= @record.sim_leave_requests.active.where(status: %w[pending approved]).touching(@draft.period)
          .order(:id).select { |request| times_overlap?(request) }
      end

      def times_overlap?(request)
        return true if request.all_day? || @draft.all_day?

        request.start_time < @draft.end_time && @draft.start_time < request.end_time
      end

      def duplicate
        existing.find do |request|
          [ request.record_type, request.period, request.start_time, request.end_time ] ==
            [ @draft.type, @draft.period, @draft.start_time, @draft.end_time ]
        end
      end

      def quantity
        @draft.all_day? ? WorkCalendar.all_day(@draft.period) : WorkCalendar.hourly(@draft.start_time, @draft.end_time)
      end

      def status_on_create = @record.auto_approve? ? "approved" : "pending"
      def overlaps = existing.map(&:to_overlap)

      def warnings
        warnings = existing.map { |request| "overlapping_#{request.status}" }.uniq.sort
        warnings << "zero_quantity" if quantity.hours.zero?
        warnings
      end

      # La nota non entra nell'impronta (specifiche, 5.5).
      def digest
        outcome = [ @draft.to_h.except(:notes), quantity.to_h, status_on_create, warnings, overlaps.map(&:id) ]
        Digest::SHA256.hexdigest(outcome.to_json)
      end
    end
  end
end
