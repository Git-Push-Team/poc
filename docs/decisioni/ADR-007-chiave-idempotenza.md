# ADR-007 – Chiave di idempotenza generata alla conferma

**Stato:** proposta, da ratificare a verbale. **Data:** 3 dicembre 2026.

## Contesto

Se la risposta a un inserimento si perde, va ripetuto senza creare due richieste (RF-53). Eggon riconosce la ripetizione da una chiave UUID, valida 24 ore (specifiche, 5.1).

## Decisione

- La chiave nasce **quando la persona conferma** e si salva **prima** della chiamata.
- Ogni tentativo riusa la stessa chiave e lo stesso corpo.
- Con la chiave si invia sempre `preview_digest`, l'impronta del riepilogo confermato (5.5).
- Se nel frattempo i dati sono cambiati (409 `preview_mismatch`), si mostra un riepilogo nuovo. La nuova conferma genera una chiave nuova.
- La **cancellazione non usa la chiave**: ripeterla è già sicuro (6).

## Alternative scartate

- **Chiave nuova a ogni tentativo:** resterebbe solo il controllo dei doppioni esatti.
- **Chiave creata con il riepilogo:** la stessa chiave potrebbe valere per dati poi modificati.

## Conseguenze

- Un doppio clic su «Conferma» crea una sola richiesta.
- Dopo i tentativi falliti non si genera una chiave nuova: si controlla l'elenco e si dice che l'esito non è confermato (8.2).
