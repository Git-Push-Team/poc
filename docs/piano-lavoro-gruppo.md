# Piano di lavoro del gruppo

Dice che cosa deve fare ogni ruolo per il PoC, quante ore servono e quando. Il codice lo scrive Claude Code: qui ci sono solo le **ore delle persone**, cioè lettura, prove, verifica, decisioni e caricamento. Il dettaglio tecnico è nel [piano a tappe](piano-tappe.md).

## Che cosa si può fare subito

Queste attività non dipendono da nessun'altra.

| Ruolo | Ore | Che cosa | Entro |
|---|---|---|---|
| Responsabile | 0,5 | Portare il piano e le [decisioni](decisioni/) in riunione; inviare le [domande a Eggon](domande-eggon.md) | 8 dicembre |
| Amministratore | 1,5 | Configurare GitHub in `POC` ([passi](#configurazione-di-github)) | 8 dicembre |
| Amministratore | 0,5 | Dare l'accesso a Bedrock a chi esegue gli spike, con un limite di spesa | 5 dicembre |
| Analista | 3 | Approvare o correggere le [proposte sui requisiti](proposte-requisiti.md) | 13 dicembre |
| Analista | 6 | Scrivere i primi 10 casi di valutazione dal regolamento | 13 dicembre |
| Progettista | 1 | Leggere il piano e le decisioni, e segnalare che cosa non convince | 8 dicembre |
| Verificatore | 1 | Verificare questi documenti | 8 dicembre |

Un caso di valutazione contiene: la domanda di un dipendente, la risposta attesa e l'articolo che la giustifica. Due o tre casi devono avere come risposta giusta «non lo so».

> **Attenzione alle ore dell'Analista.** Nello Sprint 3 ne restano 18, ma per gli Sprint 4–6 solo **2,67**. Requisiti e primi casi vanno chiusi entro il 13 dicembre. Se il tempo non basta, si correggono solo i cinque requisiti in contrasto.

## Dopo la tappa 0, sempre entro il 13 dicembre

| Ruolo | Ore | Che cosa |
|---|---|---|
| Programmatore | 3 | Avviare il progetto con Docker, leggere il codice e caricarlo in `POC` |
| Programmatore | 4 | Eseguire i tre spike e scrivere i risultati nelle schede |
| Programmatore | 3,5 | Provare la NEXUM simulata (T1) e caricarla in `POC` |
| Progettista | 1 | Rivedere la struttura del progetto |
| Progettista | 2 | Scegliere i modelli in base agli spike |
| Progettista | 2,5 | Confermare i nomi di classi e metodi della porta NEXUM e rivederla |
| Verificatore | 1,5 | Verificare T0 |
| Verificatore | 1 | Verificare gli spike |
| Verificatore | 2,5 | Verificare T1 |
| Amministratore | 1 | Rendere obbligatorio il controllo «Esito CI»; provare `/ore` e il Project su una issue |
| Responsabile | 0,5 | Dare il via libera alla tappa successiva |

## Sprint 4–6: ore per ruolo

I nomi li decidete voi. Membri: biasini, cescobolla, corro, guglielmo, mazzurana, spagnoli. Chi verifica una tappa non può averla caricata.

### Sprint 4 (14–27 dicembre): T3, T5, T4

| Ruolo | Ore | Che cosa | Persona |
|---|---|---|---|
| Responsabile | 1,5 | Via libera alle tre tappe; regolamento e permesso di salvarlo in git | |
| Amministratore | 1 | Decidere e preparare il bucket S3 | |
| Analista | 0 | – | |
| Progettista | 6 | Rivedere modello, server MCP e conoscenza; scegliere dipendenti e aziende di prova | |
| Programmatore | 13 | Provare le tre tappe con Bedrock e caricarle | |
| Verificatore | 8 | Verificare le tre tappe; provare ad aggirare l'identità; controllare le porzioni | |

### Sprint 5 (28 dicembre – 10 gennaio): T6, T7, T2

| Ruolo | Ore | Che cosa | Persona |
|---|---|---|---|
| Responsabile | 1,5 | Via libera alle tre tappe; mostrare la chat a Eggon | |
| Amministratore | 0,5 | Credenziale di Eggon nel file `.env`, se l'ambiente di test c'è | |
| Analista | 1,5 | Portare i casi di valutazione ad almeno 20 e convalidarli con Eggon | |
| Progettista | 6,5 | Rivedere le tre tappe; leggere i risultati della valutazione | |
| Programmatore | 17 | Provare la chat, eseguire le misure, caricare le tre tappe | |
| Verificatore | 10 | Verificare le tre tappe | |

### Sprint 6 (11–24 gennaio): T9

| Ruolo | Ore | Che cosa | Persona |
|---|---|---|---|
| Responsabile | 2 | Approvare il PoC; preparare la candidatura | |
| Amministratore | 3 | Provare l'installazione da zero; controllare la repository | |
| Analista | 0,5 | Controllare che i limiti noti corrispondano ai requisiti | |
| Progettista | 5 | Scrivere la Technology Baseline | |
| Programmatore | 3 | Ultimi caricamenti e prova della demo | |
| Verificatore | 4 | Verificare il PoC e la demo | |

Se l'11 gennaio si decide di fare anche T8 si aggiungono: Responsabile 0,5, Progettista 2, Programmatore 6, Verificatore 4. Con il limite di 6 ore a testa per gli esami servono due Programmatori.

### Le ore bastano?

I conti del gruppo sono **giusti**: li ho rifatti sul Piano di Progetto e coincidono per tutti i ruoli.

| Sprint 4–6 | Re | Am | An | Pt | Pr | Ve | Totale |
|---|---|---|---|---|---|---|---|
| Disponibili | 18 | 19,5 | 2,67 | 24,5 | 42,5 | 32,49 | 139,66 |
| PoC senza T8 | 5 | 4,5 | 2 | 17,5 | 33 | 22 | 84 |
| Restano per i documenti della RTB | 13 | 15 | 0,67 | 7 | 9,5 | 10,49 | 55,66 |
| PoC con T8 | 5,5 | 4,5 | 2 | 19,5 | 39 | 26 | 96,5 |
| In `pianificazione.toml` | 22,5 | 6 | 14 | 20 | 36 | 22 | 120,5 |

**Da correggere:** `pianificazione.toml` ha già ruoli e nomi per gli Sprint 4–6, ma con ore diverse dal Piano di Progetto. Il comando `/ore` e il cruscotto leggono quel file. Il Responsabile lo riallinea con una pull request in `Git-Push-Team/.github`. I punti più lontani:
- **Analista:** ne prevede 14 ore, ne restano 2,67;
- **Verificatore, Sprint 5:** ne prevede 3, ne servono 10;
- **Amministratore:** ne prevede 6 in tutto, il Piano di Progetto 19,5.

## Settimana per settimana

| Settimana | Re | Am | An | Pt | Pr | Ve |
|---|---|---|---|---|---|---|
| 3–6 dicembre | Piano in riunione | Accesso a Bedrock | Requisiti | Legge il piano | Avvia Docker | Verifica i documenti |
| 7–13 dicembre | Domande a Eggon | GitHub in `POC` | 10 casi di valutazione | Porta NEXUM, scelta dei modelli | T0, spike, T1 | T0, spike, T1 |
| 14–20 dicembre | Regolamento | Bucket S3 | – | T3, aziende di prova | T3, T5 | T3 |
| 21–27 dicembre | Via libera | – | – | T5, T4 | T5, T4 | T5 |
| 28 dicembre – 3 gennaio | Via libera | – | Casi fino a 20 | T6 | T6 | T4, T6 |
| 4–10 gennaio | Chat a Eggon | Credenziale di Eggon | Convalida con Eggon | T7, T2, risultati | T7, T2 | T7, T2 |
| 11–17 gennaio | Decisione su T8 | Installazione da zero | Limiti noti | Technology Baseline | Ultimi caricamenti | PoC e demo |
| 18–24 gennaio | **Congelamento**, candidatura | – | – | Correzioni | Correzioni | Ultima verifica |
| 25 gennaio | **Candidatura RTB** | | | | | |

## Caricare un componente in `POC`

Lo fa il Programmatore, quando la tappa è finita e il Responsabile ha dato il via libera.

1. **Issue.** In `Git-Push-Team/POC` aprite una issue con il modello *Attività*. Indicate ruolo e stima: entra da sola nel Project. Segnatevi il numero, per esempio 12.
2. **Collegamento alla copia di lavoro**, solo la prima volta. Con `POC` e `poc-clone` nella stessa cartella, da dentro `POC`:

   ```powershell
   git remote add lavoro ..\poc-clone
   ```

3. **Branch**, con il numero della issue:

   ```powershell
   git fetch lavoro --tags
   ```

   ```powershell
   git switch -c poc/12-porta-nexum origin/main
   ```

4. **Copia dei commit** della tappa. L'intervallo giusto è nella tabella qui sotto:

   ```powershell
   git cherry-pick --no-merges tappa-0..tappa-1
   ```

5. **Test**, seguendo l'`AGENTS.md` della cartella. Poi il caricamento:

   ```powershell
   git push -u origin poc/12-porta-nexum
   ```

6. **Pull request** con `Closes #12` nella descrizione e il Verificatore come revisore.
7. **Verifica.** Il Verificatore esegue i test seguendo l'`AGENTS.md`, legge il codice e approva con *Review changes → Approve*. Poi unisce.
8. **Ore.** Ognuno scrive le sue in un commento: `/ore 2`, oppure `/ore 1,5 verificatore`.

### Ordine di caricamento

| Ordine | Componente | Commit da copiare | Dopo |
|---|---|---|---|
| 1 | Documenti del PoC | `1d35eb8..lavoro/doc/piano-poc` | – |
| 2 | Infrastruttura, contratto di Eggon, GitHub (T0) | `lavoro/doc/piano-poc..tappa-0` | 1 |
| 3 | Porta NEXUM e simulato (T1) | `tappa-0..tappa-1` | 2 |
| 4 | Modello ed embedding (T3) | `tappa-1..tappa-3` | 2 |
| 5 | Server MCP (T5) | `tappa-3..tappa-5` | 3 e 4 |
| 6 | Conoscenza (T4) | `tappa-5..tappa-4` | 4 e 5 |
| 7 | Orchestratore, API e chat (T6) | `tappa-4..tappa-6` | 5 e 6 |
| 8 | Traccia e valutazione (T7) | `tappa-6..tappa-7` | 7 |
| 9 | Adattatore HTTP di Eggon (T2) | `tappa-7..tappa-2` | 3 |
| 10 | Operazioni (T8), se si fa | `tappa-2..tappa-8` | 7 |
| 11 | Rifinitura (T9) | dall'ultima tappa fatta a `tappa-9` | tutti |

Le etichette `tappa-N` le crea Claude Code alla fine di ogni tappa.

**In parallelo** si possono verificare T1 e T3, e T2 insieme a T4, T5 o T6 se viene anticipata. Gli spike non dipendono da niente. Due pull request aperte insieme possono toccare gli stessi file (`Gemfile.lock`, `AGENTS.md`): si unisce la prima, poi si aggiorna la seconda.

> **`POC` è pubblica.** Contratto di Eggon, domande e proposte sui requisiti diventano leggibili da tutti. Prima del primo caricamento il Responsabile controlla che l'ok di Eggon valga anche per questo.

## Configurazione di GitHub

Compito dell'Amministratore, nella repository `Git-Push-Team/POC`. Se un'impostazione è già a posto, si passa alla successiva.

1. **Protezione di `main`.** *Settings → Branches*, oppure *Settings → Rules → Rulesets* se la regola è lì. Sulla regola di `main`:
   - attivare *Require a pull request before merging*, con 1 approvazione;
   - **dopo la pull request della T0**, attivare *Require status checks to pass* e scegliere **Esito CI**. Prima non compare nell'elenco;
   - non rendere obbligatori i controlli *Project* e *Ore*: sulle pull request di Dependabot falliscono sempre.
2. **Etichette.** *Issues → Labels → New label*: `attività`, `bug`, `esperimento`, `riunione`, `dipendenze`. Se un'etichetta manca, il modello di issue non la applica.
3. **Segreti.** *Settings → Secrets and variables → Actions*. Controllare che ci siano la variabile `GESTIONE_APP_ID` e il segreto `GESTIONE_APP_KEY`. Non serve altro: le chiavi di Bedrock e di Eggon restano nei file `.env` di ognuno.
4. **Sicurezza.** *Settings → Advanced Security* (o *Code security*). Attivare *Secret scanning* con *Push protection* e gli avvisi di Dependabot.
5. **Permessi dei workflow.** *Settings → Actions → General → Workflow permissions*: scegliere *Read repository contents and packages permissions*. Poi provare `/ore` su una issue per controllare che funzioni ancora.
6. **Project.** Nel Project «GIT PUSH TEAM», *⋯ → Settings*: controllare che esistano i campi `Ruolo`, `Ore stimate`, `Ore effettive`, `Sprint` e `Status`, scritti così.

Nella repository personale `poc-clone` i workflow *Project* e *Ore* falliscono perché mancano i segreti dell'organizzazione. È normale.
