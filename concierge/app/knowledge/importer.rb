module Knowledge
  class Importer
    def initialize(splitter: PdfSplitter.new)
      @splitter = splitter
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

      version.transaction do
        sections.each { version.portions.create!(it.to_h) }
        version.activate!
      end
    rescue UnreadablePdf => error
      version.reload.mark_failed!(error.message)
    rescue StandardError => error
      version.reload.mark_failed!("Elaborazione non riuscita per un errore imprevisto (#{error.class.name}).")
    end
  end
end
