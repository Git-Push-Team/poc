# concierge/app/mcp/

## Scopo

Il server MCP che darà al modello gli strumenti per leggere le richieste di ferie e permessi, su `/mcp`.

## Specifiche

- Requisiti: RV-06 (ognuno vede solo i propri dati), RV-15 (abilità via MCP).

## Struttura

- `endpoint.rb`: il server, montato su `/mcp` in `config/routes.rb`. Per ora non offre strumenti.
- `identity_token.rb`: il token interno che dice per chi lavora il server. Si crea con `issue(user)`, si controlla con `verify(token)`.

## Note e decisioni

- Il server non conserva sessioni: ogni richiesta porta il suo token nell'intestazione `Authorization: Bearer`.
- Il token è un `signed_id` dell'utente con scopo `mcp` e vale un minuto. Scaduto, alterato, firmato con un'altra chiave, nato per un altro scopo o di un utente cancellato: la risposta è 401.
- Chi scrive si ricava solo dal token, mai da un parametro: così il modello non può chiedere i dati di un altro.

## Progresso

- [x] Token interno ed endpoint `/mcp` (T5)
- [ ] Strumenti `elenca_richieste` e `stato_richiesta` (T5)

## Commenti e aperti

- Nessuno.
