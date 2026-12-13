# Domande per Eggon

Da inviare a nome del gruppo. I numeri tra parentesi sono i paragrafi delle specifiche 0.6. In fondo a ogni domanda c'è l'ipotesi su cui si lavora finché non arriva la risposta.

## Urgenti

1. **Ambiente di test.** In che data sarà disponibile? Ci serve prima di metà gennaio.
   *Ipotesi: usiamo la NEXUM simulata e lo dichiariamo nella demo.*
2. **Credenziali e dati di prova.** Potete prepararci:
   - due aziende, per provare che i dati restino separati, di cui una con approvazione automatica;
   - un dipendente con il profilo presenze incompleto;
   - ferie collettive e festività;
   - un modo per approvare e rifiutare le richieste durante le prove?
3. **Approvazione automatica.** Il 25 novembre ci avevate detto che l'approvazione arriva pochi secondi dopo. Le specifiche dicono che la richiesta nasce già approvata (5). Quale vale?
   *Ipotesi: nasce già approvata.*
4. **Ferie di un solo giorno.** Con `all_day: true` l'inizio e la fine coincidono, ma la fine «deve essere successiva all'inizio» (5). Come si invia un giorno solo?
   *Ipotesi: stessa data in entrambi i campi.*
5. **Nota della malattia.** Che cosa deve contenere? Vorremmo evitare che il dipendente scriva dati sanitari in chat.
   *Ipotesi: un testo fisso, senza dettagli.*

## Comportamento delle API

6. **Riepilogo.** In test è simulato e non segue le richieste inserite (4.5). Si può calcolare sulle richieste vere almeno lì?
   *Ipotesi: lo mostriamo dichiarandolo simulato.*
7. **Conteggio dei giorni.** Le ferie dal 10 al 12 dicembre 2026, da giovedì a sabato, sono contate 3 giorni e 24 ore (5). Secondo la 4.4, per chi lavora dal lunedì al venerdì sarebbero 2 giorni e 16 ore. È un refuso?
   *Ipotesi: vale la 4.4.*
8. **Richieste a ore su più giorni.** Sono ammesse? La 4.4 definisce la quantità solo per le richieste nello stesso giorno.
   *Ipotesi: non le inviamo.*
9. **Cancellazione.** Il dipendente può cancellare via API anche richieste già approvate o inserite da un amministratore, senza che gli amministratori ricevano un avviso (6). È voluto?
   *Ipotesi: sì.*
10. **Ricerca per email.** Distingue maiuscole e minuscole (2.3)?
    *Ipotesi: inviamo l'email così com'è registrata.*
11. **Elenco con un solo estremo.** Che cosa succede con `from` senza `to`, o il contrario (4.1)?
    *Ipotesi: li inviamo sempre insieme.*
12. **Ripetizioni.** «Al più tre volte» (8.2) vuol dire tre tentativi in tutto, o il primo più tre?
    *Ipotesi: tre in tutto.*
13. **Profilo incompleto.** Su quali chiamate può arrivare `attendance_profile_incomplete` (8)?
    *Ipotesi: su tutte.*
14. **Richieste a ore in un giorno non lavorativo.** La quantità è la durata dell'intervallo (4.4) o zero, con l'avviso `zero_quantity` (5.2)?
    *Ipotesi: la durata, altrimenti lo straordinario di domenica varrebbe zero.*

## Segnalazione

Nello zip della collection il nome del file «Calendario delle festività» si rovina quando si estrae su Windows. Un nome senza accento risolve.

## Già risolte, da non inviare

- **La nota è facoltativa per gli altri tipi?** Sì: è obbligatoria solo per la malattia (5).
- **Refuso `datetime` nell'esempio di schema (10.5)?** Non c'è: è «date-time» spezzato a fine riga nel PDF. Lo schema consegnato è corretto.
