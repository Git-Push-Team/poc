module Llm
  # RubyLLM esegue il giro degli strumenti; qui si traduce tra i suoi oggetti e i nostri.
  class RubyLlmChat < ChatModel
    include RubyLlmErrors

    # Un modello confuso potrebbe chiedere strumenti all'infinito, e ogni giro si paga.
    MAX_TOOL_ROUNDS = 8

    def initialize(model:, provider:, context:)
      @model = model
      @provider = provider
      @context = context
    end

    def complete(messages:, tools: [], schema: nil)
      started = Process.clock_gettime(Process::CLOCK_MONOTONIC, :millisecond)
      chat = translate_errors { run(messages, tools, schema) }
      reply(chat, sent: messages.size, latency_ms: Process.clock_gettime(Process::CLOCK_MONOTONIC, :millisecond) - started)
    end

    private

    def run(messages, tools, schema)
      # Il modello non si cerca nell'elenco di RubyLLM: su Bedrock gli identificativi
      # con la regione davanti possono mancare.
      chat = @context.chat(model: @model, provider: @provider, assume_model_exists: true)
      chat.with_tools(*tools.map { RubyLlmTool.new(it) }).with_tool_options(rounds: MAX_TOOL_ROUNDS) if tools.any?
      chat.with_schema({ name: "risposta", schema: }) if schema
      messages.each { |message| chat.add_message(role: message.role, content: message.text) }
      chat.complete
      chat
    end

    def reply(chat, sent:, latency_ms:)
      received = chat.messages.drop(sent).select { it.role == :assistant }
      Reply.new(
        text: received.last.content,
        tool_calls: received.flat_map { it.tool_calls.to_a }.map { ToolCall.new(name: it.name, arguments: it.arguments) },
        model: @model,
        input_tokens: received.sum { it.tokens.input.to_i },
        output_tokens: received.sum { it.tokens.output.to_i },
        latency_ms:
      )
    end
  end
end
