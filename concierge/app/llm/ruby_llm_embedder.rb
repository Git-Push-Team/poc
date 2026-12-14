module Llm
  class RubyLlmEmbedder < Embedder
    include RubyLlmErrors

    attr_reader :dimensions

    def initialize(model:, provider:, dimensions:, context:)
      @model = model
      @provider = provider
      @dimensions = dimensions
      @context = context
    end

    def embed(texts)
      return [] if texts.empty?

      translate_errors do
        @context.embed(texts, model: @model, provider: @provider, assume_model_exists: true, dimensions:).vectors
      end
    end
  end
end
