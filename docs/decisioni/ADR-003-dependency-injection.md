# ADR-003 – Dependency injection dal costruttore, senza contenitore

**Stato:** proposta, da ratificare a verbale. **Data:** 3 dicembre 2026.

## Contesto

I test devono sostituire NEXUM e il modello con versioni finte. Eggon chiede codice semplice da leggere.

## Decisione

Ogni classe riceve le sue dipendenze nel costruttore. Il valore predefinito arriva dalle fabbriche in `config/initializers/`. Il nome di un adattatore concreto compare **solo lì**, e un test lo controlla.

## Alternative scartate

- **Contenitore** (per esempio dry-container): una libreria e un concetto in più, per poche dipendenze.
- **Sostituire metodi globali nei test:** lega i test ai dettagli interni.

## Conseguenze

- Dal costruttore si capisce di che cosa ha bisogno una classe.
- Per cambiare modello o servizio si modifica un solo file.
