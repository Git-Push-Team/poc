module Knowledge
  class Importer
    def initialize(splitter: PdfSplitter.new, embedder: Llm.embedder)
      @splitter = splitter
      @embedder = embedder
    end

    def submit(company:, title:, label:, io:, filename:)
      source = Source.find_or_create_by!(company:, title:)
      version = source.versions.create!(label:, document: { io:, filename: })
      ImportJob.perform_later(version)
      version
    end

    def import(version)
      version.start_processing!
      process(version)
    end

    private

    # Il testo di un errore imprevisto non si salva: potrebbe contenere dati personali.
    def process(version)
      sections = version.document.open { @splitter.split(it) }
      vectors = @embedder.embed(sections.map { [ it.title, it.text ].compact.join("\n") })

      version.transaction do
        sections.zip(vectors) { |section, embedding| version.portions.create!(**section.to_h, embedding:) }
        version.activate!
      end
    rescue UnreadablePdf => error
      version.reload.mark_failed!(error.message)
    rescue Llm::Error
      version.reload.mark_failed!(
        "Non è stato possibile calcolare gli embedding delle porzioni: il servizio non risponde o le chiavi sono scadute. Si può importare di nuovo il PDF."
      )
    rescue StandardError => error
      version.reload.mark_failed!("Elaborazione non riuscita per un errore imprevisto (#{error.class.name}).")
    end
  end
end
