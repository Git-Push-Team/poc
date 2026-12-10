module Nexum
  # `code` e `request_id` sono quelli di NEXUM: il secondo serve al supporto di Eggon.
  class Error < StandardError
    attr_reader :code, :request_id

    def initialize(message = nil, code: nil, request_id: nil)
      super(message)
      @code = code
      @request_id = request_id
    end
  end
end
