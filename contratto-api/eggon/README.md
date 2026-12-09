# Collezione Bruno «Nexum Integrations API» — bozza

Collezione delle API di NEXUM per i sistemi di terze parti: `POST /oauth/token` con `client_credentials` e le rotte sotto `/v3/integrations`. È la bozza del pacchetto da consegnare a chi si integra, insieme al documento delle API.

## Stato

- **L'API non è sviluppata.** Nessuna rotta di questa collezione risponde oggi in alcun ambiente; `baseUrl` dell'ambiente `Esempio` è l'indirizzo previsto per l'ambiente di test.
- **Gli esempi sono scritti a mano dal contratto**, non registrati da chiamate vere. Saranno sostituiti dagli esempi registrati quando l'API esisterà.
- **Il contratto descritto è quello della versione 0.6 in bozza** del documento «Specifiche API — Integrazioni di terze parti con NEXUM». Ogni richiesta dichiara nella scheda Docs che cosa è nuovo o cambiato rispetto alla 0.4; negli schemi i campi nuovi portano la dicitura «[Nuovo nella 0.5]» nella descrizione. I dettagli possono ancora cambiare: ogni modifica sarà comunicata.
- **Riepilogo e saldi rispondono con valori simulati** nell'ambiente di test (`simulated: true`) e con 501 in produzione.
- **La collezione non è stata aperta in Bruno.** I file seguono il formato YAML delle collezioni Bruno e sono stati letti con un parser YAML; l'apertura in Bruno e gli script sono da provare.

## Contenuto

| Cartella | Richieste |
| --- | --- |
| `Accesso/` | Token del sistema, Ricerca del dipendente, Token del dipendente |
| `Gestione presenze/` | Riepilogo, Elenco delle richieste, Dettaglio di una richiesta, Anteprima di una richiesta, Inserimento di una richiesta, Eliminazione di una richiesta, Calendario delle festività, Saldi |
| `schemas/` | Uno schema JSON (dialetto 2020-12) per ogni corpo di richiesta, per ogni risposta di successo e per il formato degli errori |
| `environments/` | `Esempio`: indirizzo di base e variabili, senza segreti |

## Uso

1. Scegliere l'ambiente e valorizzare `clientId` e `clientSecret`; i valori segreti restano sul computer di chi usa la collezione.
2. Eseguire nell'ordine «Token del sistema», «Ricerca del dipendente», «Token del dipendente»: gli script salvano `systemToken`, `employeeId`, `employeeToken`.
3. Le richieste di `Gestione presenze/` usano `employeeToken`.

## Schemi

- Gli schemi delle risposte ammettono campi in più e dichiarano obbligatori i campi pubblicati.
- I formati (`date`, `date-time`, `uuid`) vanno verificati: con Ajv serve `ajv-formats`; `date-time` richiede l'offset.
- Lo schema del corpo dell'inserimento descrive la forma; le regole fra campi le verifica il server.
- Gli elenchi di valori sono chiusi negli schemi di questa versione e possono ricevere valori nuovi in una versione successiva della collezione: il client gestisce un valore sconosciuto senza andare in errore.

## Rigenerazione e verifica

Schemi e richieste nascono da `../_collezione/genera.mjs`, che contiene il contratto in una sola struttura e verifica ogni esempio contro il suo schema (68 verifiche, comprese 14 negative). Nella cartella dello script: `npm i ajv@8 ajv-formats@3 yaml@2`, poi `node genera.mjs "<percorso di questa cartella>"`.
