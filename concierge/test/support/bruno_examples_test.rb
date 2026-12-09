require "test_helper"

class BrunoExamplesTest < ActiveSupport::TestCase
  test "trova un esempio per richiesta e nome" do
    example = BrunoExamples.find("Ricerca del dipendente", "200 dipendente trovato")

    assert_equal 200, example.status
    assert_equal "Europe/Rome", example.response_body["time_zone"]
  end

  test "un esempio inesistente è un errore, non un valore vuoto" do
    assert_raises(KeyError) { BrunoExamples.find("Ricerca del dipendente", "200 inventato") }
  end

  test "ogni risposta di esempio rispetta lo schema di Eggon (RV-13)" do
    assert_operator BrunoExamples.all.size, :>=, 47

    BrunoExamples.all.each do |example|
      errors = example.response_schemas.map { |schema| BrunoExamples.schema_errors(schema, example.response_body) }

      assert errors.any?(&:empty?), "#{example.title}: #{errors.flatten.first(3).join('; ')}"
    end
  end

  test "ogni corpo accettato da Eggon rispetta lo schema della richiesta (RV-13)" do
    accepted = BrunoExamples.all.select { |example| example.success? && example.request_schema }
    assert_not_empty accepted

    accepted.each do |example|
      assert_empty BrunoExamples.schema_errors(example.request_schema, example.request_body), example.title
    end
  end

  test "un orario senza offset non rispetta lo schema (RV-13)" do
    body = { "record_type" => "time_off", "all_day" => false,
             "time_start" => "2026-12-04T15:00:00", "time_end" => "2026-12-04T17:00:00" }

    assert_not_empty BrunoExamples.schema_errors("request-create.request.json", body)
  end
end
