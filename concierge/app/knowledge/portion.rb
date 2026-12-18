module Knowledge
  class Portion < ApplicationRecord
    belongs_to :source_version

    delegate :source, to: :source_version
  end
end
