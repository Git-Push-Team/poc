require "test_helper"

class Knowledge::RagStrategyTest < ActiveSupport::TestCase
  include KnowledgeData
  include Knowledge::StrategyContract

  test "dà le porzioni più vicine alla domanda, dalla più vicina, fino al limite (RF-23)" do
    active_source

    found = strategy(limit: 2).search(company: companies(:uno), question: "Con quanto preavviso si chiedono le ferie?")

    assert_equal 2, found.size
    assert_equal "Ferie e permessi", found.first.title
  end

  test "si chiama rag" do
    assert_equal "rag", strategy.name
  end

  private

  def strategy(limit: 5) = Knowledge::RagStrategy.new(embedder: Llm::FakeEmbedder.new, limit:)
end
