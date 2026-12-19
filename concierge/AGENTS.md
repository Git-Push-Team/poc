# concierge/

## Scopo

L'applicazione Rails del PoC. Per ora un modello su Bedrock legge, tramite il server MCP, le richieste dei dipendenti da una NEXUM finta e cerca nel regolamento dell'azienda. La chat arriva in T6.

## Specifiche

- Un'unica applicazione, divisa in fasce: ingresso, applicazione, dominio, porte, adattatori. Una classe usa solo la propria fascia e quelle sotto.
- Requisiti: RQ-12 (installazione), RV-16 (Rails e RubyLLM).

## Struttura

- `Dockerfile`, `bin/avvia`: immagine di sviluppo; ogni container prepara i database e poi esegue il comando. Servizi in `../docker-compose.yml`.
- `bin/jobs`, `config/queue.yml`: il worker di Solid Queue per i lavori in sottofondo, servizio `worker`.
- `Gemfile`: librerie con le versioni fissate.
- `app/nexum/`: porta verso NEXUM, vedi [app/nexum/AGENTS.md](app/nexum/AGENTS.md).
- `app/llm/`: porte verso il modello e gli embedding, vedi [app/llm/AGENTS.md](app/llm/AGENTS.md).
- `app/mcp/`: server MCP su `/mcp` e token interno, vedi [app/mcp/AGENTS.md](app/mcp/AGENTS.md).
- `app/knowledge/`: fonti, versioni e porzioni, vedi [app/knowledge/AGENTS.md](app/knowledge/AGENTS.md).
- `app/models/`: aziende, utenti di prova e righe della traccia.
- `app/trace/`: traccia delle chiamate, vedi [app/trace/AGENTS.md](app/trace/AGENTS.md).
- `config/database.yml`: connessione, da variabili `DATABASE_*`.
- `db/`: migrazioni e schema. Le tabelle della conoscenza sono `sources`, `source_versions` e `portions`, con i vettori in `portions.embedding` (pgvector).
- `test/`: vedi [test/AGENTS.md](test/AGENTS.md).

## Note e decisioni

- Tutte le librerie del PoC sono già nel `Gemfile`, così due tappe in parallelo non si scontrano su `Gemfile.lock`.
- Niente `credentials` di Rails: i segreti stanno nel file `.env` della radice.
- Rails tratta ogni cartella di `app/` come radice: i namespace come `Nexum` si registrano in `config/initializers/autoloading.rb`.
- Il server gira solo in sviluppo. La produzione non fa parte del PoC.

## Progresso

- [x] Scheletro, Docker, database con pgvector (T0, 3 dicembre 2026)
- [x] Porta NEXUM e simulato (T1, 3 dicembre 2026)
- [x] Modello ed embedding (T3)
- [x] Server MCP, utenti e traccia minima (T5)
- [x] Conoscenza (T4)

## Commenti e aperti

- Nessuno.
