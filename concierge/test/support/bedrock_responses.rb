# Fa rispondere Bedrock senza rete, nei formati di Claude e di Titan.
module BedrockResponses
  HOST = %r{\Ahttps://bedrock-runtime\.eu-north-1\.amazonaws\.com/}
  STATUSES = { Llm::Unavailable => 503, Llm::AccessDenied => 403 }.freeze

  private

  def bedrock
    RubyLLM.context do |config|
      config.bedrock_api_key = "chiave-di-prova"
      config.bedrock_secret_key = "segreto-di-prova"
      config.bedrock_region = "eu-north-1"
      config.max_retries = 0
    end
  end

  # I vettori sono quelli di Llm::FakeEmbedder: testi simili danno vettori vicini, come con Titan.
  def stub_titan
    embedder = Llm::FakeEmbedder.new

    stub_request(:post, %r{/model/amazon\.titan-embed}).to_return do |request|
      json({ embedding: embedder.embed([ JSON.parse(request.body)["inputText"] ]).first, inputTextTokenCount: 1 })
    end
  end

  def stub_claude(*replies)
    stub_request(:post, HOST).to_return(*replies.map { claude_response(it) })
  end

  def claude_response(reply)
    return json({ message: "rifiutata" }, status: STATUSES.fetch(reply.class)) if reply.is_a?(Exception)

    content = { type: "text", text: reply }
    content = { type: "tool_use", id: "toolu_1", name: reply.name, input: reply.arguments } if reply.is_a?(Llm::ToolCall)
    json({
      id: "msg_1", type: "message", role: "assistant", model: "claude-di-prova", content: [ content ],
      stop_reason: reply.is_a?(Llm::ToolCall) ? "tool_use" : "end_turn",
      usage: { input_tokens: 120, output_tokens: 30 }
    })
  end

  def json(body, status: 200)
    { status:, body: body.to_json, headers: { "Content-Type" => "application/json" } }
  end
end
