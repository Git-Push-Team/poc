# Scrive PDF piccoli per i test con i caratteri standard, Helvetica e Helvetica-Bold:
# niente file binari nella repository, e ogni test mostra che cosa c'è nel PDF.
module TestPdf
  Bold = Data.define(:text)

  WIDTH = 420
  HEIGHT = 300

  # Ogni pagina è un elenco di righe; le righe in grassetto si scrivono con bold("...").
  def self.render(*pages) = document(pages.map { |lines| text_stream(lines) })

  # Una pagina con solo un rettangolo disegnato: come una scansione, nessun testo.
  def self.scan = document([ "40 40 300 200 re f" ])

  def self.bold(text) = Bold.new(text)

  def self.text_stream(lines)
    lines.each_with_index.map do |line, index|
      font, size = line.is_a?(Bold) ? [ "F2", 13 ] : [ "F1", 11 ]
      "BT /#{font} #{size} Tf 30 #{HEIGHT - 30 - (index * 18)} Td (#{escape(line.is_a?(Bold) ? line.text : line)}) Tj ET"
    end.join("\n")
  end

  def self.escape(text) = text.encode("Windows-1252").b.gsub(/[\\()]/) { "\\#{it}" }

  def self.document(streams)
    pages = streams.each_index.map { |index| 5 + (index * 2) }
    objects = [
      "<< /Type /Catalog /Pages 2 0 R >>",
      "<< /Type /Pages /Kids [#{pages.map { "#{it} 0 R" }.join(" ")}] /Count #{pages.size} >>",
      "<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica /Encoding /WinAnsiEncoding >>",
      "<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica-Bold /Encoding /WinAnsiEncoding >>"
    ]
    streams.each_with_index do |stream, index|
      objects << "<< /Type /Page /Parent 2 0 R /MediaBox [0 0 #{WIDTH} #{HEIGHT}] " \
                 "/Resources << /Font << /F1 3 0 R /F2 4 0 R >> >> /Contents #{pages[index] + 1} 0 R >>"
      objects << "<< /Length #{stream.b.bytesize} >>\nstream\n#{stream.b}\nendstream"
    end

    pdf = "%PDF-1.4\n".b
    offsets = objects.each_with_index.map do |object, index|
      pdf.bytesize.tap { pdf << "#{index + 1} 0 obj\n#{object.b}\nendobj\n".b }
    end
    xref = pdf.bytesize
    pdf << "xref\n0 #{objects.size + 1}\n0000000000 65535 f \n"
    offsets.each { pdf << format("%010d 00000 n \n", it) }
    pdf << "trailer\n<< /Size #{objects.size + 1} /Root 1 0 R >>\nstartxref\n#{xref}\n%%EOF\n"
  end
end
