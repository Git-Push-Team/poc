require "test_helper"

class McpTest < ActionDispatch::IntegrationTest
  HEADERS = { "Content-Type" => "application/json", "Accept" => "application/json, text/event-stream" }.freeze
  LIST = { jsonrpc: "2.0", id: 1, method: "tools/list" }.to_json

  setup { host! "localhost" }

  test "senza un token valido la risposta è 401 (RV-06)" do
    [ nil, "Bearer inventato", "Bearer #{users(:mario).signed_id(purpose: :altro)}" ].each do |authorization|
      post "/mcp", params: LIST, headers: HEADERS.merge("Authorization" => authorization).compact

      assert_response :unauthorized
    end
  end

  test "con un token valido risponde secondo il protocollo MCP (RV-15)" do
    token = Mcp::IdentityToken.issue(users(:mario))
    post "/mcp", params: LIST, headers: HEADERS.merge("Authorization" => "Bearer #{token}")

    assert_response :success
    assert_kind_of Array, response.parsed_body.dig("result", "tools")
  end
end
