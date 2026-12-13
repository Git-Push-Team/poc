# ADR-002 – Porte e adattatori, con un simulato che ricorda

**Stato:** proposta, da ratificare a verbale. **Data:** 3 dicembre 2026.

## Contesto

L'ambiente di test di Eggon non c'è ancora. Il Concierge deve funzionare adesso e passare alla NEXUM vera senza riscritture (RV-13, RV-14).

## Decisione

Il resto dell'applicazione parla solo con la porta `Nexum::Gateway`. Ci sono due adattatori:
- **simulato**, con le richieste salvate in tabelle `sim_`: dopo un inserimento l'elenco cambia davvero;
- **HTTP**, verso le API di Eggon.

Le stesse [prove di contratto](ADR-004-minitest-tdd-prove-di-contratto.md) girano su entrambi.

Rispetto alla guida di sviluppo cambiano tre punti:
- la fabbrica è `Nexum.gateway(company)`, perché una credenziale vale per una sola azienda (specifiche, 2.1);
- l'email del dipendente si riprende dalla domanda, perché la ricerca non la restituisce (2.3);
- i namespace si registrano in Zeitwerk. Altrimenti Rails cercherebbe `Gateway` e non `Nexum::Gateway` in `app/nexum/gateway.rb`.

## Alternative scartate

- **Risposte finte fisse:** non permettono di provare inserimento, doppioni e cancellazione.
- **Chiamate HTTP sparse nel codice:** ogni modifica di Eggon toccherebbe più parti.

## Conseguenze

- Si passa al servizio vero da configurazione.
- Il simulato va mantenuto, e nella demo va dichiarato (RQ-11).
