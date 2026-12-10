module Nexum
  module Simulated
    # Otto ore dal lunedì al venerdì, festività nazionali escluse.
    module WorkCalendar
      HOURS_PER_DAY = 8
      HOLIDAYS = %w[01-01 01-06 04-25 05-01 06-02 08-15 10-04 11-01 12-08 12-25 12-26].freeze
      EASTER_MONDAYS = %w[2026-04-06 2027-03-29 2028-04-17].freeze

      module_function

      def all_day(period)
        days = (period.from..period.to).count { |date| working?(date) }

        Quantity.new(hours: days * HOURS_PER_DAY, days:)
      end

      def hourly(start_time, end_time)
        Quantity.new(hours: (minutes(end_time) - minutes(start_time)) / 60.0, days: nil)
      end

      def working?(date)
        date.on_weekday? && HOLIDAYS.exclude?(date.strftime("%m-%d")) && EASTER_MONDAYS.exclude?(date.iso8601)
      end

      def minutes(time)
        hours, minutes = time.split(":").map(&:to_i)
        hours * 60 + minutes
      end
    end
  end
end
