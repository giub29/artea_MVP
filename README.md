# Artèa: Guida museale intelligente

Artèa è un'applicazione mobile sviluppata nell'ambito del corso di Enterprise Mobile Application Development (EMAD) dell'Università degli Studi di Salerno.

L'applicazione nasce con l'obiettivo di migliorare l'esperienza di visita museale attraverso l'integrazione di tecnologie mobile e intelligenza artificiale, favorendo l'interazione tra visitatori, opere d'arte e curatori.

## Funzionalità

### Area visitatore

- Consultazione del catalogo delle opere.
- Visualizzazione delle immagini e delle informazioni storico-artistiche.
- Consultazione delle descrizioni approvate dal curatore.
- Possibilità di formulare domande sulle opere in linguaggio naturale.
- Generazione di risposte mediante intelligenza artificiale.

### Area curatore

- Accesso protetto tramite PIN.
- Generazione automatica delle descrizioni delle opere.
- Revisione e salvataggio delle descrizioni generate.
- Consultazione dello storico delle domande dei visitatori.
- Inserimento di nuove opere nel catalogo.
- Modifica delle informazioni relative alle opere esistenti.

## Catalogo iniziale

Il catalogo iniziale dell'applicazione comprende tre opere appartenenti a differenti periodi storico-artistici:

| Opera | Artista | Periodo artistico |
|---|---|---|
| Vaso Portland | Autore sconosciuto | Arte romana |
| La Primavera | Sandro Botticelli | Rinascimento |
| Nike di Samotracia | Autore sconosciuto | Arte ellenistica |

Il catalogo è progettato per essere estendibile attraverso le funzionalità riservate al curatore.

## Tecnologie utilizzate

- **Flutter:** sviluppo dell'interfaccia mobile multipiattaforma.
- **Dart:** linguaggio di programmazione del frontend.
- **Supabase:** infrastruttura backend e gestione del database.
- **PostgreSQL:** persistenza dei dati.
- **Supabase Edge Functions:** implementazione della logica applicativa lato server.
- **TypeScript e Deno:** sviluppo ed esecuzione delle Edge Functions.
- **Google Gemini:** generazione delle risposte e delle descrizioni attraverso un modello linguistico.
- **Git e GitHub:** gestione e versionamento del codice sorgente.

## Architettura

Artèa adotta un'architettura client-server che separa l'interfaccia utente dalla logica applicativa e dalla gestione dei dati.

Il frontend, sviluppato in Flutter, gestisce l'interazione con il visitatore e il curatore. Il backend, implementato mediante Supabase, gestisce la persistenza delle informazioni, le operazioni riservate al curatore e l'integrazione con Gemini.

Il modello linguistico viene interrogato attraverso il backend, evitando di esporre direttamente al client le relative chiavi API.

## Database

Il database PostgreSQL è costituito da due tabelle principali:

- `artworks`: contiene le informazioni storico-artistiche, le immagini e le descrizioni delle opere.
- `questions`: contiene le domande formulate dai visitatori, le risposte generate, la lingua e la data di creazione.

Le due tabelle sono associate attraverso una relazione uno-a-molti: a ciascuna opera possono corrispondere più domande.

## Edge Functions

| Funzione | Descrizione |
|---|---|
| `ask_question` | Genera una risposta alla domanda del visitatore e la registra nel database. |
| `generate_description` | Genera una descrizione dell'opera mediante Gemini. |
| `save_description` | Salva la descrizione revisionata dal curatore. |
| `get_questions` | Recupera lo storico delle domande dei visitatori. |
| `add_artwork` | Inserisce una nuova opera nel catalogo. |
| `update_artwork` | Aggiorna le informazioni di un'opera esistente. |

## Sicurezza

La gestione degli accessi al database utilizza le policy di Row Level Security (RLS) e i privilegi associati ai ruoli PostgreSQL.

Le operazioni riservate al curatore vengono autorizzate mediante un PIN verificato lato server.

Le credenziali riservate e le chiavi API sono gestite attraverso le variabili d'ambiente del backend e non devono essere pubblicate nella repository.

Il sistema di autorizzazione tramite PIN rappresenta una soluzione semplificata adottata nell'ambito del progetto didattico.

## Avvio dell'applicazione

Prerequisiti:

- Flutter SDK
- Dart SDK
- Android Studio o un ambiente di sviluppo compatibile
- Un progetto Supabase configurato
- Una chiave API Gemini configurata nel backend

Installazione delle dipendenze:

```bash
flutter pub get
```

Avvio dell'applicazione:

```bash
flutter run
```

## Stato di sviluppo

Le funzionalità di inserimento e modifica delle opere sono implementate e testate lato backend. La relativa integrazione nell'interfaccia del curatore e la gestione delle immagini delle nuove opere sono in fase di sviluppo.

## Contesto accademico

Università degli Studi di Salerno  
Dipartimento di Informatica  
Enterprise Mobile Application Development  
Anno accademico 2026/2027