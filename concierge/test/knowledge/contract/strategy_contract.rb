module Knowledge
  # Che cosa promette ogni strategia di ricerca nelle fonti. Chi lo include definisce
  # `strategy` e include anche KnowledgeData.
  module StrategyContract
    extend ActiveSupport::Concern

    included do
      test "contratto: solo porzioni attive dell'azienda di chi scrive, mai ritirate, in errore o di altre aziende (RF-22, RF-84, RF-85)" do
        active_source(label: "2025", sections: { "Ferie" => "Le ferie si chiedono 3 giorni prima." })
        current = active_source(label: "2026", sections: { "Ferie" => "Le ferie si chiedono 7 giorni prima." })
        failed = Source.create!(company: companies(:uno), title: "Circolare sulle ferie").versions.create!(label: "1")
        failed.start_processing!
        add_portions(failed, { "Ferie" => "Le ferie si chiedono 1 giorno prima." })
        failed.mark_failed!("Elaborazione interrotta")
        active_source(company: companies(:due), sections: { "Ferie" => "Le ferie si chiedono 30 giorni prima." })

        found = strategy.search(company: companies(:uno), question: "Quanto prima si chiedono le ferie?")

        assert_equal [ current.portions.sole ], found.to_a
      end

      test "contratto: un'azienda senza fonti attive non trova niente (RF-25)" do
        active_source(company: companies(:due))

        assert_empty strategy.search(company: companies(:uno), question: "Quanto preavviso serve per le ferie?")
      end
    end
  end
end
