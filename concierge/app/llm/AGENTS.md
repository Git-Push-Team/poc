# concierge/app/llm/

## Scopo

Le porte verso il modello che scrive le risposte e verso quello che trasforma i testi in vettori. Il resto dell'applicazione non sa quale fornitore c'è dietro.

## Specifiche

- Requisiti: RV-12 (fornitore sostituibile), RV-17 (modelli su AWS), RP-04 (token per interazione).
- I modelli finti non usano la rete e non costano: rispondono nell'ordine previsto e registrano le chiamate.

## Struttura

- `chat_model.rb`, `embedder.rb`: le due porte.
- `message.rb`, `tool.rb`, `tool_call.rb`, `reply.rb`: che cosa entra e che cosa esce. `Reply#data` legge la risposta strutturata.
- `errors/`: `AccessDenied` (chiavi), `Unavailable` (si può riprovare), `InvalidReply` (risposta illeggibile).
- `ruby_llm_*.rb`: adattatori RubyLLM su Bedrock. Sono gli unici file, con la fabbrica, a nominare RubyLLM: lo controlla un test.
- I finti stanno nei test: `Llm::FakeChat` e `Llm::FakeEmbedder` in `../../test/support/`. Le prove di contratto in `../../test/llm/contract/`.

## Note e decisioni

- Si usano `Llm.chat` e `Llm.embedder` (`config/initializers/llm.rb`). Modelli, regione e chiavi vengono da variabili d'ambiente: vedi `.env.esempio` nella radice.
- Ogni implementazione, finta o vera, deve superare le prove di contratto della sua porta.
- Il giro degli strumenti lo fa l'adattatore, al massimo 8 volte per risposta. Ogni risposta riporta modello, token e latenza.
- Domande e risposte non finiscono nei log né nei messaggi d'errore.
- `FakeChat` riceve le risposte in coda: testi, `Llm::ToolCall` da eseguire, errori da sollevare. Con la coda vuota solleva un errore invece di inventare.

## Progresso

- [x] Porte e finti (T3)
- [x] Adattatori RubyLLM su Bedrock e fabbrica (T3)

## Commenti e aperti

- Modello di chat proposto: Claude Haiku. Da mettere a verbale.
- Le risposte di Bedrock nei test sono scritte a mano nel suo formato. La conferma con il servizio vero è `bin/rails llm:prova`.
- Gli strumenti MCP arrivano già pronti da `Mcp::Toolset`.
