module Mcp
  # Consegna i messaggi al server nello stesso processo: via rete, il Concierge che chiama
  # sé stesso potrebbe occupare tutti i propri thread e bloccarsi.
  class InProcessTransport
    def initialize(user, endpoint)
      @user = user
      @endpoint = endpoint
    end

    def send_request(request:)
      status, _, body = @endpoint.call(env_for(request))
      raise "Il server MCP ha risposto #{status}" unless status == 200

      JSON.parse(body.each.to_a.join)
    end

    private

    def env_for(request)
      Rack::MockRequest.env_for(
        "http://localhost/mcp",
        method: "POST", input: request.to_json,
        "CONTENT_TYPE" => "application/json", "HTTP_ACCEPT" => "application/json",
        "HTTP_AUTHORIZATION" => "Bearer #{IdentityToken.issue(@user)}"
      )
    end
  end
end
