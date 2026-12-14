module Llm
  # Presenta un nostro strumento a RubyLLM, che di solito vuole una classe per ciascuno.
  class RubyLlmTool < RubyLLM::Tool
    delegate :name, :description, to: :@tool

    def initialize(tool)
      @tool = tool
    end

    def parameters_schema = @tool.parameters.deep_stringify_keys

    def call(tool_call: nil, **arguments) = @tool.call(arguments.deep_stringify_keys)
  end
end
