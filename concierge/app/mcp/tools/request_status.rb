module Mcp
  module Tools
    class RequestStatus < BaseTool
      tool_name "stato_richiesta"
      description "Dice lo stato attuale in NEXUM di una richiesta di chi sta scrivendo. L'id si ricava da elenca_richieste."
      input_schema(properties: { id: { type: "string" } }, required: [ "id" ], additionalProperties: false)

      class << self
        private

        def perform(nexum, employee, id:) = LeaveRequestPresenter.call(nexum.leave_request(employee, id)).to_json
      end
    end
  end
end
