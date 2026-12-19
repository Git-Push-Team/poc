module Knowledge
  class Portion < ApplicationRecord
    belongs_to :source_version
    has_neighbors :embedding

    delegate :source, to: :source_version

    # Dove può cercare chi lavora per un'azienda: solo le versioni attive delle sue fonti (RF-22).
    scope :searchable_by, lambda { |company|
      joins(source_version: :source)
        .where(source_versions: { state: "active" }, sources: { company_id: company.id })
        .preload(source_version: :source)
    }
  end
end
