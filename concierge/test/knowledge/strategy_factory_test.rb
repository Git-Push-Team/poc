require "test_helper"

class Knowledge::StrategyFactoryTest < ActiveSupport::TestCase
  include EnvironmentVariables

  test "senza indicazioni si usa il documento intero" do
    assert_equal "full", with_env("KNOWLEDGE_STRATEGY" => nil) { Knowledge.strategy.name }
  end

  test "con KNOWLEDGE_STRATEGY=rag si cercano le porzioni vicine alla domanda" do
    assert_equal "rag", with_env("KNOWLEDGE_STRATEGY" => "rag") { Knowledge.strategy.name }
  end

  test "una strategia sconosciuta dice quali si possono scegliere" do
    error = assert_raises(ArgumentError) { with_env("KNOWLEDGE_STRATEGY" => "tutto") { Knowledge.strategy } }

    assert_match "full o rag", error.message
  end
end
