# concierge/app/knowledge/

## Scopo

Le fonti di un'azienda, come il regolamento di ferie e permessi: le loro versioni e le porzioni che il modello cita nelle risposte.

## Specifiche

- Requisiti: RF-71 (stato dell'elaborazione), RF-72 (porzioni con fonte e versione), RF-83 (motivo dell'errore), RF-84 e RF-85 (la nuova versione prende il posto della precedente).
- Stati di una versione: `pending` (in attesa) → `processing` (in elaborazione) → `active` (attiva) → `retired` (ritirata). Da `processing` si può passare anche a `failed` (errore), sempre con il motivo. Nessun altro passaggio è ammesso, e una versione nuova nasce sempre `pending`.

## Struttura

- `source.rb`: una fonte di un'azienda, con il titolo e le sue versioni. Tabella `sources`.
- `source_version.rb`: una versione della fonte, con il suo stato. Tabella `source_versions`.
- `portion.rb`: un pezzo di una versione, con posizione, pagina, titolo e testo. Tabella `portions`.

## Note e decisioni

- Quando una versione diventa attiva, la precedente della stessa fonte passa a ritirata nella stessa transazione. Resta nel database con le sue porzioni, così si può ricostruire su quale versione si è basata una risposta passata (RF-84).
- Anche il database accetta solo gli stati previsti e una sola versione attiva per fonte.
- Una fonte appartiene direttamente a un'azienda. I bucket del backoffice non fanno parte del PoC.

## Progresso

- [x] Fonti, versioni e porzioni (T4)
- [ ] Lettura dei PDF e divisione in porzioni (T4)
- [ ] Importazione in sottofondo con `fonti:importa` (T4)
- [ ] Ricerca nelle fonti, strategie `full` e `rag` (T4)

## Commenti e aperti

- Da decidere nel gruppo: se una versione in errore si può rielaborare (RF-87), e dove sta la categoria che le citazioni devono mostrare (RF-24): i requisiti la mettono sul bucket.
