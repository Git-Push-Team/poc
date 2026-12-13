# Crea un regolamento inventato, con un articolo a cavallo di due pagine.
module RegolamentoFinto
  ARTICOLI = {
    "Art. 1 – Ferie" => [
      "Ogni dipendente ha diritto a 26 giorni di ferie all'anno.",
      "Le ferie si chiedono con almeno 5 giorni lavorativi di anticipo.",
      "Le ferie di agosto si concordano con il responsabile entro il 30 aprile."
    ],
    "Art. 2 – Permessi" => [
      "I permessi si chiedono a ore, per un massimo di 4 ore al giorno.",
      "Il permesso per visita medica è retribuito se si presenta l'attestazione."
    ],
    "Art. 3 – Malattia" => [
      "L'assenza per malattia si comunica entro le 9 del primo giorno.",
      "Il numero di protocollo del certificato si invia entro due giorni.",
      "La malattia copre sempre la giornata intera.",
      "Durante la malattia il dipendente resta reperibile nelle fasce previste dalla legge."
    ],
    "Art. 4 – Straordinari" => [
      "Lo straordinario va autorizzato prima dal responsabile.",
      "Le ore non autorizzate non vengono pagate."
    ]
  }.freeze

  def self.crea(percorso)
    Prawn::Fonts::AFM.hide_m17n_warning = true
    Prawn::Document.generate(percorso, page_size: [ 420, 300 ]) do |pdf|
      pdf.text "Regolamento aziendale (esempio)", size: 16
      pdf.move_down 12
      ARTICOLI.each do |titolo, commi|
        pdf.text titolo, size: 13, style: :bold
        commi.each.with_index(1) { |comma, numero| pdf.text "#{numero}. #{comma}", size: 11, leading: 4 }
        pdf.move_down 14
      end
    end
  end
end
