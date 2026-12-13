module Nexum
  # Una richiesta già presente che si sovrappone a una bozza (RF-104).
  Overlap = Data.define(:id, :type, :status, :period, :start_time, :end_time)
end
