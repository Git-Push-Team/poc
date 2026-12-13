# Tappa 0 – Fondamenta

Conclusa il 3 dicembre 2026. In attesa della verifica del gruppo.

## Che cosa c'è

- **Applicazione vuota** in `concierge/`: si avvia con un comando e ha un database pronto per la ricerca nei documenti.
- **Contratto di Eggon** in `contratto-api/eggon/`, copiato identico. I 47 esempi di risposta rispettano tutti gli schemi.
- **GitHub:** modelli di issue e di pull request, controlli automatici, aggiornamenti delle librerie.
- **Mappe** `AGENTS.md`, per chi scrive codice con un agente.

14 test verdi, RuboCop senza segnalazioni. Provato anche da una copia pulita della repository.

## Come provarla

Con Docker Desktop avviato, dalla cartella della repository:

1. `docker compose up`, poi aprire http://localhost:3000/up: la pagina deve essere verde.
2. Da un altro terminale, `docker compose run --rm concierge bin/rails test`: deve finire con `0 failures, 0 errors`.

## Che cosa serve da voi

| Chi | Che cosa | Entro |
|---|---|---|
| Programmatore | Provare l'applicazione e leggere il codice | 8 dicembre |
| Verificatore | Verificare la tappa | 8 dicembre |
| Tutti | Ratificare le [decisioni](../decisioni/), SimpleCov compreso | 8 dicembre |
| Amministratore | Configurare GitHub in `POC` ([passi](../piano-lavoro-gruppo.md#configurazione-di-github)) | 13 dicembre |
| Responsabile | Dare il via libera alla tappa 1 | – |

## Da sapere

- I controlli automatici non sono ancora stati visti girare su GitHub: partono alla prima pull request. Il file è stato controllato con actionlint.
- La guida di sviluppo non è pubblicata, quindi dai modelli di issue si arriva al piano di lavoro e alle Norme, non alla guida.

## Dopo

Tappa 1 (porta NEXUM e simulato) e i tre spike.
