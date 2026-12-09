require "test_helper"

# Il workflow comune di Git-Push-Team legge ruolo e stima dai titoli dei campi:
# se cambiano, le issue entrano nel Project senza ore.
class IssueTemplatesTest < ActiveSupport::TestCase
  TEMPLATES = Rails.root.join("../.github/ISSUE_TEMPLATE")
  ROLES = %w[Responsabile Amministratore Analista Progettista Programmatore Verificatore]

  %w[attivita difetto esperimento].each do |name|
    test "il modello #{name} ha ruolo e stima leggibili dal Project (RQ-16)" do
      template = YAML.safe_load_file(TEMPLATES.join("#{name}.yml"))
      fields = template["body"].index_by { |field| field["id"] }

      assert_equal [ "Git-Push-Team/1" ], template["projects"]
      assert_equal "Ruolo", fields.dig("ruolo", "attributes", "label")
      assert_equal ROLES, fields.dig("ruolo", "attributes", "options")
      assert_equal "Stima in ore", fields.dig("stima", "attributes", "label")
      assert fields.dig("ruolo", "validations", "required")
      assert fields.dig("stima", "validations", "required")
    end
  end
end
