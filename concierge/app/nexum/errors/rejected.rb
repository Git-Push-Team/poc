module Nexum
  # NEXUM ha capito la richiesta ma dice di no: non si ripete, si spiega il motivo.
  class Rejected < Error
    attr_reader :existing_request_id

    def initialize(message = nil, existing_request_id: nil, **options)
      super(message, **options)
      @existing_request_id = existing_request_id
    end
  end
end
