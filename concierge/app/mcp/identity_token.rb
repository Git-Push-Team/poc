module Mcp
  # Il token interno che dice al server MCP per chi lavora. Vale un minuto: se ne crea uno a ogni richiesta.
  module IdentityToken
    PURPOSE = :mcp
    LIFETIME = 1.minute

    module_function

    def issue(user) = user.signed_id(purpose: PURPOSE, expires_in: LIFETIME)

    def verify(token)
      user = User.find_signed(token, purpose: PURPOSE)
      raise MCP::Server::OAuth::InvalidTokenError, "Token non valido" unless user

      MCP::Server::OAuth::AccessToken.new(token:, subject: user.id)
    end
  end
end
