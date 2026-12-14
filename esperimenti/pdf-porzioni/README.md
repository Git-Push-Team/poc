# Porzioni dal regolamento in PDF

| | |
| --- | --- |
| **Issue** | [#14](https://github.com/Git-Push-Team/poc/issues/14) |
| **Autori** | Claude Code (script), il gruppo (prova sul regolamento vero) |
| **Stato** | eseguito il 3 dicembre 2026 |
| **Esito** | ✅ riuscito, scelta da confermare in riunione |

## 1. Domanda

Dal PDF del regolamento si ricavano sezioni intere, ognuna con titolo e pagina?

## 2. Criterio di successo

- Tutte le pagine danno testo.
- Ogni sezione è una porzione sola, con titolo e pagina, e nessuna manca.
- Nessuna regola è spezzata: lo conferma chi legge le porzioni stampate.

## 3. Tecnologie

Ruby 3.4.13, `pdf-reader` 2.16.0. Non serve Bedrock.

## 4. Come eseguirlo

Serve Docker avviato. Da questa cartella:

```bash
docker compose run --rm prova     # con il regolamento inventato
```

Per il regolamento vero, copiatelo qui come `regolamento.pdf` (git lo ignora):

```bash
docker compose run --rm prova ruby prova.rb regolamento.pdf
```

## 5. Risultati

**Regolamento vero:** 12 sezioni su 12 in 6 pagine, tutte sotto i 2000 caratteri, comprese quelle a cavallo di due pagine.

**Primo tentativo fallito:** i titoli non cominciano con «Art.», quindi usciva una porzione sola. Ora un titolo è una **riga tutta in grassetto**, e funziona anche con il regolamento inventato.

**Piè di pagina:** le righe uguali in più di metà delle pagine si tolgono, altrimenti finiscono dentro le regole.

**Limiti:** un PDF con i titoli non in grassetto, o scansionato, non si divide. Lo script lo segnala.

## 6. Decisione

Da prendere in riunione. Proposta: una sezione, una porzione. Il regolamento è corto, circa 12 000 caratteri: può stare intero nella richiesta al modello. Le due strade si confrontano nella tappa 7.
