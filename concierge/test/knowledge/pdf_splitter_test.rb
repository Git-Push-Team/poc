require "test_helper"

class Knowledge::PdfSplitterTest < ActiveSupport::TestCase
  setup { @splitter = Knowledge::PdfSplitter.new }

  test "tre articoli danno tre porzioni, ognuna con posizione, pagina e titolo (RF-100)" do
    portions = split(
      [ title("Art. 1 – Ferie"), "1. Ogni dipendente ha diritto a 26 giorni di ferie all'anno.",
        title("Art. 2 – Permessi"), "1. I permessi si chiedono a ore." ],
      [ title("Art. 3 – Malattia"), "1. La malattia si comunica entro le 9 del primo giorno." ]
    )

    assert_equal [ [ 1, 1, "Art. 1 – Ferie" ], [ 2, 1, "Art. 2 – Permessi" ], [ 3, 2, "Art. 3 – Malattia" ] ],
                 portions.map { [ it.position, it.page, it.title ] }
  end

  test "una porzione contiene le righe sotto il suo titolo, fino al titolo successivo (RF-72)" do
    portions = split([
      title("Art. 2 – Permessi"), "1. I permessi si chiedono a ore.", "2. Il permesso per visita medica è retribuito.",
      title("Art. 3 – Malattia"), "1. La malattia copre sempre la giornata intera."
    ])

    assert_equal [ "1. I permessi si chiedono a ore.\n2. Il permesso per visita medica è retribuito.",
                   "1. La malattia copre sempre la giornata intera." ], portions.map(&:text)
  end

  test "un articolo a cavallo di due pagine resta una porzione sola, con la pagina in cui comincia (RF-100)" do
    portions = split(
      [ title("Art. 1 – Ferie"), "1. Le ferie si chiedono cinque giorni prima." ],
      [ "2. Le ferie di agosto si concordano entro aprile.", title("Art. 2 – Permessi"), "1. I permessi si chiedono a ore." ]
    )

    assert_equal [ "Art. 1 – Ferie", 1, "1. Le ferie si chiedono cinque giorni prima.\n2. Le ferie di agosto si concordano entro aprile." ],
                 [ portions.first.title, portions.first.page, portions.first.text ]
    assert_equal 2, portions.size
  end

  test "le righe ripetute in più di metà delle pagine, come i piè di pagina, restano fuori (RF-72)" do
    footer = "Regolamento aziendale – uso interno"
    portions = split(
      [ title("Art. 1 – Ferie"), "1. Le ferie si chiedono cinque giorni prima.", footer ],
      [ title("Art. 2 – Permessi"), "1. I permessi si chiedono a ore.", footer ],
      [ title("Art. 3 – Malattia"), "1. La malattia si comunica entro le 9.", footer ]
    )

    assert_equal 3, portions.size
    assert portions.none? { it.text.include?(footer) }
  end

  test "il testo prima del primo titolo diventa una porzione senza titolo (RF-72)" do
    portions = split([ "Regolamento aziendale", "In vigore dal 1° gennaio 2027.",
                       title("Art. 1 – Ferie"), "1. Le ferie si chiedono cinque giorni prima." ])

    assert_equal [ [ nil, "Regolamento aziendale\nIn vigore dal 1° gennaio 2027." ],
                   [ "Art. 1 – Ferie", "1. Le ferie si chiedono cinque giorni prima." ] ],
                 portions.map { [ it.title, it.text ] }
  end

  test "un PDF senza testo, come una scansione, dà un errore leggibile (RF-70, RF-83)" do
    error = assert_raises(Knowledge::UnreadablePdf) { @splitter.split(StringIO.new(TestPdf.scan)) }

    assert_match "non contiene testo", error.message
  end

  test "un PDF senza titoli in grassetto dà un errore leggibile (RF-83)" do
    error = assert_raises(Knowledge::UnreadablePdf) { split([ "Art. 1 – Ferie", "1. Le ferie si chiedono cinque giorni prima." ]) }

    assert_match "grassetto", error.message
  end

  test "un file che non è un PDF dà un errore leggibile (RF-76, RF-83)" do
    error = assert_raises(Knowledge::UnreadablePdf) { @splitter.split(StringIO.new("Questo non è un PDF")) }

    assert_match "non è un PDF", error.message
  end

  private

  def split(*pages) = @splitter.split(StringIO.new(TestPdf.render(*pages)))
  def title(text) = TestPdf.bold(text)
end
