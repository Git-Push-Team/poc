module Trace
  # L'unico punto che scrive la traccia. Degli errori salva tipo e codici, mai il testo:
  # potrebbe contenere un token o dati personali.
  class Recorder
    def tool_call(user:, tool:)
      started = Process.clock_gettime(Process::CLOCK_MONOTONIC, :millisecond)
      yield
    rescue StandardError => error
      raise
    ensure
      Interaction.create!(
        user:, company: user.company, tool:, **outcome(error),
        latency_ms: Process.clock_gettime(Process::CLOCK_MONOTONIC, :millisecond) - started
      )
    end

    private

    def outcome(error)
      return { outcome: "ok" } unless error

      codes = error.is_a?(Nexum::Error) ? { error_code: error.code, nexum_request_id: error.request_id } : {}
      { outcome: error.class.name.demodulize.underscore, **codes }
    end
  end
end
