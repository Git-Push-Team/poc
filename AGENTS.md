# NEXUM Concierge – mappa del PoC

Assistente in chat per ferie e permessi, del Git Push Team per Eggon (capitolato C2). Risponde sul regolamento dell'azienda citando le fonti e legge le richieste del dipendente da NEXUM. Non inventa: se non sa, lo dice.

## Comandi

Serve solo Docker. Dalla radice della repository:

| Che cosa | Comando |
|---|---|
| Avviare (http://localhost:3000/up) e il worker | `docker compose up` |
| Importare un PDF (lo elabora il worker) | `docker compose run --rm concierge bin/rails fonti:importa FILE=../contesto/fonti/<file>.pdf` |
| Vedere fonti, versioni e stato | `docker compose run --rm concierge bin/rails fonti:elenco` |
| Fare una domanda sulle fonti al modello vero | `docker compose run --rm concierge bin/rails fonti:prova` |
| Tutti i test | `docker compose run --rm concierge bin/rails test` |
| Un file di test | `docker compose run --rm concierge bin/rails test test/<file>` |
| Stile del codice | `docker compose run --rm concierge bin/rubocop` |
| Nomi di classi e file | `docker compose run --rm concierge bin/rails zeitwerk:check` |

## Cartelle

| Cartella | Contenuto | Sotto-mappa |
|---|---|---|
| `concierge/` | applicazione Rails | [concierge/AGENTS.md](concierge/AGENTS.md) |
| `concierge/app/nexum/` | porta verso NEXUM | [concierge/app/nexum/AGENTS.md](concierge/app/nexum/AGENTS.md) |
| `concierge/app/nexum/simulated/` | NEXUM finta | [concierge/app/nexum/simulated/AGENTS.md](concierge/app/nexum/simulated/AGENTS.md) |
| `concierge/app/llm/` | porte verso il modello e gli embedding | [concierge/app/llm/AGENTS.md](concierge/app/llm/AGENTS.md) |
| `concierge/app/mcp/` | server MCP, token interno e strumenti di lettura | [concierge/app/mcp/AGENTS.md](concierge/app/mcp/AGENTS.md) |
| `concierge/app/trace/` | traccia delle chiamate agli strumenti | [concierge/app/trace/AGENTS.md](concierge/app/trace/AGENTS.md) |
| `concierge/app/knowledge/` | fonti, versioni e porzioni | [concierge/app/knowledge/AGENTS.md](concierge/app/knowledge/AGENTS.md) |
| `concierge/test/` | test e aiuti per i test | [concierge/test/AGENTS.md](concierge/test/AGENTS.md) |
| `contratto-api/eggon/` | contratto di Eggon: non si modifica | [README](contratto-api/README.md) |
| `esperimenti/` | spike usa e getta, una cartella ciascuno | [modello](esperimenti/_modello/README.md) |
| `qualita/` | casi di valutazione, usati in T7 | [casi](qualita/casi-valutazione.yml) |
| `docs/` | piano a tappe e resoconti delle tappe (`docs/tappe/`) | – |

Prima di lavorare in una cartella leggi la sua sotto-mappa.

## Regole

- **Test prima del codice:** vederlo fallire per il motivo giusto, poi il minimo che lo fa passare, poi riordinare. Un test già approvato non si cambia senza dirlo.
- **I test non escono in rete:** mai Bedrock, mai NEXUM.
- **Porte e adattatori:** il codice parla con `Nexum::Gateway`, `Llm::ChatModel` e `Llm::Embedder`. I nomi degli adattatori compaiono solo in `config/initializers/`.
- **Dipendenze dal costruttore**, con il valore predefinito preso dalla fabbrica.
- **Identità:** il modello non la vede mai. La ricava il server MCP dal token interno.
- **Scritture su NEXUM:** solo dopo la conferma della persona. Nessuno strumento del modello scrive.
- **Segreti:** solo nel file `.env`. Mai in log, traccia o repository.
- **Lingue:** codice in inglese; testi per l'utente, strumenti MCP e documentazione in italiano.
- **Commenti:** solo per un perché non evidente.
- **Perimetro:** non si allarga da soli. Si propone e decide il gruppo.
- **Commit** piccoli e in italiano. Push e repository dell'organizzazione solo su richiesta.

## Alla fine di ogni lavoro

- **Issue:** aggiorna «Progresso» e «Commenti e aperti» nella sotto-mappa.
- **Tappa:** aggiorna la tabella qui sotto e fermati.
- Una cartella nuova con codice ha il suo `AGENTS.md` e un `CLAUDE.md` con la sola riga `@AGENTS.md`. Forma e lunghezza le controlla un test.

## Tappe

| Tappa | Stato |
|---|---|
| T0 Fondamenta | fatta |
| T1 Porta NEXUM e simulato | fatta |
| T3 Modello ed embedding | fatta |
| T5 Server MCP | fatta, da verificare |
| T4 Conoscenza | fatta, da verificare |
| T6 Orchestratore, API e chat | da fare |
| T7 Traccia e valutazione | da fare |
| T2 Adattatore HTTP di Eggon | da fare |
| T8 Operazioni | facoltativa |
| T9 Rifinitura | da fare |

## Documenti

- [Piano a tappe](docs/piano-tappe.md)
- Resoconti: [tappa 5](docs/tappe/tappa-5.md), [tappa 4](docs/tappe/tappa-4.md)
