module Mcp
  # Il server MCP. Non conserva sessioni: ogni richiesta porta il suo token.
  module Endpoint
    TOOLS = [].freeze

    module_function

    def call(env)
      server = MCP::Server.new(name: "concierge", tools: TOOLS)

      MCP::Server::Transports::StreamableHTTPTransport.new(
        server, stateless: true, enable_json_response: true, token_verifier: IdentityToken
      ).call(env)
    end
  end
end
