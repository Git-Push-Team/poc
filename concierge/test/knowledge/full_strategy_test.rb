require "test_helper"

class Knowledge::FullStrategyTest < ActiveSupport::TestCase
  include KnowledgeData
  include Knowledge::StrategyContract

  test "dà tutte le porzioni attive dell'azienda, fonte per fonte e nell'ordine del documento, qualunque sia la domanda (RF-23)" do
    policy = active_source
    manual = active_source(title: "Manuale NEXUM", sections: { "Timbratura" => "Si timbra dal menu Presenze." })

    found = strategy.search(company: companies(:uno), question: "Mi spettano i buoni pasto?")

    assert_equal policy.portions.order(:position).to_a + manual.portions.to_a, found.to_a
  end

  test "si chiama full" do
    assert_equal "full", strategy.name
  end

  private

  def strategy = Knowledge::FullStrategy.new
end
