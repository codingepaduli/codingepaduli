---
type: "javascript"
title: "JavaScript Lez. 06 - Approfondimento - Orari e date"
description: "Descrizione degli orari, delle date, dell'internazionalizzazione, delle operazioni possibili per la manipolazione"
date: 2025-03-10
publishdate: 2025-03-10
categories: ["coding", "web", "javascript"]
keywords: ["coding", "web", "javascript"]
draft: false
toc: false
summary: "Orari e date"
weight: 8930

references:
    -   title: "L'oggetto Date"
        disableNextLineWorkaround: <!-- markdown-link-check-disable-next-line -->
        link: "https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Global_Objects/Date"
        description: "Documentazione dell'oggetto Date, che rappresenta un singolo momento nel tempo in un formato indipendente dalla piattaforma. Proprietà e metodi disponibili"
    -   title: "L'oggetto Temporal"
        disableNextLineWorkaround: <!-- markdown-link-check-disable-next-line -->
        link: "https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Global_Objects/Temporal"
        description: "Documentazione dell'oggetto Temporal, che semplifica, corregge e modernizza la gestione delle date e dell'ora. Proprietà e metodi disponibili"
---

# Data e ora

Per essere universalmente comprensibili, date ed orari devono essere rappresentati secondo le regole dello standard internazionale
[ISO-8601-2019 Information interchange - Representation of dates and times](https://www.iso.org/obp/ui#iso:std:iso:8601:-1:ed-1:v1:en) del 2019, che aggiorna la versione precedenti dello standard [ISO 8601 Information interchange - Representation of dates and times](https://it.wikipedia.org/wiki/ISO_8601) del 2004.

In particolare sui protocolli internet le rappresentazioni di date ed orari sono ulteriormente ristrette dalla specifica [RFC 9557 del 2024](https://www.rfc-editor.org/rfc/rfc9557.pdf) che estende la [RFC 3339 del 2004](https://datatracker.ietf.org/doc/html/rfc3339). Queste specifiche escludono la rappresentazione di formati settimanali o con date ordinali.

Lo standard internazionale definisce il seguente formato in cui scrivere date e orari: ``YYYY``-``MM``-``DD``T``hh``:``mm``:``ss``.``KKK`` ``timezone``, come nel seguente esempio:

```plaintext
2022-07-08T00:14:07Z[Europe/London]
2022-07-08T00:14:07+03.30[Europe/London]
```

Definisce inoltre i periodo con i formati ``PyYmMdDThHmMsS``, ```dataInizio/Pperiodo``` e ``dataInizio/dataFine`` come nel seguente esempio:

```plaintext
P4Y3M2DT1H1M
2022-07-08T00:14:07Z[Europe/London]/P4Y3M
2022-07-08T00:14:07Z[Europe/London]/2023-09-08[Europe/London]
```

Per maggiori informazioni si rimanda al capitolo sulle etichette di HTML, alle specifiche del W3C ed agli standard sopra menzionati.

Le date e gli orari in JavaScript sono implementati utilizzando fino a qualche anno fa l'oggetto ``Date``, mentre da qualche anno si utilizza l'oggetto ``Temporal``, entrambi gli oggetti rappresentano un singolo momento nel tempo in un formato indipendente dalla piattaforma.

L'oggetto ``Date`` basa su delle specifiche di più di 30 anni fa, per cui sono emersi alcuni problemi nell'utilizzare questo oggetto:

- supporta solo l'ora locale dell'utente e l'orario UTC;
- non supporta il fuso orario;
- la conversione da stringa a data/ora è inaffidabile e può portare a degli errori difficili da rintracciare;
- i calcoli in cui è coinvolta l'ora legale (DST) e i cambiamenti del calendario storico non sono calcoli affidabili.

L'oggetto ``Temporal`` modernizza e semplifica la gestione delle date, degli orari, dei fusi orari e delle nonostante le quasi 300 pagine di documentazione che stanno ad indicare quanto il concetto della data e dell'ora sia importante nella nostra società. Permette di:

- rappresentare un'ora senza informazioni sulla data e sul fuso orario, utilizzando l'oggetto ``Temporal.PlainDate``;
- rappresentare una data senza informazioni sull'ora e sul fuso orario, utilizzando l'oggetto ``Temporal.PlainTime``;
- rappresentare data e ora senza informazioni sul fuso orario, utilizzando l'oggetto ``Temporal.PlainDateTime``;
- rappresentare un mese dell'anno, senza informazioni sul giorno, sull'ora e sul fuso orario, utilizzando l'oggetto ``Temporal.PlainYearMonth``;
- rappresentare un giorno del mese, senza informazioni sull'anno, sull'ora e sul fuso orario, utilizzando l'oggetto ``Temporal.PlainMonthDay``;
- rappresentare data e ora con informazioni sul fuso orario, utilizzando l'oggetto ``Temporal.ZonedDateTime``;
- rappresentare una durata di tempo (ad esempio, giorni, ore, minuti), utilizzando l'oggetto ``Temporal.Duration``;
- rappresentare un punto specifico nel tempo, espresso in millisecondi dall'epoca Unix (1 gennaio 1970) utilizzando l'oggetto ``Temporal.Instant``.

## Il problema della mancanza del fuso orario

Il problema della rappresentazione dell'orario senza indicare la zona non permette di contestualizzare l'evento accaduto. Ad esempio:

A Sydney un utente ha notifica di un acquisto alle 12.00 del 16 agosto 2024. La banca salva il pagamento in questo formato: ``2024-08-16T12:00:00+10:00``. Il +10:00 indica che, in quel momento, Sydney è 10 ore avanti rispetto all’UTC. Lo stesso orario può essere rappresentato in UTC con ``1723759200000``.

L'utente a Sydney visualizza il pagamento e l'orario dell'acquisto è indicato con ``16 agosto 2024 ore 12.00``.

L'utente vuole bloccare il pagamento e contatta la banca. Ma il direttore della banca non vede nessun pagamento effettuato nell'orario indicato dall'utente. Ne vede uno effettuato il ``16 agosto 2024 ore 4.00``.

L'utente, confuso, si collega tramite VPN al suo pc aziendale a Madrid, qui sono le ore ``04:00 del 16 agosto``. La notifica sul pc aziendale indica un acquisto effettuato il ``16 agosto 2024 ore 4.00``.

Quando è stato effettuato l'acquisto?

Contattati gli sviluppatori del sistema informatico, a seguito di un confronto tra il direttore e l'utente, si comprende che l'orario del pagamento salvato sul sistema ``2024-08-16T12:00:00+10:00`` è riferito a Sydney, che si trova al fuso orario ``UTC+10``, mentre a Madrid, che si trova al fuso orario ``UTC+2`` il pagamento viene visualizzato con le otto ore di differenza, per cui le ``12.00`` di Sydney sono le ``4.00`` di Madrid.

Ciò significa che dato un evento salvato su un server aziendale, nessuno può sapere se l'evento è avvenuto a Sydney (``UTC+10``), a Madrid (``UTC+2``) o in quale altra parte del mondo, e questo può essere un problema nelle comunicazioni.

## Utilizzo dell'oggetto ``Date``

E' possibile creare una variabile a cui assegnare un momento temporale utilizzando l'oggetto ``Date``. Possiamo indicare in formato stringa il momento temporale desiderato, se non indichiamo nulla viene assegnata la data, l'ora  ed il fuso orario attuale:

```javascript
const date2 = new Date();
const date1 = new Date('1995-12-17T03:24:00+01:00');
```

### Conversione in una rappresentazione ISO-8601-2019

La funzione progettata per convertire la data in una rappresentazione testuale ISO-8601-2019 è ``toISOString()``, la cui firma è la seguente:

```plaintext
Syntax: Date.toISOString()

Returns:
    String: the ISO-8601 representation of the date
```

Un esempio d'uso è il seguente:

```javascript
let date = new Date('2022-11-02T13:02:00+00:00');
let orario1 = date.toISOString); // 2022-11-02T13:02:00Z
```

### Conversione in una rappresentazione testuale localizzata

La funzione progettata per convertire la data in una rappresentazione testuale localizzata è ``toLocaleString``, la cui firma è la seguente:

```plaintext
Syntax: Date.toLocaleString([locales[, options]])

Parameters:
    locales    String | Array: a string with a BCP 47 language tag or an array of such strings
    options    Object (optional): an object that can specify formatting options

Returns:
    String: the locale-specific string representation of the date
```

Il parametro formale ``locales`` è opzionale e rappresenta il codice IETF (il codice di lingua ed il codice del paese) da utilizzare per indicare le usanze locali di scrittura delle date.
Il parametro formale ``options`` è opzionale e rappresenta le opzioni di formattazione.

Il valore restituito è la rappresentazione in stringa specifica per le usanze locali di scrittura delle data. Può essere salvato in una variabile.

Di seguito alcuni esempi che, utilizzando il parametro ``locales``, convertono la data in una stringa secondo le usanze Americane e secondo quelle della Gran Bretagna, :

```javascript
let date = new Date('2022-11-02T13:02:00+00:00');
let orario1 = date.toLocaleString('en-US'); // 02/11/2022,  1:02:00 PM
let orario2 = date.toLocaleString('en-GB'); // 11/02/2022, 13:02:00
```

Le proprietà ``dateStyle`` e ``timeStyle`` del parametro ``options`` indicano rispettivamente il formato della data e dell'ora, non necessariamente devono essere inserite entrambe, possono assumere uno dei seguenti valori:

- ``full`` indica tutti i dati in formato testuale completo, ad esempio ``giovedì 11 aprile 2024 alle ore 19:20:42 Tempo coordinato universale``;
- ``long`` indica tutti i dati in formato testuale abbreviato, ad esempio ``11 aprile 2024 alle ore 19:21:18 UTC``;
- ``medium`` indica tutti i dati in formato numerico, ad esempio ``11 apr 2024, 19:21:18``;
- ``short`` indica tutti i dati in formato numerico ridotto, ad esempio ``11/04/24, 19:21``.

Un esempio è il seguente:

```javascript
let date = new Date('2022-11-02T13:02:00+00:00');
let orario1 = date.toLocaleString('en-US'); // 02/11/2022,  1:02:00 PM
let orario2 = date.toLocaleString('it-IT', {
  'dateStyle': 'long',
  'timeStyle': 'long'
}); // 11 novembre 2024 alle ore 13:02:00 UTC

let orario3 = new Date().toLocaleString('it-IT', {
  'dateStyle': 'full', 
  'timeStyle': 'full'
}); // giovedì 13 marzo 2025 alle ore 08:32:58 Ora del meridiano di Greenwich
```

Se si vuole specificare il formato per una specifica parte della data e dell'orario, si possono utilizzare le seguenti proprietà del parametro ``options``:

- ``day``, ``month``, ``year``, ``hour``, ``minute``, ``second`` permettono di visualizzare il campo numerico nel formato seguente:
  - ``numeric`` a una o due cifre;
  - ``2-digit`` sempre a due cifre (ad esempio ``03``).

- ``fractionalSecondDigits`` permette di visualizzare il numero di millisecondi nei seguenti formati:
  - ``1``: una sola cifra;
  - ``2``: due cifre;
  - ``3``: tre cifre;

- ``hour12`` visualizza l'ora nel formato a 12 o 24 ore:
  - ``true``: con 12 ore e indicatori AM e PM;
  - ``false``: con 24 cifre;

- ``weekday``, ``era``, ``month``, ``dayPeriod`` e ``timeZoneName`` permettono di visualizzare il nome del campo in uno dei seguenti formati:
  - ``long`` nome completo del campo;
  - ``short`` nome abbreviato del campo;
  - ``narrow`` iniziale del nome del campo;

Ad esempio, per specificare data e ora con le informazioni ``aprile 2024 dopo Cristo sabato alle ore 14:35:50,777`` è necessario specificare le seguenti proprietà:

```javascript
console.log(new Date().toLocaleString('it-IT', {
  'era': 'long',
  'year': 'numeric',
  'month': 'long',
  'weekday': 'long',
  'hour': 'numeric',
  'minute': 'numeric',
  'second': 'numeric',
  'fractionalSecondDigits': '3',
  'hour12': false
}));
```

### Accesso e modifica dei campi

I metodi che permettono di accedere ad uno specifico campo della data sono:

1. ``getFullYear()``: Restituisce l'anno della data;
2. ``getMonth()``: Restituisce il mese della data (0-11);
3. ``getDate()``: Restituisce il giorno del mese della data (1-31);
4. ``getDay()``: Restituisce il giorno della settimana della data (0-6, dove 0 è Domenica e 6 è Sabato);
5. ``getHours()``: Restituisce l'ora della data (0-23);
6. ``getMinutes()``: Restituisce i minuti della data (0-59);
7. ``getSeconds()``: Restituisce i secondi della data (0-59);
8. ``getMilliseconds()``: Restituisce i millisecondi della data (0-999);
9. ``getTimezoneOffset()``: Restituisce il fuso orario in minuti.

Un esempio d'uso è il seguente:

```javascript
let date = new Date('2023-03-15T10:30:45.000+01:00');

// Utilizziamo i metodi getter per ottenere informazioni sulla data
let year = date.getFullYear();   // Ottiene l'anno (2023)
let month = date.getMonth();     // Ottiene il mese (2 per marzo, 0-based)
let day = date.getDate();        // Ottiene il giorno del mese (15)
let dayOfWeek = date.getDay();   // Ottiene il giorno della settimana (3 per mercoledì, 0-based)
let hours = date.getHours();     // Ottiene le ore (10)
let minutes = date.getMinutes(); // Ottiene i minuti (30)
let seconds = date.getSeconds(); // Ottiene i secondi (45)
let milliseconds = date.getMilliseconds(); // Ottiene i millisecondi (0)
let timezoneOffset = date.getTimezoneOffset(); // Ottiene il fuso orario in minuti (60)
```

I metodi che permettono di impostare uno specifico campo della data sono:

1. ``setFullYear(year)``: Imposta l'anno della data;
2. ``setMonth(month)``: Imposta il mese della data (0 per gennaio, 1 per febbraio, ecc.);
3. ``setDate(day)``: Imposta il giorno del mese della data;
4. ``setHours(hours)``: Imposta le ore della data (0-23);
5. ``setMinutes(minutes)``: Imposta i minuti della data (0-59);
6. ``setSeconds(seconds)``: Imposta i secondi della data (0-59);
7. ``setMilliseconds(milliseconds)``: Imposta i millisecondi della data (0-999).

Un esempio d'uso è il seguente:

```javascript
date.setFullYear(2024);    // Imposta l'anno a 2024
date.setMonth(5);          // Imposta il mese a giugno (5, 0-based)
date.setDate(20);          // Imposta il giorno del mese a 20
date.setHours(15);         // Imposta le ore a 15 (3 PM)
date.setMinutes(45);       // Imposta i minuti a 45
date.setSeconds(30);       // Imposta i secondi a 30
date.setMilliseconds(500); // Imposta i millisecondi a 500
```

### Sommare o sottrarre periodi di tempo

La classe ``Date`` non fornisce metodi specifici per sommare o sottrarre periodi di tempo direttamente, ma la modifica di una proprietà comporta l'aggiornando a cascata di tutte le altre proprietà, permettendo quindi la somma o la sottrazione di periodi da una data. Ad esempio:

- quando si sommano o si sottraggono mesi, è gestito automaticamente il passaggio tra gli anni. Ad esempio, se si somma un mese a dicembre, il mese diventerà gennaio dell'anno successivo, e viceversa;
- quando si sommano o si sottraggono giorni, è gestito automaticamente il passaggio tra i mesi e gli anni;

Un esempio di somma e sottrazione dei periodi di tempo è il seguente:

```javascript
let date = new Date('2023-03-15T10:30:45.000+01:00');
// sommo 12 ore, 20 giorni, 11 mesi ed 1 anno 
date.setHours(date.getHours() + 12);
date.setDate(date.getDate() + 20);
date.setMonth(date.getMonth() + 11);
date.setFullYear(date.getFullYear() + 1);
// output 04/03/2025, 21:30:45
```

<!-- Esempio completo: /static/coding/web/JavaScript/dateTime.js -->

## Utilizzo dell'oggetto ``Temporal``

E' possibile creare una variabile a cui assegnare un momento temporale utilizzando le varie specializzazioni dell'oggetto ``Temporal``, che sono:

- ``Temporal.PlainDate``: rappresenta una data senza informazioni sull'orario e sul fuso orario;
- ``Temporal.PlainTime``: rappresenta un'orario senza informazioni sulla data e sul fuso orario;
- ``Temporal.PlainDateTime``: rappresenta data e ora senza informazioni sul fuso orario;
- ``Temporal.PlainYearMonth``: rappresenta un mese dell'anno, senza informazioni sul giorno, sull'ora e sul fuso orario;
- ``Temporal.PlainMonthDay``: rappresenta un giorno del mese, senza informazioni sull'anno, sull'ora e sul fuso orario;
- ``Temporal.ZonedDateTime``: rappresenta data e ora con informazioni sul fuso orario;
- ``Temporal.Duration``: rappresenta una durata di tempo (ad esempio, giorni, ore, minuti);
- ``Temporal.Instant``: rappresenta un punto specifico nel tempo, espresso in millisecondi dall'epoca Unix (1 gennaio 1970);

Inoltre è disponibile un oggetto ``Temporal.Now`` per riferirsi all'attuale istante di tempo (data, ora e fuso orario).

Tutte le specializzazioni dell'oggetto ``Temporal`` ereditano gli stessi metodi:

- ``from()``: Crea un'istanza di Temporal da una stringa o un oggetto;
- ``add()``: Aggiunge un periodo di tempo;
- ``subtract()``: Sottrae un periodo di tempo;
- ``toString()``: Restituisce una rappresentazione di tipo stringa;
- ``toLocaleString()``: Restituisce una rappresentazione di tipo stringa;
- ``equals()``: Confronta due date e ore per verificare se sono uguali.

Ogni specializzazione contiene inoltre proprietà e metodi specifici per gestire la specifica informazione. Andiamo a vedere nel dettaglio i metodi disponibili.

### Creazione del momento temporale attuale

Per accedere all'attuale momento temporale, si usa l'oggetto ``Temporal.Now`` che può essere poi convertito in una delle specializzazioni seguenti, a seconda delle informazioni che si necessita:

- ``Temporal.Now.instant()``: Restituisce il tempo corrente come ``Temporal.Instant``.
- ``Temporal.Now.plainDateISO()``: Restituisce la data corrente come ``Temporal.PlainDate``, nel calendario ISO 8601 e nel fuso orario specificato.
- ``Temporal.Now.plainDateTimeISO()``: Restituisce la data e l'ora corrente come ``Temporal.PlainDateTime``, nel calendario ISO 8601 e nel fuso orario specificato.
- ``Temporal.Now.plainTimeISO()``: Restituisce il tempo corrente come ``Temporal.PlainTime``, nel fuso orario specificato.
- ``Temporal.Now.timeZoneId()``: Restituisce un identificatore del fuso orario che rappresenta il fuso orario corrente del sistema.
- ``Temporal.Now.zonedDateTimeISO()``: Restituisce la data e l'ora corrente come ``Temporal.ZonedDateTime``, nel calendario ISO 8601 e nel fuso orario specificato.

Vediamo degli esempi d'uso:

```javascript
let istantanea = Temporal.Now.instant();
let istantaneaString = istantanea.toString();
console.log("Rappresentazione Istant as ZonedDateTime: " + istantaneaString);

let dataCorrente = Temporal.Now.plainDateISO();
let dataCorrenteString = dataCorrente.toString();
console.log("Rappresentazione PlainDate: " + dataCorrenteString);

let dataOraCorrente = Temporal.Now.plainDateTimeISO();
let dataOraCorrenteString = dataOraCorrente.toString();
console.log("Rappresentazione PlainDateTime: " + dataOraCorrenteString);

let tempoCorrente = Temporal.Now.plainTimeISO();
let tempoCorrenteString = tempoCorrente.toString();
console.log("Rappresentazione PlainTime: " + tempoCorrenteString);

let fusoOrario = Temporal.Now.timeZoneId();
console.log("Rappresentazione timeZoneId: " + fusoOrario);

let dataOraFuso = Temporal.Now.zonedDateTimeISO();
let dataOraFusoString = dataOraFuso.toString();
console.log("Rappresentazione ZonedDateTime: " + dataOraFusoString);
```

Nello specifico, gli oggetti di tipo ``Temporal.Instant`` hanno la proprietà ``epochMilliseconds`` che indica il numero di millisecondi trascorsi dal'orario UTC. Si può visualizzare il valore di questa proprietà come nel seguente esempio:

```javascript
let istantaneaString = istantanea.toString();
console.log("Rappresentazione Istant in millisecondi: " + istantanea.epochMilliseconds);
```

### Creazione di un momento temporale

La funzione progettata per eseguire la creazione di una qualsiasi istanza di ``Temporal`` a partire da una data o un ora indicata è ``from()``, la cui firma è la seguente:

```plaintext
Syntax: Temporal.from(item)

Parameters:
    item    String | Object: a string representation of a date and time or an object with date and time properties

Returns:
    Temporal: an instance of Temporal representing the specified date and time
```

Il parametro formale ``item`` è una stringa indicante la rappresentazione, come previsto dallo standard ISO, del momento temporale da creare.
In alternativa, il parametro formale ``item`` può essere un oggetto con proprietà che definiscono la data e l'ora (che sono ``year``, ``month``, ``day``, ``hour``, ``minute``, ``second``, e ``millisecond``).

Il valore restituito è un'istanza di ``Temporal`` che rappresenta l'oggetto' specificate. Può essere salvato in una variabile.

Al parametro formale ``item`` dobbiamo quindi sostituire la stringa che rappresenta l'informazione desiderata, ovvero quella solo con la data o quella solo con l'ora, ad esempio.

Nel seguente esempio creiamo le varie istanze di Temporal invocando il metodo ``from`` e passando come valore del parametro ``item`` la stringa che rappresenta, secondo lo standard ISO, l'informazione desiderata:

```javascript
let date = Temporal.PlainDate.from('2023-10-01');
let time = Temporal.PlainTime.from('14:30:00');
let dateTime = Temporal.PlainDateTime.from('2023-10-01T14:30:00');
let yearMonth = Temporal.PlainYearMonth.from('2023-10');
let monthDay = Temporal.PlainMonthDay.from('02-29');
let zonedDateTime = Temporal.ZonedDateTime.from('2023-10-01T14:30:00[Europe/Rome]');
let instantNow = Temporal.Instant.from('2023-10-01T14:30:00Z');

console.log("Rappresentazione PlainDate: " + date.toString())
console.log("Rappresentazione PlainTime: " + time.toString())
console.log("Rappresentazione PlainDateTime: " + dateTime.toString())
console.log("Rappresentazione PlainYearMonth: " + yearMonth.toString())
console.log("Rappresentazione PlainMonthDay: " + monthDay.toString())
console.log("Rappresentazione ZonedDateTime: " + zonedDateTime.toString())
console.log("Rappresentazione Instant: " + instantNow.toString())
```

In alternativa, possiamo creare il parametro formale ``item`` come oggetto con le proprietà ed i valori necessari, invocando la funzione nel seguente modo:

```javascript
let item1 = { year: 2023, month: 3, day: 15, hour: 10, minute: 30, second: 45 }
let dataOraOggetto = Temporal.PlainDateTime.from(item1);
console.log("Rappresentazione PlainDateTime: " + dataOraOggetto.toString())

let item2 = { year: 2023, month: 3, day: 15 }
let dataOggetto = Temporal.PlainDate.from(item2);
console.log("Rappresentazione PlainDate: " + dataOggetto.toString())
```

Nello specifico, è possibile creare un oggetto ``Temporal.Instant`` utilizzando il metodo ``fromEpochMilliseconds`` che prende come parametro il numero di millisecondi trascorsi dal'orario UTC, come nel seguente esempio:

```javascript
let instantNowMillis = Temporal.Instant.fromEpochMilliseconds(1696170600000);
console.log("Rappresentazione Instant: " + instantNowMillis..toString());
```

### Creazione di un periodo

La creazione di un periodo può essere realizzata invocando il metodo ``from`` e passando come valore del parametro ``item`` la stringa che rappresenta, secondo lo standard ISO, il periodo, come nel seguente esempio:

```javascript
const duration1 = Temporal.Duration.from("P1Y");
const duration2 = Temporal.Duration.from({ years: 1 });
let duration3 = Temporal.Duration.from("P2DT3H15M");
console.log("Rappresentazione Duration 1: " + duration1.toString());
console.log("Rappresentazione Duration 2: " + duration2.toString());
console.log("Rappresentazione Duration 3: " + duration3.toString());
```

#### Aggiunta o sottrazione di un momento temporale

La funzione progettata per eseguire l'aggiunta di un periodo di tempo a un'istanza di ``Temporal`` è ``add()``, la cui firma è la seguente:

```plaintext
Syntax: Temporal.add(temporalDuration)

Parameters:
    temporalDuration    Temporal.Duration: un'istanza di Duration che rappresenta il periodo di tempo da aggiungere

Returns:
    Temporal: un'istanza di Temporal che rappresenta il momento temporale risultante
```

Il parametro formale ``temporalDuration`` rappresenta un'istanza di `Temporal.Duration` che specifica il periodo di tempo da aggiungere, come giorni, mesi, anni, ore, minuti, secondi, e millisecondi.

Il valore restituito è un'istanza di ``Temporal`` che rappresenta il momento temporale risultante dopo l'aggiunta del periodo specificato. Può essere salvato in una variabile.

Ecco un esempio di utilizzo del metodo ``add()`` per aggiungere 5 giorni e 2 ore:

```javascript
let dataOra = Temporal.PlainDateTime.from("2023-03-15T10:30:45");
let durationD = Temporal.Duration.from("P5DT2H");
let nuovaDataOra = dataOra.add(durationD);
console.log("Aggiunta periodo: " + nuovaDataOra.toString());
```

La funzione progettata per eseguire la sottrazione di un periodo di tempo da un'istanza di ``Temporal`` è ``subtract()``, la cui firma è la seguente:

```plaintext
Syntax: Temporal.subtract(temporalDuration)

Parameters:
    temporalDuration    Temporal.Duration: un'istanza di Duration che rappresenta il periodo di tempo da sottrarre

Returns:
    Temporal.PlainDateTime: un'istanza di Temporal che rappresenta il momento temporale risultante dopo la sottrazione
```

Il parametro formale ``temporalDuration`` rappresenta un'istanza di `Temporal.Duration` che specifica il periodo di tempo da sottrarre, come giorni, mesi, anni, ore, minuti, secondi, e millisecondi.

Il valore restituito è un'istanza di ``Temporal`` che rappresenta il momento temporale risultante dopo la sottrazione del periodo specificato. Può essere salvato in una variabile.

Ecco un esempio di utilizzo del metodo ``subtract()`` per sottrarre 3 giorni ed 1 ora:

```javascript
let dataOra = Temporal.PlainDateTime.from("2023-03-15T10:30:45");
let durationS = Temporal.Duration.from("P3DT1H");
let nuovaDataOraS = dataOra.add(durationS);
console.log("Aggiunta periodo: " + nuovaDataOraS.toString());
```

### Confronto tra date

La funzione progettata per eseguire il confronto di uguaglianza tra due istanze di ``Temporal`` è ``equals()``, la cui firma è la seguente:

```plaintext
Syntax: Temporal.equals(other)

Parameters:
    other    Temporal: un'altra istanza di Temporal da confrontare

Returns:
    Boolean: true se le due date e ore sono uguali, false altrimenti
```

Il parametro formale ``other`` rappresenta un'altra istanza di `Temporal` con cui confrontare l'istanza corrente.

Il valore restituito è un valore booleano che indica se le due istanze di ``Temporal`` rappresentano la stessa data e ora. Può essere salvato in una variabile.

Per confrontare due istanze di ``Temporal`` per verificare se sono uguali, dobbiamo quindi sostituire il parametro formale ``other`` con un'altra istanza di `Temporal`, ad esempio ``Temporal.PlainDateTime.from("2023-03-15T10:30:45")``.

Ecco un esempio di utilizzo del metodo ``equals()``:

```javascript
let dataOra1 = Temporal.PlainDateTime.from("2023-03-15T10:30:45");
let dataOra2 = Temporal.PlainDateTime.from("2023-03-15T10:30:45");
let dataOra3 = Temporal.PlainDateTime.from("2023-03-16T10:30:45");

let sonoUguali1 = dataOra1.equals(dataOra2); // true
let sonoUguali2 = dataOra1.equals(dataOra3); // false

console.log(sonoUguali1); // Output: true
console.log(sonoUguali2); // Output: false
```

In questo esempio, la prima comparazione restituisce `true` perché `dataOra1` e `dataOra2` rappresentano la stessa data e ora, mentre la seconda comparazione restituisce `false` perché `dataOra1` e `dataOra3` rappresentano date diverse.

### Conversione in una rappresentazione testuale localizzata

La funzione progettata per eseguire la conversione di un'istanza di ``Temporal`` in una stringa formattata secondo le convenzioni locali è ``toLocaleString()``, la cui firma è la seguente:

```plaintext
Syntax: Temporal.toLocaleString([locales[, options]])

Parameters:
    locales    String | Array: a string with a BCP 47 language tag or an array of such strings
    options    Object (optional): an object that can specify formatting options

Returns:
    String: the locale-specific string representation of the date
```

Poichè la firma ed il comportamento sono praticamente identici al metodo ``toLocaleString`` della classe ``Date``, si rimanda a questa per le specifiche tecniche.

Ecco un esempio di come utilizzare il metodo `toLocaleString` con un'istanza di `Temporal.PlainDateTime`:

```javascript
let dataOra = Temporal.PlainDateTime.from("2023-03-15T10:30:00");

let dataLocale = dataOra.toLocaleString();
console.log(dataLocale); // Output: "2023-03-15T10:30:00" (formato predefinito)

let dataLocaleIt = dataOra.toLocaleString('it-IT', {
  year: 'numeric', month: 'long', day: 'numeric',
  hour: '2-digit', minute: '2-digit' 
});
console.log(dataLocaleIt); // Output: "15 marzo 2023, 10:30"

let dataLocaleUS = dataOra.toLocaleString('en-US', { 
  year: 'numeric', month: 'long', day: 'numeric',
  hour: '2-digit', minute: '2-digit'
});
console.log(dataLocaleUS); // Output: "March 15, 2023, 10:30 AM"
```
