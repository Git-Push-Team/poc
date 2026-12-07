require "json_schemer"

# Legge gli esempi e gli schemi della collection di Eggon, in contratto-api/eggon/.
module BrunoExamples
  ROOT = Rails.root.join("../contratto-api/eggon")

  Example = Data.define(:request, :name, :status, :request_body, :response_body, :request_schema, :response_schemas) do
    def title = "#{request} / #{name}"
    def success? = status < 400
  end

  class << self
    def all
      @all ||= ROOT.glob("*/*.yml").sort.flat_map { |file| read(file) }
    end

    def find(request, name)
      all.find { |example| example.request == request && example.name == name } ||
        raise(KeyError, "nessun esempio «#{name}» in «#{request}»")
    end

    def schema_errors(schema, body)
      schemer = JSONSchemer.schema(ROOT.join("schemas", schema), ref_resolver: method(:resolve))
      schemer.validate(body).map { |error| error["error"] }
    end

    private

    def read(file)
      collection = YAML.safe_load_file(file)
      schemas = schemas_in(collection["docs"].to_s)

      Array(collection["examples"]).map do |example|
        response = example["response"]
        status = response["status"]

        Example.new(
          request: collection.dig("info", "name"),
          name: example["name"],
          status:,
          request_body: parse(example.dig("request", "body", "data")),
          response_body: parse(response.dig("body", "data")),
          request_schema: schemas.find { |schema| schema.end_with?(".request.json") },
          response_schemas: schemas.reject { |schema| schema.end_with?(".request.json") }
                                   .select { |schema| schema.end_with?("error.json") == (status >= 400) }
        )
      end
    end

    # La collection dice quali schemi valgono solo nel testo della scheda «docs».
    def schemas_in(docs) = docs.scan(%r{schemas/([\w.-]+\.json)}).flatten

    # Un esempio di Eggon ha apposta un corpo illeggibile (400 invalid_json).
    def parse(text)
      JSON.parse(text) if text.present?
    rescue JSON::ParserError
      text
    end

    def resolve(uri) = JSON.parse(ROOT.join("schemas", File.basename(uri.path)).read)
  end
end
