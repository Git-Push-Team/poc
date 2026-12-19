module Mcp
  module Tools
    class SearchSources < BaseTool
      tool_name "cerca_nelle_fonti"
      description <<~TEXT.squish
        Cerca nelle fonti dell'azienda di chi scrive, come il regolamento di ferie e permessi, le porzioni utili a rispondere.
        Rispondi solo con quello che dicono le porzioni e cita ogni porzione che usi con il suo id tra parentesi quadre, per esempio [P12].
        Se le porzioni non rispondono alla domanda, di' che il regolamento non ne parla e suggerisci di rivolgersi all'amministrazione;
        se rispondono, non suggerirlo.
      TEXT
      input_schema(
        properties: { domanda: { type: "string", description: "La domanda di chi scrive, anche riformulata." } },
        required: [ "domanda" ],
        additionalProperties: false
      )

      class << self
        private

        def run(user, server_context, domanda:)
          portions = server_context[:knowledge].search(company: user.company, question: domanda).to_a
          return "Per l'azienda di chi scrive non c'è nessuna fonte attiva: non c'è niente da citare." if portions.empty?

          { porzioni: portions.map { present(it) } }.to_json
        end

        def present(portion)
          {
            id: "P#{portion.id}", fonte: portion.source.title, versione: portion.source_version.label,
            pagina: portion.page, sezione: portion.title, testo: portion.text
          }.compact
        end
      end
    end
  end
end
