# ADR-005 – pgvector con neighbor

**Stato:** proposta, da ratificare a verbale. **Data:** 3 dicembre 2026.

## Contesto

La strategia RAG cerca le porzioni di regolamento più vicine alla domanda. Servono un archivio di vettori e filtri sicuri per azienda e versione (RF-22).

## Decisione

I vettori stanno in **PostgreSQL** con l'estensione `pgvector`, usata da Rails con la gem `neighbor`. Dimensione proposta: 1024, provata con lo spike `rubyllm-bedrock`.

## Alternative scartate

- **Database vettoriale dedicato:** un servizio in più da avviare e proteggere.
- **Knowledge Bases di Bedrock:** nasconde i passaggi che il PoC deve misurare e lega l'applicazione ad AWS.

## Conseguenze

- Filtri per azienda, stato e somiglianza stanno nella stessa interrogazione.
- Cambiare dimensione richiede una migrazione e il ricalcolo dei vettori.
- Con pochi documenti non serve un indice: la ricerca esatta basta.
