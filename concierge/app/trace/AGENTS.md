# concierge/app/trace/

## Scopo

La traccia: chi ha usato quale strumento, quando e con che esito.

## Specifiche

- Requisiti: RF-15 (traccia delle interazioni), RQ-06 (errori).

## Struttura

- `recorder.rb`: l'unico punto che scrive la traccia. La tabella è `interactions`, il modello `Interaction` sta in `app/models/`.

## Note e decisioni

- Ogni chiamata a uno strumento salva persona, azienda, strumento, esito e durata, anche quando fallisce.
- Degli errori si salvano tipo, codice e `X-Request-Id`, mai il testo: potrebbe contenere un token o dati personali.

## Progresso

- [x] Chiamate agli strumenti (T5)
- [ ] Turni di conversazione, fonti, modello e costi (T7)

## Commenti e aperti

- Nessuno.
