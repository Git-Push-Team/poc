# Tracciamento requisiti -> test (pagina "Requisiti e test" del sito dei docs).
#
# Se la variabile TRACCIAMENTO contiene un percorso (in CI tmp/tracciamento.json),
# alla fine dei test scrive lì un JSON con ogni test eseguito: file e riga in cui è
# definito, nome ed esito. Senza la variabile non fa niente, quindi in locale i test
# girano come prima.
#
# I codici dei requisiti non si leggono qui: li estrae scripts/tracciamento.py del
# repository docs dal nome del test, es. test "... (RF-15)", o da un commento
# subito sopra, es. # RF-15. Un errore in questo file non fa mai fallire i test:
# al massimo stampa un avviso.
require "fileutils"
require "json"
require "pathname"
require "time"

module Tracciamento
  ESITI = { "." => "superato", "S" => "saltato", "F" => "fallito", "E" => "errore" }.freeze

  class Reporter < Minitest::AbstractReporter
    def initialize(percorso)
      super()
      @percorso = percorso
      @radice = radice_del_repository
      @test = []
    end

    def record(risultato)
      file, riga = risultato.source_location
      @test << {
        file: relativo(file),
        riga: riga.to_i,
        classe: risultato.klass,
        nome: risultato.name,
        esito: ESITI.fetch(risultato.result_code, "errore"),
        durata: risultato.time.to_f.round(3),
        messaggio: messaggio(risultato)
      }
    rescue StandardError => errore
      warn "Tracciamento: test #{risultato.name} non registrato (#{errore.class})"
    end

    def report
      FileUtils.mkdir_p(File.dirname(@percorso))
      File.write(@percorso, JSON.pretty_generate(dati))
    rescue StandardError => errore
      warn "Tracciamento: #{@percorso} non scritto (#{errore.message})"
    end

    private

    def dati
      {
        versione: 1,
        generato: Time.now.utc.iso8601,
        repository: ENV["GITHUB_REPOSITORY"],
        commit: ENV["GITHUB_SHA"],
        esecuzione: url_esecuzione,
        test: @test.sort_by { |t| [ t[:file], t[:riga], t[:classe].to_s, t[:nome] ] }
      }
    end

    # I percorsi partono dalla cartella del repository (concierge/test/...),
    # così la pagina può collegarli direttamente su GitHub.
    def radice_del_repository
      Pathname.pwd.ascend.find { |cartella| cartella.join(".git").exist? } || Pathname.pwd
    end

    def relativo(file)
      Pathname(file).expand_path.relative_path_from(@radice).to_s
    rescue ArgumentError
      file.to_s
    end

    # Solo la prima riga del messaggio di un fallimento o di uno skip, accorciata.
    def messaggio(risultato)
      testo = risultato.failure&.message.to_s.lines.first.to_s.strip
      testo.length > 300 ? "#{testo[0, 297]}..." : testo
    end

    def url_esecuzione
      return unless ENV["GITHUB_RUN_ID"]

      "#{ENV.fetch("GITHUB_SERVER_URL", "https://github.com")}/#{ENV["GITHUB_REPOSITORY"]}/actions/runs/#{ENV["GITHUB_RUN_ID"]}"
    end
  end
end

module Minitest
  def self.plugin_tracciamento_init(_opzioni)
    percorso = ENV["TRACCIAMENTO"].to_s.strip
    return if percorso.empty?

    reporter << Tracciamento::Reporter.new(File.expand_path(percorso))
  end
end

Minitest.extensions << "tracciamento" unless Minitest.extensions.include?("tracciamento")
