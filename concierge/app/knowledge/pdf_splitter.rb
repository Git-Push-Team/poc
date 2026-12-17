module Knowledge
  class PdfSplitter
    Section = Data.define(:position, :page, :title, :text)
    Line = Data.define(:text, :page, :title)

    # pdf-reader dà il testo ma non il carattere: qui si raccolgono le righe in grassetto.
    class BoldText < PDF::Reader::PageTextReceiver
      def page=(page)
        @bold_lines = Hash.new { |lines, y| lines[y] = +"" }
        super
      end

      def bold_lines = @bold_lines.values

      private

      def internal_show_text(string)
        before = @characters.size
        super
        return unless @state.current_font&.basefont.to_s.match?(/bold/i)

        @characters.drop(before).each { @bold_lines[it.y.round] << it.text }
      end
    end

    def split(io)
      reader = PDF::Reader.new(io)
      lines = reader.pages.flat_map { lines_of(it) }
      raise UnreadablePdf, "Il PDF non contiene testo: forse è una scansione. Serve un PDF testuale." if lines.empty?

      lines = without_repeated(lines, reader.page_count)
      raise UnreadablePdf, "Nel PDF non ci sono titoli in grassetto: non si può dividere in porzioni." if lines.none?(&:title)

      lines.slice_before(&:title).map.with_index(1) { |group, position| section(group, position) }
    rescue PDF::Reader::MalformedPDFError
      raise UnreadablePdf, "Il file non è un PDF leggibile."
    end

    private

    def lines_of(page)
      bold = BoldText.new.tap { page.walk(it) }.bold_lines.map { compact(it) }

      page.text.lines.map { clean(it) }.reject(&:empty?)
          .map { Line.new(text: it, page: page.number, title: bold.include?(compact(it))) }
    end

    # Intestazioni e piè di pagina: righe uguali in più di metà delle pagine.
    def without_repeated(lines, page_count)
      repeated = lines.uniq { [ it.text, it.page ] }.map(&:text).tally
                      .select { |_, count| count > 1 && count > page_count / 2.0 }.keys
      lines.reject { repeated.include?(it.text) }
    end

    def section(lines, position)
      heading = lines.first if lines.first.title
      body = heading ? lines.drop(1) : lines

      Section.new(position:, page: lines.first.page, title: heading&.text, text: body.map(&:text).join("\n"))
    end

    def clean(text) = text.delete("​﻿").gsub(/\s+/, " ").strip
    def compact(text) = clean(text).delete(" ")
  end
end
