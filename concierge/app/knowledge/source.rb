module Knowledge
  class Source < ApplicationRecord
    belongs_to :company
    has_many :versions, -> { order(:id) }, class_name: "Knowledge::SourceVersion", inverse_of: :source
    has_one :active_version, -> { where(state: "active") }, class_name: "Knowledge::SourceVersion"
  end
end
