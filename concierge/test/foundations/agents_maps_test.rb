require "test_helper"

class AgentsMapsTest < ActiveSupport::TestCase
  ROOT = Rails.root.join("..").expand_path
  MAP = ROOT.join("AGENTS.md")
  SUBMAPS = ROOT.glob("concierge/**/AGENTS.md")
  SECTIONS = [ "Scopo", "Specifiche", "Struttura", "Note e decisioni", "Progresso", "Commenti e aperti" ]

  test "la mappa principale è breve e porta a ogni sotto-mappa" do
    map = MAP.read

    assert_operator map.lines.size, :<=, 150
    SUBMAPS.each { |submap| assert_includes map, submap.relative_path_from(ROOT).to_s }
  end

  test "ogni sotto-mappa è breve e ha le sezioni fisse, in ordine" do
    assert_not_empty SUBMAPS

    SUBMAPS.each do |submap|
      text = submap.read

      assert_operator text.lines.size, :<=, 120, submap
      assert_equal SECTIONS, text.scan(/^## (.+)$/).flatten, submap
    end
  end

  test "accanto a ogni mappa c'è un CLAUDE.md che la carica" do
    [ MAP, *SUBMAPS ].each { |map| assert_equal "@AGENTS.md", map.dirname.join("CLAUDE.md").read.strip, map }
  end
end
