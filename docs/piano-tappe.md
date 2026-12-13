# Piano a tappe del PoC

Approvato il 3 dicembre 2026. Il PoC va congelato tra il 15 e il 20 gennaio 2027; la candidatura RTB è il 25 gennaio.

Il codice lo scrive Claude Code in questa repository, con i test prima del codice. Il gruppo decide, verifica, prova i servizi veri e carica i componenti in `Git-Push-Team/POC`.

Chi fa cosa e quando è nel [piano di lavoro del gruppo](piano-lavoro-gruppo.md). Le scelte tecniche sono in [decisioni](decisioni/), i punti aperti in [domande per Eggon](domande-eggon.md) e [proposte sui requisiti](proposte-requisiti.md).

## Calendario

| Sprint | Tappe | Date |
|---|---|---|
| 3 | Documenti, T0, T1, spike | 4–13 dicembre |
| 4 | T3, T5, T4 | 14–27 dicembre |
| 5 | T6, T7, T2 | 28 dicembre – 10 gennaio |
| 6 | T8 se si decide di farla, poi T9 | 11–18 gennaio, limite il 20 |

L'ordine non segue i numeri. Le abilità MCP (T5) vengono presto perché sono l'obiettivo dello Sprint 4. Il collegamento vero con Eggon (T2) non blocca il percorso completo: si anticipa se Eggon apre l'ambiente di test.

| Tappa | Dipende da |
|---|---|
| T0 Fondamenta | – |
| T1 Porta NEXUM e simulato | T0 |
| T2 Adattatore HTTP di Eggon | T1 |
| T3 Modello ed embedding | T0 |
| T4 Conoscenza | T3, T5 |
| T5 Server MCP | T1, T3 |
| T6 Orchestratore, API e chat | T4, T5 |
| T7 Traccia e valutazione | T6 |
| T8 Operazioni (facoltativa) | T6 |
| T9 Rifinitura e consegna | tutte |

## Regole valide per ogni tappa

**Claude Code** scrive i test, li vede fallire, scrive il codice minimo e riordina, con un commit per ogni passo verde. Alla fine aggiorna le mappe `AGENTS.md`, scrive il resoconto `docs/tappe/tappa-N.md` e si ferma.

**Il gruppo**, a fine tappa:
- il Programmatore legge ed esegue il codice in locale, poi apre la pull request in `POC`;
- il Verificatore prova e approva entro 48 ore (MPC-TV);
- il Responsabile dà il via libera alla tappa successiva.

**Una tappa è finita quando:**
- test e RuboCop sono verdi, e nessun test esce in rete;
- la copertura è almeno 80 % delle istruzioni (MPC-COV) e 70 % dei rami (MPC-BC);
- la sotto-mappa è aggiornata;
- nessun nome di adattatore compare fuori dalle fabbriche (lo controlla un test).

Un test già approvato non si modifica senza dirlo, come indicato da Eggon l'11 novembre.

Le ore nelle tabelle delle issue misurano la dimensione del lavoro. Le **ore umane** sono quelle che il gruppo può registrare con `/ore`.

## T0 – Fondamenta (4–8 dicembre)

**Obiettivo:** applicazione avviabile con un comando e repository pronta per il gruppo. Requisiti: RQ-12, RQ-16, RV-16 (Rails e RubyLLM).

| Issue | Ore | Primi test |
|---|---|---|
| Scheletro Rails 8.1 in `concierge/`, Docker Compose, RuboCop, SimpleCov | 2 | `/up` risponde 200; l'estensione `vector` è attiva; una chiamata in rete nei test solleva un errore |
| Contratto di Eggon in `contratto-api/eggon/` e aiuto `bruno_examples.rb` | 2 | ogni esempio è valido contro il suo schema; l'aiuto trova un esempio per nome |
| GitHub: modelli di issue e di pull request, `ci.yml`, Dependabot | 2 | lo script comune ricava ruolo e stima da una issue compilata |
| Mappe `AGENTS.md`, `CLAUDE.md`, README | 1 | limiti di righe e sezioni fisse rispettati |

- **Prima:** avviare Docker Desktop sul PC di lavoro (Programmatore, 4 dicembre). Ruby non serve: gira tutto nei container.
- **Durante:** ratificare le decisioni e l'uso di SimpleCov in riunione (tutti, entro l'8 dicembre).
- **Dopo:** configurare GitHub in `POC` (Amministratore, entro il 13 dicembre).
- **Ore umane:** Pr 3, Pt 1, Am 3, Ve 1,5, Re 0,5.
- **Rischio:** gli script dei container si rompono con i fine riga di Windows. `.gitattributes` li fissa a `eol=lf`.

## Spike (entro il 13 dicembre, in parallelo a T1)

Claude Code prepara schede e script in `esperimenti/`. **Li esegue il gruppo** con le proprie chiavi e riporta i risultati nella scheda. Ogni spike dura al massimo 4 ore.

| Spike | Domanda |
|---|---|
| `rubyllm-bedrock` | RubyLLM su Bedrock usa insieme strumenti e risposta strutturata? |
| `mcp-rubyllm` | Gli strumenti del server MCP arrivano al modello senza esporre l'identità? |
| `pdf-porzioni` | Dal regolamento vero si ricavano articoli con titolo e pagina? |

- **Da decidere con i risultati:** modello di chat, modello di confronto, modello di embedding. Proposta per gli embedding: vettori da 1024 dimensioni.
- **Ore umane:** Pr 4, Pt 2, Ve 1.

## T1 – Porta NEXUM e simulato (8–13 dicembre)

**Obiettivo:** il Concierge parla con una NEXUM finta che ricorda le richieste. Requisiti: RF-31–RF-39, RF-105, RV-13, RV-14, RQ-06.

| Issue | Ore | Primi test |
|---|---|---|
| Oggetti del dominio ed errori | 2 | malattia a giornata intera e con nota, straordinario mai a giornata intera (RF-45, RF-46); periodo di un solo giorno valido |
| Prove di contratto e letture simulate | 3 | email sconosciuta → `EmployeeNotFound`; nessuna richiesta → elenco vuoto (RF-37); richiesta di un altro → `RequestNotFound` (RF-38) |
| Scritture simulate | 3 | stessa chiave → stessa richiesta; doppione → `Rejected`; impronta cambiata → `PreviewChanged`; cancellazione ripetuta non è un errore |

- **Prima:** confermare i nomi di classi e metodi della porta (Progettista, 8 dicembre).
- **Durante:** approvare le proposte sui requisiti e scrivere i primi 10 casi di valutazione (Analista, entro il 13 dicembre).
- **Dopo:** controllare che ogni test descriva il requisito giusto (Verificatore, 14 dicembre).
- **Ore umane:** Pr 3,5, Pt 2,5, Ve 2,5, An 9.
- **Rischio:** le specifiche sono ancora in bozza. Si segue la lettura più prudente; un cambiamento tocca solo simulato e mappature. **Piano B:** le scritture simulate slittano a prima di T8.

## T3 – Modello ed embedding (14–16 dicembre)

**Obiettivo:** il modello si cambia dalla configurazione. Requisiti: RV-12, RV-17, RP-04.

| Issue | Ore | Primi test |
|---|---|---|
| Porte `Llm::ChatModel` e `Llm::Embedder`, con i finti | 1,5 | il finto risponde nell'ordine previsto e registra le chiamate |
| Adattatori RubyLLM | 2,5 | stesse prove di contratto su finto e adattatore; una risposta registrata porta token e latenza |

- **Prima:** risultati dello spike su Bedrock (Programmatore, 13 dicembre).
- **Dopo:** una prova reale con le chiavi nel file `.env` (Programmatore, 17 dicembre).
- **Ore umane:** Pr 2,5, Pt 1,5, Ve 1,5, Re 0,5.
- **Piano B:** se strumenti e risposta strutturata non convivono, la risposta finale passa da uno strumento `rispondi`.

## T5 – Server MCP, lettura (17–21 dicembre)

**Obiettivo:** abilità di lettura tramite MCP, con identità sicura. Requisiti: RF-02, RF-15, RF-31–RF-39, RF-105, RQ-10, RV-06, RV-15; metriche MPD-AUT e MPD-DAT.

| Issue | Ore | Primi test |
|---|---|---|
| Aziende, utenti e traccia minima | 3 | un errore della porta salva `X-Request-Id`; nessun campo contiene un token |
| Token interno ed endpoint `/mcp` | 3 | token scaduto, alterato o firmato con un'altra chiave → 401 |
| Strumenti `elenca_richieste` e `stato_richiesta` | 3 | gli argomenti che indicano un collega sono ignorati; servizio assente → messaggio leggibile |
| Client MCP verso RubyLLM | 2 | gli strumenti arrivano al modello senza un parametro «dipendente» |

- **Durante:** scegliere due dipendenti e due aziende di prova (Progettista, 18 dicembre).
- **Dopo:** provare ad aggirare l'identità a mano (Verificatore, 22 dicembre).
- **Ore umane:** Pr 5, Pt 2,5, Ve 3,5, Re 0,5.
- **Piano B:** se il client della gem `mcp` non basta, se ne scrive uno minimo con lo stesso protocollo.

## T4 – Conoscenza (22–27 dicembre)

**Obiettivo:** il regolamento diventa porzioni citabili, con due strategie: documento intero e RAG. Requisiti: RF-21–RF-25, RF-71, RF-72, RF-83–RF-85, RF-100, RP-01, RQ-07.

| Issue | Ore | Primi test |
|---|---|---|
| Fonti, versioni e stati | 2 | solo passaggi di stato ammessi; la nuova versione attiva sostituisce la precedente |
| Estrazione e porzioni | 3 | tre articoli → tre porzioni con pagina e titolo |
| Importazione con `fonti:importa` | 3 | PDF di prova → versione attiva; eccezione → stato di errore con il motivo |
| Recupero e due strategie | 3 | mai porzioni di altre aziende o versioni ritirate (RF-22) |

- **Prima:** mettere il regolamento in `contesto/fonti/`, che git ignora, e dire se si può salvare in git (Responsabile, 20 dicembre). Decidere se creare il bucket S3 (Amministratore, 20 dicembre).
- **Dopo:** controllare a campione le porzioni del regolamento vero (Verificatore, 28 dicembre).
- **Ore umane:** Pr 5,5, Pt 2, Ve 3, Am 1, Re 0,5.
- **Piano B:** senza S3 si legge da una cartella; il passaggio a S3 sarà solo configurazione. Se le festività rallentano, il documento intero viene prima della RAG.

## T6 – Orchestratore, API e chat (28 dicembre – 2 gennaio)

**Obiettivo:** percorso completo, dalla domanda in chat alla risposta con le fonti. Requisiti: RF-01, RF-03–RF-05, RF-08–RF-18, RF-20, RF-24, RF-25; metrica MPD-CIT.

| Issue | Ore | Primi test |
|---|---|---|
| Orchestratore e istruzioni | 4 | domanda fuori perimetro → nessuna citazione (RF-18); data e fuso nelle istruzioni |
| Validatore di citazioni | 2 | porzione mai mostrata al modello → scartata e contata; titolo, categoria, versione e pagina presenti (RF-24) |
| Accesso e API JSON | 3 | senza sessione 401; conversazione di un altro 404; dipendente non trovato → niente strumenti |
| Chat minimale | 2 | un messaggio inviato riceve una risposta con le fonti |

- **Durante:** provare la chat con Bedrock e segnalare le risposte sbagliate (Programmatore, 2 gennaio).
- **Dopo:** mostrarla a Eggon al primo incontro utile (Responsabile).
- **Ore umane:** Pr 5,5, Pt 2,5, Ve 3,5, Re 0,5.
- **Limite noto:** la chat minimale è una pagina semplice. Angular (RV-16) arriva con l'MVP e userà le stesse API.
- **Piano B:** la risposta arriva intera, senza comparire parola per parola.

## T7 – Traccia completa e valutazione (3–7 gennaio)

**Obiettivo:** confronto ripetibile tra documento intero e RAG. Requisiti: RF-15, RF-95 (solo dati), RQ-01–RQ-05, RQ-08, RQ-09, RP-02, RP-04; metriche MPD-RIS, MPD-REC, MPD-CAP, MPD-COS.

| Issue | Ore | Primi test |
|---|---|---|
| Fonti e versioni nella traccia | 2 | due citazioni → due fonti con la loro versione |
| Casi e punteggi | 3 | risposta dove era attesa un'astensione → errore in MPD-RIS |
| Comando `valutazione:esegui` e resoconto | 3 | il resoconto somma bene casi e costi |

- **Prima:** almeno 20 casi convalidati (Analista con Eggon, 4 gennaio).
- **Dopo:** eseguire le misure su Bedrock e leggere i risultati (Programmatore e Progettista, 10 gennaio).
- **Ore umane:** Pr 6, Pt 2, Ve 3, An 1,5, Re 0,5.
- **Rischio:** con un regolamento corto il documento intero può vincere. Il resoconto lo dice e confronta anche costo e latenza.

## T2 – Adattatore HTTP di Eggon (7–10 gennaio)

**Obiettivo:** passare alla NEXUM vera cambiando una variabile. Requisiti: RF-53, RF-96, RV-13, RQ-06; metrica MPD-ERR.

| Issue | Ore | Primi test |
|---|---|---|
| Token e trasporto | 3 | 401 → nuovo token del dipendente, poi del sistema; nessun token nei log |
| Ripetizioni ed errori | 2 | si ripete dopo errore di rete, 500, 429 e inserimento in corso; mai dopo 400, 403, 404 e 422 |
| Mappature | 4 | da esempio di Eggon a oggetto del dominio; corpo inviato valido contro lo schema; stesse prove di contratto del simulato |

- **Durante:** chiedere la data dell'ambiente di test a ogni incontro del mercoledì (Responsabile, dal 9 dicembre).
- **Dopo, se l'ambiente c'è:** eseguire le verifiche del capitolo 15 delle specifiche (Programmatore).
- **Ore umane:** Pr 5,5, Pt 2, Ve 3,5, Am 0,5, Re 0,5.
- **Piano B:** la demo usa il simulato e lo dichiara (RQ-11).

## T8 – Operazioni con conferma (facoltativa, 11–14 gennaio)

**Si fa solo se** l'11 gennaio T6 e T7 sono chiuse e restano almeno 9 ore di Programmatore tra T8 e T9. Con il limite di 6 ore a testa per gli esami servono **due persone** in quel ruolo.

Ordine: riepilogo e saldi, poi inserimento, poi cancellazione. Requisiti: RF-35, RF-36, RF-40–RF-54, RF-102–RF-104, RV-07; metriche MPD-CNF e MPD-INJ.

| Issue | Ore | Primi test |
|---|---|---|
| Riepilogo e saldi | 2 | i dati simulati sono dichiarati; 501 → «non disponibile», mai zero |
| Preparazione dell'operazione | 4 | nessuno strumento supera lo stato `da_confermare` |
| Conferma e invio | 4 | chiave salvata prima della chiamata; doppia conferma → una sola richiesta; impronta non valida → `superata` |
| Cancellazione | 2 | richiesta già iniziata → messaggio chiaro |

- **Prima:** decidere se farla (tutti, riunione dell'11 gennaio).
- **Dopo:** provare conferme ripetute e messaggi ostili (Verificatore).
- **Ore umane:** Pr 6, Pt 2, Ve 4, Re 0,5.
- **Piano B:** solo riepilogo e saldi, dichiarati simulati.

## T9 – Rifinitura e consegna (14–18 gennaio)

**Obiettivo:** PoC congelato e materiale per la Technology Baseline. Requisiti: RQ-11–RQ-13.

| Issue | Ore | Primi test |
|---|---|---|
| Installazione da zero | 1 | una copia pulita si avvia e passa i test seguendo solo il README |
| Sintesi dell'architettura e limiti noti | 3 | ogni limite ha il riferimento al requisito o alle specifiche |
| Copione della demo, con parti vere e simulate | 2 | ogni passo del copione si ripete due volte con lo stesso esito |

- **Gruppo, entro il 18 gennaio:** ultime pull request in `POC` (Programmatore), Technology Baseline (Progettista), prova della demo (tutti), approvazione (Responsabile).
- **Ore umane:** Pr 3, Pt 5, Ve 4, Am 3, Re 2, An 0,5.
- **Rischio:** sessione d'esami. Dal 18 gennaio si fanno solo correzioni.

## Ipotesi

1. Le ore sono stime: si correggono dopo T1.
2. L'ok sul materiale di Eggon vale anche per `POC`, che è **pubblica**. Se riguardava solo questa copia privata, va detto prima del primo caricamento.
3. Se cambiano la regione o i modelli di Bedrock, cambia solo la configurazione.
