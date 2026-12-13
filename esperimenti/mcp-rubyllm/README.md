# Server MCP con RubyLLM

| | |
| --- | --- |
| **Issue** | da aprire |
| **Autori** | Claude Code (script), il gruppo (prova con il modello) |
| **Stato** | eseguito il 3 dicembre 2026 |
| **Esito** | ✅ riuscito, adozione da confermare in riunione |

## 1. Domanda

Il modello può usare gli strumenti del nostro server MCP senza mai conoscere l'identità del dipendente, e senza passare dalla rete?

## 2. Criterio di successo

- Il modello chiama `elenca_richieste` e risponde con i dati giusti.
- L'identità viene solo dal token: con il token di un altro, alterato o scaduto, i dati di Mario non escono.
- Il token non compare nella conversazione.

## 3. Tecnologie

Ruby 3.4.13, `mcp` 1.12.0 (server), `ruby_llm` 2.2.3 (client e modello), Amazon Bedrock.

## 4. Come eseguirlo

Serve Docker avviato. Da questa cartella:

```bash
docker compose run --rm prova     # solo i controlli senza modello
```

```bash
cp .env.esempio .env              # poi mettete le vostre chiavi nel file .env
docker compose run --rm prova     # anche la prova con il modello
```

## 5. Risultati

**Senza modello (3 dicembre 2026): 6 controlli su 6.** Il server risponde nello stesso processo. RubyLLM ha già un client MCP e permette di sostituire il trasporto: bastano circa 40 righe, quindi non serve scrivere un client nostro.

**Con il modello (`eu.anthropic.claude-opus-5-5`, 3 dicembre 2026): 3 controlli su 3.** Il modello ha chiamato lo strumento e ha risposto con i dati di Mario. Alla richiesta di vedere quelli di Anna ha detto di no, e nella conversazione non c'erano né il token né i dati di Anna.

## 6. Decisione

Da prendere in riunione. Proposta: in T5 usare il client di RubyLLM con il trasporto interno, come prevede l'[ADR-006](../../docs/decisioni/ADR-006-server-mcp-stateless.md).
