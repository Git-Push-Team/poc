module Llm
  # Che cosa promette ogni modello di chat. Chi lo include definisce
  # `chat_with(*replies)`: un modello che dà quelle risposte, nell'ordine. Una risposta è
  # un testo, una Llm::ToolCall da eseguire o un errore della porta da sollevare.
  module ChatModelContract
    extend ActiveSupport::Concern

    SCHEMA = {
      type: "object",
      properties: { esito: { type: "string" } },
      required: [ "esito" ],
      additionalProperties: false
    }.freeze

    included do
      test "contratto: ogni modello dà testo, modello, token e latenza nella stessa forma (RV-12, RP-04)" do
        reply = chat_with("Cinque giorni prima.").complete(messages: question)

        assert_equal "Cinque giorni prima.", reply.text
        assert_empty reply.tool_calls
        assert_predicate reply.model, :present?
        assert_operator reply.input_tokens, :>, 0
        assert_operator reply.output_tokens, :>, 0
        assert_kind_of Integer, reply.latency_ms
      end

      test "contratto: lo strumento riceve gli argomenti e la risposta dice che è stato usato" do
        received = nil
        chat = chat_with(Llm::ToolCall.new(name: "elenca_richieste", arguments: { "stato" => "approvata" }), "Una.")

        reply = chat.complete(messages: question, tools: [ tool { |arguments| received = arguments and "1" } ])

        assert_equal({ "stato" => "approvata" }, received)
        assert_equal [ "elenca_richieste" ], reply.tool_calls.map(&:name)
        assert_equal [ { "stato" => "approvata" } ], reply.tool_calls.map(&:arguments)
        assert_equal "Una.", reply.text
      end

      test "contratto: la risposta porta anche il risultato degli strumenti" do
        reply = chat_with(Llm::ToolCall.new(name: "elenca_richieste", arguments: {}), "Una.").complete(messages: question, tools: [ tool { "ferie" } ])

        assert_equal [ "ferie" ], reply.tool_calls.map(&:result)
      end

      test "contratto: i token di una risposta con strumenti sommano tutte le chiamate (RP-04)" do
        call = Llm::ToolCall.new(name: "elenca_richieste", arguments: {})
        simple = chat_with("Una.").complete(messages: question)
        longer = chat_with(call, "Una.").complete(messages: question, tools: [ tool { "1" } ])

        assert_operator longer.input_tokens, :>, simple.input_tokens
        assert_operator longer.output_tokens, :>, simple.output_tokens
      end

      test "contratto: con uno schema la risposta si legge come dati" do
        reply = chat_with('{"esito":"risposta"}').complete(messages: question, schema: SCHEMA)

        assert_equal({ "esito" => "risposta" }, reply.data)
      end

      test "contratto: una risposta che non rispetta il formato è un errore della porta" do
        reply = chat_with('{"esito":"rispo').complete(messages: question, schema: SCHEMA)

        assert_raises(Llm::InvalidReply) { reply.data }
      end

      test "contratto: un modello che non risponde è Unavailable" do
        assert_raises(Llm::Unavailable) { chat_with(Llm::Unavailable.new).complete(messages: question) }
      end

      test "contratto: chiavi rifiutate sono AccessDenied" do
        assert_raises(Llm::AccessDenied) { chat_with(Llm::AccessDenied.new).complete(messages: question) }
      end
    end

    private

    def question = [ Llm::Message.new(role: :user, text: "Quando chiedo le ferie?") ]

    def tool(&handler)
      parameters = { type: "object", properties: { stato: { type: "string" } } }
      Llm::Tool.new(name: "elenca_richieste", description: "Elenca le richieste.", parameters:, handler:)
    end
  end
end
