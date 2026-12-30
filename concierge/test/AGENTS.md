# concierge/test/

## Scopo

I test dell'applicazione e gli aiuti che usano.

## Specifiche

- Minitest, un file per classe, descrizioni in italiano con il requisito tra parentesi.
- WebMock blocca ogni chiamata in rete (RP-04).
- Copertura minima, controllata in CI: 80 % delle istruzioni (MPC-COV) e 70 % dei rami (MPC-BC).

## Struttura

- `test_helper.rb`: copertura, blocco della rete, caricamento degli aiuti.
- `foundations/`: controlli su database, rete, modelli di issue, mappe e lavori in sottofondo.
- `nexum/`: porta, simulato e prove di contratto (`contract/gateway_contract.rb`), da includere nei test di ogni adattatore.
- `llm/`: porte verso il modello e prove di contratto (`contract/`), da includere nei test di ogni adattatore.
- `models/`, `trace/`: utenti di prova e traccia delle chiamate.
- `mcp/`: token interno, strumenti e tentativi di leggere i dati altrui. `support/mcp_tools.rb` usa gli strumenti come il modello, passando dal protocollo MCP.
- `knowledge/`: fonti, versioni con i loro stati e porzioni, divisione dei PDF, importazione, strategie di ricerca con la loro prova di contratto (`contract/strategy_contract.rb`). I lavori in sottofondo si eseguono con `perform_enqueued_jobs`.
- `support/knowledge_data.rb`: `active_source` crea una fonte attiva con le sue porzioni e i vettori del finto.
- `support/test_pdf.rb`: scrive PDF piccoli con i caratteri standard. `render` riceve le righe di ogni pagina, `bold` segna un titolo, `scan` imita una scansione.
- `tasks/`: comandi `rails`.
- `fixtures/`: dati di prova, usati anche da `db:seed`. Tre utenti in due aziende: Mario e Anna in Azienda Uno, Sara in Azienda Due.
- `integration/`: richieste HTTP all'applicazione.
- `support/bruno_examples.rb`: esempi e schemi di Eggon. `find` cerca un esempio, `schema_errors` controlla un corpo.
- `support/fake_chat.rb`, `fake_embedder.rb`: i modelli finti, senza rete e senza costi. `bedrock_responses.rb` fa rispondere Bedrock senza rete: `stub_claude` con testi e strumenti, `stub_titan` con i vettori del finto.
- `support/environment_variables.rb`: `with_env`, per i test che dipendono dalla configurazione.
- `support/tracciamento.rb`: se c'è la variabile `TRACCIAMENTO` (solo in CI), scrive in JSON l'esito di ogni test. Il repository `docs` lo incrocia con l'Analisi dei Requisiti nella pagina [Requisiti e test](https://git-push-team.github.io/docs/tracciamento.html).

## Note e decisioni

- Il codice del requisito, nel nome del test o in un commento subito sopra (`# RF-15`), è quello che finisce nel tracciamento. Un codice che non esiste nell'Analisi dei Requisiti dà un avviso nella PR, senza bloccarla.
- Minitest, TDD e prove di contratto.
- Lo schema di ogni esempio si ricava dal testo `docs` della collection: Eggon non lo indica altrove.
- Per provare le soglie di copertura in locale: `docker compose run --rm -e CI=1 concierge bin/rails test`.
- I PDF di prova si scrivono nel test con `TestPdf`, non con una libreria: `prawn` non è nel `Gemfile`, e i file binari nella repository non si leggono in revisione.

## Progresso

- [x] Copertura, blocco della rete, lettura della collection (T0, 3 dicembre 2026)
- [x] Prove di contratto della porta NEXUM (T1, 3 dicembre 2026)
- [x] Prove di contratto delle porte verso il modello e degli adattatori RubyLLM (T3)
- [x] Strumenti MCP e tentativi di leggere i dati altrui (T5)
- [x] Fonti, versioni e porzioni (T4)
- [x] Divisione dei PDF in porzioni (T4)
- [x] Importazione in sottofondo e comandi `fonti:` (T4)
- [x] Ricerca nelle fonti e strategie `full` e `rag` (T4)
- [x] Tracciamento dei requisiti citati dai test, in CI (issue 49)

## Commenti e aperti

- Nessuno.
