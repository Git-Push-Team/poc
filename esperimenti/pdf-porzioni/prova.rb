require "bundler/inline"

gemfile(true, quiet: true) do
  source "https://rubygems.org"
  gem "pdf-reader", "2.16.0"
  gem "prawn"
end

require "tmpdir"
require_relative "regolamento_finto"

$stdout.sync = true

LUNGHEZZA_MASSIMA = 4000

# pdf-reader dà il testo ma non il carattere: qui si raccoglie ciò che è in grassetto, riga per riga.
class Grassetto < PDF::Reader::PageTextReceiver
  def page=(pagina)
    @righe = Hash.new { |righe, altezza| righe[altezza] = +"" }
    super
  end

  def righe = @righe.values

  private

  def internal_show_text(testo)
    prima = @characters.size
    super
    return unless @state.current_font&.basefont.to_s.match?(/bold/i)

    @characters.drop(prima).each { @righe[it.y.round] << it.text }
  end
end

Riga = Data.define(:testo, :pagina, :titolo)
Porzione = Data.define(:righe) do
  def titolo = righe.first.testo
  def con_titolo? = righe.first.titolo
  def pagine = righe.map(&:pagina).uniq
  def testo = righe.map(&:testo).join("\n")
end

def pulisci(testo) = testo.delete("\u200B\uFEFF").gsub(/\s+/, " ").strip
def compatta(testo) = pulisci(testo).delete(" ")

def righe_di(pagina)
  grassetto = Grassetto.new.tap { pagina.walk(it) }.righe.map { compatta(it) }
  pagina.text.lines.map { pulisci(it) }.reject(&:empty?)
        .map { Riga.new(testo: it, pagina: pagina.number, titolo: grassetto.include?(compatta(it))) }
end

def controlla(descrizione, problemi)
  puts "#{problemi.empty? ? "OK " : "NO "} #{descrizione}"
  problemi.each { puts "    #{it}" }
end

percorso = ARGV.first || File.join(Dir.tmpdir, "regolamento-finto.pdf").tap { RegolamentoFinto.crea(it) }
pdf = PDF::Reader.new(percorso)
tutte = pdf.pages.flat_map { righe_di(it) }

# Intestazioni e piè di pagina: righe uguali in più di metà delle pagine.
ripetute = tutte.uniq { [ it.testo, it.pagina ] }.map(&:testo).tally
                .select { |_, volte| volte > 1 && volte > pdf.page_count / 2.0 }.keys
righe = tutte.reject { ripetute.include?(it.testo) }

# Da un titolo al successivo: una porzione, anche se occupa più pagine.
porzioni = righe.slice_before(&:titolo).map { Porzione.new(righe: it) }
sezioni = porzioni.select(&:con_titolo?)

porzioni.each do |porzione|
  puts "── #{porzione.titolo}  (pagina #{porzione.pagine.join("-")}, #{porzione.testo.size} caratteri)"
  porzione.righe.drop(1).each { puts "   #{it.testo}" }
  puts
end
puts "Righe ripetute, tolte:", ripetute.map { "   #{it}" }, "" if ripetute.any?

controlla "tutte le #{pdf.page_count} pagine danno testo",
          (pdf.pages.map(&:number) - righe.map(&:pagina)).map { "pagina #{it} vuota: forse è un'immagine" }
controlla "i titoli si riconoscono", sezioni.size < 2 ? [ "trovati #{sezioni.size}: forse non sono in grassetto" ] : []
controlla "ogni titolo è seguito da un testo", sezioni.select { it.righe.one? }.map(&:titolo)
controlla "ogni sezione finisce con una frase completa",
          sezioni.reject { it.testo.match?(/[.;!?»”"]\z/) }.map { "#{it.titolo} finisce con «#{it.righe.last.testo}»" }
controlla "nessuna porzione supera #{LUNGHEZZA_MASSIMA} caratteri",
          porzioni.select { it.testo.size > LUNGHEZZA_MASSIMA }.map { "#{it.titolo}: #{it.testo.size}" }

puts "\n#{sezioni.size} sezioni in #{pdf.page_count} pagine."
