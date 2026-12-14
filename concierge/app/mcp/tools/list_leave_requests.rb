module Mcp
  module Tools
    class ListLeaveRequests < BaseTool
      TYPES = LeaveRequestPresenter::TYPES
      STATUSES = LeaveRequestPresenter::STATUSES

      tool_name "elenca_richieste"
      description <<~TEXT.squish
        Elenca le richieste di ferie, permessi, malattia e straordinario di chi sta scrivendo. Non mostra quelle di altre persone.
        Le quantità vanno riportate come sono, senza sommarle né convertirle.
      TEXT
      input_schema(
        properties: {
          tipo: { type: "string", enum: TYPES.values },
          stato: { type: "string", enum: STATUSES.values },
          dal: { type: "string", description: "Primo giorno del periodo, AAAA-MM-GG. Va indicato insieme ad «al»." },
          al: { type: "string", description: "Ultimo giorno del periodo, AAAA-MM-GG. Va indicato insieme a «dal»." }
        },
        additionalProperties: false
      )

      class << self
        private

        def perform(nexum, employee, tipo: nil, stato: nil, dal: nil, al: nil)
          requests = nexum.leave_requests(employee, type: TYPES.key(tipo), status: STATUSES.key(stato), period: period(dal, al))
          return "Nessuna richiesta corrisponde a questi criteri. NEXUM ha risposto: non è un errore." if requests.empty?

          { richieste: requests.map { LeaveRequestPresenter.call(it) } }.to_json
        end

        def period(from, to)
          return unless from || to

          Nexum::Period.new(from: Date.iso8601(from.to_s), to: Date.iso8601(to.to_s))
        rescue Date::Error
          raise Nexum::Rejected, "Vanno indicate entrambe le date, nella forma AAAA-MM-GG."
        end
      end
    end
  end
end
