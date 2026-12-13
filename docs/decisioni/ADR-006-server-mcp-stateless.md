# ADR-006 – Server MCP senza stato, identità dal token interno

**Stato:** proposta, da ratificare a verbale. **Data:** 3 dicembre 2026.

## Contesto

Il modello usa le abilità tramite MCP. Un messaggio ostile può spingerlo a chiedere i dati di un collega (MPD-AUT).

## Decisione

- Il server usa la gem `mcp` e non conserva sessioni.
- A ogni richiesta il Concierge crea un **token interno** firmato e di breve durata. Il server ricava il dipendente **solo da lì**.
- Nessuno strumento ha un parametro «dipendente», e nessuno scrive su NEXUM.
- Il client chiama l'endpoint MCP **nello stesso processo**, senza passare dalla rete. Se il Concierge chiamasse sé stesso via HTTP, potrebbe occupare tutti i thread e bloccarsi.

Lo spike `mcp-rubyllm` ha confermato l'ultimo punto.

## Alternative scartate

- **Identità come parametro dello strumento:** il modello potrebbe cambiarla.
- **Gem `ruby_llm-mcp`:** la versione 1.0.1 richiede RubyLLM 1.9, mentre usiamo la 2.2.
- **Server in un processo separato:** utile in futuro, per il PoC è un servizio in più. Il protocollo è lo stesso, quindi si può separare dopo.

## Conseguenze

- Anche se il modello viene ingannato, vede solo i dati di chi scrive.
- La chiave di firma è un segreto e sta nel file `.env`.
