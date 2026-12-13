# concierge/test/

## Scopo

I test dell'applicazione e gli aiuti che usano.

## Specifiche

- Minitest, un file per classe, descrizioni in italiano con il requisito tra parentesi.
- WebMock blocca ogni chiamata in rete (RP-04).
- Copertura minima, controllata in CI: 80 % delle istruzioni (MPC-COV) e 70 % dei rami (MPC-BC).

## Struttura

- `test_helper.rb`: copertura, blocco della rete, caricamento degli aiuti.
- `foundations/`: controlli su database, rete, modelli di issue e mappe.
- `nexum/`: porta, simulato e prove di contratto (`contract/gateway_contract.rb`), da includere nei test di ogni adattatore.
- `tasks/`: comandi `rails`.
- `fixtures/`: dati di prova, usati anche da `db:seed`.
- `integration/`: richieste HTTP all'applicazione.
- `support/bruno_examples.rb`: esempi e schemi di Eggon. `find` cerca un esempio, `schema_errors` controlla un corpo.

## Note e decisioni

- [ADR-004](../../docs/decisioni/ADR-004-minitest-tdd-prove-di-contratto.md): Minitest, TDD e prove di contratto.
- Lo schema di ogni esempio si ricava dal testo `docs` della collection: Eggon non lo indica altrove.
- Per provare le soglie di copertura in locale: `docker compose run --rm -e CI=1 concierge bin/rails test`.

## Progresso

- [x] Copertura, blocco della rete, lettura della collection (T0, 3 dicembre 2026)
- [x] Prove di contratto della porta NEXUM (T1, 3 dicembre 2026)

## Commenti e aperti

- Nessuno.
