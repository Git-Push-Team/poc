module Mcp
  # Il server MCP. Non conserva sessioni: ogni richiesta porta il suo token.
  class Endpoint
    TOOLS = [ Tools::ListLeaveRequests, Tools::RequestStatus, Tools::SearchSources ].freeze

    def initialize(
      nexum: ->(company) { company.nexum }, recorder: Trace::Recorder.new, knowledge: Knowledge.strategy, logger: Rails.logger
    )
      @context = { nexum:, recorder:, knowledge: }
      # Senza il testo dell'errore, che potrebbe contenere dati personali.
      report = ->(error, _) { logger.error("Server MCP: #{error.class} in #{error.backtrace&.first}") }
      @configuration = MCP::Configuration.new(exception_reporter: report)
    end

    def call(env)
      server = MCP::Server.new(name: "concierge", tools: TOOLS, server_context: @context, configuration: @configuration)

      MCP::Server::Transports::StreamableHTTPTransport.new(
        server, stateless: true, enable_json_response: true, token_verifier: IdentityToken
      ).call(env)
    end
  end
end
