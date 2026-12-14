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
      received = translate_errors { run(messages, tools, schema) }
      reply(received, latency_ms: Process.clock_gettime(Process::CLOCK_MONOTONIC, :millisecond) - started)
    end

    private

    def run(messages, tools, schema)
      chat = prepare(messages, tools, schema)
      sent = chat.messages.size
      chat.complete
      chat.messages.drop(sent)
    end

    def prepare(messages, tools, schema)
      # Il modello non si cerca nell'elenco di RubyLLM: su Bedrock gli identificativi
      # con la regione davanti possono mancare.
      chat = @context.chat(model: @model, provider: @provider, assume_model_exists: true)
      chat.with_tools(*tools.map { RubyLlmTool.new(it) }).with_tool_options(rounds: MAX_TOOL_ROUNDS) if tools.any?
      chat.with_schema({ name: "risposta", schema: }) if schema
      messages.each { add(chat, it) }
      chat
    end

    def add(chat, message)
      add_tool_calls(chat, message.tool_calls) if message.tool_calls.any?
      chat.add_message(role: message.role, content: message.text)
    end

    def add_tool_calls(chat, used)
      calls = used.map { RubyLLM::ToolCall.new(id: SecureRandom.uuid, name: it.name, arguments: it.arguments) }

      chat.add_message(role: :assistant, content: "", tool_calls: calls)
      calls.zip(used) { |call, tool_call| chat.add_message(role: :tool, content: tool_call.result, tool_call_id: call.id) }
    end

    def reply(messages, latency_ms:)
      received = messages.select { it.role == :assistant }
      results = messages.select { it.role == :tool }.to_h { [ it.tool_call_id, it.content ] }

      Reply.new(
        text: received.last.content,
        tool_calls: received.flat_map { it.tool_calls.to_a }.map { ToolCall.new(name: it.name, arguments: it.arguments, result: results[it.id]) },
        model: @model,
        input_tokens: received.sum { it.tokens.input.to_i },
        output_tokens: received.sum { it.tokens.output.to_i },
        latency_ms:
      )
    end
  end
end
