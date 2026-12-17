namespace :fonti do
  desc "Importa un PDF come nuova versione di una fonte (FILE=..., TITOLO=..., VERSIONE=..., AZIENDA=...)"
  task importa: :environment do
    path = ENV["FILE"].to_s
    abort "Indicate un PDF che esiste con FILE=percorso/del/file.pdf, per esempio FILE=../contesto/fonti/regolamento.pdf." unless File.file?(path)

    name = ENV.fetch("AZIENDA", "Azienda Uno")
    company = Company.find_by(name:) || abort("L'azienda #{name} non c'è. I dati di prova si creano con bin/rails db:seed.")

    version = File.open(path, "rb") do |file|
      Knowledge::Importer.new.submit(
        company:, title: ENV.fetch("TITOLO", File.basename(path, ".*")), label: ENV.fetch("VERSIONE", Date.current.iso8601),
        io: file, filename: File.basename(path)
      )
    end

    puts "#{version.source.title}, versione #{version.label}: in attesa.",
         "La elabora il worker in sottofondo (docker compose up). Lo stato si vede con bin/rails fonti:elenco."
  end

  desc "Elenca le fonti con le loro versioni e lo stato dell'elaborazione"
  task elenco: :environment do
    sources = Knowledge::Source.includes(:company, :versions).order(:id)
    puts "Nessuna fonte. Si importa con bin/rails fonti:importa FILE=..." if sources.empty?

    sources.each do |source|
      puts "#{source.company.name} – #{source.title}"
      source.versions.each { puts "  #{it.label}: #{[ it.state_label, it.failure_reason ].compact.join(", ")}" }
    end
  end
end
