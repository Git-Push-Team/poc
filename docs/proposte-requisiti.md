# Proposte di modifica ai requisiti

Per l'Analista. Le specifiche di Eggon 0.6 sono arrivate dopo l'analisi dei requisiti e in alcuni punti la contraddicono. Qui c'è un testo pronto per ogni punto: si può approvare, cambiare o rifiutare. La repository dei documenti non è stata toccata.

Se il tempo è poco, bastano i **primi cinque**: senza quelli requisiti e PoC si contraddicono.

## Da correggere

### RF-49 – Esito di un'operazione

- **Oggi:** «Il sistema deve mostrare l'esito effettivo restituito dal servizio: una richiesta inserita risulta sempre in attesa di approvazione; per una cancellazione, il sistema conferma che la richiesta è stata cancellata. Se l'azienda approva in automatico, il sistema avvisa che l'approvazione arriverà a breve e permette di verificarla (UC19).»
- **Proposta:** «Il sistema deve mostrare l'esito effettivo restituito dal servizio: una richiesta inserita risulta in attesa di approvazione oppure, se l'azienda approva in automatico, già approvata. Il riepilogo indica in anticipo in quale stato nascerà la richiesta. Per una cancellazione, il sistema conferma che la richiesta è stata cancellata.»
- **Motivo:** con l'approvazione automatica la richiesta nasce già approvata, e l'anteprima lo annuncia in `status_on_create`.
- **Fonte:** specifiche, cap. 5 e 5.4. Il verbale del 25 novembre dice altro: è la [domanda 3 a Eggon](domande-eggon.md). Conviene aspettare la risposta prima di approvare.

### RF-104 – Sovrapposizioni

- **Oggi:** «Il sistema deve controllare, prima del riepilogo e con l'elenco delle richieste del dipendente, che una nuova richiesta non si sovrapponga a una richiesta in attesa o approvata, e in quel caso segnalarlo.»
- **Proposta:** «Il sistema deve segnalare nel riepilogo le sovrapposizioni con richieste in attesa o approvate indicate dal servizio. Una richiesta identica a una già presente non viene inviata.»
- **Motivo:** le sovrapposizioni le restituisce l'anteprima. NEXUM rifiuta solo il doppione esatto e accetta le sovrapposizioni parziali.
- **Fonte:** specifiche, 5.2 e 5.4.

### RF-54 – Cancellazione

- **Oggi:** «Il sistema deve permettere al dipendente di cancellare una propria richiesta, con riepilogo e conferma. La correzione di una richiesta avviene tramite cancellazione e nuovo inserimento. Quali richieste si possono cancellare lo stabiliscono le regole aziendali (RF-103).»
- **Proposta:** «Il sistema deve permettere al dipendente di cancellare una propria richiesta non ancora iniziata, con riepilogo e conferma. La correzione di una richiesta avviene tramite cancellazione e nuovo inserimento. Se la richiesta è già iniziata o deriva da ferie collettive, il sistema lo comunica e invita a rivolgersi all'amministrazione. Le regole aziendali possono porre altri limiti (RF-103).»
- **Motivo:** questi limiti li impone NEXUM, non le regole aziendali.
- **Fonte:** specifiche, cap. 6.

### RF-103 – Regole aziendali

- **Oggi:** «Il sistema deve verificare, prima del riepilogo, le regole aziendali applicabili, come preavviso minimo, cancellabilità e saldo disponibile, sui documenti di regole dell'azienda; se una regola impedisce l'operazione, non deve inviarla e deve comunicarla al dipendente citandone la fonte.»
- **Proposta:** «Il sistema deve verificare, prima del riepilogo, le regole aziendali applicabili, come preavviso minimo e cancellabilità, sui documenti di regole dell'azienda; se una regola impedisce l'operazione, non deve inviarla e deve comunicarla al dipendente citandone la fonte. Se il saldo non è disponibile o è simulato, il sistema non deve affermare che la richiesta è coperta.»
- **Motivo:** NEXUM non gestisce ancora i saldi, quindi il controllo non si può fare.
- **Fonte:** specifiche, cap. 3 e 5.3.

### RF-53 – Invio interrotto

- **Oggi:** «Dopo un invio interrotto da un errore del servizio o di rete, il sistema deve ripetere in automatico la stessa operazione con la stessa chiave di idempotenza, senza chiedere una nuova conferma e rispettando i tempi indicati dal servizio. Se l'esito resta incerto, lo verifica sui dati e lo comunica al dipendente; l'operazione non viene mai duplicata.»
- **Proposta:** «Dopo un invio interrotto da un errore del servizio o di rete, il sistema deve ripetere in automatico la stessa operazione, senza chiedere una nuova conferma e rispettando i tempi indicati dal servizio. Un inserimento si ripete con la stessa chiave di idempotenza; una cancellazione si ripete senza chiave. Se l'esito resta incerto, lo verifica sui dati e lo comunica al dipendente; l'operazione non viene mai duplicata.»
- **Motivo:** la cancellazione non usa la chiave, e ripeterla è già sicuro.
- **Fonte:** specifiche, 5.1, cap. 6 e 8.2.

## Da precisare

| Codice | Modifica proposta | Motivo | Fonte |
|---|---|---|---|
| RF-45 | Alla fine: «gli straordinari sono sempre a ore **e la malattia sempre a giornate**» | NEXUM rifiuta la malattia a ore | cap. 5 |
| RF-35 | Aggiungere: «Se il saldo è simulato, il sistema lo dichiara; se non è disponibile, lo comunica» | Simulato in test, assente in produzione (501) | cap. 3 |
| RF-34 | «nel fuso orario **della sede di lavoro** del dipendente indicato dal servizio» | Non è il fuso del dispositivo | 4.3 |
| RQ-13 | Aggiungere tra i limiti: «e l'indisponibilità in produzione di saldi e riepilogo» | NEXUM risponde 501 a entrambi | cap. 3 e 4.5 |
| MPD-ERR | Togliere il codice `503` dagli esempi e mettere `500` e `429` | Il 503 non è nel contratto | cap. 8 |

**RF-36 non va cambiato:** è già in linea con le specifiche.

## Casi d'uso collegati

Se si approvano le proposte, vanno allineati anche questi punti dell'analisi dei requisiti:

| Punto | Che cosa non torna più |
|---|---|
| UC20, scenario 6a | Dice che una richiesta sovrapposta non si invia. Vale solo per il doppione esatto |
| UC28, descrizione | Parla della chiave di idempotenza anche per la cancellazione |
| UC29, descrizione | Dice che si possono cancellare le richieste passate |
| Perimetro dell'MVP | «La malattia a ore è da confermare»: ora si sa che non è ammessa |
| UC16, descrizione | Dice che Eggon fornisce il saldo. In produzione per ora non lo fa |
