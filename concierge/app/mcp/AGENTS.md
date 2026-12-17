# concierge/app/mcp/

## Scopo

Il server MCP che dà al modello gli strumenti per leggere le richieste di ferie e permessi di chi scrive e per cercare nelle fonti della sua azienda, su `/mcp`.

## Specifiche

- Requisiti: RV-06 (ognuno vede solo i propri dati), RV-15 (abilità via MCP), RF-31–RF-39 (lettura delle richieste), RF-105 (chi non è in NEXUM), RF-21–RF-25 e RF-100 (risposte dalle fonti, con le citazioni).

## Struttura

- `endpoint.rb`: il server, montato su `/mcp` in `config/routes.rb`, con gli strumenti di lettura.
- `tools/`: `base_tool.rb` (di chi sono i dati, traccia, errori leggibili), `list_leave_requests.rb` (`elenca_richieste`, con filtri per tipo, stato e periodo), `request_status.rb` (`stato_richiesta`), `search_sources.rb` (`cerca_nelle_fonti`, con la strategia di `Knowledge.strategy`; non passa da NEXUM).
- `leave_request_presenter.rb`: una richiesta come la legge il modello, in italiano e senza note.
- `toolset.rb`, `in_process_transport.rb`: gli strumenti come `Llm::Tool`, chiamati nello stesso processo, già legati a una persona.
- `../../lib/tasks/mcp.rake`: `bin/rails mcp:prova` fa una domanda al modello vero a nome di un utente di prova (`EMAIL=`, `DOMANDA=`).
- `identity_token.rb`: il token interno che dice per chi lavora il server. Si crea con `issue(user)`, si controlla con `verify(token)`.

## Note e decisioni

- Il server non conserva sessioni: ogni richiesta porta il suo token nell'intestazione `Authorization: Bearer`.
- Il token è un `signed_id` dell'utente con scopo `mcp` e vale un minuto. Scaduto, alterato, firmato con un'altra chiave, nato per un altro scopo o di un utente cancellato: la risposta è 401.
- Chi scrive si ricava solo dal token, mai da un parametro: così il modello non può chiedere i dati di un altro. Gli strumenti accettano solo gli argomenti previsti (`additionalProperties: false`).
- Gli errori di NEXUM diventano frasi leggibili per il modello; il testo originale non arriva né al modello né al log.
- Le note delle richieste restano fuori: possono contenere dati sanitari.
- Nessuno strumento scrive su NEXUM.
- `cerca_nelle_fonti` dice al modello come usare le porzioni: citarle come `[P12]`, dire quando non bastano e solo allora suggerire l'amministrazione. Le regole viaggiano con lo strumento, qualunque sia chi lo usa.

## Progresso

- [x] Token interno ed endpoint `/mcp` (T5)
- [x] Strumenti `elenca_richieste` e `stato_richiesta` (T5)
- [x] Comando `mcp:prova` (T5)
- [ ] Strumento `cerca_nelle_fonti` (T4)

## Commenti e aperti

- Nessuno.
