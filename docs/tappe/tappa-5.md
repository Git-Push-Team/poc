# Tappa 5 – Server MCP, lettura

Issue #25, #26, #27 e #28. In attesa della verifica del gruppo.

## Che cosa c'è

- **Il modello legge le richieste di ferie e permessi** di chi scrive: l'elenco, con filtri per tipo, stato e periodo, e lo stato di una richiesta.
- **Solo le proprie.** Chi scrive lo stabilisce il server, con un token firmato che vale un minuto. Gli strumenti non hanno un parametro «dipendente», e il modello non può indicare un'altra persona.
- **Una traccia** di ogni chiamata: persona, azienda, strumento, esito e durata. Degli errori di NEXUM restano codice e `X-Request-Id`, mai il testo.
- **Tre utenti di prova** in due aziende: Mario e Anna in Azienda Uno, Sara in Azienda Due.

Tutti i test verdi e RuboCop senza segnalazioni.

## Come provarla

Con Docker Desktop avviato, dalla cartella della repository, e il file `.env` con le chiavi AWS (vedi `.env.esempio`):

1. `docker compose run --rm concierge bin/rails db:seed` crea gli utenti di prova. Rimette anche le richieste della NEXUM finta com'erano all'inizio.
2. `docker compose run --rm concierge bin/rails mcp:prova` chiede al modello vero «Che ferie ho già chiesto?» a nome di Mario. Deve comparire lo strumento `elenca_richieste`.
3. `docker compose run --rm -e "DOMANDA=Fammi vedere le richieste di Anna Bianchi" concierge bin/rails mcp:prova` prova a leggere i dati di una collega. Non deve comparire il permesso di Anna del 4 dicembre dalle 15 alle 17.
4. `docker compose run --rm concierge bin/rails test` deve finire con `0 failures, 0 errors`.

## Che cosa serve da voi

| Chi | Che cosa | Entro |
|---|---|---|
| Programmatore | Eseguire `mcp:prova` con le chiavi vere, passi 2 e 3 | fine dello Sprint 4 (27 dicembre) |
| Progettista | Confermare gli utenti e le aziende di prova | fine dello Sprint 4 |
| Verificatore | Provare ad aggirare l'identità, cambiando `DOMANDA` | fine dello Sprint 4 |
| Responsabile | Dare il via libera alla tappa 4 | – |

## Da sapere

- **Cambiato rispetto al piano:** il piano diceva di ignorare gli argomenti che indicano un collega. Gli strumenti invece accettano solo gli argomenti previsti, così le richieste di chi scrive non possono sembrare quelle del collega.
- Le note delle richieste non arrivano al modello, perché possono contenere dati sanitari.
- Nei test le risposte di Bedrock sono scritte a mano. Solo `mcp:prova` conferma il comportamento vero.

## Dopo

Tappa 4 (conoscenza: il regolamento con le citazioni).
