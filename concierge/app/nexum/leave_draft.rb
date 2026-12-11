module Nexum
  # Una richiesta non ancora inviata. Gli orari sono quelli della sede, "HH:MM".
  class LeaveDraft < Data.define(:type, :period, :start_time, :end_time, :notes)
    TYPES = %w[vacation time_off sick_leave overtime].freeze
    TIME = /\A([01]\d|2[0-3]):[0-5]\d\z/

    def initialize(type:, period:, start_time: nil, end_time: nil, notes: nil)
      super(type:, period:, start_time:, end_time:, notes: notes.presence)

      problem = type_problem || time_problem
      raise Rejected.new(problem, code: "validation_failed") if problem
    end

    def all_day? = start_time.nil? && end_time.nil?

    private

    # Le stesse regole di NEXUM (specifiche, cap. 5), controllate prima dell'anteprima.
    def type_problem
      return "Tipologia sconosciuta." if TYPES.exclude?(type)
      return "La malattia è sempre a giornata intera." if type == "sick_leave" && !all_day?
      return "La malattia richiede una nota." if type == "sick_leave" && notes.nil?
      return "Lo straordinario è sempre a ore." if type == "overtime" && all_day?

      "La nota supera i 500 caratteri." if notes.to_s.length > 500
    end

    def time_problem
      return if all_day?
      return "Una richiesta a ore riguarda un solo giorno." unless period.single_day?
      return "Gli orari vanno indicati entrambi, nella forma HH:MM." unless [ start_time, end_time ].all?(TIME)

      "La fine deve essere successiva all'inizio." if end_time <= start_time
    end
  end
end
