module Knowledge
  class SourceVersion < ApplicationRecord
    TRANSITIONS = {
      "pending" => %w[processing],
      "processing" => %w[active failed],
      "active" => %w[retired],
      "failed" => [],
      "retired" => []
    }.freeze
    LABELS = {
      "pending" => "in attesa",
      "processing" => "in elaborazione",
      "active" => "attiva",
      "failed" => "errore",
      "retired" => "ritirata"
    }.freeze

    belongs_to :source
    has_many :portions
    has_one_attached :document

    validates :failure_reason, presence: true, if: -> { state == "failed" }
    validates :state, inclusion: { in: %w[pending], message: "di una versione nuova deve essere pending" }, on: :create
    validate :allowed_transition, on: :update, if: :state_changed?

    def start_processing! = update!(state: "processing")
    def mark_failed!(reason) = update!(state: "failed", failure_reason: reason)
    def retire! = update!(state: "retired")
    def state_label = LABELS.fetch(state)

    # La fonte bloccata mette in fila due attivazioni contemporanee. Se questa
    # versione non può diventare attiva, il rollback rimette attiva la precedente.
    def activate!
      transaction do
        source.lock!.active_version&.retire!
        update!(state: "active")
      end
    end

    private

    def allowed_transition
      return if TRANSITIONS.fetch(state_was).include?(state)

      errors.add(:state, "non può passare da #{state_was} a #{state}")
    end
  end
end
