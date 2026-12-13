# concierge/app/nexum/simulated/

## Scopo

Una NEXUM finta con memoria, per sviluppare, provare e mostrare il Concierge senza l'ambiente di Eggon.

## Specifiche

- Si comporta come il contratto: stessa chiave, stessa richiesta; un periodo occupato è rifiutato; un'anteprima cambiata va rifatta; cancellare due volte non è un errore.
- Requisiti: RF-31–RF-39, RV-13, RV-14, RQ-06.

## Struttura

- `gateway.rb`: l'adattatore. `fail_next_call_with(errore)` fa fallire la chiamata successiva, per provare gli errori.
- `previewer.rb`: controlli, quantità, avvisi e impronta.
- `work_calendar.rb`: giorni e ore lavorative.
- `sim_employee.rb`, `sim_leave_request.rb`: le tabelle `sim_*`.

## Note e decisioni

- Dati di partenza in `test/fixtures/sim_*.yml`. Li ripristina `bin/rails db:seed`, che **cancella** le richieste inserite a mano.
- Mario e Anna stanno in `azienda-uno`, Sara in `azienda-due`, dove le richieste si approvano da sole.
- La chiave di idempotenza sta sulla riga della richiesta e vale 24 ore. Durante l'inserimento la riga del dipendente è bloccata: così più conferme contemporanee creano una sola richiesta.
- `bin/rails nexum:prova` percorre tutta la porta, e accetta `AZIENDA` ed `EMAIL`.

## Progresso

- [x] Letture, anteprima, inserimento e cancellazione (T1, 3 dicembre 2026)
- [ ] Riepilogo, saldi e approvazione ritardata (T8)

## Commenti e aperti

- Dove il contratto è ancora in bozza vale la lettura più prudente: le domande sono in [docs/domande-eggon.md](../../../../docs/domande-eggon.md).
