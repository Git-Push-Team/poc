class AddEmbeddingToPortions < ActiveRecord::Migration[8.1]
  def change
    # La dimensione è quella predefinita di DIMENSIONE_EMBEDDING.
    add_column :portions, :embedding, :vector, limit: 1024
  end
end
