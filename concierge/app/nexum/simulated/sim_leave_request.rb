module Nexum
  module Simulated
    class SimLeaveRequest < ApplicationRecord
      belongs_to :sim_employee

      scope :touching, ->(period) { where(starts_on: ..period.to, ends_on: period.from..) }

      def period = Period.new(from: starts_on, to: ends_on)
      def all_day? = start_time.nil?

      def to_domain(within: nil, as_of: Time.current)
        LeaveRequest.new(
          id: external_id, type: record_type, status:, period:, start_time:, end_time:,
          time_zone: sim_employee.time_zone, temporal_state: temporal_state(as_of), as_of:,
          quantity: quantity(period), quantity_in_period: within && quantity(within),
          notes:, reject_reason:
        )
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
