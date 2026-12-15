require "test_helper"

class Llm::FakeChatTest < ActiveSupport::TestCase
  include Llm::ChatModelContract

  test "dà le risposte nell'ordine in cui sono in coda e registra le chiamate, senza rete (RV-12)" do
    chat = Llm::FakeChat.new("Prima.", "Seconda.")

    assert_equal "Prima.", chat.complete(messages: question).text
    assert_equal "Seconda.", chat.complete(messages: [], schema: {}).text
    assert_equal [ { messages: question, tools: [], schema: nil }, { messages: [], tools: [], schema: {} } ], chat.calls
  end

  test "con la coda vuota lo dice, invece di inventare una risposta (RV-12)" do
    error = assert_raises(RuntimeError) { Llm::FakeChat.new.complete(messages: question) }

    assert_match "coda", error.message
  end

  private

  def chat_with(*replies) = Llm::FakeChat.new(*replies)
end
