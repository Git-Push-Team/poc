require "test_helper"

class Llm::RubyLlmChatTest < ActiveSupport::TestCase
  include Llm::ChatModelContract
  include BedrockResponses

  test "una risposta di Bedrock porta i suoi token e il modello chiesto (RV-17, RP-04)" do
    reply = chat_with("Cinque giorni prima.").complete(messages: question)

    assert_equal [ 120, 30 ], [ reply.input_tokens, reply.output_tokens ]
    assert_equal "eu.anthropic.claude-di-prova", reply.model
  end

  test "manda istruzioni, conversazione, strumenti e schema" do
    messages = [
      Llm::Message.new(role: :system, text: "Rispondi in italiano."),
      Llm::Message.new(role: :user, text: "Ciao"),
      Llm::Message.new(role: :assistant, text: "Ciao, dimmi."),
      Llm::Message.new(role: :user, text: "Quando chiedo le ferie?")
    ]
    chat_with("{}").complete(messages:, tools: [ tool { "1" } ], schema: Llm::ChatModelContract::SCHEMA)

    assert_requested(:post, BedrockResponses::HOST) do |request|
      body = JSON.parse(request.body)
      assert_match "Rispondi in italiano.", body["system"].to_json
      assert_equal %w[user assistant user], body["messages"].map { it["role"] }
      assert_equal [ "elenca_richieste" ], body["tools"].map { it["name"] }
      assert_equal [ "stato" ], body["tools"].first["input_schema"]["properties"].keys
      assert_equal [ "esito" ], body.dig("output_config", "format", "schema", "required")
    end
  end

  test "il risultato dello strumento torna al modello" do
    call = Llm::ToolCall.new(name: "elenca_richieste", arguments: {})
    chat_with(call, "Una.").complete(messages: question, tools: [ tool { "ferie di Natale" } ])

    assert_requested(:post, BedrockResponses::HOST, body: /ferie di Natale/, times: 1)
  end

  test "gli strumenti usati nei messaggi prima tornano al modello con i loro risultati" do
    used = Llm::ToolCall.new(name: "elenca_richieste", arguments: { "stato" => "approvata" }, result: "ferie di Natale")
    messages = [ *question, Llm::Message.new(role: :assistant, text: "Una.", tool_calls: [ used ]), *question ]

    reply = chat_with("Sì.").complete(messages:, tools: [ tool { "1" } ])

    assert_empty reply.tool_calls
    assert_requested(:post, BedrockResponses::HOST) do |request|
      call, result, answer = JSON.parse(request.body)["messages"][1..3]

      assert_equal [ "elenca_richieste", { "stato" => "approvata" } ], call["content"].last.values_at("name", "input")
      assert_equal call["content"].last["id"], result["content"].first["tool_use_id"]
      assert_match "ferie di Natale", result.to_json
      assert_match "Una.", answer.to_json
    end
  end

  test "un modello che continua a chiedere strumenti viene fermato" do
    call = Llm::ToolCall.new(name: "elenca_richieste", arguments: {})

    assert_raises(Llm::InvalidReply) { chat_with(call).complete(messages: question, tools: [ tool { "1" } ]) }
  end

  test "senza chiavi l'errore è AccessDenied" do
    chat = Llm::RubyLlmChat.new(model: "eu.anthropic.claude-di-prova", provider: :bedrock, context: RubyLLM.context { })

    assert_raises(Llm::AccessDenied) { chat.complete(messages: question) }
  end

  private

  def chat_with(*replies)
    stub_claude(*replies)
    Llm::RubyLlmChat.new(model: "eu.anthropic.claude-di-prova", provider: :bedrock, context: bedrock)
  end
end
