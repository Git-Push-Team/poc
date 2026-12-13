module Nexum
  module Simulated
    class SimLeaveRequest < ApplicationRecord
      belongs_to :sim_employee

      scope :active, -> { where(cancelled_at: nil) }
      scope :touching, ->(period) { where(starts_on: ..period.to, ends_on: period.from..) }

      def period = Period.new(from: starts_on, to: ends_on)
      def all_day? = start_time.nil?

      def to_domain(within: nil, as_of: Time.current, status: self.status)
        LeaveRequest.new(
          id: external_id, type: record_type, status:, period:, start_time:, end_time:,
          time_zone: sim_employee.time_zone, temporal_state: temporal_state(as_of), as_of:,
          quantity: quantity(period), quantity_in_period: within && quantity(within),
          notes:, reject_reason:
        )
      end

      def to_overlap
        Overlap.new(id: external_id, type: record_type, status:, period:, start_time:, end_time:)
      end

      # La richiesta com'era alla creazione: è ciò che NEXUM restituisce a una ripetizione.
      def as_created = to_domain(as_of: created_at, status: status_on_create)

      def same_data?(draft)
        [ record_type, period, start_time, end_time, notes ] ==
          [ draft.type, draft.period, draft.start_time, draft.end_time, draft.notes ]
      end

      def temporal_state(as_of = Time.current)
        return "future" if as_of < starts_at
        return "past" if as_of >= ends_at

        "ongoing"
      end

      private

      def starts_at = local("#{starts_on} #{start_time}")
      def ends_at = all_day? ? local(ends_on.next_day.to_s) : local("#{ends_on} #{end_time}")
      def local(text) = text.in_time_zone(sim_employee.time_zone)

      def quantity(within)
        return WorkCalendar.hourly(start_time, end_time) unless all_day?

        WorkCalendar.all_day(Period.new(from: [ starts_on, within.from ].max, to: [ ends_on, within.to ].min))
      end
    end
  end
end
