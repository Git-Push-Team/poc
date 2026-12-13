# Tappa 1 – Porta NEXUM e simulato

Conclusa il 3 dicembre 2026. In attesa della verifica del gruppo.

## Che cosa c'è

- **La porta verso NEXUM:** leggere le richieste, fare l'anteprima, inserire, cancellare. Quando arriverà l'ambiente di Eggon si cambierà solo l'adattatore.
- **Una NEXUM finta**, che ricorda le richieste e rifiuta i doppioni come quella vera.
- **Tre esperimenti** pronti in [`esperimenti/`](../../README.md#esperimenti). Li eseguite voi con le vostre chiavi.

68 test verdi, RuboCop senza segnalazioni. Provato anche da una copia pulita della repository.

## Come provarla

Con Docker Desktop avviato, dalla cartella della repository:

1. `docker compose run --rm concierge bin/rails db:seed` carica i dati di esempio.
2. `docker compose run --rm concierge bin/rails nexum:prova` legge le richieste di Mario, ne inserisce una due volte con la stessa chiave e la cancella. Deve comparire «una sola richiesta».
3. `docker compose run --rm concierge bin/rails test` deve finire con `0 failures, 0 errors`.

## Che cosa serve da voi

| Chi | Che cosa | Entro |
|---|---|---|
| Programmatore | Eseguire i tre esperimenti e compilare le schede | 13 dicembre |
| Progettista | Confermare i nomi della porta e scegliere i modelli | 13 dicembre |
| Analista | Approvare le [proposte sui requisiti](../proposte-requisiti.md) e scrivere i primi 10 casi di valutazione | 13 dicembre |
| Verificatore | Verificare le tappe 0 e 1 | 14 dicembre |
| Responsabile | Dare il via libera alla tappa 3 | – |

## Da sapere

- Riepilogo e saldi non ci sono: arrivano con la tappa 8, se si fa.
- Dall'esperimento sul server MCP è già emerso che RubyLLM ha un client adatto: nella tappa 5 non va scritto da zero.

## Dopo

Tappa 3 (modello ed embedding). Serve prima il risultato di `rubyllm-bedrock`.
