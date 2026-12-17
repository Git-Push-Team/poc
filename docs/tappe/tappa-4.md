# Tappa 4 – Conoscenza

Issue #29, #30, #31 e #32. In attesa della verifica del gruppo.

## Che cosa c'è

- **Il regolamento diventa porzioni citabili.** Un PDF testuale si divide in sezioni: ognuna va da un titolo in grassetto al successivo, anche su più pagine, e conserva pagina e titolo. Intestazioni e piè di pagina si tolgono.
- **L'importazione avviene in sottofondo.** `fonti:importa` crea una versione in attesa, il worker la elabora e `fonti:elenco` ne mostra lo stato e quante porzioni ha. Un PDF illeggibile o un errore lasciano la versione in errore, con il motivo.
- **Le versioni.** Una nuova versione prende il posto di quella attiva, che resta nello storico con le sue porzioni.
- **La ricerca.** Il modello cerca con lo strumento `cerca_nelle_fonti` e cita le porzioni come `[P12]`. Ogni porzione citata si ricollega a fonte, versione e pagina. Si cerca solo nelle versioni attive dell'azienda di chi scrive.
- **Due strategie,** che si scelgono con `KNOWLEDGE_STRATEGY`:
  - `full`, il regolamento intero, è quella usata se la variabile manca;
  - `rag` dà le 5 porzioni più vicine alla domanda.
- **`fonti:prova`** fa una domanda al modello vero e mostra le porzioni citate.

Tutti i test verdi e RuboCop senza segnalazioni.

## Come provarla

Servono Docker Desktop avviato, la cartella della repository e il file `.env` con le chiavi AWS (vedi `.env.esempio`). Anche l'importazione usa le chiavi, per calcolare i vettori delle porzioni.

1. Mettete il regolamento in `contesto/fonti/`, che git ignora.
2. `docker compose up` avvia l'applicazione e il worker. Lasciatelo acceso e usate un altro terminale.
3. `docker compose run --rm concierge bin/rails db:seed` crea le aziende e gli utenti di prova.
4. `docker compose run --rm concierge bin/rails fonti:importa FILE=../contesto/fonti/regolamento.pdf "TITOLO=Regolamento ferie e permessi" VERSIONE=13-10-2025` mette in coda il regolamento.
5. `docker compose run --rm concierge bin/rails fonti:elenco` deve dire «attiva, 12 porzioni», una per sezione del regolamento.
6. `docker compose run --rm concierge bin/rails fonti:prova` chiede «Quanto preavviso serve per chiedere le ferie?». La risposta deve citare almeno una porzione, e sotto devono comparire fonte, versione e pagina.
7. `docker compose run --rm -e "DOMANDA=Mi spettano i buoni pasto quando lavoro da casa?" concierge bin/rails fonti:prova` deve dire che il regolamento non ne parla e suggerire l'amministrazione.
8. Ripetete i passi 6 e 7 con `-e KNOWLEDGE_STRATEGY=rag`.
9. `docker compose run --rm concierge bin/rails test` deve finire con `0 failures, 0 errors`.

## Che cosa serve da voi

| Chi | Che cosa | Entro |
|---|---|---|
| Responsabile | Mettere il regolamento in `contesto/fonti/` e dire se può stare in git | 20 dicembre |
| Amministratore | Decidere se creare il bucket S3 | 20 dicembre |
| Programmatore | Eseguire i passi 4–8 con il regolamento vero | fine dello Sprint 4 (27 dicembre) |
| Verificatore | Controllare a campione le porzioni del regolamento vero | 28 dicembre |
| Gruppo | Decidere se una versione in errore si può rielaborare (RF-87) e dove sta la categoria da citare (RF-24) | – |
| Responsabile | Dare il via libera alla tappa 6 | – |

## Da sapere

- **Prova dal vivo del 17 dicembre,** con un regolamento inventato di 5 sezioni e il modello vero, con tutte e due le strategie:
  - sul preavviso delle ferie la risposta cita la porzione giusta e non suggerisce l'amministrazione;
  - sui buoni pasto dice che il regolamento non ne parla e suggerisce l'amministrazione;
  - una volta ha riportato regole vicine senza citarle;
  - con un documento intitolato «di prova» suggeriva comunque di verificare con l'amministrazione.
  
  Il confronto vero, sul regolamento di Eggon, si fa in T7.
- **Chiavi scadute:** con le chiavi scadute l'importazione è finita in errore con il motivo, come previsto.
- **Aggiunto rispetto al piano:** `fonti:elenco`, per vedere stato, motivo degli errori e numero di porzioni (RF-71, RF-83, RQ-07).
- **I vettori si calcolano a ogni importazione,** anche con `full`. Così si cambia strategia senza importare di nuovo, ma senza chiavi valide la versione va in errore.
- **Le regole di risposta stanno nella descrizione di `cerca_nelle_fonti`:** citare le porzioni, dire quando il regolamento non ne parla e solo allora suggerire l'amministrazione. Valgono anche per l'orchestratore di T6.
- **Il documento caricato** resta allegato alla versione, in `concierge/storage/`, che ora git ignora davvero. Passare a S3 è solo configurazione.
- **Ancora da correggere:** anche `config/master.key` e `public/assets/` sono ignorati solo nella radice. Nel PoC non c'è un `master.key`.

## Dopo

Tappa 6 (orchestratore, API e chat).
