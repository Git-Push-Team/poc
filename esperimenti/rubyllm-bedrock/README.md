# RubyLLM con Bedrock

| | |
| --- | --- |
| **Issue** | [#14](https://github.com/Git-Push-Team/poc/issues/14) |
| **Autori** | Claude Code (script), il gruppo (prove) |
| **Stato** | eseguito il 3 dicembre 2026 |
| **Esito** | ✅ riuscito, scelta dei modelli da prendere in riunione |

## 1. Domanda

Con RubyLLM, un modello su Bedrock può usare uno strumento **e** rispondere in JSON nella stessa conversazione? E gli embedding hanno tutti la stessa dimensione?

## 2. Criterio di successo

- Cinque domande in italiano su cinque: JSON valido, esito giusto, strumento chiamato solo quando serve.
- Venti frasi danno vettori da 1024 numeri, e la domanda sulle ferie somiglia di più alla regola sulle ferie.

## 3. Tecnologie

Ruby 3.4.13, `ruby_llm` 2.2.3, Amazon Bedrock.

## 4. Come eseguirlo

Serve Docker avviato. Da questa cartella:

```bash
cp .env.esempio .env      # poi mettete le vostre chiavi nel file .env
docker compose run --rm prova
```

Per confrontare un altro modello cambiate `MODELLO_CHAT` in `.env` e rieseguite. Gli identificativi sono nella console di Bedrock e devono essere attivi nella vostra regione. Ogni esecuzione costa pochi centesimi.

## 5. Risultati

**Sì: strumenti e risposta JSON funzionano nella stessa conversazione.** Una riga per modello:

| Modello | Domande riuscite | Secondi per domanda | Token in ingresso e in uscita | Note |
| --- | --- | --- | --- | --- |
| `eu.anthropic.claude-opus-5-5` | 5 su 5 | 3,5 in media | 5855 e 754 in tutto | regione `eu-north-1`; circa 0,04 dollari per le cinque domande, secondo i prezzi in RubyLLM |
| `eu.anthropic.claude-haiku-5-5` | 5 su 5 | 2,8 in media | 6064 e 1201 in tutto | stessa regione; circa 0,001 dollari |

**Embedding:** `amazon.titan-embed-text-v2:0`, 20 frasi da 1024 numeri in 8,1 secondi, una chiamata per frase. La regola giusta è risultata la più vicina alla domanda.

**Limiti:** cinque domande facili con un regolamento di una riga: non bastano per dire che i due modelli si equivalgono. La qualità delle risposte si misura nella tappa 7.

**Chiavi:** vengono dal portale di accesso AWS e scadono dopo qualche ora. Serve anche il token di sessione.

## 6. Decisione

Da prendere in riunione: modello di chat, modello di confronto, modello di embedding.
