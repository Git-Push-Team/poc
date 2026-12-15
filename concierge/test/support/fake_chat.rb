module Llm
  # Il modello finto dei test: dà le risposte messe in coda e ricorda che cosa ha ricevuto.
  # In coda vanno testi, Llm::ToolCall da eseguire ed errori da sollevare.
  class FakeChat < ChatModel
    attr_reader :calls

    def initialize(*replies)
      @replies = replies
      @calls = []
    end

    def complete(messages:, tools: [], schema: nil)
      @calls << { messages:, tools:, schema: }
      tool_calls = []

      while (reply = next_reply).is_a?(ToolCall)
        tool_calls << reply.with(result: tools.find { it.name == reply.name }.call(reply.arguments))
      end

      rounds = tool_calls.size + 1
      Reply.new(text: reply, tool_calls:, model: "finto", input_tokens: 10 * rounds, output_tokens: 5 * rounds, latency_ms: 0)
    end

    private

    def next_reply
      raise "Nella coda di FakeChat non ci sono altre risposte" if @replies.empty?

      reply = @replies.shift
      reply.is_a?(Exception) ? raise(reply) : reply
    end
  end
end
