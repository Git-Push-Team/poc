module Nexum
  # Una richiesta registrata in NEXUM. Date e orari sono quelli della sede (`time_zone`).
  # `status` e `type` possono assumere valori che Eggon aggiungerà in futuro.
  LeaveRequest = Data.define(
    :id, :type, :status, :period, :start_time, :end_time, :time_zone,
    :temporal_state, :as_of, :quantity, :quantity_in_period, :notes, :reject_reason
  )
end
