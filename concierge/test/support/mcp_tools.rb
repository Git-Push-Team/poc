# Usa gli strumenti come farebbe il modello, passando dal protocollo MCP.
module McpTools
  def use_tool(name, user: users(:mario), endpoint: Mcp::Endpoint.new, **arguments)
    tool = Mcp::Toolset.new(user, endpoint:).tools.find { it.name == name }
    tool.call(arguments.deep_stringify_keys)
  end

  def endpoint_failing_with(error)
    Mcp::Endpoint.new(nexum: ->(company) { company.nexum.tap { it.fail_next_call_with(error) } })
  end
end
