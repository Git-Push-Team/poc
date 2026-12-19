# concierge/app/knowledge/

## Scopo

Le fonti di un'azienda, come il regolamento di ferie e permessi: le loro versioni e le porzioni che il modello cita nelle risposte.

## Specifiche

- Requisiti: RF-70 e RF-76 (solo PDF testuali), RF-71 e RP-01 (elaborazione in sottofondo, con il suo stato), RF-72 (porzioni con fonte e versione), RF-83 (motivo dell'errore), RF-84 e RF-85 (la nuova versione prende il posto della precedente), RF-100 (pagina o sezione citata), RF-21–RF-23 e RF-25 (risposte solo dalle fonti dell'azienda), RQ-07 (completezza dell'elaborazione).
- Stati di una versione: `pending` (in attesa) → `processing` (in elaborazione) → `active` (attiva) → `retired` (ritirata). Da `processing` si può passare anche a `failed` (errore), sempre con il motivo. Nessun altro passaggio è ammesso, e una versione nuova nasce sempre `pending`.

## Struttura

- `source.rb`: una fonte di un'azienda, con il titolo e le sue versioni. Tabella `sources`.
- `source_version.rb`: una versione della fonte, con il suo stato. Tabella `source_versions`.
- `portion.rb`: un pezzo di una versione, con posizione, pagina, titolo e testo. Tabella `portions`.
- `pdf_splitter.rb`: legge un PDF e lo divide in porzioni, senza toccare il database.
- `importer.rb`: `submit` crea la versione in attesa con il suo documento e mette in coda l'elaborazione; `import` la elabora, fino ad attiva o a errore con il motivo.
- `import_job.rb`: il lavoro in sottofondo che chiama `import`.
- `full_strategy.rb`, `rag_strategy.rb`: le due strategie di ricerca. `search(company:, question:)` dà porzioni delle versioni attive dell'azienda: `full` tutte, `rag` le più vicine alla domanda.
- `../../config/initializers/knowledge.rb`: `Knowledge.strategy`, scelta con `KNOWLEDGE_STRATEGY` (`full` se manca).
- `../../lib/tasks/fonti.rake`: `bin/rails fonti:importa FILE=... TITOLO=... VERSIONE=... AZIENDA=...`, `bin/rails fonti:elenco` e `bin/rails fonti:prova EMAIL=... DOMANDA=...`, che fa una domanda al modello vero.
- `errors/unreadable_pdf.rb`: il PDF non si può dividere; il messaggio dice perché, in italiano.

## Note e decisioni

- Quando una versione diventa attiva, la precedente della stessa fonte passa a ritirata nella stessa transazione. Resta nel database con le sue porzioni, così si può ricostruire su quale versione si è basata una risposta passata (RF-84).
- Anche il database accetta solo gli stati previsti e una sola versione attiva per fonte.
- Una fonte appartiene direttamente a un'azienda. I bucket del backoffice non fanno parte del PoC.
- Divisione dei PDF, dallo spike `esperimenti/pdf-porzioni`: un titolo è una riga tutta in grassetto, e una porzione va da un titolo al successivo, anche su più pagine. La pagina della porzione è quella in cui comincia.
- Le righe uguali in più di metà delle pagine, come intestazioni e piè di pagina, si tolgono. Il testo prima del primo titolo diventa una porzione senza titolo.
- Un PDF senza testo (una scansione), senza titoli in grassetto o che non è un PDF dà `UnreadablePdf`.
- Il documento sta allegato alla versione con Active Storage: in sviluppo nella cartella `storage/`, che git ignora; passare a S3 è solo configurazione.
- I lavori in sottofondo li esegue Solid Queue, con le sue tabelle nello stesso database, nel servizio `worker` di Docker Compose. Un'importazione fallita non si ripete da sola: resta in errore con il motivo.
- I vettori delle porzioni si calcolano nell'importazione, prima dell'attivazione, qualunque sia la strategia: si può cambiare strategia senza importare di nuovo. La colonna è `vector(1024)`: un'altra `DIMENSIONE_EMBEDDING` richiede una migrazione.
- Entrambe le strategie cercano solo nelle versioni attive delle fonti dell'azienda di chi scrive: lo controlla la stessa prova di contratto.
- Le porzioni si citano con il loro id, come `[P12]`: è lo stesso in ogni ricerca, così una risposta si ricollega a fonte, versione e pagina.
- Si parte da `full`: il regolamento è corto, circa 12 000 caratteri, e il piano B mette il documento intero prima della RAG. Le due strategie si confrontano in T7.

## Progresso

- [x] Fonti, versioni e porzioni (T4)
- [x] Lettura dei PDF e divisione in porzioni (T4)
- [x] Importazione in sottofondo con `fonti:importa` (T4)
- [x] Ricerca nelle fonti, strategie `full` e `rag` (T4)

## Commenti e aperti

- L'importazione chiede sempre i vettori a Bedrock, anche con `full`: senza chiavi valide la versione va in errore con il motivo.
- Da decidere nel gruppo: se una versione in errore si può rielaborare (RF-87), e dove sta la categoria che le citazioni devono mostrare (RF-24): i requisiti la mettono sul bucket.
