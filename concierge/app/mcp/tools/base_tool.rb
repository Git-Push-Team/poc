module Mcp
  module Tools
    # La parte uguale per tutti: di chi sono i dati, traccia ed errori. Ogni strumento di NEXUM
    # aggiunge `perform`; uno che non passa da NEXUM ridefinisce `run`.
    class BaseTool < MCP::Tool
      class << self
        def call(server_context:, **arguments)
          user = User.find(server_context.auth_info.subject)

          answer = server_context[:recorder].tool_call(user:, tool: tool_name) { run(user, server_context, **arguments) }
          respond(answer)
        rescue Nexum::Error, Llm::Error => error
          respond(explain(error), error: true)
        end

        private

        def run(user, server_context, **arguments)
          nexum = server_context[:nexum].call(user.company)
          perform(nexum, user.nexum_employee(nexum), **arguments)
        end

        def respond(text, **) = MCP::Tool::Response.new([ { type: "text", text: } ], **)

        def explain(error)
          case error
          when Llm::Error then "La ricerca nelle fonti non è disponibile in questo momento: si può riprovare più tardi."
          when Nexum::EmployeeNotFound then "Chi scrive non risulta in NEXUM: le sue ferie e i suoi permessi non si possono consultare né inserire."
          when Nexum::RequestNotFound then "Tra le richieste di chi scrive non ce n'è una con questo id."
          when Nexum::AccessDenied then "NEXUM ha negato l'accesso a questi dati."
          when Nexum::Rejected then error.message
          else "NEXUM non è disponibile in questo momento: si può riprovare più tardi."
          end
        end
      end
    end
  end
end
