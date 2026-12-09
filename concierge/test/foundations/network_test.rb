require "test_helper"

class NetworkTest < ActiveSupport::TestCase
  test "i test non possono uscire in rete (RP-04)" do
    assert_raises(WebMock::NetConnectNotAllowedError) { Faraday.get("https://nexum.invalid") }
  end
end
