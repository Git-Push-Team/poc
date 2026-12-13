# ADR-001 – Contratto NEXUM: specifiche di Eggon 0.6

**Stato:** proposta, da ratificare a verbale. **Data:** 3 dicembre 2026.

## Contesto

Il gruppo aveva proposto un proprio contratto per le API (la v3). Eggon ha poi consegnato le sue specifiche, versione 0.6, con una collection Bruno di esempi e schemi JSON. I due contratti non coincidono.

## Decisione

Vale il contratto di Eggon. La collection si copia **identica** in `contratto-api/eggon/` e i test usano i suoi esempi e i suoi schemi. Le sole differenze: si corregge il nome del file «Calendario delle festività», rovinato dallo zip, e si toglie `.DS_Store`.

Nell'API `employee_id` è la matricola. L'identificativo da usare è `id`, che nel Concierge si chiama `employee.id`.

## Alternative scartate

- **La nostra v3:** nessun servizio la realizzerà.
- **Una copia adattata della collection:** a ogni nuova versione di Eggon andrebbe adattata di nuovo.

## Conseguenze

- Le specifiche sono ancora in bozza. Un cambiamento tocca solo le mappature e il simulato ([ADR-002](ADR-002-porte-e-adattatori.md)).
- Alcuni requisiti vanno riscritti: sono nelle [proposte sui requisiti](../proposte-requisiti.md).
- La collection diventa pubblica quando si carica in `POC`.
