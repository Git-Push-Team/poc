require "test_helper"

class Llm::RubyLlmEmbedderTest < ActiveSupport::TestCase
  include Llm::EmbedderContract
  include BedrockResponses

  setup do
    stub_request(:post, BedrockResponses::HOST).to_return do |request|
      text = JSON.parse(request.body)["inputText"]
      json({ embedding: [ text.size, 0.0, 1.0 ], inputTextTokenCount: 3 })
    end
  end

  test "i vettori di Bedrock sono nell'ordine dei testi (RV-17)" do
    assert_equal [ 5, 8 ], embedder.embed([ "ferie", "permessi" ]).map(&:first)
  end

  test "un solo testo dà comunque un elenco di vettori" do
    assert_equal [ [ 5, 0.0, 1.0 ] ], embedder.embed([ "ferie" ])
  end

  test "Bedrock che non risponde è Unavailable" do
    stub_request(:post, BedrockResponses::HOST).to_timeout

    assert_raises(Llm::Unavailable) { embedder.embed([ "ferie" ]) }
  end

  private

  def embedder
    Llm::RubyLlmEmbedder.new(model: "amazon.titan-embed-text-v2:0", provider: :bedrock, dimensions: 3, context: bedrock)
  end
end
