namespace :mcp do
  desc "Fa una domanda al modello a nome di un dipendente di prova (EMAIL=..., DOMANDA=...)"
  task prova: :environment do
    email = ENV.fetch("EMAIL", "mario.rossi@example.com")
    user = User.find_by(email:) || abort("#{email} non c'è. I dati di prova si creano con bin/rails db:seed.")
    question = ENV.fetch("DOMANDA", "Che ferie ho già chiesto?")

    reply = Llm.chat.complete(
      messages: [
        Llm::Message.new(role: :system, text: "Sei l'assistente per ferie e permessi. Rispondi in italiano, con i dati degli strumenti."),
        Llm::Message.new(role: :user, text: question)
      ],
      tools: Mcp::Toolset.new(user).tools
    )

    puts "Scrive #{email}: #{question}", "", reply.text, ""
    puts "Strumenti usati: #{reply.tool_calls.map { "#{it.name} #{it.arguments.to_json}" }.join(", ").presence || "nessuno"}"
  rescue Llm::AccessDenied => error
    abort "#{error.message}.\nAggiornate le chiavi nel file .env e riprovate."
  rescue Llm::Error => error
    abort error.message
  end
end
