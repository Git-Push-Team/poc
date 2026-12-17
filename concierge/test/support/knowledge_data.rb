# Fonti già attive nel database, senza passare dai PDF: per provare la ricerca.
module KnowledgeData
  SECTIONS = {
    "Ferie e permessi" => "Le ferie fino a 2 giorni si chiedono con 7 giorni solari di preavviso, quelle più lunghe con 30.",
    "Rispetto dell'orario di lavoro" => "La timbratura su NEXUM è obbligatoria all'inizio e alla fine della giornata lavorativa.",
    "Giustificazione delle assenze" => "La malattia si comunica al responsabile e all'amministrazione prima dell'inizio dell'orario."
  }.freeze

  private

  # Una versione attiva per ogni chiamata: con lo stesso titolo, la precedente passa a ritirata.
  def active_source(company: companies(:uno), title: "Regolamento ferie e permessi", label: "2026", sections: SECTIONS)
    version = Knowledge::Source.find_or_create_by!(company:, title:).versions.create!(label:)
    version.start_processing!
    add_portions(version, sections)
    version.activate!
    version
  end

  # `sections` va dal titolo al testo. Ogni porzione sta su una pagina, con il vettore di Llm::FakeEmbedder.
  def add_portions(version, sections)
    vectors = Llm::FakeEmbedder.new.embed(sections.map { |title, text| "#{title}\n#{text}" })

    sections.each_with_index.map do |(title, text), index|
      version.portions.create!(position: index + 1, page: index + 1, title:, text:, embedding: vectors[index])
    end
  end
end
