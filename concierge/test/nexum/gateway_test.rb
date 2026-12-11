require "test_helper"

class Nexum::GatewayTest < ActiveSupport::TestCase
  test "i dati che NEXUM non fornisce non si ricostruiscono (RF-36)" do
    assert_raises(Nexum::NotSupported) { Nexum::Gateway.new.leave_balances(nil, year: 2026) }
    assert_raises(Nexum::NotSupported) { Nexum::Gateway.new.leave_summary(nil, period: nil) }
  end
end
