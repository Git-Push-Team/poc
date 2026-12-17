module Mcp
  # Gli strumenti MCP pronti per il modello, già legati a una persona.
  class Toolset
    def initialize(user, endpoint: Endpoint.new)
      @client = MCP::Client.new(transport: InProcessTransport.new(user, endpoint))
    end

    def tools
      @client.tools.map do |tool|
        Llm::Tool.new(
          name: tool.name, description: tool.description, parameters: tool.input_schema,
          handler: ->(arguments) { call(tool.name, arguments) }
        )
      end
    end

    private

    def call(name, arguments)
      @client.call_tool(name:, arguments:).dig("result", "content").map { it["text"] }.join("\n")
    end
  end
end
