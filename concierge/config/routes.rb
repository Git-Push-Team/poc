Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  # Con la lambda, in sviluppo, si usa sempre il codice aggiornato.
  mount ->(env) { Mcp::Endpoint.new.call(env) } => "/mcp"
end
