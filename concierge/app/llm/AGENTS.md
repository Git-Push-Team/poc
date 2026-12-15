# concierge/app/llm/

## Scopo

Le porte verso il modello che scrive le risposte e verso quello che trasforma i testi in vettori. Il resto dell'applicazione non sa quale fornitore c'è dietro.

## Specifiche

- Requisiti: RV-12 (fornitore sostituibile), RV-17 (modelli su AWS).
- I modelli finti non usano la rete e non costano: rispondono nell'ordine previsto e registrano le chiamate.

## Struttura

- `chat_model.rb`, `embedder.rb`: le due porte.
- `message.rb`, `tool.rb`, `tool_call.rb`, `reply.rb`: che cosa entra e che cosa esce. `Reply#data` legge la risposta strutturata.
- `errors/`: `AccessDenied` (chiavi), `Unavailable` (si può riprovare), `InvalidReply` (risposta illeggibile).
- I finti stanno nei test: `Llm::FakeChat` e `Llm::FakeEmbedder` in `../../test/support/`. Le prove di contratto in `../../test/llm/contract/`.

## Note e decisioni

- Ogni implementazione, finta o vera, deve superare le prove di contratto della sua porta.
- `FakeChat` riceve le risposte in coda: testi, `Llm::ToolCall` da eseguire, errori da sollevare. Con la coda vuota solleva un errore invece di inventare.
- `FakeEmbedder` ricava i vettori dalle parole: stesso testo, stesso vettore; testi con parole in comune, vettori vicini.

## Progresso

- [x] Porte e finti (T3)
- [ ] Adattatori RubyLLM su Bedrock e fabbrica (T3)

## Commenti e aperti

- Nessuno.
