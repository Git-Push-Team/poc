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
    # Da confrontare con le sezioni del PDF, per vedere se ne manca qualcuna (RQ-07).
    counts = Knowledge::Portion.group(:source_version_id).count

    sources.each do |source|
      puts "#{source.company.name} – #{source.title}"
      source.versions.each do |version|
        portions = counts.fetch(version.id, 0)
        details = [ version.state_label, ("#{portions} #{portions == 1 ? "porzione" : "porzioni"}" if portions.positive?), version.failure_reason ]
        puts "  #{version.label}: #{details.compact.join(", ")}"
      end
    end
  end

  desc "Fa una domanda sulle fonti al modello vero, a nome di un dipendente di prova (EMAIL=..., DOMANDA=...)"
  task prova: :environment do
    email = ENV.fetch("EMAIL", "mario.rossi@example.com")
    user = User.find_by(email:) || abort("#{email} non c'è. I dati di prova si creano con bin/rails db:seed.")
    unless Knowledge::Portion.searchable_by(user.company).exists?
      abort "#{user.company.name} non ha fonti attive. Si importano con bin/rails fonti:importa FILE=... e si controllano con bin/rails fonti:elenco."
    end

    question = ENV.fetch("DOMANDA", "Quanto preavviso serve per chiedere le ferie?")
    strategy = Knowledge.strategy
    reply = Llm.chat.complete(
      messages: [
        Llm::Message.new(role: :system, text: "Sei l'assistente per ferie e permessi. Rispondi in italiano. Le regole dell'azienda le trovi con cerca_nelle_fonti."),
        Llm::Message.new(role: :user, text: question)
      ],
      tools: Mcp::Toolset.new(user, endpoint: Mcp::Endpoint.new(knowledge: strategy)).tools
    )

    puts "Strategia: #{strategy.name}", "Scrive #{email}: #{question}", "", reply.text, ""
    puts "Strumenti usati: #{reply.tool_calls.map { "#{it.name} #{it.arguments.to_json}" }.join(", ").presence || "nessuno"}"

    found = reply.tool_calls.select { it.name == "cerca_nelle_fonti" }.flat_map { it.result.to_s.scan(/"id":"P(\d+)"/).flatten }
    cited = reply.text.to_s.scan(/\[([^\]]*)\]/).flatten.flat_map { it.scan(/P(\d+)/).flatten }.uniq
    puts cited.empty? ? "Porzioni citate: nessuna" : "Porzioni citate:"
    cited.each do |id|
      next puts("  [P#{id}] non è tra le porzioni trovate") unless found.include?(id)

      portion = Knowledge::Portion.find(id)
      puts "  [P#{id}] #{portion.source.title}, versione #{portion.source_version.label}, pagina #{portion.page}, «#{portion.title}»"
    end
  rescue Llm::AccessDenied => error
    abort "#{error.message}.\nAggiornate le chiavi nel file .env e riprovate."
  rescue Llm::Error => error
    abort error.message
  end
end
