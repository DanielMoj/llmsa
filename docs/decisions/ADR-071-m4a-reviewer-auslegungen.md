# ADR-071 — Auslegungen des Reviewers zu M4a: Prüfformen K-M4a-1 bis K-M4a-7 (ACC-4, ACC-6 bis ACC-19), Anker ANK-97, ANK-98 und ANK-TOL.decompose_min_events, Festlegungen zum Plan

## Status

Angenommen (Reviewer, `30-plan-review` M4a, Runde 1, 13.12.2026). Bindet nach dem Ende der Planrunden (AGENTS.md, Handoff-Disziplin; `contracts/PROTOCOLS.md` §3).

- Nr. 1 hält die Auslegungen fest, die `orchestrator/handoff/M4a/CRITERIA.json` unter `open` als ACC-4 und ACC-6 bis ACC-19 führt. Ihr Status kündigt dieses ADR an, weil `10-acceptance` `docs/decisions/` nicht schreiben darf; Vorbild ist ADR-066.
- Nr. 2 begründet die Anker ANK-97, ANK-98 und `ANK-TOL.decompose_min_events` (ACC-1 bis ACC-3) nach ADR-069 Nr. 19 und hält die eigene Nachrechnung fest.
- Nr. 3 entscheidet die Vorschläge P-M4a-01 bis P-M4a-03 aus `orchestrator/handoff/M4a/PLAN.md` (Runde 1).
- Nr. 4 bis 7 präzisieren den Plan, wo die Spec schweigt. Die Befunde in `orchestrator/handoff/M4a/PLAN-REVIEW.md` (Runde 1) verweisen hierher: E1 auf Nr. 4, E2 auf Nr. 5, E3 auf Nr. 6, E4 auf Nr. 7. Wo `PLAN.md` und dieses ADR abweichen, gilt das ADR.
- Nr. 8 enthält Hinweise, keine neuen Regeln.
- ACC-5 hat der Betreiber mit ADR-070 entschieden; dieses ADR ändert daran nichts.
- Kein Abnahmetest ändert sich durch dieses ADR. Einzelheiten der Prüfreihen stehen im Feld `note` des jeweiligen ACC-Eintrags; weicht ein Eintrag von diesem ADR ab, gilt dieses ADR.
- Schreibweise: Unter „Status“ und in den Überschriften der Entscheidung meint „Nr.“ Punkte dieses ADR. Sonst meint „Nr. x.y“ die Liste in docs/05 §M4a, und Verweise auf Punkte dieses ADR heißen „ADR-071 Nr.“.

## Kontext

- **Die Spec schweigt** (docs/05 §M4a) zur Prüfform der sieben Kriterien und zu einzelnen Randfällen:
  - K-M4a-1: zum Lesen von `http_status` neben dem Fehlertext (ACC-4), zu Leerraum und „belegt“ (ACC-6), zu den Schreibweisen von `finish_reason` (ACC-7), zur Wortsuche im Einzelnen (ACC-8), zur Form von `$calls` (ACC-9), zum Generator (ACC-10), zum Import (ACC-11) und zur Form der benannten Fehler (ACC-12).
  - K-M4a-2: zu Spaltennamen und Folge von `$summary` (ACC-13).
  - K-M4a-3: zu „gleich“ und zur Prüfung von `$backend` (ACC-14, ACC-15).
  - K-M4a-4 bis K-M4a-7: zum Prüfweg auf den AP1-Dateien (ACC-16), zu Labels und Nullnennern (ACC-17), zur Prüfung im HTML (ACC-18) und zur Regel der Zerlegung im Test (ACC-19).
  - Außerdem: zu einem Lauf, in dem genau eines von `runs` und Plan die Spalte `arm` hat; zu den Spalten von `$calls`, wenn `runs` importierte Spalten trägt; zur technischen Form der Zahlen im Bericht; zu den Typen der Felder, die K-M4a-3 mit `identical()` vergleicht.
- **Anker:** ADR-069 Nr. 19 verlangt, dass der Reviewer jeden Anker in seinem ADR zum Plan-Review begründet und jede Zahl selbst nachrechnet; die Vorarbeit des Betreibers ist der zweite Beleg, nicht die Quelle.
- **Plan:** `PLAN.md` (Runde 1) übernimmt die Lesarten von ACC-4 und ACC-6 bis ACC-19 und legt drei Vorschläge zur Entscheidung vor (P-M4a-01 bis P-M4a-03, PLAN.md Z. 263–265).
- Wörtlich widersprechen sich keine Stellen der Spec; die eine bekannte Lücke (ACC-5, leere Antwort ohne Spalte `response`) hat ADR-070 geschlossen.

## Entscheidung

### Nr. 1 — Auslegungen ACC-4 und ACC-6 bis ACC-19

Die Auslegungen gelten, wie sie im Feld `note` des jeweiligen Eintrags stehen. Kurzfassung:

1. **ACC-4 (Rang 1):** `timeout` verlangt einen belegten Fehlertext, der keine leere Antwort meldet, und dazu `timed out` oder `timeout` im Text (ohne Rücksicht auf Groß- und Kleinschreibung) oder `http_status` 408 oder 504. Ein `http_status` 408 oder 504 ohne belegten Fehlertext oder bei einem Text, der mit `Empty response:` beginnt, macht die Zeile nicht zum `timeout`; sie wird nach den übrigen Zeilen der Tabelle eingestuft.
2. **ACC-6:** Leerraum sind Leerzeichen, Tabulator, Wagenrücklauf und Zeilenvorschub; `""` ist eine Antwort nur aus Leerraum und damit leer (Nr. 1.4). „Belegt“ heißt für `error`, `value`, `meta` und `status`: nicht `NA` und nicht `""`; ein Text nur aus Leerraum ist dort belegt. `value` ist eine Stufe nur bei zeichengleichem Text, ohne Umwandlung von Groß- und Kleinschreibung oder Leerraum.
3. **ACC-7:** `finish_reason` ist das Feld der obersten Ebene des JSON-Objekts in `meta`, wenn es ein einzelner Text ist, in Kleinbuchstaben. Unbekannt sind `NA`, `""`, ein Objekt ohne das Feld, unlesbares JSON und die fehlende Spalte; ebenso JSON `null`, ein Wert, der kein Text ist, und ein nur verschachteltes Feld (PLAN.md Z. 76; kein Abnahmetest).
4. **ACC-8:** Die Stufensuche des Produkts folgt Nr. 1.5 und damit `parse_choice(whole_word = TRUE)` (`R/parse.R:136–163`): Wörter sind die maximalen Folgen von Buchstaben und Ziffern nach `tolower()`; von links nach rechts geht an jeder Position die Stufe mit den meisten Wörtern vor; getroffene Wörter sind verbraucht; jede Stufe zählt einmal. Die Mini-Referenz sucht über den ganzen Text, längere Stufen zuerst. Für die fünf Klassen von ANK-69, die alle M4a-Abnahmetests als Skala nutzen, ergeben beide dieselbe Zahl verschiedener Stufen. Gebunden ist das Produkt an Nr. 1.5, nicht an die Form der Mini-Referenz.
5. **ACC-9:** `$calls` ist ein `data.frame` mit mindestens `block`, `item_id`, `prompt_id`, `model_id`, `rep` (mit Spalte `arm` in `runs` auch `arm`), `status` und `status_detail`. Es hat je Zeile von `runs` und je Planaufruf ohne Zeile genau eine Zeile. Planaufrufe ohne Zeile haben `not_run` und `status_detail` `NA`. Ergänzt durch ADR-071 Nr. 5.
6. **ACC-10:** Generator mit Datensatz A (Spalte `http_status`: 200, 408, 429, 504) und B (ohne Spalte). Varianten: ohne `meta`, ohne `error`, ohne `response` (ohne die Zeilen der Lücke ACC-5), ohne `block`, ohne Plan, mit Armen (ohne Plan), mit Import und mit eigener Liste. Umfang und Seed der Texte stammen aus `ANK-TOL.parser_cases`.
7. **ACC-11:** Ein belegter Eintrag der Spalte `status` ersetzt die Einstufung seiner Zeile; zulässig sind die elf Codes einschließlich `not_run`. Ein importiertes `ok` braucht ein belegtes `value`, aber keine Stufe aus `levels` (Nr. 1.8 nennt nur diese Bedingung). `status_detail` kommt dann aus der Spalte `status_detail` von `runs`, wenn sie vorhanden ist (sonst ADR-071 Nr. 3.2). Einträge außerhalb der elf Codes und `ok` ohne Wert sind benannte Fehler mit dem Namen `runs` und der Zahl der Zeilen. Mehrfache Aufrufe sind ein Fehler mit der Zahl der mehrfachen Aufrufe, nicht der überzähligen Zeilen.
8. **ACC-12:** Benannter Fehler nach ADR-062 Nr. 1.1 (Klasse `error`, der Name des Arguments steht in der Meldung), bei `msa_failures()` mit `conditionCall()` gleich `NULL`. `by = character()` und `levels = character()` sind gültig.
9. **ACC-13:** Die Spalten aus `by` heißen wie in `runs` (`model_id`, `prompt_id`, `block`, `arm`) oder wie der Eintrag von `by`. Es gibt eine Zeile je Kombination unter allen Aufrufen, auch für Gruppen nur aus `not_run` oder Backendfehlern (`items` 0, `prop_items` und `upper` `NA`). Die Folge ist `order(method = "radix")` auf den Werten als Text in der Folge von `by`.
10. **ACC-14:** „Gleich“ in K-M4a-3 heißt `identical()` je Zeile für `items`, `items_nonevaluable`, `prop_items` und `upper`, Zeilen über die Werte von `by` abgeglichen. Für `$decomposition` heißt es: jedes Feld außer `fit` `identical()`, `fit` in beiden Aufrufen oder in keinem, Fits über `msa_grr()` `identical()`.
11. **ACC-15:** `$backend` hat Zeilen nur für `backend_error` und `timeout`. `window` sind die ersten 13 Zeichen von `timestamp`. `first` und `last` sind kleinster und größter Zeitstempel als Text in Bytefolge. `block` wird als Text verglichen, die Folge der Zeilen ist frei.
12. **ACC-16:** K-M4a-4 prüft je Datei die SHA-256 aus ANK-97 und öffnet sie dann mit `RSQLite::SQLITE_RO`. Der Test liest die Tabelle `runs` ganz und übergibt sie über `as_msa_runs()` ohne Plan. `levels` sind die fünf Klassen von ANK-69, `refusal_patterns` ist `NULL`. Alle Aufruf- und Itemgruppen werden exakt verglichen, ohne fehlende oder zusätzliche Gruppe.
13. **ACC-17:** `labels` werden über `run_id` als Text verbunden; nur gelabelte Zeilen zählen; `n_labelled` ist die Zahl der Zeilen von `labels`; ein Nenner 0 ergibt `NA`. Mit `labels` ist der Status `"validated"`, ohne `labels` `"not validated"`.
14. **ACC-18:** Geprüft wird im HTML mit xml2 wie bei K-M4q-4: Überschriften der Ebene 2, Abschnitte 1 bis 8 textgleich zum Bericht ohne `sections`, Abschnitt 9 über den Titel, Tabellen über ihre Kopfzeilen, Formate nach Nr. 6.4. Jede Zahl im Abschnitt, auch in den Beschriftungen, stammt aus `f`.
15. **ACC-19:** Ereignisse sind die inhaltlichen Ausfälle, Nichtereignisse die Aufrufe mit `ok`, gezählt über alle Aufrufe mit inhaltlichem Status, unabhängig von `by`. Parameter sind 1 plus die Zahl der Faktoren Item, Prompt und Modell mit mindestens zwei Stufen unter diesen Aufrufen; der Block zählt nicht. (a) wird vor (b) geprüft. Der Test nimmt für `min_events` 10 oder 10 mal die Parameterzahl an; das Produkt legt ADR-071 Nr. 3.1 fest.

### Nr. 2 — Anker (ACC-1 bis ACC-3; ADR-069 Nr. 19)

1. **ANK-97.**
   - **Begründung:** K-M4a-4 und Nr. 7.2 verlangen auf den zwei AP1-Läufen die Zählungen je Lauf, Modell, Prompt, Block und Code und die Itemzahlen je Lauf, Modell und Prompt.
   - **Herkunft:** Erhoben in ACCEPTANCE mit der Mini-Referenz. Zweiter Beleg ist die Nachzählung des Betreibers vom 12.12.2026 (Feld `verification`).
   - **Eigene Nachrechnung in dieser Phase:** ein eigenes R-Skript ohne Code des Pakets und ohne die Mini-Referenz. Grundlage: Tabelle Nr. 1.1 mit Nr. 1.2 bis 1.7, die Liste aus dem Codeblock von Nr. 2.1 und als `levels` die fünf Klassen aus dem Anker.
     - Vorgabeliste aus dem Codeblock: SHA-256 `f22c6d1e00dbe2e0a832a564060302aad397ce98de058760f9a8830e1b222348`, gleich Nr. 2.1 und Anker.
     - Beide Dateien: SHA-256, Bytes und 9090 Zeilen gleich dem Anker, gelesen mit `SQLITE_RO`.
     - en: `ok` 8992, `truncated` 52, `backend_error` 46 (42 Fehlertexte `HTTP 429 Too Many Requests.`, 4 fehlgeschlagene HTTP-Anfragen; kein Text mit `timeout` oder `timed out`). `finish_reason`: `length` 52, `stop` 8992, unbekannt 46.
     - de: `ok` 8988, `truncated` 75, `refusal` 21 (alle `de-01`), `backend_error` 6 (5 und 1 derselben Texte). `finish_reason`: `length` 75, `stop` 9009, unbekannt 6.
     - Je Lauf sind alle 54 Aufrufgruppen (je `planned` und elf Zählungen) und alle 45 Itemgruppen (je `items` und `items_nonevaluable`) gleich dem Anker. Keine Gruppe fehlt, keine kommt hinzu.
     - Der Hintergrund von Nr. 2.5 (kein Kriterium) stimmt ebenfalls: Im ersten Block trifft die Liste alle 12 Antworten mit Text ohne Wert (alle im deutschen Lauf) und keine der 12 670 Antworten mit Wert (6350 en, 6320 de).
   - Kein Antworttext aus AP1 steht in diesem ADR oder in einem anderen Artefakt dieser Phase (BL-09).
2. **ANK-98.**
   - **Begründung:** K-M4a-5 und Nr. 7.4 verlangen einen konstruierten Satz mit Werten, die von Hand als Brüche gerechnet sind.
   - **Eigene Nachrechnung:** Die zwölf Zeilen wurden mit demselben eigenen Skript eingestuft, ohne und mit `levels` (ANK-69). `status` und `status_detail` sind gleich dem Anker: 1-1 und 1-4 `t-01`; 1-2 `t-02`; 1-3, 1-11 und 1-12 `t-03`; 1-5 und 1-6 `parse_error`; 1-7 bis 1-10 `ok`.
   - **Gewichtet** (w = 1/`prob`): tp 5, fp 3, fn 5, also Precision 5/8 und Recall 5/10 = 1/2.
   - **Ungewichtet:** tp 4, fp 2, fn 2, also Precision 2/3 und Recall 2/3.
   - Gewichtete und ungewichtete Werte sind verschieden. Die Verweigerung 1-7 trägt einen gültigen Wert, ist `ok` und zählt als übersehen (Nr. 7.4).
3. **`ANK-TOL.decompose_min_events`.**
   - **Begründung:** K-M4a-7 und Nr. 5.2 verweisen auf diesen Eintrag. Er gibt die Betreiberentscheidung ADR-069 Nr. 8 wieder („zehn Ereignisse je geschätztem Parameter …, gezählt an der selteneren Ausprägung“): `events_per_parameter` 10, Parameter nach Nr. 5.2, gezählt an der selteneren Ausprägung.
   - **Nachgeprüft:** Wert und Wortlaut sind gleich ADR-069 Nr. 8; zu rechnen gibt es nichts.
   - Eine Literaturquelle für die Zahl ist nicht am Wortlaut geprüft. Hilfe und Bericht beschreiben die Regel deshalb ohne Quellenangabe (ADR-069 Nr. 22 sinngemäß).
   - Die älteren installierten Kopien von ANK-TOL unter `inst/validation/` enthalten den Eintrag nicht und bleiben unverändert (PLAN.md Z. 100).

### Nr. 3 — Vorschläge des Plans

1. **P-M4a-01 angenommen.**
   - `min_events` ist die Mindestzahl je Ausprägung: `events_per_parameter` mal die Zahl der Parameter nach Nr. 5.2, gezählt unter den Aufrufen mit inhaltlichem Status.
   - Das Feld steht in jedem Status, auch bei `"not requested"`.
   - Begründung: Nr. 5.2 vergleicht „die Zahl der Ausfälle und die Zahl der Aufrufe mit ok“ mit „dem Produkt“. Ein Feld, das genau diese Schwelle nennt, ist ohne Nebenrechnung lesbar.
   - ACC-19 nimmt beide Lesarten an; diese Festlegung bindet Produkt, Hilfe und Unit-Tests.
2. **P-M4a-02 angenommen.** Fehlt die Spalte `status_detail`, ist `status_detail` jeder Zeile mit importiertem Status `NA`. Zeilen ohne belegten Import behalten das Detail ihrer Einstufung (Nr. 1.8).
3. **P-M4a-03 angenommen und präzisiert.**
   - „Leer“ heißt: `runs` hat keine Zeile, und der Plan hat keinen Aufruf. Hat der Plan Aufrufe, entstehen `not_run`-Zeilen, und der Lauf ist nicht leer.
   - Bei einem leeren Lauf gilt:
     - `$summary` hat mit `by = character()` genau eine Zeile: `planned`, alle `n_<code>`, `items` und `items_nonevaluable` 0, `prop_items` und `upper` `NA`. Mit nichtleerem `by` hat es null Zeilen mit denselben Spalten und Typen.
     - `$backend` hat null Zeilen.
     - `$decomposition` nennt `n_events` 0, `n_nonevents` 0 und `min_events` 10 (nur der Achsenabschnitt). Mit `decompose = TRUE` ist der Grund `too_few_events`.
   - Eine gültige `labels`-Tabelle ohne Zeilen ergibt `"validated"`, `n_labelled` 0 und viermal `NA` (ACC-17: mit `labels` „validated“).

### Nr. 4 — Versuchsarme nur auf einer Seite (E1)

- Hat genau eines von `runs` und Plan (Attribut `design`) die Spalte `arm`, lässt sich kein Planaufruf eindeutig einer Zeile zuordnen (Nr. 1.6). `msa_failures()` endet dann mit einem benannten Fehler, der `runs` und `arm` nennt (Nr. 1.10).
- Ohne Plan gilt Nr. 1.6 unverändert: Hat `runs` die Spalte `arm`, gehört sie zum Schlüssel.
- Der Abnahmetest berührt den Fall nicht: Die Variante mit Armen hat keinen Plan (`tests/acceptance/setup-m4a.R:523–528`), und die Mini-Referenz lehnt einen Plan mit Armen ab (Z. 296–298).
- Ein Unit-Test des Builders deckt beide Richtungen ab.

### Nr. 5 — Spalten von `$calls` (E2)

- `$calls` enthält die Schlüsselspalten nach ACC-9 je genau einmal. `block` steht auch dann darin, wenn `runs` die Spalte nicht hat; der Wert ist dann 1.
- Dazu kommt genau eine Spalte `status` und genau eine Spalte `status_detail`, jeweils mit dem Ergebnis der Einstufung oder des Imports. Vorhandene Spalten `status` und `status_detail` von `runs` werden dadurch ersetzt, nicht verdoppelt.
- Die übrigen Spalten von `runs` bleiben erhalten; Zeilen nur aus dem Plan haben dort `NA`.
- Folge der Zeilen: zuerst die Zeilen von `runs` in ihrer Folge, danach die `not_run`-Zeilen in der Folge des Plans.

### Nr. 6 — Zahlen im Bericht (E3)

Das Ergebnis legt Nr. 6.4 fest. Für die Technik gilt:

- **Zählungen** erscheinen ohne wissenschaftliche Schreibweise und ohne Tausendertrennzeichen, etwa mit `formatC(x, format = "d", big.mark = "")`. `as.character()` und `format()` schreiben 100000 als `1e+05`.
- **Prozentwerte** entstehen mit `formatC(100 * x, digits = 1, format = "f")` und dem Dezimalpunkt `.` unabhängig von `OutDec`.
  - `formatC()` nimmt `decimal.mark` aus `getOption("OutDec")`, und `msa_report()` setzt `OutDec = "."` erst unmittelbar vor dem Rendern (`R/report.R:124`).
  - Deshalb entweder `decimal.mark = "."` übergeben oder bei gesetztem `OutDec` formatieren und die Option des Aufrufers danach wiederherstellen.
- **Satz zur Zerlegung:** Er druckt nur Zahlen, die Felder von `f` sind (`n_events`, `n_nonevents`, `min_events`). Den Faktor 10 und die Parameterzahl druckt er nicht, weil K-M4a-6 verlangt: „jede dort gedruckte Zahl gleicht dem Wert in `f`“. Die Jahreszahl der Quelle steht nur in der Hilfe (PLAN.md Z. 128).
- **Unit-Tests:** einer mit einer Zählung ab 100000 und einer mit `OutDec = ","`.

### Nr. 7 — Typen der verglichenen Felder (E4)

K-M4a-3 vergleicht mit `identical()` (ACC-14). Deshalb gilt:

- **`$summary`:** `planned`, alle `n_<code>`, `items` und `items_nonevaluable` sind `integer`. `prop_items` und `upper` sind `double` mit fehlenden Werten als `NA_real_`, auch wenn alle Werte einer Spalte fehlen.
- **`$decomposition`** ist eine Liste mit allen sechs Elementen in fester Folge: `status`, `reason`, `fit`, `n_events`, `n_nonevents`, `min_events`.
  - `reason` und `fit` sind bei Bedarf `NULL`-Elemente der Liste, gebaut mit `list()`. `x$reason <- NULL` würde das Element entfernen.
  - `n_events`, `n_nonevents` und `min_events` haben in jedem Fall denselben Typ.
- **Abhängigkeit:** Diese Felder hängen nur von den Aufrufen mit inhaltlichem Status ab, nicht von `by`, `conf_level` oder anderen Zeilen.

### Nr. 8 — Hinweise (keine neuen Regeln)

1. **Beispiel und Vignette ohne jsonlite.**
   - `backend_mock` schreibt `meta`: mit jsonlite als JSON, ohne jsonlite als `mock=TRUE` (`R/run.R:138–145`). Beides ist belegt, und `msa_failures()` verlangt dann jsonlite (Nr. 1.7).
   - Der zweite Lauf von LINT prüft ohne Suggests (`orchestrator/config.env:206`).
   - Das Beispiel rechnet deshalb auf einem kleinen Datenrahmen ohne `meta` (PLAN.md R-M4a-08).
   - Der Vignettenabschnitt entfernt `meta` vor dem Aufruf oder läuft nur mit `requireNamespace("jsonlite", quietly = TRUE)`.
2. **`meta` lesen:** mit `jsonlite::parse_json()`. Das liest nur Text, keine Datei und keine URL; ohne Vereinfachung bleibt `["length"]` eine Liste und ist damit kein Text. Jeder verschiedene Wert wird einmal gelesen; auf AP1 dauert das je Lauf 0,16 bis 0,20 s für 9044 bzw. 9084 verschiedene Werte.
3. **Vorgabeliste lesen:** mit `encoding = "UTF-8"` (markiert, ohne Umwandlung in die native Kodierung). Die Muster enthalten `’` und Umlaute, und die Prüfumgebung kennt nur die Locales `C`, `C.utf8` und `POSIX` (ACC-13; BL-72).
4. **Markdown:** Text in Tabellenzellen und Beschriftungen, der aus den Daten kommt (Kennungen), wird wie in der Vorlage maskiert (`|`, Funktion `esc()`). Der Helfer gehört nach `R/report-sections.R`. In der `asis`-Ausgabe trennen Leerzeilen Überschrift, Absätze und Tabellen.
5. **Kommentare:** Neue Kommentare in `R/` nennen keine Anker-, ADR- oder Backlog-Kennung (ADR-069 Nr. 5). Die Herkunft der Konstante 10 steht im Builder-ADR. Bestehende Kommentare wie `R/report.R:117` bleiben (BL-177).
6. **BL-158:** Die Warnung zu `output_file` hat schon `call. = FALSE` (`R/report.R:128–133`). Der Teil `R/report.R` verlangt den Test und die Kennzeichnung, keine Produktänderung.
7. **`sections = f`:** Ein einzelnes Ergebnis statt einer Liste ist selbst eine Liste. Die Prüfung je Element meldet dann Position 1; Nr. 6.1 ist damit erfüllt. Eine Meldung, die zusätzlich auf `list(f)` hinweist, ist erlaubt.
8. **`$backend`:** Besteht eine Gruppe nur aus fehlenden Zeitstempeln, sind `first` und `last` `NA`, ohne Warnung (kein `min()` auf einer leeren Menge).
9. **Mutation:** `R/failures.R` wird ganz mutiert. Es gibt deshalb keine Vorratsparameter und keine Zweige ohne unterscheidenden Test, auch nicht für den internen Einstieg späterer Meilensteine.
10. **`by`:** Ein doppelter Eintrag macht `by` zu keiner Teilmenge (Nr. 1.10). Das ist ein benannter Fehler, der `by` nennt.

## Konsequenzen

- **Builder:** BUILD setzt `PLAN.md` mit ADR-071 Nr. 3 bis 7 um und belegt diese Punkte mit Unit-Tests (`CRITERIA.json` ACC-23). Das Builder-ADR erhält die nächste freie Nummer, ADR-072 (PLAN.md Z. 25).
- **Reviewer:** Das Code-Review prüft ADR-071 Nr. 3 bis 8, die Dokumentationsliste von docs/05 §M4a und ADR-069 Nr. 5 und Nr. 22 an den neuen Texten.
- **Abnahmetests:** Sie bleiben unverändert. In `CRITERIA.json` sind die Status von ACC-1 bis ACC-19 nachgeführt; ACC-23 ist neu.
