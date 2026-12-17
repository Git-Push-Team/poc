module Knowledge
  # Come si cerca nelle fonti: il documento intero o le porzioni più vicine alla domanda.
  # Si parte dal documento intero, come prevede il piano B.
  def self.strategy
    case ENV["KNOWLEDGE_STRATEGY"].presence || "full"
    when "full" then FullStrategy.new
    when "rag" then RagStrategy.new(embedder: Llm.embedder)
    else raise ArgumentError, "KNOWLEDGE_STRATEGY può essere full o rag, non «#{ENV["KNOWLEDGE_STRATEGY"]}»"
    end
  end
end
