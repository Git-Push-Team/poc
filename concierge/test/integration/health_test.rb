require "test_helper"

class HealthTest < ActionDispatch::IntegrationTest
  test "l'applicazione risponde su /up" do
    get "/up"

    assert_response :ok
  end
end
