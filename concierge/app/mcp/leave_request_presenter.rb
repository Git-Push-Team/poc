module Mcp
  # Una richiesta come la legge il modello: parole italiane e quantità così come le dà NEXUM (RF-32).
  # Le note restano fuori: possono contenere dati sanitari.
  module LeaveRequestPresenter
    TYPES = { "vacation" => "ferie", "time_off" => "permesso", "sick_leave" => "malattia", "overtime" => "straordinario" }.freeze
    STATUSES = { "pending" => "in attesa di approvazione", "approved" => "approvata", "rejected" => "rifiutata" }.freeze
    TEMPORAL_STATES = { "past" => "passata", "ongoing" => "in corso", "future" => "futura" }.freeze

    module_function

    # NEXUM può aggiungere valori nuovi: quelli sconosciuti passano come sono.
    def call(request)
      {
        id: request.id,
        tipo: TYPES.fetch(request.type, request.type),
        stato: STATUSES.fetch(request.status, request.status),
        collocazione: TEMPORAL_STATES.fetch(request.temporal_state, request.temporal_state),
        dal: request.period.from, al: request.period.to,
        dalle: request.start_time, alle: request.end_time, fuso_orario: request.time_zone,
        quantita: quantity(request.quantity), quantita_nel_periodo: quantity(request.quantity_in_period),
        motivo_rifiuto: request.reject_reason,
        aggiornata_al: request.as_of.in_time_zone(request.time_zone).iso8601
      }.compact
    end

    def quantity(quantity)
      return unless quantity

      quantity.days ? { valore: quantity.days, unita: "giorni" } : { valore: quantity.hours, unita: "ore" }
    end
  end
end
