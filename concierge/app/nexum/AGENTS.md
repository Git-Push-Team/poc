# concierge/app/nexum/

## Scopo

La porta verso NEXUM: che cosa il Concierge può chiedere, con quali oggetti e quali errori. Non sa se dall'altra parte c'è il simulato o l'API di Eggon.

## Specifiche

- Requisiti: RF-31–RF-39 e RF-105 (letture), RF-45 e RF-46 (bozza), RV-13 (porta sostituibile), RQ-06 (errori).
- Significato dei campi e regole: [contratto di Eggon](../../../contratto-api/README.md).

## Struttura

- `gateway.rb`: i metodi della porta. Riepilogo e saldi sollevano `NotSupported`.
- `employee.rb`, `period.rb`, `quantity.rb`, `leave_request.rb`: i dati letti.
- `leave_draft.rb`, `preview.rb`, `overlap.rb`, `submission.rb`, `cancellation.rb`: i dati delle operazioni.
- `errors/`: un errore per ogni caso che il chiamante distingue. `Rejected` ha il codice di NEXUM, `UncertainOutcome` significa «non so se è stata creata».
- `simulated/`: vedi [simulated/AGENTS.md](simulated/AGENTS.md).

## Note e decisioni

- La porta si prende da `Nexum.gateway(company)` (`config/initializers/nexum.rb`), che sceglie l'adattatore da `NEXUM_ADAPTER`. I nomi degli adattatori stanno solo lì: lo controlla un test.
- Ogni adattatore passa le stesse prove: `test/nexum/contract/gateway_contract.rb`.
- Date e orari sono quelli locali della sede (`"09:00"`): nel dominio non ci sono istanti UTC.
- `Submission` non ripete gli avvisi: l'impronta garantisce che sono quelli dell'anteprima.
- Decisioni: [ADR-002](../../../docs/decisioni/ADR-002-porte-e-adattatori.md).

## Progresso

- [x] Oggetti, errori e porta (T1, 3 dicembre 2026)
- [ ] Adattatore HTTP di Eggon (T2)
- [ ] Riepilogo e saldi (T8)

## Commenti e aperti

- Un metodo `supports?` si aggiunge quando serve a qualcuno (T5 o T8).
