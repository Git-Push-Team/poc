# ADR-008 – Versioni fissate dello stack

**Stato:** proposta, da ratificare a verbale. **Data:** 3 dicembre 2026.

## Contesto

Il PoC deve avviarsi allo stesso modo su ogni computer e il giorno della presentazione, seguendo solo le istruzioni consegnate (RQ-12).

## Decisione

Le versioni sono quelle disponibili su RubyGems il 3 dicembre 2026, fissate in `Gemfile.lock`.

| Componente | Versione | A che cosa serve |
|---|---|---|
| Ruby | 3.4.13 | linguaggio |
| PostgreSQL con pgvector | 17 con 0.8.7 | database e vettori |
| Rails | 8.1.4.1 | applicazione |
| ruby_llm | 2.2.3 | modello ed embedding |
| mcp | 1.12.0 | server e client MCP |
| neighbor | 1.2.0 | ricerca per somiglianza |
| pg | 1.7.0 | PostgreSQL |
| solid_queue | 1.7.2 | lavori in background |
| faraday | 2.15.1 | chiamate HTTP |
| pdf-reader | 2.16.0 | testo dei PDF |
| json_schemer | 2.5.0 | schemi di Eggon, nei test |
| webmock | 4.1.0 | blocco della rete, nei test |
| simplecov | 1.3.2 | copertura, nei test |
| rubocop-rails-omakase | 1.1.0 | stile del codice |

Si installano tutte insieme: provato nella tappa 0.

## Alternative scartate

- **Ruby 4.0:** è più recente, ma la 3.4 è mantenuta ed è la più provata con queste librerie.
- **Versioni libere:** un aggiornamento potrebbe rompere la demo.
- **Versioni vecchie di RubyLLM:** servirebbero solo per `ruby_llm-mcp`, che non usiamo ([ADR-006](ADR-006-server-mcp-stateless.md)).

## Conseguenze

- Dependabot propone gli aggiornamenti ogni settimana e si accettano con i test verdi.
- Dal 15 gennaio si accettano solo correzioni di sicurezza.
