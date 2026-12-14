namespace :nexum do
  desc "Prova il giro completo con NEXUM: legge, inserisce, ripete e cancella (AZIENDA=..., EMAIL=...)"
  task prova: :environment do
    nexum = Nexum.gateway(ENV.fetch("AZIENDA", "azienda-uno"))
    employee = nexum.find_employee(ENV.fetch("EMAIL", "mario.rossi@example.com"))
    puts "Dipendente: #{employee.email}, sede in #{employee.time_zone}"

    puts "\nRichieste presenti:"
    nexum.leave_requests(employee).each do |request|
      puts "- #{request.type}, dal #{request.period.from} al #{request.period.to}: #{request.status}, #{request.temporal_state}"
    end

    monday = 2.months.from_now.to_date.next_occurring(:monday)
    draft = Nexum::LeaveDraft.new(type: "vacation", period: Nexum::Period.new(from: monday, to: monday + 1))
    preview = nexum.preview(employee, draft)
    puts "\nAnteprima di ferie dal #{monday} al #{monday + 1}: #{preview.quantity.days} giorni, nascerebbe #{preview.status_on_create}"

    key = SecureRandom.uuid
    first, second = Array.new(2) { nexum.submit(employee, draft, key:, digest: preview.digest) }
    same = first.request.id == second.request.id
    puts "Inviata due volte con la stessa chiave: #{same ? "una sola richiesta" : "ERRORE, due richieste"}"

    nexum.cancel(employee, first.request.id)
    puts "Richiesta di prova cancellata"
  end
end
