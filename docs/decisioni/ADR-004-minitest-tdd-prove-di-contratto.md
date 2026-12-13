# ADR-004 – Minitest, TDD e prove di contratto

**Stato:** proposta, da ratificare a verbale. **Data:** 3 dicembre 2026.

## Contesto

Il codice è scritto da un agente e verificato da persone. Servono test leggibili, veloci e senza costi. Il Piano di Qualifica chiede copertura di istruzioni (MPC-COV) e rami (MPC-BC).

## Decisione

- **Minitest**, già incluso in Rails.
- **TDD:** test che fallisce, codice minimo, riordino.
- **Prove di contratto:** un solo gruppo di test per porta, eseguito su ogni adattatore.
- I test **non escono in rete**: WebMock blocca ogni chiamata. Le risposte HTTP sono gli esempi di Eggon.
- I corpi inviati si controllano contro gli schemi di Eggon con `json_schemer`.
- **SimpleCov** misura la copertura. È uno strumento nuovo: va ratificato.

## Alternative scartate

- **RSpec:** valido, ma aggiunge una sintassi e una dipendenza.
- **Registrare chiamate vere con VCR:** l'API non esiste ancora, e le registrazioni possono contenere segreti.

## Conseguenze

- La CI non ha bisogno di segreti.
- I test non dicono se il modello risponde bene: lo dicono gli spike e la valutazione (T7), che esegue il gruppo.
