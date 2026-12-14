require "test_helper"

class Mcp::IdentityTokenTest < ActiveSupport::TestCase
  setup { @token = Mcp::IdentityToken.issue(users(:mario)) }

  test "il token dice chi è l'utente (RV-06)" do
    assert_equal users(:mario).id, Mcp::IdentityToken.verify(@token).subject
  end

  test "un token scaduto dopo un minuto è rifiutato (RV-06)" do
    travel 2.minutes

    assert_rejected @token
  end

  test "un token alterato è rifiutato (RV-06)" do
    data, signature = @token.split("--")
    other_data, = Mcp::IdentityToken.issue(users(:anna)).split("--")

    assert_rejected "#{other_data}--#{signature}"
    assert_rejected "#{data}--#{signature.reverse}"
    assert_rejected "testo a caso"
  end

  test "un token firmato con un'altra chiave è rifiutato (RV-06)" do
    forger = ActiveSupport::MessageVerifier.new("altra chiave", digest: "SHA256", serializer: JSON, url_safe: true)

    assert_rejected forger.generate(users(:mario).id, purpose: "user/mcp", expires_in: 1.minute)
  end

  test "un token nato per un altro scopo è rifiutato (RV-06)" do
    assert_rejected users(:mario).signed_id(purpose: :password_reset)
  end

  test "il token di un utente cancellato è rifiutato (RV-06)" do
    users(:mario).destroy!

    assert_rejected @token
  end

  private

  def assert_rejected(token)
    assert_raises(MCP::Server::OAuth::InvalidTokenError) { Mcp::IdentityToken.verify(token) }
  end
end
