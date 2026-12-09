# Contratto delle API NEXUM

`eggon/` contiene la collection Bruno e gli schemi JSON consegnati da Eggon, versione 0.6 in bozza. **Non si modificano**: quando arriva una versione nuova si sostituisce tutta la cartella. Rispetto allo zip di Eggon è corretto solo il nome del file «Calendario delle festività» e manca `.DS_Store`.

I test leggono esempi e schemi da qui, con `concierge/test/support/bruno_examples.rb`.

Attenzione ai nomi: nell'API `employee_id` è la matricola. L'identificativo del dipendente è `id`.

Perché si usa questo contratto: [ADR-001](../docs/decisioni/ADR-001-contratto-eggon-0-6.md).
