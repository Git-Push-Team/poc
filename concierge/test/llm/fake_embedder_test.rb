require "test_helper"

class Llm::FakeEmbedderTest < ActiveSupport::TestCase
  include Llm::EmbedderContract

  test "lo stesso testo ha sempre lo stesso vettore, testi diversi no (RV-12)" do
    first, second, again = embedder.embed([ "ferie", "permessi", "ferie" ])

    assert_equal first, again
    assert_not_equal first, second
  end

  test "testi con parole in comune si somigliano di più (RV-12)" do
    question, close, far = embedder.embed([ "quando chiedo le ferie", "le ferie si chiedono prima", "mensa aperta a mezzogiorno" ])

    assert_operator similarity(question, close), :>, similarity(question, far)
  end

  private

  def embedder = Llm::FakeEmbedder.new

  def similarity(one, other) = one.zip(other).sum { |a, b| a * b }
end
