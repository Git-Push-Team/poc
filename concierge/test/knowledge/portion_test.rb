require "test_helper"

class Knowledge::PortionTest < ActiveSupport::TestCase
  test "una porzione conserva la fonte, l'azienda e la versione da cui viene (RF-72)" do
    source = Knowledge::Source.create!(company: companies(:uno), title: "Regolamento ferie e permessi")
    portion = source.versions.create!(label: "2026").portions.create!(
      position: 1, page: 2, title: "Art. 3 – Permessi", text: "I permessi si chiedono entro il giorno prima."
    )

    assert_equal [ "Regolamento ferie e permessi", companies(:uno), "2026", 2, "Art. 3 – Permessi" ],
                 [ portion.source.title, portion.source.company, portion.source_version.label, portion.page, portion.title ]
  end
end
