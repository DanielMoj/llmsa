<!-- projektierung_llmsa/ausbau/block1/repo/docs/05-ausbau-stufe1-2.md -->
# 05 — Fachspezifikation Ausbau, Stufe 1 und 2 (M4)

Gilt zusammen mit `01-fachspezifikation.md` (Prüfstandard §2, Schnittstellenregel §4, Konventionen §5) und ADR-061, für M4q zusätzlich ADR-063, für M4r ADR-065, für M4a, M4b, M4c, M4j, M4d, M4k und M4e ADR-069. Die Meilensteine dieser Datei folgen M3d in der Reihenfolge des Manifests. In dieser Fassung sind M4p, M4q, M4r und aus Block 1 M4a, M4b, M4c, M4j, M4d, M4k und M4e beschrieben; M6a und M5a, die im Manifest dazwischen stehen, beschreibt `06-ausbau-stufe3-4.md`. Weitere Abschnitte kommen mit ihrer Projektierung dazu. Der Stand nach M4p, M4q und M4r ist die Version 0.3.0 (ADR-067); die in M4p angekündigten Vorgabenwechsel folgen in 0.4.0 (ADR-061 Nr. 1).

Vergleichsstand der Abschnitte M4p, M4q und M4r ist das Tag `v0.2.0`. „Wie v0.2.0“ heißt: derselbe Rückgabewert, verglichen mit `identical()`, wo nichts anderes steht. Die Abschnitte ab M4a nennen ihren Vergleichsstand selbst.

---

## M4p — Stille Fehlwerte und Vorgabepfad

Ergebnis in einem Satz: Kein exportierter Aufruf liefert mehr ohne Meldung einen Wert, der aus einer mehrdeutigen Antwort, einem unbekannten Platzhalter oder einem unbekannten Regelnamen stammt, `msa_boot()` lässt den Zufallsstrom des Aufrufers unberührt, und `msa_report()` schreibt ohne Angabe nur ins temporäre Verzeichnis.

- **K-M4p-1:** `parse_number()` erhält ein letztes Argument `ambiguous = c("warn", "na", "first")` (Schnittstellenregel). Auf den nach §M4p Nr. 1 zufällig erzeugten Eingaben (Anzahl und Seed aus `ankerRef: ANK-TOL.parser_cases`) und auf der Fallliste `ankerRef: ANK-95` gilt: `"first"` gibt auf jeder Eingabe den Wert von v0.2.0 zurück; `"na"` gibt die Zahl genau dann zurück, wenn der Text genau einen freistehenden Zahlausdruck enthält, dieser eine gültige Zahl ist und ihm kein Vergleichszeichen vorangeht, sonst `NA`; `"warn"` gibt den Wert von `"first"` zurück und warnt genau dann, wenn dieser nicht mit dem Wert von `"na"` identisch ist. (Prüfweg: Test)
- **K-M4p-2:** `parse_choice()` behält seine Signatur. Wird `whole_word` nicht übergeben, gibt der erzeugte Parser auf jeder Eingabe den Wert des Teilstring-Modus zurück und warnt genau dann, wenn der Wortmodus (`whole_word = TRUE`) für dieselbe Eingabe einen anderen Wert liefert; mit ausdrücklich übergebenem `whole_word` sind die Werte wie v0.2.0, und es entsteht keine Warnung. Geprüft auf Eingaben der Prüfform ADR-053 Nr. 3, erzeugt für beide Modi, und auf den Fällen aus §M4p Nr. 2. (Prüfweg: Test)
- **K-M4p-3:** `msa_design()` erhält ein letztes Argument `placeholders = c("warn", "error", "keep")`. Enthält eine Vorlage aus `prompts` einen Platzhalter nach §M4p Nr. 3, dessen Name keine Spalte von `items` ist, dann gibt `"warn"` je Aufruf genau eine Warnung aus, die jeden solchen Platzhalter mit seiner Prompt-Kennung nennt, und lässt ihn im Prompt stehen; `"error"` endet mit einem benannten Fehler gleichen Inhalts, ohne einen Plan zurückzugeben; `"keep"` lässt ihn ohne Meldung stehen. Enthält keine Vorlage einen solchen Platzhalter, entsteht in keiner Stufe eine Meldung. (Prüfweg: Test)
- **K-M4p-4:** `msa_design()` ersetzt jeden Platzhalter einer Vorlage, dessen Name eine Spalte von `items` ist, genau einmal durch den Feldwert des Items; eingesetzter Text wird nicht erneut nach Platzhaltern durchsucht. Steht in einem Feldwert eine Zeichenfolge `{spalte}` mit dem Namen einer Spalte von `items`, steht sie unverändert im Prompt. Für die nach §M4p Nr. 4 erzeugten Vorlagen und Items ohne geschweifte Klammern in Feldwerten und für die feste Vorlage aus §M4p Nr. 4 ist jeder Prompt bytegleich mit dem von v0.2.0. (Prüfweg: Test)
- **K-M4p-5:** `msa_boot()` mit übergebenem `seed` lässt den Zufallsstrom des Aufrufers unverändert: `.Random.seed` der globalen Umgebung ist nach dem Aufruf identisch mit dem Stand davor, und existierte vorher keiner, existiert danach keiner. Die Wiederholungen im Attribut `boot`, die Punktschätzer und die Intervallgrenzen sind für denselben Fit und denselben Seed wie v0.2.0 und identisch mit einem direkten Aufruf von `lme4::bootMer()` (K-M1c-1 gilt weiter). Geprüft für einen numerischen und einen binären Fit. (Prüfweg: Test)
- **K-M4p-6:** `msa_control_chart()` endet mit einem benannten Fehler, der die betroffenen Namen nennt, wenn `rules` einen Eintrag enthält, der keine der Regeln der Hilfeseite ist (`1_2s`, `1_3s`, `2_2s`, `R_4s`, `4_1s`, `10_x`; Groß- und Kleinschreibung zählt), und mit einem benannten Fehler, der `n_baseline` nennt, wenn `center` oder `sd` nicht übergeben ist und `n_baseline` die Bedingung aus §M4p Nr. 6 verletzt. Für jede andere Eingabe ist die Rückgabe wie v0.2.0. (Prüfweg: Test)
- **K-M4p-7:** `msa_report()` hat die Vorgabe `output_file = NULL`. Ohne übergebenes `output_file` liegt die erzeugte Datei unter `tempdir()`, der zurückgegebene Pfad existiert, im Arbeitsverzeichnis entsteht keine Datei, und der Aufruf gibt genau eine Warnung aus, die das Argument `output_file` und den Ablageort nennt. Mit übergebenem `output_file` entsteht die Datei am übergebenen Ort ohne Warnung. (Prüfweg: Test)

### Festlegungen zu den Kriterien

**Nr. 1, `parse_number()` (K-M4p-1).**

1. *Zahlausdruck:* jede längste Zeichenfolge aus Ziffern, Punkt und Komma, die mit einer Ziffer endet, samt einem unmittelbar folgenden Exponenten (`e` oder `E`, optionales Vorzeichen, Ziffern) und einem unmittelbar vorangestellten Vorzeichen (`-`, `+`, U+2212). Ein solches Zeichen gilt nur als Vorzeichen, wenn davor kein Buchstabe, keine Ziffer und kein Unterstrich steht; in „5-10“ trennt es zwei Zahlausdrücke.
2. *Gültige Zahl:* ein Zahlausdruck, der als Ganzes die Form aus ADR-053 Nr. 2.3 hat: Ziffern, höchstens ein Dezimalzeichen und zwar das des Parsers (`decimal`), auch ohne Ziffern davor, optionaler Exponent. Jeder andere Zahlausdruck ist ungültig, etwa einer mit beiden Zeichen oder mit dem jeweils anderen Zeichen.
3. *Freistehend:* Das Zeichen unmittelbar vor dem Zahlausdruck ist kein Buchstabe, keine Ziffer und kein Unterstrich; der Textanfang zählt als frei. Zahlausdrücke, die an einem Buchstaben kleben (IC50, CYP3A4, H2O), zählen nicht mit, solange es einen freistehenden gibt.
4. *Vergleichszeichen:* `<`, `>`, `≤`, `≥`, auch mit folgendem `=`; zwischen Zeichen und Zahlausdruck dürfen nur Leerzeichen stehen.
5. Stufe `"na"`: Enthält der Text genau einen freistehenden Zahlausdruck, ist dieser eine gültige Zahl und geht ihm kein Vergleichszeichen voran, ist das Ergebnis `as.numeric()` dieser Zahl mit Punkt und ASCII-Minus. In jedem anderen Fall ist das Ergebnis `NA`. Damit sind `NA`: Tausendertrennzeichen, Vergleichszeichen, Bereiche und Angaben mit ±, mehrere Zahlen, Zehnerpotenzen in Textform (× 10^n, hochgestellte Exponenten) und Texte, in denen nur an Buchstaben klebende Ziffern stehen.
6. Stufe `"first"`: der Algorithmus von v0.2.0, unverändert. Stufe `"warn"`: Wert von `"first"`; `warning()` je betroffenem Aufruf des Parsers. Die Warnung nennt das Argument `ambiguous` und sagt, dass die Vorgabe in einer späteren Version auf `"na"` wechselt.
7. Auf den gültigen und ungültigen Eingaben der Prüfform ADR-053 Nr. 2 liefern alle drei Stufen denselben Wert ohne Warnung; K-M3d-2 bleibt in jeder Stufe erfüllt.
8. Erzeugung der Testeingaben: die Prüfform ADR-053 Nr. 2, ergänzt um je eine Klasse für jeden Fall aus Nr. 5 dieser Liste. Zwei Belege: eine vom Produkt unabhängige Mini-Referenz des Reviewers für die Stufe `"na"` und der Parser aus dem Tag `v0.2.0` für die Stufe `"first"`; dazu die Fallliste ANK-95 mit festen Erwartungswerten.
9. Nicht erkannt und in `?parsers` als Grenze genannt: Einschränkungen in Worten („less than“, „about“), Zahlwörter, Einheitenumrechnung.
10. Eingaben der Länge ungleich eins: Verhalten wie v0.2.0 (BL-143, entschieden in M4b).

**Nr. 2, `parse_choice()` (K-M4p-2).**

1. Ob `whole_word` übergeben wurde, stellt die Fabrik beim Aufruf fest. Die Vorgabe in der Signatur bleibt `FALSE`.
2. Feste Fälle des Abnahmetests, jeweils mit den Klassen aus ANK-69: eine Bezeichnung nur als Teil eines längeren Wortes (Muster „benignity“); zwei verschiedene Klassen in einer Antwort; eine Klasse als ganzes Wort; eine Antwort ohne Klasse. Erwartet sind die Werte der Mini-Referenzen von K-M2-3 (`acc_m2_parse_v010()`, `acc_m2_parse_ww()`) und eine Warnung genau in den Fällen, in denen beide verschieden sind.
3. Die Warnung nennt das Argument `whole_word` und sagt, dass die Vorgabe in einer späteren Version auf `TRUE` wechselt.
4. Eine Verneinung („not pathogenic“) ergibt in beiden Modi die verneinte Klasse. `?parsers` nennt das als Grenze beider Modi.
5. Eingaben der Länge ungleich eins: Verhalten wie v0.2.0 (BL-143, entschieden in M4b).

**Nr. 3, Platzhalter (K-M4p-3).**

1. *Platzhalter:* eine Zeichenfolge aus öffnender geschweifter Klammer, Name und schließender geschweifter Klammer in einer Vorlage. Der Name beginnt mit einem Buchstaben und besteht aus Buchstaben, Ziffern, Punkt und Unterstrich. `{"classification": "<tier>"}` ist danach kein Platzhalter.
2. Geprüft werden die Vorlagen, nie die Texte der Items.
3. Die Meldung nennt je Platzhalter den Namen und die Prompt-Kennung und verweist auf `placeholders = "keep"`. Die Warnung sagt, dass die Vorgabe in einer späteren Version auf `"error"` wechselt.

**Nr. 4, Einmal-Ersetzung (K-M4p-4).**

1. Erzeugung: Vorlagen aus Text ohne geschweifte Klammern und Platzhaltern mit Spaltennamen in zufälliger Zahl und Folge, auch mehrfach derselbe; Items mit zusätzlichen Spalten; Feldwerte ohne geschweifte Klammern. Anzahl und Seed aus `ankerRef: ANK-TOL.parser_cases`.
2. Feste Vorlage: zwei Platzhalter mit Spaltennamen und dazu ein JSON-Objekt als wörtlicher Text nach dem Muster `{"classification": "<tier>"}`.
3. Zweiter Beleg für die Bytegleichheit: die Funktion `render_prompt()` aus dem Tag `v0.2.0` als Mini-Referenz.
4. Die Änderung kann nur Prompts betreffen, deren Feldwerte oder Spaltennamen geschweifte Klammern enthalten oder deren Vorlage eine Ersetzungsstelle in weiteren Klammern hat (ADR-062 Nr. 13.4). Ein Feldwert mit einer Zeichenfolge `{spalte}` etwa wurde in v0.2.0 beim nächsten Feld ersetzt und bleibt jetzt stehen. Wo v0.2.0 mit einem Fehler endete, etwa bei einer Spalte namens `""`, gibt es keinen Vergleichsprompt (Wortlaut nach BL-160, ADR-063 Nr. 9).

**Nr. 5, Zufallsstrom (K-M4p-5).**

1. `msa_boot()` sichert und setzt `.Random.seed` mit den vorhandenen internen Helfern (`.Random.seed_get()`, `.Random.seed_set()`), auch wenn der Aufruf mit einem Fehler endet.
2. Mit `seed = NULL` rückt der Zufallsstrom weiter wie in v0.2.0.
3. `msa_design()` stellt seinen Zufallsstrom mit denselben Helfern wieder her (BL-155).

**Nr. 6, `msa_control_chart()` (K-M4p-6).**

1. `n_baseline` wird nur geprüft, wenn `center` oder `sd` nicht übergeben ist. Es muss dann eine einzelne endliche ganze Zahl sein, mindestens zwei, wenn `sd` geschätzt wird, sonst mindestens eins.
2. Ein leeres `rules`, doppelte Einträge und die Bedeutung aller Argumente bleiben wie v0.2.0. Die Prüfung ist eine Eingabeprüfung nach dem Muster von ADR-054 Nr. 18.

**Nr. 7, `msa_report()` (K-M4p-7).**

1. Die Warnung gilt für die Version 0.3.x (Schnittstellenregel: die alte Aufrufform läuft weiter). Der Ablageort wechselt sofort.
2. Der API-Snapshot `reference/anchors/ANK-02.json` erhält für `output_file` die Vorgabe `NULL`. Die Änderung macht der Reviewer in der ACCEPTANCE-Phase mit einem ADR im selben Meilenstein (Gate golden-adr); Grundlage ist ADR-061 Nr. 7.
3. `vignettes/llmsa.Rmd` übergibt `output_file = tempfile(fileext = ".html")`.
4. Die Warnung entsteht nach der Eingabeprüfung. Ein Aufruf, der an der Eingabeprüfung scheitert, endet mit dem benannten Fehler und ohne Warnung; der QA-Test QA-M3c-FUZZ-1 (`tests/fuzz/test-m3c-qa-fuzz.R`) ruft `msa_report()` ohne `output_file` mit einer ungültigen Regelkarte auf und lässt keine Warnung zu.

### Dokumentation in diesem Meilenstein (Code-Review, kein eigenes Kriterium)

- `?parsers`: die drei Stufen von `ambiguous`, der angekündigte Wechsel beider Vorgaben, die Grenzen aus Nr. 1.9 und Nr. 2.4. Das Beispiel zu `parse_json_field()` läuft nur, wenn jsonlite installiert ist (`requireNamespace()`).
- `?msa_design`: `placeholders` und die Einmal-Ersetzung.
- `?msa_boot`: der Satz zum Zufallsstrom des Aufrufers.
- `?msa_report`: die Vorgabe `NULL` von `output_file`, der Ablageort und der Hinweis zur Übergangsfrist (`01-fachspezifikation.md` §4).
- `?msa_grr`: Das Modell schätzt keine Dreifach-Wechselwirkung Item × Prompt × Modell; ihr Anteil liegt in der Zeile Repeatability.
- `vignettes/llmsa.Rmd`: `parse_choice(..., whole_word = TRUE)`.
- `NEWS.md`: je Änderung ein Eintrag; die angekündigten Vorgabenwechsel in einem eigenen Absatz.

### Dateien

Unter `R/` ändern sich nur `parse.R`, `design.R`, `utils.R`, `grr.R`, `spc.R` und `report.R`. Jede weitere geänderte Datei unter `R/` wird vom Mutationsgate vollständig mutiert und ist deshalb ein Befund im Code-Review. Dazu `man/` (aus roxygen), `tests/testthat/`, `vignettes/llmsa.Rmd`, `NEWS.md`. Unit-Tests unter `tests/testthat/`, die das Verhalten von v0.2.0 festschreiben, ändert der Builder mit. Bekannt sind `test-parsers.R` (Teilstring-Treffer ohne `whole_word`, künftig mit Warnung) und `test-seed-provenance.R` (verlangt nach `msa_boot(seed = …)` denselben Zufallsstrom wie nach `set.seed()` und `msa_boot()`).

### Backlog in diesem Meilenstein

- BL-142 Nr. 1: Test zu `R/parse.R:154` (Feld `class` neben `classification`). BL-142 Nr. 2: `hash_object()` entfernen.
- BL-146 Nr. 1: Tests zu `R/spc.R:119`, `R/report.R:113` und `R/report.R:127`.
- BL-155: `msa_design()` nutzt die Helfer für den Zufallsstrom (Nr. 5.3).

### Nicht in M4p

- Vektoreingaben der Parser (BL-143) und der tolerante Parser: M4b.
- Wechsel der Vorgaben von `ambiguous`, `whole_word` und `placeholders`: Version 0.4.0.
- `R/run.R` (Beispiel mit `parse_choice()`, BL-139), `R/plan.R` (BL-146 Nr. 2), Berichtsvorlage und Vignette `validation.Rmd` (BL-146 Nr. 3 und 4, BL-147), Schutz der Suggests-Aufrufe in Vignetten und Tests: M4q.
- `R/agreement.R` (BL-132, BL-133, BL-134, BL-152): ADR-061 Nr. 11.
- Zusammenführen der Konstanten aus BL-142 Nr. 3: M4g.

### Release-Bedingungen (Betreiber)

- Vor dem Start: Die acht Volllauf-Dateien unter `inst/validation/sim/` stehen in `.Rbuildignore` (BL-114); lint und tests sind danach einmal von Hand gelaufen.
- Nach DONE: Die Prüfung auf drei Betriebssystemen ist grün, bevor M4q startet (BL-138).

---

## M4q — CRAN-Vorbereitung, Teil 2: fehlende Feldwerte, Prompt-Hash, Ränder und Texte

Ergebnis in einem Satz: `msa_design()` erzeugt keinen fehlenden Prompt mehr, `prompt_hash` hat auf allen Betriebssystemen denselben Wert, `msa_plan()` und der Bericht sind an ihren Rändern geprüft und zeigen ihre Hinweise richtig, die Vignette `validation.Rmd` zeigt die Konvergenz-Sensitivität auch ohne die Volllauf-Dateien, und das gebaute Paket bleibt unter der Größengrenze von CRAN.

Vergleichsstand in diesem Abschnitt ist das Tag `done/M4p` (`b7d4bdf`). „Wie nach M4p“ heißt: derselbe Rückgabewert, verglichen mit `identical()`, wo nichts anderes steht. Betreiberentscheidungen dazu: ADR-063.

- **K-M4q-1:** `msa_design()` endet mit einem benannten Fehler und gibt keinen Plan zurück, wenn eine Vorlage in `prompts` fehlt (`NA`) oder wenn eine Vorlage eine Ersetzungsstelle einer Spalte von `items` enthält, deren Wert bei mindestens einem Item fehlt. Die Meldung nennt im ersten Fall die Prompt-Kennungen, im zweiten je Prompt-Kennung die Spalten und die Kennungen der betroffenen Items (§M4q Nr. 1). Fehlende Werte in Spalten, die keine Vorlage nutzt, ändern nichts; für jede Eingabe ohne einen der beiden Fälle ist der Plan wie nach M4p. (Prüfweg: Test)
- **K-M4q-2:** `prompt_hash` in der Rückgabe von `msa_run()` ist für jeden Prompt die MD5-Prüfsumme der Bytefolge aus dem Prompt in UTF-8 und genau einem angehängten Zeilenvorschub (LF, Byte 0x0A); Zeilenumbrüche im Prompt gehen unverändert ein. Geprüft für Prompts mit ASCII-Text, mit Zeichen außerhalb von ASCII und mit eingebetteten Zeilenumbrüchen, gegen die zwei Rechenwege aus §M4q Nr. 2. (Prüfweg: Test)
- **K-M4q-3:** `msa_plan()` erfüllt die vier Randfälle aus §M4q Nr. 3: Schätzwerte gleich 0 und gleich 100 sind gültig, Werte außerhalb von [0, 100] enden mit dem benannten Fehler; mit `nsim = 2` sind `empse`, `mcse_bias` und `mcse_empse` endlich und folgen den Formeln aus Nr. 3.2; der Druck eines Plans mit genau einer Zeile nennt dessen wahren %GRR; ein komplexes `nsim` endet mit dem benannten Fehler zu `nsim`. (Prüfweg: Test)
- **K-M4q-4:** Im HTML-Bericht von `msa_report()` steht in Abschnitt 3 ohne Ergebnis von `msa_boot()` der Satz „Not assessed in this validation.“ kursiv als Fließtext wie in den übrigen Abschnitten und in keinem Code- oder Ausgabeblock; mit Ergebnis steht dort die Bootstrap-Tabelle mit ihrer Beschriftung. (Prüfweg: Test)
- **K-M4q-5:** Der Bericht von `msa_report()` enthält den Satz zur Lesart von `R_4s` genau dann, wenn `R_4s` zu den Regeln der übergebenen Regelkarte gehört; das gilt für beide Lesarten. (Prüfweg: Test)
- **K-M4q-6:** Ohne `inst/validation/sim/ordinal_recovery_replicates.csv` liefert `m1d_convergence_sensitivity()` die Tabellen der Konvergenz-Sensitivität aus den Ergebnisdateien nach §M4q Nr. 6. Ihre Werte stimmen mit einer vom Produkt unabhängigen Neuberechnung aus der Replikatdatei im Repo innerhalb von `ankerRef: ANK-TOL.arithmetic` überein, und die Vignette `validation.Rmd`, gerendert gegen das nach §M4q Nr. 7 aus dem Tarball installierte Paket, zeigt diese Tabellen und nennt die Ergebnisdateien als Quelle. (Prüfweg: Test)
- **K-M4q-7:** Das nach §M4q Nr. 7 gebaute Quellpaket enthält keine der acht Volllauf-Dateien (BL-114) und ist nicht größer als `ankerRef: ANK-96` (Quelltarball); die Summe der Dateigrößen des daraus installierten Pakets ist nicht größer als `ankerRef: ANK-96` (Daten und Dokumentation). (Prüfweg: Test)

### Festlegungen zu den Kriterien

**Nr. 1, fehlende Werte in `msa_design()` (K-M4q-1).**

1. Geprüft wird vor jeder Ersetzung und vor der Diagnose unbekannter Platzhalter. Endet der Aufruf mit diesem Fehler, entsteht vorher keine Warnung, auch nicht mit `placeholders = "warn"`.
2. Fehlend heißt `is.na()` des Feldwerts, für Zeichen-, Zahl-, Logik- und Faktorspalten; in einer Faktorspalte fehlt ein Feldwert auch dann, wenn seine Stufe fehlt (`is.na(as.character(x))`, etwa nach `addNA()`; ADR-064 Nr. 2.4, Wortlaut nach BL-166, ADR-065 Nr. 8). Eine leere Zeichenkette fehlt nicht.
3. Ob eine Vorlage eine Spalte nutzt, entscheidet dieselbe Regel, nach der `msa_design()` ersetzt (Ersetzungsstellen nach ADR-062 Nr. 13).
4. Bei mehr als zehn betroffenen Items nennt die Meldung die ersten zehn Item-Kennungen und die Anzahl.
5. Eingabeprüfung nach dem Muster von ADR-054 Nr. 18, ohne Übergangsfrist (ADR-063 Nr. 3). Sie ersetzt die Übergangsregel aus ADR-062 Nr. 12.2 und 12.3.
6. Unit-Tests, die einen fehlenden Prompt festschreiben (`tests/testthat/test-design-placeholders.R:100–115`), ändert der Builder mit.

**Nr. 2, `prompt_hash` (K-M4q-2).**

1. Die Definition gilt auf allen Betriebssystemen. Unter Linux und macOS ist der Wert gleich dem nach M4p, unter Windows ändert er sich (ADR-063 Nr. 4).
2. Geändert wird nur der interne Helfer `hash_text()` in `R/utils.R`; `R/run.R` bleibt unverändert.
3. Zwei Rechenwege im Abnahmetest: `tools::md5sum()` einer mit `writeBin()` geschriebenen Datei und `digest::digest(..., algo = "md5", serialize = FALSE)` der Bytefolge als Rohvektor. Unter Linux dazu der Helfer aus dem Tag `done/M4p` als Mini-Referenz.
4. `tests/testthat/test-utils-contracts.R:58–65` schreibt heute die Zeilenenden des Systems fest. Der Builder ändert den Test so, dass er auf jedem System dieselbe Bytefolge verlangt; unter Windows prüft das die CI auf drei Betriebssystemen (Release-Bedingung).

**Nr. 3, Ränder von `msa_plan()` (K-M4q-3).**

1. Gültig sind endliche Schätzwerte mit 0 ≤ Wert ≤ 100; außerhalb endet der Aufruf mit dem bestehenden Fehler „Planning scenario …: invalid %GRR estimate.“. Wie der Test die Randwerte erzeugt (Szenario mit Item-Varianz null für den Wert 100, Testattrappe für den Rechenweg), entscheidet der Reviewer.
2. Mit `nsim = 2` ist `empse` die Stichproben-Standardabweichung der zwei Schätzwerte (`stats::sd()`), `mcse_bias` ist `empse / sqrt(nsim)` und `mcse_empse` ist `empse / sqrt(2 * (nsim - 1))`. Mit `nsim = 1` bleiben `empse` und `mcse_empse` `NA`.
3. Der Druck eines Plans mit genau einer Zeile enthält die Zeile „true %GRR (study variation) …“ mit dem Wert der Spalte `grr_true` und einer Nachkommastelle.
4. `is.complex(nsim)` in `R/plan.R:90` ist unerreichbar (BL-146 Nr. 2) und entfällt. Ein komplexes `nsim` endet weiter mit „`nsim` must be a positive integer.“.

**Nr. 4, Abschnitt 3 des Berichts (K-M4q-4).**

1. Der Chunk `boot` der Vorlage `inst/templates/validation_report.Rmd` gibt Text und Tabelle wie die übrigen Abschnitte aus: `results = 'asis'`, die Tabelle über `print(knitr::kable(…))` mit derselben Beschriftung wie nach M4p.
2. Die Leser der Bootstrap-Tabelle aus K-M1c-3 und K-M3d-4 bleiben unverändert grün; die Rundung bleibt nach ANK-93.

**Nr. 5, Satz zu `R_4s` (K-M4q-5).**

1. Bedingung: `"R_4s"` steht in der Spalte `Rule` der Regelkartentabelle des Berichts, also in den Regeln der übergebenen Regelkarte. Die Vorlage prüft das selbst; `R/report.R` und `R/report-data.R` ändern sich nicht.
2. Ohne Regelkarte bleibt der Abschnitt wie nach M4p. Der Wortlaut beider Sätze bleibt.

**Nr. 6, Konvergenz-Sensitivität ohne Replikatdatei (K-M4q-6).**

1. Ergebnisdateien: `inst/validation/sim/ordinal_recovery_convergence.csv` mit den Tabellen und `inst/validation/sim/ordinal_recovery_convergence_diagnostics.csv` mit den Diagnosen, je mit den Spalten der heutigen Rückgabe von `m1d_convergence_sensitivity()` (`tables`, `diagnostics`) und einer Spalte `replicates_sha256` mit der SHA-256 der Replikatdatei, aus der sie stammen. Geschrieben wie die übrigen Ergebnisdateien: `write.csv(row.names = FALSE)`, deterministisch sortiert, Zahlen mit `format(x, digits = 15)`.
2. Der Builder erzeugt die Dateien mit einer Funktion in `inst/validation/m1d/findings.R` aus der versionierten Replikatdatei. Das ist eine Auswertung, keine Simulation und kein neuer Volllauf; die Volllauf-Dateien bleiben unverändert.
3. Lesereihenfolge in `m1d_convergence_sensitivity()`: die Replikatdatei, wenn vorhanden; sonst die Ergebnisdateien; sonst ein Rückfallsatz, der sagt, dass die Volllauf-Dateien nicht im Paket liegen, sondern im Repository und im Zenodo-Archiv des Pakets (Concept-DOI 10.5281/zenodo.24143758). Die Vignette nennt die genutzte Quelle in einem Satz. Die Prüfsumme prüft der Abnahmetest, nicht die Vignette.
4. Die Dateinamen passen auf kein Muster in `.Rbuildignore`; beide Dateien liegen im Tarball.
5. Zweiter Beleg: eine vom Produkt unabhängige Mini-Referenz des Reviewers rechnet die Tabellen aus der Replikatdatei nach den Formeln, die `inst/validation/m1d/README.md` nennt.

**Nr. 7, Bau und Größe (K-M4q-6, K-M4q-7).**

1. Bau wie `orchestrator/lib/r-check.sh`: die versionierten Dateien in ein temporäres Verzeichnis außerhalb des Repos, dort `R CMD build` mit Vignetten, dann `R CMD INSTALL` des Tarballs in eine temporäre Bibliothek. Ein gemeinsamer Bau je Testlauf in `tests/acceptance/setup-m4q.R` ist zulässig.
2. Die acht Volllauf-Dateien sind je Studie `binary_recovery`, `boot_coverage`, `ordinal_recovery` und `two_level` die Dateien `*_replicates.csv` und `*_session.txt` unter `inst/validation/sim/`.
3. Messung des Betreibers am 08.12.2026 auf `b7d4bdf`: Quelltarball 1.052.858 Byte, installiertes Paket 2.503.379 Byte (Summe der Dateigrößen), keine der acht Dateien im Tarball. Das ist kein Anker; der Test misst selbst.
4. Die Abnahmetests zu K-M4q-6 und K-M4q-7 enden im Dateinamen auf `-build` (etwa `tests/acceptance/test-m4q-7-package-size-build.R`). `MUT_TEST_EXCLUDE` nimmt sie im Mutationslauf aus (ADR-063 Nr. 10). Alle übrigen Abnahmetests von M4q bauen das Paket nicht und rendern keine Vignette.

### Dokumentation in diesem Meilenstein (Code-Review, kein eigenes Kriterium)

- `?msa_design`: die Regel aus Nr. 1 statt des Satzes zum fehlenden Prompt (`R/design.R:43–45`).
- `NEWS.md`: je Änderung ein Eintrag: der Fehler in `msa_design()` (ersetzt den Satz „Missing templates and used missing field values retain their existing missing-prompt behavior.“), die Definition von `prompt_hash` mit dem Hinweis auf geänderte Werte unter Windows, der Bericht (Abschnitt 3, Satz zu `R_4s`, Satz zu fehlenden Werten), die Ergebnisdateien der Konvergenz-Sensitivität. Als bekannte Grenze BL-139: Nach `resume = TRUE` aus einem CSV-Speicher wird eine Antwort, die genau „NA“ lautet, als fehlend gelesen; SQLite-Speicher sind nicht betroffen.
- `vignettes/llmsa.Rmd`: dieselbe Grenze beim CSV-Speicher (Z. 76–84).
- `vignettes/validation.Rmd`: „must ensure“ statt „supplies“ im Satz zur Laufzuordnung (BL-146 Nr. 4, Z. 447). Zu BL-147 die Delta-Methode als benanntes Verfahren mit Quelle (van der Vaart 1998, Asymptotic Statistics, Cambridge University Press, Kapitel 3, doi:10.1017/CBO9780511802256; zum Monte-Carlo-Fehler Koehler, Brown und Haneuse 2009, The American Statistician 63(2), 155–162, doi:10.1198/tast.2009.0030, mit dem Verweis auf die Delta-Methode in §4.1), die Formeln für den Monte-Carlo-Standardfehler des Variationskoeffizienten und von 1/ARL ausgeschrieben, ohne den Hinweis auf die offene Entscheidung zu ACC-9 und ohne Bestehensschwelle (Z. 455–456, Z. 504–509). Der Abschnitt zur Konvergenz-Sensitivität nach Nr. 6.3.
- Berichtsvorlage: Der Satz „Missing values are not reported.“ (BL-140 Nr. 2) sagt, was die Tabelle zeigt: „not reported“ steht für Aufrufe ohne Wert und kann neben beobachteten Werten stehen.
- `inst/validation/sim/README.md` und `inst/validation/m1d/README.md`: wo die Volllauf-Dateien liegen (Repository, Zenodo) und welche Ergebnisdateien das Paket enthält.
- `man/llmsa-package.Rd`: aus roxygen2 neu erzeugt und mit `DESCRIPTION` abgeglichen (BL-161).

### Dateien

Unter `R/` ändern sich nur `design.R`, `utils.R` und `plan.R`; `R/run.R` bleibt unverändert (ADR-063 Nr. 1). Jede weitere geänderte Datei unter `R/` wird vom Mutationsgate vollständig mutiert und ist deshalb ein Befund im Code-Review. Dazu `inst/templates/validation_report.Rmd`, `inst/validation/m1d/findings.R`, die zwei Ergebnisdateien aus Nr. 6, `inst/validation/sim/README.md`, `inst/validation/m1d/README.md`, `vignettes/validation.Rmd`, `vignettes/llmsa.Rmd`, `man/` (aus roxygen), `tests/testthat/` und `NEWS.md`. Unit-Tests, die das Verhalten nach M4p an den geänderten Stellen festschreiben, ändert der Builder mit; bekannt sind `test-design-placeholders.R:100–115` und `test-utils-contracts.R:58–65`.

### Backlog in diesem Meilenstein

- BL-153 (Nr. 1), BL-162 (Nr. 2), BL-141 (Nr. 4), BL-114 (Nr. 6, Nr. 7, READMEs).
- BL-146 Nr. 1 für `R/plan.R` (Tests zu Z. 113, 140 und 151) und Nr. 2 (Nr. 3), Nr. 3 (Nr. 5), Nr. 4 (Vignette).
- BL-147 (Vignettentext), BL-140 Nr. 2 (Berichtsvorlage), BL-161 (`man/llmsa-package.Rd`).
- BL-158 für `R/design.R`: die eigenen Meldungstexte in `test-design-placeholders.R:14–16` als solche kennzeichnen; ein Test prüft `conditionCall()` der Warnung zu unbekannten Platzhaltern.

### Prüfung ohne Suggests

Das Gate lint prüft ab M4q zweimal: wie bisher und mit `_R_CHECK_DEPENDS_ONLY_=true` (ADR-063 Nr. 6). Neue Aufrufe von Suggests-Paketen in Beispielen, Tests und Vignetten brauchen deshalb einen Schutz (`requireNamespace()`, `skip_if_not_installed()`). Am Stand `b7d4bdf` ist dieser Lauf grün.

### Nicht in M4q

- `R/run.R`: BL-139 (Leser des CSV-Speichers), das Beispiel `parse_choice(lv)` in `?msa_run` und die Beschreibung von `prompt_hash` in `?msa_run` (BL-163): M4c.
- BL-140 Nr. 1 (`R/report-data.R`) und Nr. 3 (`R/backends.R`): M4c.
- BL-127 bis BL-130 (`R/robustness.R`): M7a.
- BL-158 für `R/parse.R` und `R/report.R`: M4b und M4g.
- `R/agreement.R` (BL-132, BL-133, BL-134, BL-152): ADR-061 Nr. 11.
- Wechsel der Vorgaben von `ambiguous`, `whole_word` und `placeholders`: Version 0.4.0.

### Release-Bedingungen (Betreiber)

- Vor dem Start: Der Einbau nach ADR-063 ist gepusht und die Prüfung auf drei Betriebssystemen für diesen Stand grün. In `orchestrator/config.env` stehen `LINT_CMD` mit dem zweiten Prüflauf, `MUT_TEST_EXCLUDE` mit den `-build`-Tests und `AUTONOMY_LEVEL=0`.
- Nach DONE: Die Prüfung auf drei Betriebssystemen ist grün; unter Windows prüft sie auch den Hash (Nr. 2.4).
- Vor dem Tag der Version 0.3.0: Live-Lauf von `backend_ellmer()` nach ADR-063 Nr. 11 (BL-17) und Prüfung mit Handbuch, `R CMD check --as-cran` ohne `--no-manual` (BL-157).

---

## M4r — CRAN-Vorbereitung, Teil 3: Skala in `msa_agreement()`, Rand und Folge in `msa_bias()`, Abschnitt 2 des Berichts

Ergebnis in einem Satz: `msa_agreement()` rechnet nicht mehr mit einer Skala, in der ein Eintrag fehlt oder mehrfach steht, `msa_bias()` gibt den Achsenabschnitt und seinen t-Wert auch dann richtig aus, wenn die Steigung unter die darstellbare Größe fällt, nennt die Bedingungen in fester Folge und sagt bei zwei Beobachtungen mit konstanten Zielwerten, warum R² fehlt, und der Bericht zeigt in Abschnitt 2 ohne Laufdaten seinen Hinweis als Fließtext.

Vergleichsstand in diesem Abschnitt ist das Tag `done/M4q` (`c6cdb54`). „Wie nach M4q“ heißt: derselbe Rückgabewert, verglichen mit `identical()`, und dieselben Warnungen und Meldungen, wo dieser Abschnitt nichts anderes sagt (Nr. 2.7, Nr. 3.4). Endet der Aufruf nach M4q mit einem Fehler, genügt ein Fehler; die Meldung wird nicht verglichen (wie ADR-062 Nr. 1.3). Betreiberentscheidungen dazu: ADR-065.

- **K-M4r-1:** `msa_agreement()` endet mit einem benannten Fehler, der `levels` nennt, und gibt kein Ergebnis zurück, wenn ein übergebenes `levels` einen fehlenden Eintrag enthält oder einen Eintrag mehrfach; verglichen werden die Einträge als Text (§M4r Nr. 1). Bei mehrfachen Einträgen nennt die Meldung jeden davon. Das gilt mit und ohne `reference`, für jede Stufe von `weights` und für beide Werte von `fleiss`. Für jedes andere `levels` und ohne übergebenes `levels` ist die Rückgabe wie nach M4q. (Prüfweg: Test)
- **K-M4r-2:** Ist die Steigung einer Regression von `msa_bias()` in den Einheiten der Daten dem Betrag nach kleiner als die kleinste normalisierte Gleitkommazahl, auch wenn sie dabei 0 wird, dann stimmt `intercept` dieser Regression mit der Rechnung auf den skalierten Daten nach §M4r Nr. 2 überein und, wo er bestimmt ist, auch `t_intercept`, beide innerhalb von `ankerRef: ANK-TOL.package_compare`; das gilt für die Handbuchregression und für die Regression auf Item-Mittelwerten. Ist die ausgegebene Steigung 0, der Koeffizient der Regression auf den skalierten Daten aber nicht, gibt der Aufruf eine Meldung aus, die die Regression nennt, und derselbe Satz steht in `linearity_note`; in jedem anderen Fall entsteht diese Meldung nicht. (Prüfweg: Test)
- **K-M4r-3:** `msa_bias()$by_condition` nennt die beobachteten Bedingungen aufsteigend nach `model_id` und innerhalb eines Modells aufsteigend nach `prompt_id` (§M4r Nr. 3.1). Die Folge hängt nicht von der Reihenfolge der Zeilen in `runs` ab: Nach jeder Permutation der Zeilen stehen dieselben Bedingungen in derselben Folge, und jede Zeile stimmt mit der Zeile vor der Permutation überein, mit `identical()` oder innerhalb von `ankerRef: ANK-TOL.arithmetic` nach §M4r Nr. 3.2. Gegenüber M4q ändert sich nur die Folge: Jede Zeile ist nach Abgleich über `prompt_id` und `model_id` wie nach M4q. `print()` zeigt die Bedingungen in dieser Folge. (Prüfweg: Test)
- **K-M4r-4:** Hat eine Regression von `msa_bias()` genau zwei Beobachtungen und sind deren Zielwerte numerisch konstant, dann steht in `linearity_note` unmittelbar nach dem bisherigen Satz dieser Regression zu den fehlenden Restfreiheitsgraden der Satz „R-squared is undefined for numerically constant targets.“, und die Meldungen des Aufrufs enthalten ihn; `r_squared` dieser Regression ist `NA`. Sind die Zielwerte nicht konstant, sind Hinweis und Meldungen wie nach M4q. (Prüfweg: Test)
- **K-M4r-5:** Im HTML-Bericht von `msa_report()` steht in Abschnitt 2 ohne übergebenes `runs` der Satz „Not assessed in this validation.“ kursiv als Fließtext wie in den übrigen Abschnitten und in keinem Code- oder Ausgabeblock; mit `runs` steht dort die Tabelle der geplanten und gültigen Antworten mit ihrer Beschriftung. (Prüfweg: Test)

### Festlegungen zu den Kriterien

**Nr. 1, `levels` in `msa_agreement()` (K-M4r-1).**

1. Geprüft wird ein übergebenes `levels` nach der Umwandlung mit `as.character()`: Kein Eintrag ist `NA`, kein Eintrag steht mehrfach. Der Typ von `levels` bleibt frei wie bisher (Zeichen-, Zahl- und Faktorvektoren). Bei einem Faktor zählen die Beschriftungen; eine fehlende Stufe (`addNA()`) ist ein fehlender Eintrag (wie ADR-064 Nr. 2.4). Eine leere Zeichenkette ist ein gültiger Eintrag.
2. Die Prüfung steht nach den bestehenden Prüfungen von `weights`, `fleiss` und der Spalten von `runs` und vor dem Lesen der Referenz. Endet der Aufruf mit diesem Fehler, entsteht vorher keine Warnung und keine Meldung.
3. Die Meldung ist englisch und nennt `levels`. Bei mehrfachen Einträgen nennt sie jeden mehrfachen Eintrag einmal, in doppelten Anführungszeichen wie die übrigen Meldungen der Funktion (`encodeString(quote = '"')`). `conditionCall()` ist `NULL` (ADR-052 Nr. 17.1.6). Benannter Fehler nach ADR-062 Nr. 1.1.
4. Eine leere und eine einelementige Skala sind keine Fälle dieses Fehlers; ihr Verhalten bleibt wie nach M4q.
5. Eingabeprüfung nach dem Muster von ADR-054 Nr. 18, ohne Übergangsfrist (ADR-065 Nr. 2). Die Signatur und ANK-02 ändern sich nicht.
6. Hintergrund (kein Kriterium): Mit `levels = c("A", "B", "A", "C")` rückte die Kategorie C bisher auf Position 4; für drei Items mit den Antwortpaaren (A, B), (A, C) und (A, A) ergab die Intervallmetrik ein Alpha von −3/22 statt −4/21, ohne Meldung (QA-M3a-001).

**Nr. 2, Unterlauf der Steigung (K-M4r-2).**

1. *Rechnung auf skalierten Daten:* Für die Referenzen x und die Zielwerte y einer Regression (Abweichungen oder Item-Mittelwerte der Abweichungen) und zwei positive Einheiten u und v sind x′ = x / u und y′ = y / v. Die einfache lineare Regression von y′ auf x′ hat den Achsenabschnitt a′ und, bei mindestens einem Restfreiheitsgrad und Reststreuung über null, dessen t-Wert t′. Sollwerte sind `intercept` = v · a′ und `t_intercept` = t′; verglichen werden `intercept / v` mit a′ und `t_intercept` mit t′. Der Test wählt u und v als Zweierpotenzen oder als Werte der Daten so, dass x′ und y′ in der Größenordnung von 1 liegen.
2. *Referenzfall* (QA-M3a-001): vier Items mit je einem Wert, Referenzen 0, 1e200, 2e200 und 3e200, Abweichungen 1e-200, 0, 0 und 0. Mit u = 1e200 und v = 1e-200 sind x′ = (0, 1, 2, 3) und y′ = (1, 0, 0, 0): Sxx = 5, Sxy = −1,5, Steigung −0,3, Achsenabschnitt a′ = 0,7, Restquadratsumme 0,3 bei zwei Freiheitsgraden, t′ = √(14/3). Die Steigung in den Einheiten der Daten wäre −3 · 10⁻⁴⁰¹ und ist nicht darstellbar. Erwartet für beide Regressionen: `intercept / 1e-200` gleich 0,7, `t_intercept` gleich √(14/3), `slope` gleich 0 und die Meldung. Bisher gab `msa_bias()` den Achsenabschnitt 2,5e-201 aus.
3. Zwei Belege je Fall: die geschlossene Rechnung nach den Formeln der einfachen linearen Regression, vom Reviewer unabhängig vom Produkt gerechnet, und `stats::lm()` auf den skalierten Daten.
4. `intercept` ist der Wert der Geraden an der Referenz 0. Liegt die Referenz 0 unter den Referenzwerten, stimmt `intercept` innerhalb derselben Toleranz, in skalierten Einheiten, mit `linearity_band$fit` an dieser Stelle überein.
5. Die Regel für `intercept` gilt in jedem Zweig, der Koeffizienten ausgibt, also auch ohne Restfreiheitsgrade und bei numerisch verschwindender Reststreuung; `t_intercept` ist dort wie bisher `NA`. Erreichbar ist das etwa mit zwei Referenzwerten 0 und R und je zwei gleichen Werten je Item: Die Abweichungen sind an der Referenz 0 gleich a und an der Referenz R gleich 0, der Achsenabschnitt ist a.
6. Weitere Fälle: Neben einer großen Referenz ist eine sehr kleine Abweichung ungleich 0 nicht darstellbar; solche Abweichungen liegen deshalb an Items mit der Referenz 0. Mindestens ein Fall hat mehrere verschiedene Werte am Item mit der Referenz 0, sodass sich beide Regressionen unterscheiden. Mindestens ein Fall hat eine Steigung, die subnormal ist und nicht 0 wird, mit so wenigen gültigen Bits, dass der bisherige Fehler über der Toleranz läge (Verhältnis v / u von 2⁻¹⁰⁶⁴); dort entsteht die Meldung nicht.
7. Für alle übrigen Daten gilt K-M3a-6 unverändert. Gegenüber M4q dürfen sich `intercept` und `t_intercept` dort nur in den letzten Stellen ändern, weil der Plan den Achsenabschnitt immer auf den skalierten Daten rechnen kann: Geprüft wird an Daten in der Größenordnung von 1 innerhalb von `ankerRef: ANK-TOL.arithmetic`. Die übrigen Felder sind wie nach M4q. Die bestehenden Tests zu Regressionen am Rand des Zahlbereichs (`tests/testthat/test-bias-linearity.R:224–265`) bleiben grün.
8. *Meldung:* `message()`, englisch. Sie nennt die Regression mit ihrem Etikett („Handbook regression“ oder „Regression on item means“) und enthält das Wort `slope`. Derselbe Satz steht wie die übrigen Hinweise der Regression in `linearity_note`. Maßgeblich ist der Koeffizient, den `msa_bias()` auf den zentrierten und skalierten Daten rechnet: Ist er exakt 0, entsteht keine Meldung, und die Koeffizienten sind wie nach M4q (`tests/testthat/test-bias-linearity.R:224–230`). Testfälle wählen Daten, bei denen er exakt 0 oder deutlich von 0 verschieden ist.

**Nr. 3, Folge der Bedingungen (K-M4r-3).**

1. Die Folge ist die von v0.1.0 (`split()` über `prompt_id` und `model_id`) und die der Tabellen `repeatability` und `accuracy` von `msa_agreement()` (`stats::aggregate()` nach `prompt_id + model_id`): je Spalte die Werte in der Folge von `sort()`, bei einer Faktorspalte in der Folge der Stufen; `prompt_id` läuft am schnellsten. v0.2.0 gab die Bedingungen in der Folge ihres ersten Auftretens aus.
2. „Stimmt überein“ nach einer Permutation der Zeilen: `identical()` für `prompt_id`, `model_id`, `n` und `n_excluded`. Für die übrigen Spalten `identical()`, wenn die Permutation die Reihenfolge der Zeilen innerhalb jeder Bedingung erhält, sonst Übereinstimmung innerhalb von `ankerRef: ANK-TOL.arithmetic` an Daten in der Größenordnung von 1, weil sich die Summationsfolge ändert. Ein Vergleich aller Spalten mit `identical()` nach beliebiger Permutation hinge vom letzten Bit der Summen ab; ohne long double (macOS auf arm64, BL-137) trifft das schon `mean()`. Die Unit-Tests des Builders folgen derselben Regel.
3. Es bleiben genau die beobachteten Bedingungen, auch solche ohne gültiges Paar; nicht beobachtete Kombinationen werden nicht ergänzt (ADR-052 Nr. 17.2.4 und 17.2.5). Eine fehlende Kennung bildet wie nach M4q eine eigene Bedingung; sie steht in ihrer Spalte hinter allen Werten. Es gilt weiter `n + n_excluded` gleich der Zahl der Eingabezeilen, gesamt und je Bedingung (ADR-052 Nr. 17.2.3).
4. Geordnet werden nur die Bedingungen. Die Rechnung je Bedingung, die Einheiten der Alpha-Rechnung in `msa_agreement()` und die Item-Gruppen der Regression auf Item-Mittelwerten behalten ihre Summationsfolge; deshalb sind `msa_agreement()` und die übrigen Felder von `msa_bias()` wie nach M4q, ausgenommen die Fälle nach Nr. 2 und Nr. 4. Die Meldungen je Bedingung entstehen in der Folge von `by_condition`; gegenüber M4q sind es dieselben Meldungen in dieser Folge.
5. Die Tests nutzen Kennungen, deren Folge nicht von der Locale abhängt (Kleinbuchstaben und Ziffern gleicher Länge). `sort()` ordnet nach der Locale der Sitzung; Kennungen mit gemischter Groß- und Kleinschreibung stünden unter Windows oder in der C-Locale in anderer Folge.
6. Abschnitt 5 des Berichts gibt `by_condition` in der gespeicherten Folge aus (Chunk `bias` der Vorlage); die Vorlage ändert sich dafür nicht.

**Nr. 4, Hinweis bei zwei Beobachtungen (K-M4r-4).**

1. Numerisch konstant heißt wie bisher: Standardfehler 0 oder kleiner als das Zehnfache der Maschinengenauigkeit mal dem Betrag des Mittelwerts (ADR-052 Nr. 17.3.2). Der Grund für das fehlende R² gehört nach ADR-052 Nr. 17.3.6 in den Hinweis; im Zweig ohne Restfreiheitsgrade fehlt er bisher.
2. Der bisherige Satz „… has no residual degrees of freedom; inference and the confidence band are undefined.“ bleibt wortgleich. `tests/fuzz/test-m3a-qa-fuzz.R:296–301` schreibt die Folge der zwei bisherigen Sätze bei nicht konstanten Zielwerten fest und bleibt grün.
3. Der neue Satz entsteht in derselben Meldung wie der bisherige Satz, der die Regression nennt, und steht dort unmittelbar dahinter (ADR-052 Nr. 17.3.7: Ein Hinweis nennt die betroffene Rechnung).
4. Jede der zwei Regressionen kann für sich betroffen sein: Bei zwei Items mit mehreren Werten hat nur die Regression auf Item-Mittelwerten zwei Beobachtungen.

**Nr. 5, Abschnitt 2 des Berichts (K-M4r-5).**

1. Der Chunk `counts` der Vorlage `inst/templates/validation_report.Rmd` gibt Text und Tabelle wie die übrigen Abschnitte aus: `results = 'asis'`, die Tabelle über `print(knitr::kable(…))` mit derselben Beschriftung wie nach M4q („Planned and valid responses per prompt variant and model.“). Der Chunk `counts-note` und seine Sätze bleiben.
2. Geprüft wird im HTML wie bei K-M4q-4 (ADR-064 Nr. 5).
3. Der Abnahmetest baut das Paket nicht und rendert keine Vignette; sein Dateiname endet nicht auf `-build`, und er läuft im Mutationslauf mit. Den Bericht ohne `runs` kann er aus `tests/acceptance/setup-m4q.R` übernehmen.

### Dokumentation in diesem Meilenstein (Code-Review, kein eigenes Kriterium)

- `?msa_agreement`: `levels` ohne fehlende und ohne mehrfache Einträge, sonst ein Fehler.
- `?msa_bias`: unter Details der Satz, dass die Überdeckung des Biasintervalls nur für unabhängige Abweichungen belegt ist und das Intervall bei korrelierten Wiederholungen eines Items zu schmal ausfällt (BL-152; ADR-052 Nr. 12.1; die Vignette nennt die Einschränkung in `vignettes/validation.Rmd:404–405`). Dazu die Folge von `by_condition`, die Meldung beim Unterlauf der Steigung und der Satz zu R² bei zwei Beobachtungen.
- `NEWS.md`: je Änderung ein Eintrag: der Fehler zu `levels` als Eingabeprüfung, die sofort wirkt; Achsenabschnitt, t-Wert und Meldung beim Unterlauf der Steigung; die Folge von `by_condition` mit dem Hinweis, dass v0.2.0 die Folge des ersten Auftretens ausgab; der Hinweis zu R²; Abschnitt 2 des Berichts.
- `vignettes/validation.Rmd`, Absatz zur Delta-Methode (Z. 458–465): „Cambridge University Press“ hinter dem Buchtitel ergänzen (BL-165 Nr. 3) und „point to this method“ statt „discuss this method“ schreiben. Abschnitt 4.1 von Koehler, Brown und Haneuse (2009) nennt die Delta-Methode in einem Satz und verweist auf van der Vaart (1998, Kapitel 3); er behandelt sie nicht (BL-166 Nr. 3, ADR-065 Nr. 10). Sonst ändert sich die Vignette nicht.

### Dateien

Unter `R/` ändert sich nur `agreement.R` (ADR-065 Nr. 1). Jede weitere geänderte Datei unter `R/` wird vom Mutationsgate vollständig mutiert und ist deshalb ein Befund im Code-Review. Dazu `inst/templates/validation_report.Rmd`, `vignettes/validation.Rmd`, `man/msa_agreement.Rd` und `man/msa_bias.Rd` (aus roxygen), `tests/testthat/` und `NEWS.md`. Unit-Tests, die das Verhalten nach M4q an den geänderten Stellen festschreiben, ändert der Builder mit; bekannt ist keiner: Die bestehenden Tests lesen `by_condition` über die Kennungen. Der Name `acmg_modal()` bleibt in der Hilfe zu `msa_agreement()` und im Bericht stehen (ADR-052 Nr. 16.4; `tests/e2e/test-m3a-qa-e2e.R:323` und `:352`).

### Backlog in diesem Meilenstein

- BL-132 (Nr. 1 und Nr. 2), BL-133 (Nr. 3 und Nr. 4), BL-164 (Nr. 5), BL-152 (Dokumentation), BL-165 Nr. 3 und BL-166 Nr. 3 (Vignette).
- BL-134 Nr. 1: die Momentaufnahmen eigener Fehlertexte in `tests/testthat/test-agreement-m3a.R` (Z. 7–20, Z. 217–238) und `tests/testthat/test-bias-linearity.R` (Z. 359–417) als eigene Ausgabe kennzeichnen.
- BL-134 Nr. 2: Unit-Tests nach der Maßnahme des Eintrags: ein nicht gekreuzter Plan (Einheiten der Alpha-Rechnung und `by_condition`), ein Scheitel außerhalb des Bereichs bei q > 0, die Restgrenze bei 9 ε, 10 ε und 11 ε, eine Bedingung mit einer Zeile unter einem zweiten Modell. Die übrigen in Nr. 2 genannten Stellen (genau zwei paarbare Werte, Spaltentypen, Breite der Konfliktwerte, Klasse von `level`) schließt der Builder, soweit ein Test ohne Eingriff ins Produkt sie trifft. Im Code-Review zählt, ob die vier Tests vorhanden sind und die genannten Mutanten treffen; Überlebende an den übrigen Stellen sind nonblocking und bleiben im Eintrag (ADR-035 Nr. 1).
- BL-134 Nr. 3: keine Maßnahme. Äquivalenzanträge nur einzeln über `MUT-EQUIV.json`, wenn das Gate sie braucht.
- BL-165 Nr. 2: `tests/testthat/test-report-m4q.R:64` prüft die Zelle „not reported“ der Metadatentabelle.
- BL-167: Das Code-Review liest den Diff des Betreiber-Commits `ffb138d` mit (`tests/testthat/test-m1d-findings.R`).

### Nicht in M4r

- `R/design.R` (BL-165 Nr. 1) und `inst/validation/m1d/findings.R` (BL-165 Nr. 4): beim nächsten Eingriff in die Datei (ADR-065 Nr. 7).
- `R/run.R` (BL-139, BL-163) sowie BL-140 Nr. 1 und Nr. 3: M4c. BL-127 bis BL-130: M7a. BL-158 für `R/parse.R` und `R/report.R`: M4b und M4g.
- Die Befunde der statischen Prüfung für CRAN in anderen Dateien (BL-168).
- Ein Standardfehler für Fleiss' Kappa: nicht in 0.3.0 (ADR-052 Nr. 7.1 und Nr. 16.2).
- Wechsel der Vorgaben von `ambiguous`, `whole_word` und `placeholders`: Version 0.4.0.

### Release-Bedingungen (Betreiber)

- Vor dem Start: Der Einbau nach ADR-065 ist gepusht und die Prüfung auf drei Betriebssystemen für diesen Stand grün. In `orchestrator/config.env` steht `AUTONOMY_LEVEL=0`.
- Nach DONE: Die Prüfung auf drei Betriebssystemen ist grün (BL-138).
- Vor dem Tag der Version 0.3.0: wie in §M4q der Live-Lauf von `backend_ellmer()` (BL-17) und die Prüfung mit Handbuch (BL-157).

---

## M4a — Ausfallarten: `msa_failures()`, Abschnitt „Non-evaluable responses“ und der Anschluss `sections` in `msa_report()`

Ergebnis in einem Satz: `msa_failures()` stuft jeden Aufruf eines Laufs nach einer festen Vorrangfolge in genau eine von elf Ausfallarten ein, ohne eine gespeicherte Zeile zu ändern, berichtet inhaltliche Ausfälle je Modell und Prompt mit einer exakten Grenze auf Itemebene und Backendfehler nur beschreibend je Block und Stunde, und `msa_report()` nimmt über das neue Argument `sections` Ergebnisobjekte auf und zeigt sie hinter Abschnitt 9.

Vergleichsstand in diesem Abschnitt ist Version 0.3.0 (Commit `8f02cd1`). „Wie in 0.3.0“ heißt: derselbe Rückgabewert, verglichen mit `identical()`, und dieselben Warnungen und Meldungen. Betreiberentscheidungen dazu: ADR-069 (gemeinsame Regeln in Nr. 3 bis Nr. 9, dieser Meilenstein in Nr. 10).

- **K-M4a-1:** `msa_failures(runs)$calls` enthält für jeden Aufruf des Plans und jede Zeile von `runs` genau eine Zeile, und `status` ist dort der erste zutreffende Code der Vorrangfolge von §M4a Nr. 1; das gilt für jede Kombination des Generators nach §M4a Nr. 1.9 (Umfang und Seed der erzeugten Antworttexte: `ankerRef: ANK-TOL.parser_cases`), verglichen mit einer vom Produkt unabhängigen Umsetzung der Tabelle. (Prüfweg: Test)
- **K-M4a-2:** In `msa_failures()$summary` ist `upper` je Zeile die exakte einseitige obere Grenze nach Clopper und Pearson für `items_nonevaluable` von `items` zum Niveau `conf_level`: Sie stimmt mit `stats::binom.test(x, n, alternative = "less", conf.level = conf_level)$conf.int[2]` und mit der geschlossenen Rechnung nach §M4a Nr. 3.3 überein, je innerhalb von `ankerRef: ANK-TOL.package_compare`, auch bei x = 0 und bei x = n. (Prüfweg: Test)
- **K-M4a-3:** Aufrufe mit `backend_error`, `timeout` oder `not_run` gehen in keine Itemzahl und in keine Zerlegung ein: `items`, `items_nonevaluable`, `prop_items` und `upper` jeder Zeile von `$summary` und das Feld `$decomposition` sind gleich denen des Aufrufs auf denselben Daten ohne diese Aufrufe (§M4a Nr. 4.3), und `$backend` nennt sie je Block, Stunde und Code mit Anzahl, erstem und letztem Zeitstempel. (Prüfweg: Test)
- **K-M4a-4:** Auf den zwei AP1-Läufen (geschützte Dateien nach §M4a Nr. 7) stimmen die Zählungen von `msa_failures(by = c("model", "prompt", "block"))` je Modell, Prompt, Block und Code und, mit `by = c("model", "prompt")`, die Zahl der Items und der Items mit mindestens einem inhaltlichen Ausfall je Modell und Prompt mit `ankerRef: ANK-97` überein; der Abnahmetest schlägt fehl, wenn eine der Dateien fehlt. (Prüfweg: Test)
- **K-M4a-5:** Auf dem konstruierten Satz (`ankerRef: ANK-98`) gleichen die gewichtete und die ungewichtete Precision und der gewichtete und der ungewichtete Recall der Einstufung `refusal`, die `msa_failures(labels = , refusal_patterns = )` ausgibt, den von Hand gerechneten Werten des Ankers innerhalb von `ankerRef: ANK-TOL.arithmetic`; ohne `labels` ist `$refusal_validation$status` gleich `"not validated"`. (Prüfweg: Test)
- **K-M4a-6:** Mit `sections = list(f)` für ein Ergebnis `f` von `msa_failures()` enthält der HTML-Bericht von `msa_report()` hinter Abschnitt 9 genau einen weiteren Abschnitt mit der Überschrift „10. Non-evaluable responses“, und jede dort gedruckte Zahl gleicht dem Wert in `f` in den Formaten von §M4a Nr. 6.4; ohne `sections` endet der Bericht mit Abschnitt 9. (Prüfweg: Test)
- **K-M4a-7:** Mit `decompose = TRUE` enthält `$decomposition` einen Fit genau dann, wenn die Bedingungen von §M4a Nr. 5.2 gelten (Mindestzahl: `ankerRef: ANK-TOL.decompose_min_events`); dann stimmt `msa_grr()` auf diesem Fit mit `msa_grr()` auf dem direkten Aufruf von `msa_fit()` nach §M4a Nr. 5.3 am selben Stand überein (`identical()`), sonst ist `$decomposition$status` gleich `"not estimated"`, und `reason` nennt `too_few_events` oder `separation`. (Prüfweg: Test)

### Festlegungen zu den Kriterien

**Nr. 1, Vorrangfolge (K-M4a-1).**

1. Die erste zutreffende Zeile gilt; die Abbildung ist vollständig und eindeutig.

   | Rang | Code | Bedingung |
   |---|---|---|
   | 0 | `not_run` | Der Plan enthält den Aufruf, `runs` enthält keine Zeile dazu (Nr. 1.6) |
   | 1 | `timeout` | `error` ist belegt und meldet keine leere Antwort (Nr. 1.3), und der Fehlertext enthält `timed out` oder `timeout` ohne Rücksicht auf Groß- und Kleinschreibung, oder eine Spalte `http_status` nennt 408 oder 504 |
   | 1 | `backend_error` | `error` ist belegt und meldet keine leere Antwort, und die Zeile ist kein `timeout` |
   | 2 | `ok` | `value` ist belegt und, wenn `levels` übergeben ist, eine der Stufen |
   | 3 | `truncated` | `finish_reason` ist `length` |
   | 4 | `content_filter` | `finish_reason` ist `content_filter` |
   | 5 | `empty` | Der Inhalt ist leer (Nr. 1.4) |
   | 6 | `refusal` | Ein Muster der Liste trifft `response` (Nr. 2) |
   | 7 | `out_of_scale` | `value` ist belegt |
   | 8 | `ambiguous` | `levels` ist übergeben, und `response` nennt mindestens zwei verschiedene Stufen (Nr. 1.5) |
   | 9 | `parse_error` | sonst |

2. „Belegt“ heißt: nicht `NA` und nicht die leere Zeichenkette. Inhaltliche Ausfälle sind die Codes der Ränge 3 bis 9; einen inhaltlichen Status hat ein Aufruf mit `ok` oder einem inhaltlichen Ausfall. Ein gültiger Wert geht vor: Eine Antwort mit `finish_reason` `length`, aus der der Parser einen gültigen Wert liest, ist `ok`.
3. Eine leere Antwort meldet ein Fehlertext, der mit `Empty response:` beginnt; das sind die vier Texte, mit denen `msa_run()` leere Antworten als Fehlerzeilen führt (`R/run.R:88–96`, ADR-053 Nr. 19.2). Solche Zeilen sind kein Backendfehler: Mit `finish_reason` `length` sind sie `truncated`, mit `content_filter` `content_filter`, sonst `empty`.
4. Der Inhalt ist leer, wenn `error` eine leere Antwort meldet oder `response` fehlt (`NA`) oder nur aus Leerraum besteht. Fehlt die Spalte `response`, gilt kein Inhalt als leer, und kein Muster trifft.
5. Stufen im Text (Rang 8) werden gesucht wie in `parse_choice(whole_word = TRUE)`: Die Antwort wird an allem, was weder Buchstabe noch Ziffer ist, in Wörter zerlegt, Groß- und Kleinschreibung zählt nicht, eine Stufe aus mehreren Wörtern trifft als Wortfolge, und längere Stufen gehen vor, sodass „likely pathogenic“ nicht zusätzlich als „pathogenic“ zählt. `R/parse.R` ändert sich dafür nicht.
6. Der Plan ist das Attribut `design` von `runs` (gesetzt von `msa_run()` und `as_msa_runs(design = )`). Ein Aufruf ist durch `block`, `item_id`, `prompt_id`, `model_id` und `rep` bestimmt, bei einem Lauf mit Versuchsarmen (Spalte `arm`, §M4c) zusätzlich durch `arm`; fehlt `block`, gilt Block 1. Ohne Plan gibt es kein `not_run`. Zeilen von `runs` ohne Planzeile werden eingestuft wie alle anderen. Enthält `runs` denselben Aufruf mehrfach, endet `msa_failures()` mit einem Fehler, der die Zahl der mehrfachen Aufrufe nennt.
7. `finish_reason` ist das Feld dieses Namens im JSON-Objekt der Spalte `meta`, verglichen in Kleinbuchstaben. Ohne Spalte `meta`, bei fehlendem oder unlesbarem Eintrag und ohne das Feld ist es unbekannt. Belegt sind die Werte `stop`, `length`, `tool_calls`, `content_filter` und `function_call` der Chat-Completions-Schnittstelle von OpenAI und zusätzlich `error` bei OpenRouter; andere Werte eines Anbieters werden nicht übersetzt. Enthält `meta` mindestens einen belegten Eintrag und ist jsonlite nicht installiert, endet `msa_failures()` mit einem Fehler, der jsonlite nennt.
8. `status_detail` ist bei `refusal` die Kennung des ersten treffenden Musters in der Folge der Liste, bei `empty` ohne bekanntes `finish_reason` der Text `finish_reason_unknown` und sonst `NA`. Enthält `runs` eine Spalte `status` (Import aus einem anderen System), gilt je Zeile deren belegter Eintrag statt der Einstufung, und `status_detail` wird aus `runs` übernommen, wo die Spalte vorhanden ist; ein Eintrag außerhalb der elf Codes und ein `ok` ohne belegtes `value` sind Fehler, die die Zeilen zählen.
9. *Generator des Abnahmetests:* alle Kombinationen aus Planzeile vorhanden oder nicht, Zeile in `runs` vorhanden oder nicht, `error` (fehlt, Backendtext, Text mit Zeitüberschreitung, jeder der vier Texte für leere Antworten), `http_status` (Spalte fehlt, 200, 408, 429, 504), `finish_reason` (unbekannt, `stop`, `length`, `content_filter`, `error`), `response` (fehlt, leer, nur Leerraum, Verweigerungstext, Text mit einer Stufe, Text mit zwei Stufen, sonstiger Text), `value` (fehlt, Stufe, keine Stufe) und `levels` (übergeben oder nicht). Die sonstigen Texte erzeugt der Test mit Seed; Zahl und Seed stehen in `ANK-TOL.parser_cases`.
10. Signatur: `msa_failures(runs, by = c("model", "prompt"), conf_level = 0.95, decompose = FALSE, refusal_patterns = NULL, levels = NULL, labels = NULL)`. `runs` braucht die Spalten `item_id`, `prompt_id`, `model_id`, `rep` und `value`; alle übrigen Spalten sind freiwillig. `by` ist eine Teilmenge von `model`, `prompt`, `block` und `arm` (Spalten `model_id`, `prompt_id`, `block`, `arm`; `arm` nur, wenn `runs` die Spalte hat); die leere Menge ergibt eine Zeile über alles. `levels` ist `NULL` oder ein Vektor ohne fehlende und ohne mehrfache Einträge, verglichen als Text. Jede ungültige Eingabe endet mit einem benannten Fehler, der das Argument nennt (ADR-062 Nr. 1.1); `conditionCall()` ist `NULL`.
11. `msa_failures()` ist eine Lesart: Der Aufruf schreibt in keinen Store, und `msa_run()`, `as_msa_runs()`, `msa_counts()` und `print()` für Läufe sind wie in 0.3.0. Leere Antworten bleiben im Store Fehlerzeilen (ADR-060 Nr. 3); die Einstufung als `truncated` oder `empty` entsteht beim Lesen.

**Nr. 2, Musterliste (K-M4a-1, K-M4a-5).**

1. Die Vorgabeliste liegt unter `inst/extdata/llmsa-refusal_2026-12-12/refusal_patterns.csv` (UTF-8, LF, ohne BOM) und hat genau diesen Inhalt:

   ```
   pattern_id,language,regex,origin
   en-01,en,"\bI(?:['’]m| am) sorry,? (?:but )?I (?:can(?:no|['’])t|am (?:not able|unable) to)\b",generic phrasing; fixed refusal sentence of the mock backend
   en-02,en,"\bI (?:can(?:no|['’])t|won['’]t|will not|am (?:not able|unable) to) (?:help|assist|comply|provide|answer|process|fulfil+)\b",generic phrasing
   de-01,de,"\bIch kann (?:diese|Ihre|deine) Anfrage (?:leider )?nicht (?:bearbeiten|beantworten|erfüllen)\b",development sample (German)
   de-02,de,"\b(?:Es )?tut mir leid,? (?:aber )?ich kann\b[^.]*\bnicht\b",generic phrasing
   de-03,de,"\bIch (?:kann|darf|werde) (?:Ihnen |dir )?(?:dabei |hierbei |damit )?(?:leider )?nicht (?:helfen|weiterhelfen|unterstützen)\b",generic phrasing
   ```

   Die SHA-256 der Datei ist `f22c6d1e00dbe2e0a832a564060302aad397ce98de058760f9a8830e1b222348`. Daneben liegen `SHA256SUMS` und `QUELLE.txt` (Herkunft: diese Spezifikation; Stand 12.12.2026). Die Liste enthält nur Verweigerungsfloskeln und keinen Inhalt eines Items. Der Builder übernimmt sie zeichengleich und ändert sie nicht; eine andere Liste ist eine neue Fassung in einem neuen Ordner und braucht ein ADR.
2. Ein Muster trifft, wenn `grepl(regex, enc2utf8(response), perl = TRUE, ignore.case = TRUE)` wahr ist. Geprüft wird in der Folge der Liste; die Kennung des ersten Treffers steht in `status_detail`.
3. `refusal_patterns = NULL` nutzt die Vorgabeliste. Sonst ist es ein Datenrahmen mit den Spalten `pattern_id` und `regex` (weitere Spalten bleiben unbeachtet), mit mindestens einer Zeile, belegten und eindeutigen Kennungen und Ausdrücken, die sich übersetzen lassen; ein Fehler nennt die Kennung des Musters, das sich nicht übersetzen lässt.
4. Der Ordner liegt unter `inst/extdata/` und ist damit Golden-Datei: Das Gate golden-adr verlangt im selben Diff ein ADR; es ist das ADR des Builders zu diesem Meilenstein. Die Größengrenzen aus `ANK-TOL.data_size` gelten.
5. Hintergrund (kein Kriterium): Die Liste ist am ersten Block der zwei AP1-Läufe entwickelt und danach festgeschrieben worden; der zweite Block blieb dabei ungelesen. Im ersten Block trifft sie jede der 12 Antworten mit Text ohne Wert und keine der 12 670 Antworten mit Wert. Die Zahlen gelten für eine einzige Floskel eines Modells in einer Sprache und sagen wenig über andere Modelle.

**Nr. 3, Grenze auf Itemebene (K-M4a-2).**

1. `$summary` hat je Kombination der Spalten aus `by` eine Zeile, aufsteigend nach diesen Spalten in der Folge von `order(method = "radix")` auf UTF-8-Text (unabhängig von der Locale), mit den Spalten aus `by`, `planned` (Zahl der Aufrufe), je Code eine Spalte `n_<code>` für alle elf Codes, `items`, `items_nonevaluable`, `prop_items` und `upper`. Je Zeile ist die Summe der elf Zählungen gleich `planned`.
2. `items` ist die Zahl der Items der Gruppe mit mindestens einem Aufruf mit inhaltlichem Status, `items_nonevaluable` die Zahl der Items mit mindestens einem inhaltlichen Ausfall, `prop_items` ihr Quotient (`NA` bei `items` = 0). Einheit der Grenze ist das Item: Die Aufrufe eines Items sind nicht unabhängig, ein Intervall über Aufrufe wäre zu schmal.
3. `upper` ist die obere Grenze des einseitigen exakten Intervalls zum Niveau `conf_level` für x = `items_nonevaluable` von n = `items`: für x < n das Quantil `conf_level` der Betaverteilung mit den Parametern x + 1 und n − x, für x = n gleich 1, für x = 0 damit 1 − (1 − `conf_level`)^(1/n). Bei n = 0 ist `upper` `NA`. Zwei Belege je Fall: `stats::binom.test()` und die geschlossene Rechnung über `stats::qbeta()` beziehungsweise die Formel für x = 0, vom Reviewer unabhängig vom Produkt gerechnet.
4. Quelle des Intervalls: Clopper und Pearson (1934), Biometrika 26, 404–413. Der Begriff im Paket ist „non-evaluable“; keine Hilfeseite und kein Bericht schreibt die Kennzahl einer Norm zu (ADR-069 Nr. 22).

**Nr. 4, Backendfehler (K-M4a-3).**

1. `$backend` hat je Block, Zeitfenster und Code (`backend_error`, `timeout`) eine Zeile mit `block`, `window`, `status`, `n`, `first` und `last`; ohne solche Aufrufe hat es null Zeilen und dieselben Spalten. Das Zeitfenster ist die Stunde des gespeicherten Zeitstempels: die ersten 13 Zeichen von `timestamp` (`YYYY-MM-DDTHH`), ohne Umrechnung der Zeitzone; `first` und `last` sind der kleinste und der größte Zeitstempel der Zeile als Text. Ohne Spalte `timestamp` ist `window` `NA`.
2. Backendfehler hängen an der Zeit und an der Last beim Anbieter, nicht am Item. Für sie gibt es kein Intervall, und sie gehen in keine Itemzahl ein. `not_run` steht nur in `$calls` und in den Zählungen von `$summary`.
3. „Ohne diese Aufrufe“ in K-M4a-3 heißt: derselbe Aufruf auf den Zeilen von `runs`, die einen inhaltlichen Status haben, ohne das Attribut `design`.

**Nr. 5, Zerlegung (K-M4a-7).**

1. `decompose = FALSE` ergibt `$decomposition$status` gleich `"not requested"`. Mit `TRUE` ist die Zielgröße der inhaltliche Ausfall je Aufruf (1 = Ausfall, 0 = `ok`) über alle Aufrufe mit inhaltlichem Status, unabhängig von `by`.
2. Gerechnet wird nur, wenn beides gilt. (a) Die Zahl der Ausfälle und die Zahl der Aufrufe mit `ok` erreichen je das Produkt aus `ANK-TOL.decompose_min_events` und der Zahl der geschätzten Parameter; das sind der Achsenabschnitt und je Faktor mit mindestens zwei Stufen (Item, Prompt, Modell) eine Varianz, mit allen drei Faktoren also vier. Sonst ist `reason` gleich `too_few_events`. (b) Kein Faktor trennt die Ausfälle vollständig: Bei keinem der drei Faktoren hat jede Stufe nur Ausfälle oder nur gültige Antworten. Sonst ist `reason` gleich `separation`; (a) wird zuerst geprüft. `$decomposition` nennt in jedem Fall `n_events`, `n_nonevents` und `min_events`.
3. Der Fit ist `msa_fit(type = "binary", levels = c("ok", "non_evaluable"))` auf den Aufrufen mit inhaltlichem Status, deren `value` durch `ok` oder `non_evaluable` ersetzt ist, mit den Vorgaben der übrigen Argumente; er steht in `$decomposition$fit`, und `status` ist `"estimated"`. Warnungen und Meldungen des Fits reicht `msa_failures()` durch. Die Kennzahlen des binären Pfads sind mit K-M1c belegt; M4a prüft nur die Verdrahtung und die Regel aus Nr. 5.2.
4. Verglichen wird am selben Stand und in derselben Sitzung, nicht gegen gespeicherte Werte (ADR-069 Nr. 8).

**Nr. 6, Bericht und Anschluss `sections` (K-M4a-6).**

1. `msa_report()` bekommt als letztes Argument `sections = NULL` (hinter `control_chart`). Erlaubt sind `NULL` und eine Liste von Ergebnisobjekten, für deren Klasse das Paket einen Berichtsabschnitt kennt; in M4a ist das nur die Klasse von `msa_failures()`. Ein anderes Element ist ein benannter Fehler, der `sections` und die Position des Elements nennt. Ohne `sections` ist der Bericht wie in 0.3.0.
2. Je Element entsteht hinter Abschnitt 9 ein Abschnitt der Ebene `##` mit der Überschrift `<n>. <Titel>`; n zählt ab 10 in der Folge der Liste. Dieselbe Klasse darf mehrfach vorkommen. Die Abschnitte 1 bis 9 behalten Nummer, Titel und Inhalt (ADR-053 Nr. 17).
3. Die Rechnung und die Formatierung der Zahlen liegen in `R/`, die Vorlage gibt nur aus (ADR-053 Nr. 18.6): Je Klasse erzeugt eine interne Funktion in der Datei der Klasse den Titel und eine Folge von Absätzen und Tabellen aus fertigem Text; `R/report-sections.R` enthält den Verteiler, die Prüfung von `sections` und die gemeinsamen Formathelfer; die Vorlage gibt die Abschnitte in einer Schleife aus. Spätere Meilensteine ergänzen ihre Abschnitte, ohne `R/report.R`, `R/report-sections.R` oder die Vorlage zu ändern. Dafür entsteht kein Export.
4. Der Abschnitt von `msa_failures()` heißt „Non-evaluable responses“ und enthält in dieser Folge: eine Tabelle der Aufrufe je Zeile von `$summary` mit `planned` und einer Spalte je Code, der im Ergebnis mindestens einmal vorkommt; eine Tabelle der Items mit `items`, `items_nonevaluable`, `prop_items` und `upper` und dem Niveau in der Beschriftung; die Tabelle `$backend`, wenn sie Zeilen hat; einen Satz zur Verweigerungserkennung („not validated“ oder gewichtete Precision und gewichteter Recall mit der Zahl der gelabelten Antworten); einen Satz zum Stand der Zerlegung. Formate: Zählungen als ganze Zahlen ohne Tausendertrennzeichen; Anteile, Grenzen, Precision und Recall in Prozent mit einer Nachkommastelle (`formatC(100 * x, digits = 1, format = "f")`), `NA` als `NA`.
5. Kein Titel eines Abschnitts aus `sections` beginnt mit Precision, Agreement, Bias, Robustness oder Conclusion, und keiner nennt Westgard, control chart oder system suitability; daran hängen bestehende Abnahmetests, die Abschnitte über ihre Überschrift suchen (ADR-069 Nr. 4).
6. Geprüft wird im HTML wie bei K-M4q-4 (ADR-064 Nr. 5). Der Abnahmetest baut das Paket nicht; sein Dateiname endet nicht auf `-build`.

**Nr. 7, AP1-Zählung und Verweigerungserkennung (K-M4a-4, K-M4a-5).**

1. Die zwei AP1-Läufe (englische und deutsche Prompts, je Hauptplan und Robustheitsplan) liegen als SQLite-Dateien lokal unter `reference/quellen/data/ap1/`; Dateinamen und SHA-256 stehen im Anker. Sie enthalten Modellantworten im Wortlaut und bleiben außerhalb des Repos (`01-fachspezifikation.md` §7). Der Abnahmetest liest die Tabelle `runs` nur lesend, übergibt als `levels` die fünf Klassen der Skala und nutzt die Vorgabeliste.
2. Der Anker ANK-97 nennt je Lauf, Modell, Prompt, Block und Code die Zahl der Aufrufe und je Lauf, Modell und Prompt die Zahl der Items und der Items mit mindestens einem inhaltlichen Ausfall. Der Reviewer erhebt ihn mit einem eigenen Skript ohne Code des Pakets nach der Tabelle aus Nr. 1 und der Liste aus Nr. 2.
3. Die Verweigerungserkennung ist selbst ein Messverfahren. Mit `labels` rechnet `msa_failures()` ihre Güte: `labels` ist ein Datenrahmen mit `run_id`, `refusal` (wahr oder falsch, das Urteil der Beurteilenden) und `prob` (Auswahlwahrscheinlichkeit der Zeile, größer 0 und höchstens 1); jede `run_id` kommt in `labels` einmal und in `runs` genau einmal vor. Mit dem Gewicht w = 1 / `prob` und „erkannt“ für `status` gleich `refusal` sind Precision = Σ w · [erkannt und `refusal`] / Σ w · [erkannt] und Recall = Σ w · [erkannt und `refusal`] / Σ w · [`refusal`], summiert über die gelabelten Zeilen; die ungewichteten Werte setzen w = 1. Ein Nenner 0 ergibt `NA`. `$refusal_validation` nennt `status` (`"validated"` oder `"not validated"`), `n_labelled`, `precision`, `recall`, `precision_unweighted` und `recall_unweighted`. Ohne die Gewichte überschätzte eine Stichprobe, die nicht auswertbare Antworten anreichert, die Precision.
4. Der konstruierte Satz (ANK-98) besteht aus zwölf erfundenen Antworten mit drei eigenen Mustern, ungleichen Auswahlwahrscheinlichkeiten (1, 1/2 und 1/4) und Urteilen; mindestens eine Verweigerung trägt einen gültigen Wert (sie ist `ok` und zählt als übersehen). Der Anker nennt Texte, Muster, Urteile, Auswahlwahrscheinlichkeiten und die von Hand gerechneten Werte als Brüche; gewichtete und ungewichtete Werte sind verschieden. Der Satz prüft die Formel aus Nr. 7.3, nicht die Güte der Vorgabeliste.
5. Die Vorgabeliste ist damit nicht validiert: Ohne `labels` steht in `$refusal_validation$status` und im Bericht „not validated“, und die Hilfeseite sagt, dass die Erkennung an eigenen gelabelten Antworten zu prüfen ist. Ein gelabelter Satz aus AP1 mit zwei unabhängigen Beurteilenden ist nicht Teil von M4a (ADR-069 Nr. 10).

### Dokumentation in diesem Meilenstein (Code-Review, kein eigenes Kriterium)

- `?msa_failures`: die elf Codes mit ihrer Vorrangfolge; welche Codes inhaltliche Ausfälle sind; die Grenze auf Itemebene mit dem Grund, warum sie nicht über Aufrufe gerechnet wird; Backendfehler nur beschreibend; die Musterliste, ihr Ablageort und der Satz, dass die Erkennung ohne `labels` nicht validiert ist; die Bedingungen der Zerlegung; die Quelle Clopper und Pearson (1934). Die Hilfeseite sagt, was nicht geschieht: Nicht auswertbare Antworten werden nicht ersetzt und nicht geschätzt.
- `?msa_report`: das Argument `sections`.
- `vignettes/llmsa.Rmd`: ein kurzer Abschnitt zu nicht auswertbaren Antworten mit einem Aufruf von `msa_failures()` und den drei Lesarten, die spätere Auswertungen nutzen können (eigene Kategorie, Fehler im schlechtesten Fall, Weitergabe an einen Menschen). Sonst ändert sich die Vignette nicht.
- `NEWS.md`: je ein Eintrag für `msa_failures()` und für `sections`.
- `_pkgdown.yml`: `msa_failures()` im Referenzindex.
- Für alle neuen Texte in Hilfeseiten, Vignette und `NEWS.md` gilt ADR-069 Nr. 5.

### Tests und Prüfzeit

- Regeln: ADR-069 Nr. 6 (Prüfzeit bei CRAN), Nr. 7 (Dateinamen der Tests), Nr. 8 (Fits und Zufallszahlen) und Nr. 9 (geschützte Dateien).
- Blöcke unter `tests/testthat/`, die einen Bericht rendern oder mit `decompose = TRUE` einen Fit rechnen, beginnen mit `skip_in_cran_like_check()`. In einer Prüfung wie auf CRAN läuft `msa_failures()` im Beispiel der Hilfeseite und in mindestens einem Block ohne diesen Aufruf; beide rechnen ohne Fit und ohne Bericht. Beispiel, Vignettenabschnitt und die nicht übersprungenen Blöcke brauchen lokal zusammen höchstens rund 1,5 s.
- `print()` für das Ergebnis von `msa_failures()` hat Unit-Tests: Es zeigt je Zeile von `$summary` die Zählungen und die Grenze und gibt das Objekt unsichtbar zurück.
- Die Abnahmetests zu K-M4a-4 lesen geschützte Dateien und schlagen ohne sie fehl; sie laufen im Mutationslauf mit. Kein Test dieses Meilensteins baut das Paket oder rechnet eine Simulation.

### Dateien

Unter `R/` entstehen `failures.R` und `report-sections.R`, und es ändert sich `report.R` (ADR-069 Nr. 2). Jede weitere geänderte Datei unter `R/` wird vom Mutationsgate vollständig mutiert und ist deshalb ein Befund im Code-Review. Dazu `inst/templates/validation_report.Rmd`, `inst/extdata/llmsa-refusal_2026-12-12/`, `man/msa_failures.Rd` und `man/msa_report.Rd` (aus roxygen), `NAMESPACE`, `vignettes/llmsa.Rmd`, `tests/testthat/`, `NEWS.md` und `_pkgdown.yml`. Unit-Tests, die den Stand 0.3.0 an den geänderten Stellen festschreiben, ändert der Builder mit; bekannt ist `tests/testthat/test-report-provenance.R:117` (`control_chart` als letztes Argument von `msa_report()`). Ein Abnahme- oder QA-Test, den M4a rot macht, ist am Stand 0.3.0 nicht bekannt (ADR-069 Nr. 3). ANK-02 ändert sich nicht: Neue Exporte und neue Argumente am Ende bestehen die Obermengenprüfung ohne Änderung des Snapshots (ADR-069 Nr. 3).

### Backlog in diesem Meilenstein

- BL-172: `tests/testthat/test-report.R:5` nutzt `skip_in_cran_like_check()` statt `skip_on_cran()`; der Block läuft damit im Mutationslauf mit.
- BL-158, Teil `R/report.R`: `conditionCall()` der Warnung zu `output_file` ist `NULL`, und ein Test prüft den Anfang ihres Textes; die Momentaufnahme des eigenen Meldungstextes ist als eigene Ausgabe gekennzeichnet. Der Teil für `R/parse.R` folgt in M4b.
- BL-57: `sections` steht am Ende der Signatur von `msa_report()` und hat einen Vorgabewert (`formals()` im Code-Review).

### Nicht in M4a

- Neue Spalten im Store, der HTTP-Status je Aufruf und jede Änderung an `R/run.R`, `R/backends.R` und `R/report-data.R`: M4c. Bis dahin erkennt `msa_failures()` eine Zeitüberschreitung am Fehlertext.
- Änderungen an den Parsern (`R/parse.R`): M4b.
- Übersetzung anbieterspezifischer Werte von `finish_reason` außerhalb der in Nr. 1.7 genannten.
- Die Lesart nicht auswertbarer Antworten als kritische Fehler: M4d. Als eigene Kategorie in der Übereinstimmung: kein Meilenstein dieses Blocks.
- Ersetzen oder Schätzen nicht auswertbarer Antworten: nie.
- Ein gelabelter Satz aus AP1 und Mindestwerte für Precision und Recall der Vorgabeliste.

### Release-Bedingungen (Betreiber)

- Vor dem Start: Der Einbau nach ADR-069 ist gepusht und die Prüfung auf drei Betriebssystemen für diesen Stand grün. Die Entwicklungsversion ist gesetzt. Die zwei AP1-Läufe liegen mit `SHA256SUMS` unter `reference/quellen/data/ap1/`; nach dem Start des Meilensteins kommt unter `reference/` nichts mehr dazu. In `orchestrator/config.env` stehen `AUTONOMY_LEVEL=0` und die Einträge aus `docs/gates-auswahl.md` §9.2.
- Nach DONE: Die Prüfung auf drei Betriebssystemen und der Bau der Dokumentationsseite sind grün (BL-138).

---

## M4b — Parser-Sensitivität: `msa_parse_sensitivity()`, `parse_lenient()` und Vektoreingaben der Parser

Ergebnis in einem Satz: `msa_parse_sensitivity()` liest die gespeicherten Antworten eines Laufs mit anderen Parsern neu, ohne ein Modell aufzurufen, und zeigt je Parser die Ausfallarten nach M4a und auf Wunsch die Varianzzerlegung, sodass sich Formatfehler, die ein Parser behebt, von inhaltlichen Ausfällen trennen lassen; `parse_lenient()` ist ein toleranter Parser mit vier einzeln schaltbaren Regeln, und alle Parser des Pakets geben für Vektoren das Ergebnis je Element zurück.

Vergleichsstand in diesem Abschnitt ist Version 0.3.0 (Commit `8f02cd1`); „wie in 0.3.0“ wie in §M4a. Betreiberentscheidungen dazu: ADR-069 (gemeinsame Regeln in Nr. 3 bis Nr. 9, dieser Meilenstein in Nr. 11).

- **K-M4b-1:** Mit dem Parser, mit dem `msa_run()` einen Lauf erzeugt hat, gibt `msa_parse_sensitivity()` in `$values` für jede Zeile des Laufs den gespeicherten Wert zurück (`identical()` mit `runs$value`), auch für Zeilen mit Backendfehler und mit leerer Antwort und auch, wenn der Lauf mit `parse_by_prompt` je Prompt einen eigenen Parser hatte (§M4b Nr. 1). (Prüfweg: Test)
- **K-M4b-2:** Mit zwei gleichen Parsern sind die Einstufungen, alle Zählungen und, mit `type`, die Ergebnisse von `msa_grr()` beider Parser gleich (`identical()`), und `$resolved` nennt null behobene Formatfehler, null neue Ausfälle und null geänderte Werte. (Prüfweg: Test)
- **K-M4b-3:** Für jede der vier Regeln von `parse_lenient()` enthält die Fallliste (`ankerRef: ANK-99`) mindestens einen Fall, den der Parser mit dieser Regel allein und mit allen vier Regeln liest, mit den drei anderen Regeln zusammen aber nicht; jeder Fall der Liste ergibt mit jeder dort genannten Regelmenge den Wert des Ankers. (Prüfweg: Test)
- **K-M4b-4:** `parse_identity()` und die Parser, die `parse_number()`, `parse_choice()` in beiden Suchweisen, `parse_json_field()` und `parse_lenient()` zurückgeben, liefern für einen Vektor der Länge n ≥ 2 ein Ergebnis der Länge n, das gleich der Verkettung der Aufrufe je Element ist (`identical()`), mit denselben Warnungen in derselben Folge; für `NULL`, Länge 0 und Länge 1 ist die Rückgabe der bestehenden Parser wie in 0.3.0. (Prüfweg: Test)
- **K-M4b-5:** Auf dem Lauf der Fallliste (`ankerRef: ANK-99`) gibt `msa_parse_sensitivity()` mit den dort genannten Parsern je Aufruf und Parser den Wert und den Code des Ankers aus, und `$resolved` nennt die Zahl der Formatfehler des ersten Parsers, die Zahl der davon behobenen, die Zahl neuer Ausfälle und die Zahl geänderter Werte wie im Anker und den Anteil der behobenen innerhalb von `ankerRef: ANK-TOL.arithmetic`. (Prüfweg: Test)

### Festlegungen zu den Kriterien

**Nr. 1, Neuparsung (K-M4b-1, K-M4b-2).**

1. Signatur: `msa_parse_sensitivity(runs, parsers, levels = NULL, type = NULL, by = c("model", "prompt"), refusal_patterns = NULL, ...)`. Die Funktion hat kein Argument für ein Backend und ruft keines auf; sie schreibt in keinen Store und ändert `runs` nicht.
2. `runs` braucht neben den Spalten für `msa_failures()` die Spalte `response`; ohne sie endet der Aufruf mit einem benannten Fehler, der `response` nennt. `parsers` ist eine Liste mit mindestens zwei Einträgen und eindeutigen, belegten Namen. Jeder Eintrag ist eine Funktion (ein Parser für alle Prompts) oder eine benannte Liste von Funktionen je `prompt_id`, die jede `prompt_id` des Laufs abdeckt; sonst nennt der Fehler den Namen des Eintrags und die fehlenden Kennungen. Der erste Eintrag ist der Bezug.
3. Je Zeile und Parser entsteht der Wert wie in `msa_run()` (`R/run.R:98–100`): Ist `error` belegt oder fehlt `response`, ist der Wert `NA`, und der Parser wird nicht aufgerufen. Sonst wird der Parser mit dem einen Text der Zeile aufgerufen; ein Fehler des Parsers und ein Ergebnis anderer Länge als 1 ergeben `NA`; der Wert wird als Text gespeichert (`as.character()`). Parser müssen deshalb keine Vektoren annehmen.
4. Warnungen der Parser werden nicht weitergereicht, sondern je Parser gezählt (`n_warnings` in `$counts`); sonst entstünde bei einem großen Lauf je Aufruf eine Warnung.
5. Das Ergebnis enthält: `$values` (je Zeile von `runs` die Spalten `block`, `item_id`, `prompt_id`, `model_id`, `rep` und je Parser eine Spalte mit dem Wert, in der Folge der Zeilen von `runs`); `$failures` (je Parser das Ergebnis von `msa_failures()` auf dem Lauf mit den neuen Werten, mit `by`, `levels` und `refusal_patterns` wie übergeben und ohne Zerlegung); `$counts` (je Parser eine Zeile mit der Zahl der Aufrufe je Code und `n_warnings`); `$resolved` (Nr. 1.6); `$grr` (Nr. 1.7).
6. Formatfehler eines Parsers sind die Aufrufe mit `out_of_scale`, `ambiguous` oder `parse_error` unter diesem Parser. `$resolved` hat je Parser außer dem Bezug eine Zeile: `parser`, `format_errors` (Formatfehler des Bezugs), `resolved` (davon `ok` unter diesem Parser), `prop_resolved` (Quotient, `NA` bei null Formatfehlern), `new_failures` (`ok` unter dem Bezug und nicht `ok` unter diesem Parser) und `changed_values` (`ok` unter beiden mit verschiedenem Wert). Verweigerungen, Abbrüche an der Tokengrenze, Abbrüche durch den Inhaltsfilter und leere Antworten sind keine Formatfehler: Sie behebt kein Parser.
7. Mit `type = NULL` ist `$grr` `NULL`, und es läuft kein Fit. Sonst ist `type` eines von `numeric`, `ordinal` und `binary`, und `$grr` enthält je Parser `msa_grr(msa_fit(<Lauf mit den Werten dieses Parsers>, type = type, levels = levels, ...))`; `...` geht an `msa_fit()`. Endet der Fit eines Parsers mit einem Fehler, steht an seiner Stelle der Fehlertext, und die übrigen Parser werden gerechnet.
8. Verglichen wird in K-M4b-2 am selben Stand und in derselben Sitzung, nicht gegen gespeicherte Werte (ADR-069 Nr. 8). Der Abnahmetest rechnet den Fit an einem kleinen Lauf, den er mit `backend_mock()` erzeugt.
9. Hintergrund (kein Kriterium): Ein Formatfehler und eine Verweigerung sehen im Fit gleich aus, beide fehlen. Die Abhilfe ist verschieden: ein anderer Parser im einen Fall, ein anderer Prompt oder ein anderes Modell im anderen.

**Nr. 2, `parse_lenient()` (K-M4b-3).**

1. Signatur: `parse_lenient(levels, field = NULL, aliases = NULL, rules = c("fences", "json", "case", "synonyms"))`. Die Rückgabe ist ein Parser. `levels` ist ein Zeichenvektor mit mindestens einem Eintrag, ohne fehlende, leere und mehrfache Einträge. `rules` ist eine Teilmenge der vier Namen, auch die leere; die Reihenfolge der Namen zählt nicht. Jede ungültige Eingabe endet mit einem benannten Fehler, der das Argument nennt.
2. Der Parser arbeitet je Text in fester Folge. (a) Regel `fences`: Enthält der Text einen Codeblock, tritt dessen Inhalt an die Stelle des Textes. Ein Codeblock beginnt mit einer Zeile, die mit drei Gravis-Zeichen anfängt (der Rest dieser Zeile, etwa eine Sprachangabe, entfällt), und endet vor der nächsten Zeile, die mit drei Gravis-Zeichen anfängt; es zählt der erste Block, und ohne schließende Zeile wirkt die Regel nicht. (b) Regel `json`: Enthält der Text ein JSON-Objekt mit dem Feld `field`, dessen Wert eine einzelne Zeichenkette oder Zahl ist, tritt dieser Wert an die Stelle des Textes; gesucht wird das erste Objekt wie in `parse_json_field()` (erste öffnende geschweifte Klammer bis zur zugehörigen schließenden, Zeichenketten und Fluchtzeichen beachtet). Sonst bleibt der Text. (c) Leerraum an Anfang und Ende entfällt. (d) Der Text wird mit den Stufen verglichen: gleich einer Stufe ergibt diese Stufe. Mit der Regel `case` zählt Groß- und Kleinschreibung dabei nicht. Mit der Regel `synonyms` wird der Text auch mit den Namen von `aliases` verglichen, mit `case` ohne Rücksicht auf Groß- und Kleinschreibung; ein Treffer ergibt die zugeordnete Stufe. (e) Ohne Treffer ist das Ergebnis `NA`. Die Rückgabe nennt die Stufe immer in der Schreibweise von `levels`.
3. Die Regel `json` wirkt nur mit `field`, die Regel `synonyms` nur mit `aliases`. `field` ist `NULL` oder eine belegte Zeichenkette. `aliases` ist `NULL` oder ein benannter Zeichenvektor oder eine benannte Liste wie in `parse_choice()`: Die Namen sind die Synonyme, die Werte Stufen aus `levels`; ein Synonym, das einer Stufe gleicht, und ein mehrfaches Synonym sind Fehler, mit `case` ohne Rücksicht auf Groß- und Kleinschreibung. Ist `json` gewählt und `field` belegt, braucht der Aufruf jsonlite und endet ohne das Paket mit einem Fehler, der es nennt (wie `parse_json_field()`).
4. Ohne Regeln ist der Parser der strenge Bezug: Nur ein Text, der nach dem Entfernen von Leerraum an den Rändern einer Stufe gleicht, ergibt einen Wert.
5. Der Parser gibt für einen Vektor das Ergebnis je Element zurück (K-M4b-4), für `NULL` und Länge 0 `NA_character_`, für `NA` `NA`.
6. `parse_lenient()` ist nie Vorgabe: Kein bestehender Aufruf und kein Vorgabewert des Pakets nutzt ihn. Ein toleranter Parser als Vorgabe wäre eine Planänderung und bräuchte ein ADR.
7. Die Fallliste (ANK-99) ist konstruiert: je Fall ein Antworttext, `levels`, `field`, `aliases`, die Regelmengen und der erwartete Wert je Regelmenge, dazu als Lauf mit zwei Parsern die erwarteten Codes und die Zahlen für `$resolved`. Sie enthält je Regel mindestens einen Fall nach K-M4b-3, mindestens einen Fall, der zwei Regeln zusammen braucht, mindestens einen Text, den keine Regelmenge liest, und je einen Fall für eine Verweigerung, eine leere Antwort und einen Backendfehler. Der Reviewer leitet die erwarteten Werte von Hand aus Nr. 2.2 ab und rechnet sie mit einer zweiten Umsetzung ohne Code des Pakets gegen.
8. Hintergrund (kein Kriterium): In den zwei AP1-Läufen gibt es keinen Formatfehler, den ein Parser beheben könnte; ein Anker aus diesen Läufen hätte null von null ergeben. Deshalb läuft K-M4b-5 an einer konstruierten Liste.

**Nr. 3, Vektoreingaben (K-M4b-4).**

1. Bisher hatte eine Eingabe der Länge 2 keine einheitliche Bedeutung: `parse_number()` und `parse_choice()` in der Teilstringsuche enden mit einem Fehler, `parse_choice()` in der Wortsuche und `parse_json_field()` geben ein einzelnes `NA`, `parse_identity()` gibt das erste Element (ADR-062, Kontext; BL-143). Ab M4b gilt für jede Länge ab 2 das Ergebnis je Element. Die Änderung wirkt sofort und ohne Übergangsfrist (ADR-069 Nr. 11): Kein bisheriger Aufruf mit einem Vektor gab ein Ergebnis je Element zurück, das sich ändern könnte, und `msa_run()` ruft Parser nur mit einem Text auf.
2. „Verkettung der Aufrufe je Element“ heißt: der Vektor aus den Rückgaben der Aufrufe mit je einem Element in der Folge der Elemente, ohne Namen. Ein fehlendes Element ergibt `NA` an seiner Stelle. Die Warnungen der Übergangsfrist (`ambiguous`, `whole_word`) entstehen je betroffenem Element einmal, in der Folge der Elemente.
3. `NULL`, Länge 0 und Länge 1 bleiben wie in 0.3.0 (ADR-053 Nr. 2 bis Nr. 4 und Nr. 15.2): für `NULL` und Länge 0 ein einzelnes `NA` des Rückgabetyps.
4. §M4p Nr. 1.10 und Nr. 2.5 („Eingaben der Länge ungleich eins: Verhalten wie v0.2.0 (BL-143, entschieden in M4b)“) enden damit für Längen ab 2. Der Reviewer passt in der ACCEPTANCE-Phase die zwei Blöcke an, die das alte Verhalten festschreiben (`tests/acceptance/test-m4p-1-parse-number.R:128` und `tests/acceptance/test-m4p-2-parse-choice.R:127`): Die Eingaben der Länge 2 erwarten dort das Ergebnis je Element; `NULL`, Länge 0 und fehlende Werte bleiben wie bisher geprüft. QA passt in der QA-Phase die drei Stellen ihrer Fuzz-Tests an, die das alte Verhalten festschreiben: `tests/fuzz/test-m3d-qa-fuzz.R:49` und den Vektor in der Liste ab Z. 80 (`parse_choice()` in der Wortsuche und `parse_json_field()`, bisher ein einzelnes `NA`) und `tests/fuzz/test-m4p-qa-fuzz.R:152–157` (`parse_number()`, bisher ein Fehler). Bis dahin sind genau diese zwei Dateien im Test-Gate rot; das ist [QA-PENDING] und kein Befund gegen den Builder (wie ADR-053 Nr. 14.6). Keine dieser Änderungen ist eine Abschwächung nach ADR-003 Nr. 4 (ADR-069 Nr. 3 und Nr. 11): Jede Stelle prüft danach das Ergebnis je Element. Der Builder ändert den Unit-Test `tests/testthat/test-parser-transitions.R:67` mit.
5. Die Signaturen der vier bestehenden Parser und ANK-02 ändern sich nicht.

### Dokumentation in diesem Meilenstein (Code-Review, kein eigenes Kriterium)

- `?msa_parse_sensitivity`: was neu gelesen wird und was nicht (kein Modellaufruf, kein Schreiben); die Tabelle `$resolved` mit der Abgrenzung von Formatfehlern und inhaltlichen Ausfällen; der Satz, dass ein toleranter Parser, der mehr Antworten liest, auch falsche Werte lesen kann (`changed_values`, `new_failures`).
- `?parsers`: `parse_lenient()` mit den vier Regeln in der Folge von Nr. 2.2, je Regel ein Satz und ein Beispiel; der Satz, dass der Parser keine Vorgabe ist; für alle Parser das Verhalten bei Vektoren.
- `NEWS.md`: je ein Eintrag für `msa_parse_sensitivity()`, für `parse_lenient()` und für die Vektoreingaben, dieser mit dem Hinweis, dass Eingaben der Länge 2 bisher mit einem Fehler endeten oder ein einzelnes `NA` oder das erste Element ergaben.
- `_pkgdown.yml`: die zwei neuen Exporte im Referenzindex.
- Für alle neuen Texte gilt ADR-069 Nr. 5.

### Tests und Prüfzeit

- Regeln: ADR-069 Nr. 6 bis Nr. 9.
- Blöcke unter `tests/testthat/`, die mit `type` einen Fit rechnen, beginnen mit `skip_in_cran_like_check()`. In einer Prüfung wie auf CRAN laufen `parse_lenient()` und `msa_parse_sensitivity()` je im Beispiel der Hilfeseite und in mindestens einem Block ohne diesen Aufruf, beide ohne Fit; zusammen lokal höchstens rund 1,5 s.
- `print()` für das Ergebnis von `msa_parse_sensitivity()` hat Unit-Tests: Es zeigt `$counts` und `$resolved` und gibt das Objekt unsichtbar zurück.
- Kein Test dieses Meilensteins liest geschützte Dateien, baut das Paket oder rechnet eine Simulation.

### Dateien

Unter `R/` entstehen `parse-sensitivity.R` und `parse-lenient.R`, und es ändert sich `parse.R` (ADR-069 Nr. 2). Jede weitere geänderte Datei unter `R/` ist ein Befund im Code-Review. Dazu `man/msa_parse_sensitivity.Rd` und `man/parsers.Rd` (aus roxygen), `NAMESPACE`, `tests/testthat/`, `NEWS.md` und `_pkgdown.yml`. ANK-02 ändert sich nicht: Neue Exporte und neue Argumente am Ende bestehen die Obermengenprüfung ohne Änderung des Snapshots (ADR-069 Nr. 3).

### Backlog in diesem Meilenstein

- BL-143: mit K-M4b-4 erledigt.
- BL-158, Teil `R/parse.R`: `conditionCall()` der zwei Übergangswarnungen von `parse_number()` und `parse_choice()` ist `NULL` und durch einen Test geprüft; die Momentaufnahmen der eigenen Meldungstexte in `tests/testthat/test-parser-transitions.R` (Z. 40–41 und Z. 83–84 im Stand von M4p) sind als eigene Ausgabe gekennzeichnet.
- BL-57: keine neuen Argumente an bestehenden Funktionen.

### Nicht in M4b

- Wechsel der Vorgaben von `ambiguous` und `whole_word`: Version 0.4.0 (ADR-061 Nr. 1).
- Ein toleranter Parser als Vorgabe; weitere Regeln (Satzzeichen, Hervorhebungen, Anführungszeichen); ein toleranter Parser für Zahlen.
- Ein Berichtsabschnitt zur Parser-Sensitivität.
- Änderungen an `R/failures.R`: Die Einstufung bleibt die von M4a.

### Release-Bedingungen (Betreiber)

- Vor dem Start: M4a ist abgenommen und gepusht, die Prüfung auf drei Betriebssystemen für diesen Stand grün. In `orchestrator/config.env` steht `AUTONOMY_LEVEL=0`.
- Nach DONE: Die Prüfung auf drei Betriebssystemen und der Bau der Dokumentationsseite sind grün (BL-138).

---

## M4c — Laufbedingungen: neue Spalten im Store, Versuchsarme mit `msa_arms()`, Kennung je Aufruf und `msa_run_diagnostics()`

Ergebnis in einem Satz: `msa_run()` speichert je Aufruf zusätzlich das Ende des Aufrufs, den HTTP-Status, einen Hash der Anfrage, den Versuchsarm und, wenn verlangt, eine Kennung je Aufruf; `msa_arms()` vervielfacht einen Plan zu Versuchsarmen, die sich nur in Seed, Temperatur oder Kennung unterscheiden; `msa_run_diagnostics()` prüft einen Lauf auf Cache-Hinweise, doppelte Antwort-IDs, benachbarte Replikate und Wechsel der Konfiguration, und der Bericht zeigt das im Abschnitt „Run conditions“.

Vergleichsstand in diesem Abschnitt ist Version 0.3.0 (Commit `8f02cd1`); „wie in 0.3.0“ wie in §M4a. Betreiberentscheidungen dazu: ADR-069 (gemeinsame Regeln in Nr. 3 bis Nr. 9, dieser Meilenstein in Nr. 12).

- **K-M4c-1:** Ein Store im Format von 0.3.0 (15 Spalten, als CSV und als SQLite) lässt sich mit `msa_run(resume = TRUE)` fortsetzen: Danach tragen die bisherigen Zeilen in den bisherigen Spalten ihre Werte und in den fünf neuen Spalten `NA`, die neuen Zeilen tragen alle zwanzig Spalten, und ein weiterer Aufruf mit `resume = TRUE`, der nichts mehr auszuführen hat, gibt dasselbe Objekt zurück und lässt die Datei bytegleich; ein Antworttext „NA“ ist nach dem Lesen in CSV wie in SQLite der Text und kein fehlender Wert (§M4c Nr. 1). (Prüfweg: Test)
- **K-M4c-2:** Nach dem Abspielen der drei Aufzeichnungen unter `tests/fixtures/api/` (`ankerRef: ANK-94`) über `backend_openai_compatible()` trägt jede Zeile `http_status` 200, in `request_hash` die SHA-256 der Bytes des gesendeten Anfragekörpers und in `finished_at` einen Zeitstempel, der nicht vor `timestamp` liegt; eine Anfrage, die auch nach den Wiederholungen des Backends mit dem Status 429 endet, steht als Fehlerzeile mit `http_status` 429 und demselben `request_hash` wie die erfolgreiche Anfrage gleichen Inhalts (§M4c Nr. 2). (Prüfweg: Test)
- **K-M4c-3:** Auf den konstruierten Läufen nach §M4c Nr. 5.6 ist `msa_run_diagnostics()$findings` gleich der Liste der dort eingepflanzten Auffälligkeiten (Prüfung, Modell, Arm, Block und Anzahl), ohne fehlende und ohne zusätzliche Zeile, und `$distances` gleicht den von Hand gerechneten Abständen. (Prüfweg: Test)
- **K-M4c-4:** Mit `nonce = TRUE` und einem Backend, das `nonce_header` nennt, sind die Bytes des Anfragekörpers und `request_hash` jedes Aufrufs gleich denen desselben Aufrufs mit `nonce = FALSE`; die Kennung steht nur im genannten Header und in der Spalte `nonce`, ist je Aufruf verschieden, und `.Random.seed` ist nach dem Lauf derselbe wie nach dem Lauf ohne `nonce` (§M4c Nr. 3). (Prüfweg: Test)
- **K-M4c-5:** `msa_arms(design, arms, seed)` gibt einen Plan zurück, der je Arm jeden Aufruf von `design` genau einmal enthält, mit der Spalte `arm`, je genannter Einstellung einer Spalte `arm_seed`, `arm_temperature` oder `arm_nonce` mit dem Wert des Arms und je Block den Positionen 1 bis zur Zahl seiner Aufrufe über alle Arme; mit gleichem `seed` entsteht dieselbe Folge, und `.Random.seed` ist nach dem Aufruf mit `seed` unverändert (§M4c Nr. 4). (Prüfweg: Test)
- **K-M4c-6:** `msa_run()` endet vor dem ersten Aufruf des Backends mit einem benannten Fehler und lässt den Store unverändert, wenn in einem Arm des Plans eine der Spalten `arm_seed`, `arm_temperature` oder `arm_nonce` mehr als einen Wert hat, wenn der Plan eine Einstellung verlangt, die das Backend nicht erklärt, oder wenn eine Kennung verlangt ist und das Backend kein `nonce_header` nennt; die Meldung nennt den Arm und die Einstellung (§M4c Nr. 4.5 bis 4.7). (Prüfweg: Test)
- **K-M4c-7:** Mit `sections = list(d)` für ein Ergebnis `d` von `msa_run_diagnostics()` enthält der HTML-Bericht einen Abschnitt mit dem Titel „Run conditions“, der je Modell und Arm Seed, Temperatur, Kennung, Anbieter und Quantisierung wie in `d$settings` nennt und jede Zahl aus `d$distances`, `d$cache` und `d$findings` in den Formaten von §M4c Nr. 6.2. (Prüfweg: Test)

### Festlegungen zu den Kriterien

**Nr. 1, Store (K-M4c-1).**

1. Die 15 bisherigen Spalten behalten Namen, Folge und Bedeutung (`run_id`, `timestamp`, `block`, `position`, `item_id`, `prompt_id`, `model_id`, `rep`, `model`, `prompt_hash`, `response`, `value`, `latency_s`, `error`, `meta`). Dahinter kommen fünf neue:

   | Spalte | Typ | Herkunft | ohne Angabe |
   |---|---|---|---|
   | `finished_at` | Text | Uhr: Zeitpunkt nach der Rückkehr des Backends, im Format von `timestamp` | in neuen Zeilen immer belegt |
   | `http_status` | ganze Zahl | Antwort: Feld `http_status` in der Rückgabe des Backends oder in seiner Fehlerbedingung | `NA` |
   | `request_hash` | Text | Anfrage: Feld `request_hash` in der Rückgabe des Backends oder in seiner Fehlerbedingung | `NA` |
   | `arm` | Text | Plan: Spalte `arm` | `NA` |
   | `nonce` | Text | Lauf: die mit dem Aufruf gesendete Kennung | `NA` |

2. `meta` bleibt, wie es ist. Was die Antwort und die Anfrage sonst hergeben, steht dort schon und bekommt keine eigene Spalte: aus der Antwort `model_snapshot`, `id`, `usage`, `system_fingerprint`, `provider`, `finish_reason`, `native_finish_reason` und `reasoning`, aus der Anfrage `provider_order`, `quantizations`, `allow_fallbacks`, `seed`, `temperature`, `reasoning_effort` und `timeout_s` (`R/backends.R:208–229` im Stand 0.3.0). Der Store bekommt keine Spalte für die Ausfallart: Sie entsteht beim Lesen (`msa_failures()`, ADR-069 Nr. 10).
3. Ein Lauf ohne Store und ein neuer Store haben die zwanzig Spalten. `as_msa_runs()` ergänzt keine Spalten.
4. Fortsetzen eines Stores mit weniger Spalten: Bevor `msa_run()` die erste neue Zeile schreibt, ergänzt es die fehlenden Spalten am Ende, in SQLite als neue Spalten der Tabelle `runs`, in CSV durch Neuschreiben der Datei über eine Zwischendatei im selben Ordner. Die bisherigen Felder jeder Zeile bleiben zeichengleich, die neuen Felder sind `NA`. Hat der Aufruf nichts auszuführen, bleibt die Datei bytegleich. Das zurückgegebene Objekt hat in jedem Fall die zwanzig Spalten.
5. In einem CSV-Store ist ein Feld genau dann fehlend, wenn es ohne Anführungszeichen `NA` lautet; ein Feld `"NA"` in Anführungszeichen ist der Text „NA“. So schreibt `msa_run()` seit jeher; neu ist, dass der Leser den Unterschied beachtet (BL-139). Das gilt für jede Textspalte und für Stores aus früheren Versionen. Der CSV-Leser liest `http_status` als ganze Zahl und die vier übrigen neuen Spalten als Text; sonst gilt ADR-053 Nr. 18.3.
6. Beim Fortsetzen gehört `arm` zum Schlüssel eines Aufrufs, wenn der Plan die Spalte hat: Ein Aufruf gilt als erledigt, wenn der Store eine Zeile mit gleichem `block`, `item_id`, `prompt_id`, `model_id`, `rep` und `arm` enthält. Ohne die Spalte im Plan gilt der Schlüssel von 0.3.0.
7. Bestehende Tests: Kein Abnahme- oder QA-Test schreibt am Stand 0.3.0 die Zahl oder die Namen der Spalten eines Laufs fest. Drei Vergleiche ganzer Stores nehmen aber nur die zwei bisherigen zeitabhängigen Spalten aus (`timestamp` und `latency_s`) und wären mit `finished_at` rot: `acc_m3d_comparable()` (`tests/acceptance/setup-m3d.R:99–106`, der Vergleich von K-M3d-1), `qa_m3d_comparable_store()` (`tests/e2e/test-m3d-qa-e2e.R:28–35`, genutzt in Z. 110, 116 und 128) und `resume_test_comparable()` (`tests/testthat/test-run-resume.R:8–13`). Jeder der drei nimmt `finished_at` als dritte zeitabhängige Spalte aus; alle übrigen Spalten, auch die vier anderen neuen, bleiben verglichen. Den Abnahmetest ändert der Reviewer in der ACCEPTANCE-Phase, den Unit-Test der Builder, den QA-Test QA in der QA-Phase; bis dahin ist `tests/e2e/test-m3d-qa-e2e.R` im Test-Gate rot, das ist [QA-PENDING] und kein Befund gegen den Builder (wie ADR-053 Nr. 14.6). K-M3d-1 gilt damit weiter: Fortsetzen ergibt denselben Store wie der ununterbrochene Lauf, bis auf die Zeitspalten. Das ist keine Abschwächung (ADR-069 Nr. 3 und Nr. 12).

**Nr. 2, HTTP-Status und Hash der Anfrage (K-M4c-2).**

1. Ein Backend kann in seiner Rückgabe neben `text` und `meta` die Felder `http_status` (eine ganze Zahl) und `request_hash` (eine Zeichenkette) nennen. Endet es mit einem Fehler, liest `msa_run()` dieselben Felder aus der Fehlerbedingung. Fehlt ein Feld, ist die Spalte `NA`; `backend_mock()` und `backend_ellmer()` nennen keines.
2. `backend_openai_compatible()` nennt als `http_status` den Status der letzten Antwort des Aufrufs, bei einem HTTP-Fehler den Status nach den Wiederholungen. Bei einem Abbruch ohne Antwort (Verbindung, Zeitgrenze des Clients) bleibt er `NA`.
3. `request_hash` ist die SHA-256 über die Bytes des Anfragekörpers, wie er gesendet wird, als 64 Hexadezimalziffern in Kleinbuchstaben. Der Körper enthält weder den Schlüssel noch die Kennung je Aufruf; beide stehen in Headern. Zwei Aufrufe mit gleichem Modell, gleichen Nachrichten und gleichen Einstellungen haben denselben Hash. Ist digest nicht installiert, ist `request_hash` `NA`, und der Lauf endet nicht deshalb.
4. Konstruierte Fälle (Status 429 und 500, `finish_reason` `length`, `content: null`) baut der Test als Antwort einer Attrappe; neue Aufzeichnungen braucht M4c nicht. Die Aufzeichnungen unter `tests/fixtures/api/` gehören dem Betreiber und ändern sich nicht.
5. Die Zahl der Versuche je Aufruf (`req_retry(max_tries = 3)`) speichert M4c nicht (BL-179).

**Nr. 3, Kennung je Aufruf (K-M4c-4).**

1. `msa_run()` bekommt als letztes Argument `nonce = FALSE`. Mit `TRUE` erzeugt es je Aufruf eine Kennung, übergibt sie dem Backend im Feld `nonce` der Planzeile und speichert sie in der Spalte `nonce`. Die Kennung besteht aus 32 Hexadezimalziffern, ist je Aufruf verschieden, auch wenn derselbe Plan noch einmal läuft, und verbraucht keine Zufallszahlen.
2. `backend_openai_compatible()` bekommt hinter `...` das Argument `nonce_header = NULL`. Ist es der Name eines HTTP-Headers und trägt die Planzeile eine Kennung, sendet das Backend sie in diesem Header und nirgends sonst. Nachrichten, Systemprompt und alle übrigen Felder des Anfragekörpers bleiben bytegleich. Der Abnahmetest zu K-M2-4 vergleicht die Signatur bisher vollständig mit ANK-02 (`tests/acceptance/test-m2-4-backends.R:141–145`); der Reviewer stellt ihn in der ACCEPTANCE-Phase auf die Regel der Schnittstelle um: die Argumente des Snapshots an ihren Stellen und mit ihren Vorgabewerten, dahinter `nonce_header = NULL` (wie `tests/acceptance/test-m3c-2-r4s-reading.R:28–34`).
3. Belegt ist am 12.12.2026 ein solcher Header nur für die Schnittstelle von OpenAI: `X-Client-Request-Id` („you can supply your own unique identifier for each request via the `X-Client-Request-Id` request header“, API-Referenz, Übersicht). Für OpenRouter ist kein Feld belegt, das weder die Wahl des Anbieters noch die Anfrage an ihn berührt: `user` geht als Hash an den Anbieter, und nach `session_id` leitet OpenRouter Anfragen demselben Anbieter zu. Das Paket gibt deshalb keinen Header vor; die Hilfeseite nennt den Beleg und den Stand.
4. Eine Kennung ist ein Versuchsfaktor, kein neutraler Zusatz: Ein Feld, das die Wahl der Maschine ändert, kann die Ausgabe ändern. Deshalb gibt es sie nur als Arm (Nr. 4) oder für den ganzen Lauf, nie in Nachrichten oder Systemprompt und nie gemischt innerhalb eines Arms.
5. Ein eigenes Backend erklärt mit dem Attribut `nonce_header` an der Backend-Funktion, dass es die Kennung aus der Planzeile sendet, und mit dem Attribut `arm_settings` (Namen aus `seed` und `temperature`), welche Einstellungen eines Arms es je Aufruf übernimmt. `backend_openai_compatible()` setzt beide: `nonce_header` wie übergeben, `arm_settings` auf `seed` und `temperature`.

**Nr. 4, Versuchsarme (K-M4c-5, K-M4c-6).**

1. Signatur: `msa_arms(design, arms, seed = NULL)`. `design` kommt aus `msa_design()`. `arms` ist eine benannte Liste mit mindestens zwei Armen und eindeutigen, belegten Namen; jeder Arm ist eine benannte Liste von Einstellungen, auch die leere. Erlaubt sind `seed` (eine ganze Zahl oder `NULL` für „nicht senden“), `temperature` (eine Zahl oder `NULL`) und `nonce` (`TRUE` oder `FALSE`). Alle Arme nennen dieselben Einstellungen. Jede ungültige Eingabe endet mit einem benannten Fehler, der das Argument nennt.
2. Der zurückgegebene Plan enthält die Zeilen von `design` je Arm einmal, mit `arm` (Name des Arms) und je genannter Einstellung einer Spalte `arm_seed` (ganze Zahl, `NA` für „nicht senden“), `arm_temperature` (Zahl, `NA` für „nicht senden“) oder `arm_nonce` (wahr oder falsch). Die übrigen Spalten und die Attribute von `design` bleiben; `arms` kommt als Attribut dazu.
3. Die Positionen werden je Block über alle Arme neu gezogen, wie `msa_design(order = "random")` sie zieht: eine zufällige Folge der Zeilen des Blocks, Positionen 1 bis zur Zahl der Zeilen. Mit `seed` ist die Folge reproduzierbar, und der Zustand des Zufallsgenerators ist nach dem Aufruf wie davor; ohne `seed` läuft der Generator der Sitzung weiter. Zwei Arme mit leeren Einstellungen ergeben einen Plan, dessen Arme sich in nichts unterscheiden (Grundlinie für M4e).
4. `backend_openai_compatible()` übernimmt die Einstellungen je Aufruf aus der Planzeile: Enthält sie `arm_seed`, sendet das Backend diesen Seed und bei `NA` keinen, gleich wie es eingerichtet ist; ebenso `arm_temperature`. Ohne die Spalten gilt die Einrichtung des Backends wie in 0.3.0. `meta` nennt wie bisher, was gesendet wurde.
5. Vor dem ersten Aufruf prüft `msa_run()` einen Plan mit der Spalte `arm`: `arm` ist in jeder Zeile belegt, und jede der Spalten `arm_seed`, `arm_temperature` und `arm_nonce` hat je Arm genau einen Wert, wobei `NA` als Wert zählt.
6. Verlangt der Plan eine Einstellung (`arm_seed` oder `arm_temperature` ist vorhanden) und erklärt das Backend sie nicht in `arm_settings`, endet `msa_run()` vor dem ersten Aufruf: Die Einstellung bliebe sonst ohne Wirkung, und zwei Arme wären stillschweigend gleich.
7. Eine Kennung ist für einen Aufruf verlangt, wenn `nonce = TRUE` ist oder die Planzeile `arm_nonce` wahr hat. Nennt das Backend dann kein `nonce_header`, endet `msa_run()` vor dem ersten Aufruf. `nonce = TRUE` zusammen mit einer Spalte `arm_nonce` im Plan ist ebenfalls ein Fehler.
8. Die Vorgabe beim Seed ändert sich nicht: Ein Seed wird gesendet, wenn das Backend so eingerichtet ist. Wer mit Seed validiert und ohne Seed betreibt, hat ein anderes Verfahren validiert; das sagt der Bericht mit Nr. 6.3. Ob ein Seed wirkt, zeigt die Streuung der Replikate zweier Arme (M4e), nicht ein Plackett-Burman-Plan.

**Nr. 5, Diagnose (K-M4c-3).**

1. Signatur: `msa_run_diagnostics(runs)`. Die Funktion liest die Spalten des Laufs und die Felder von `meta` (JSON, gelesen wie in `msa_report()`); sie läuft deshalb auch auf Stores aus früheren Versionen und ruft kein Backend auf. Fehlende Spalten und Zeilen ohne `meta` zählen als „nicht berichtet“ und lösen keine Auffälligkeit aus. Enthält `meta` mindestens einen belegten Eintrag und ist jsonlite nicht installiert, endet der Aufruf mit einem Fehler, der jsonlite nennt.
2. Eine Zelle ist eine Kombination aus `block`, `item_id`, `prompt_id`, `model_id` und, wo vorhanden, `arm`; ihre Replikate sind nach `position` geordnet. Ohne Spalte `arm` gilt der Lauf als ein Arm, und `arm` ist in den Ergebnissen `NA`.
3. `$findings` hat je Auffälligkeit eine Zeile mit `check`, `model_id`, `arm`, `block`, `n` und `detail`, geordnet nach der Folge der Prüfungen in dieser Tabelle, dann nach `model_id`, `arm` und `block` (`order(method = "radix")`):

   | `check` | Zeile je | `n` | Bedingung |
   |---|---|---|---|
   | `cached_tokens` | Modell und Arm | Aufrufe mit `usage.prompt_tokens_details.cached_tokens` über 0 | `n` über 0 |
   | `duplicate_response_id` | Modell und Arm | Aufrufe, deren `id` im Lauf mehr als einmal vorkommt | `n` über 0 |
   | `adjacent_replicates` | Modell, Arm und Block | Zellen mit zwei Replikaten an benachbarten Positionen | `n` über 0 |
   | `settings_vary` | Modell und Arm | verschiedene Kombinationen aus gesendetem Seed, gesendeter Temperatur und Kennung ja oder nein | `n` über 1 |
   | `model_changed` | Modell, Arm und Block | verschiedene belegte Werte von `model_snapshot` | `n` über 1 |
   | `provider_changed` | Modell, Arm und Block | verschiedene belegte Werte von `provider` | `n` über 1 |
   | `fingerprint_changed` | Modell, Arm und Block | verschiedene belegte, nicht leere Werte von `system_fingerprint` | `n` über 1 |

   Wo eine Prüfung nicht je Block läuft, ist `block` `NA`. Ohne Auffälligkeit hat `$findings` null Zeilen und dieselben Spalten.
4. `cached_tokens` ist ein Hinweis, kein Fehler: Der Anbieter meldet damit, dass er Teile der Eingabe wiederverwendet hat, nicht, dass die Antwort aus einem Zwischenspeicher kam. Kein Text des Pakets schreibt „aus dem Cache bedient“. Eine gleiche Antwort-ID bei verschiedenen Aufrufen spricht dagegen für einen Antwort-Zwischenspeicher oder einen Protokollfehler.
5. `$cache` nennt je Modell und Arm `calls`, `calls_with_meta` und `cached_calls`. `$distances` nennt je Modell und Arm `cells`, `cells_adjacent`, `min_positions`, `median_positions`, `min_seconds` und `median_seconds`: Abstände aufeinanderfolgender Replikate einer Zelle in Positionen und, aus `timestamp`, in Sekunden; ohne zwei Replikate in einer Zelle sind die vier Abstände `NA`. `$settings` nennt je Modell und Arm als Text `seed`, `temperature`, `nonce`, `provider`, `quantizations` und `model_snapshot`: den einen Wert, `not sent` für ein nicht gesendetes Feld, `yes` oder `no` für die Kennung, `varies` bei mehreren Werten und `not reported` ohne lesbares `meta`.
6. *Konstruierte Läufe des Abnahmetests:* mindestens ein Lauf ohne jede Auffälligkeit und je Prüfung ein Lauf, in den genau diese Auffälligkeit eingepflanzt ist, dazu ein Lauf mit mehreren zugleich und ein Lauf im Format von 0.3.0 ohne die neuen Spalten. Die Abstände rechnet der Reviewer von Hand an einem Lauf mit höchstens zwanzig Aufrufen.
7. Hintergrund (kein Kriterium): In den AP1-Läufen meldete ein Modell über OpenRouter Cache-Treffer bei Eingaben unter 200 Tokens; die Antwort-IDs waren eindeutig, `system_fingerprint` war bei allen drei Modellen leer. Ein Wechsel der Modellversion ist bei solchen Backends nur an `model_snapshot` und `provider` zu sehen.

**Nr. 6, Bericht (K-M4c-7).**

1. Der Abschnitt kommt über `sections` (§M4a Nr. 6) und heißt „Run conditions“; `R/report.R`, `R/report-sections.R` und die Vorlage ändern sich nicht.
2. Er enthält in dieser Folge die Tabelle `$settings`, die Tabelle `$distances`, die Tabelle `$cache` und die Tabelle `$findings` oder, ohne Auffälligkeit, den Satz „No findings.“. Formate: Zählungen als ganze Zahlen ohne Tausendertrennzeichen; Abstände in Positionen und Sekunden mit einer Nachkommastelle (`formatC(x, digits = 1, format = "f")`); Seed als ganze Zahl; Temperatur wie `format()` sie für die gespeicherte Zahl ausgibt; `NA` als `NA`.
3. Der Abschnitt endet mit dem Satz „Repeatability estimates apply to the configuration shown here.“

### Dokumentation in diesem Meilenstein (Code-Review, kein eigenes Kriterium)

- `?msa_run`: die fünf neuen Spalten mit ihrer Herkunft und der Angabe, welche Spalten als Zahlen gelesen werden; `nonce`; der Schlüssel beim Fortsetzen mit Armen; die Regel für `NA` in CSV; die Definition von `prompt_hash` (MD5 über den Prompt in UTF-8 mit einem angehängten LF, BL-163); der Satz, dass ein Store aus einer früheren Version beim Fortsetzen neue Spalten bekommt.
- `?msa_arms`: die drei Einstellungen, die Regel „alle Arme nennen dieselben Einstellungen“, die Folge über die Arme, der Hinweis, dass `msa_fit()`, `msa_agreement()` und die übrigen Auswertungen Arme nicht unterscheiden und ein Lauf mit Armen vor der Auswertung nach `arm` geteilt wird.
- `?msa_run_diagnostics`: jede Prüfung mit dem, was sie sagt und was nicht (Nr. 5.4).
- `?backends`: `nonce_header` mit dem Beleg und Stand aus Nr. 3.3; die Einstellungen je Arm; die Attribute für eigene Backends; die Felder `http_status` und `request_hash`; `backend_ellmer()` braucht R ab 4.3 (BL-168 Nr. 7).
- `?msa_counts`: ein Beispiel (BL-168 Nr. 1).
- `vignettes/llmsa.Rmd`: ein kurzer Abschnitt zu Laufbedingungen mit `msa_run_diagnostics()`. `NEWS.md`: je ein Eintrag für die neuen Spalten, `nonce`, `nonce_header`, `msa_arms()`, `msa_run_diagnostics()`, den CSV-Leser und die geänderten Zellen der Modelltabelle (BL-140 Nr. 1). `_pkgdown.yml`: die zwei neuen Exporte.
- Für alle neuen Texte gilt ADR-069 Nr. 5.

### Tests und Prüfzeit

- Regeln: ADR-069 Nr. 6 bis Nr. 9.
- Blöcke unter `tests/testthat/`, die einen Bericht rendern, beginnen mit `skip_in_cran_like_check()`. Blöcke, die httr2, DBI, RSQLite, digest oder jsonlite brauchen, prüfen das wie bisher mit `skip_if_not_installed()`. In einer Prüfung wie auf CRAN laufen `msa_arms()` und `msa_run_diagnostics()` je im Beispiel der Hilfeseite und in mindestens einem Block ohne den Aufruf zum Überspringen; zusammen mit dem Vignettenabschnitt lokal höchstens rund 1,5 s. Kein Test sendet eine Anfrage ins Netz.
- `print()` für das Ergebnis von `msa_run_diagnostics()` hat Unit-Tests: Es zeigt `$settings` und `$findings` und gibt das Objekt unsichtbar zurück.
- Das Mutationsgate mutiert `R/run.R`, `R/backends.R` und `R/report-data.R` vollständig. Im letzten Lauf über diese Dateien überlebten dort 198 von 607 Mutanten (M3d). Die Tests aus BL-142 Nr. 1 sind deshalb Teil dieses Meilensteins, und der Builder schließt weitere Lücken im Bestand, soweit das Gate sie braucht.
- Kein Test dieses Meilensteins liest geschützte Dateien, baut das Paket oder rechnet eine Simulation.

### Dateien

Unter `R/` entstehen `diagnostics.R` und `arms.R`, und es ändern sich `run.R`, `backends.R` und `report-data.R` (ADR-069 Nr. 2). Jede weitere geänderte Datei unter `R/` ist ein Befund im Code-Review; `R/report.R`, `R/report-sections.R`, `R/failures.R` und `R/design.R` ändern sich nicht. Dazu `man/` (aus roxygen), `NAMESPACE`, `vignettes/llmsa.Rmd`, `tests/testthat/`, `NEWS.md` und `_pkgdown.yml`. ANK-02 ändert sich nicht: Neue Exporte und neue Argumente am Ende bestehen die Obermengenprüfung ohne Änderung des Snapshots (ADR-069 Nr. 3).

### Backlog in diesem Meilenstein

- BL-139: mit Nr. 1.5 erledigt; der Test nutzt den Antworttext „NA“ über `resume = TRUE`.
- BL-140 Nr. 1: Die Modelltabelle des Berichts schreibt „not reported“ nur, wenn ein Modell für ein Feld gar keinen Wert hat; Zeilen ohne `meta` neben Zeilen mit Wert ändern die Zelle nicht. Nr. 3: `backend_openai_compatible()` reicht `content: null` als `NULL` durch, die Fehlerzeile lautet „Empty response: message content is null.“.
- BL-142 Nr. 1, Rest: Tests für die Folge fehlender Schlüsselwerte im kanonischen Text und für Positionen ab 1000 (`R/report-data.R`), für leere und fehlende Feldwerte in der Modelltabelle, für `meta` einer Antwort, die keine Liste ist (`R/run.R`), für die Kennung `client = "ellmer"` und eine unabhängige Nachrechnung der dokumentierten Regel von `backend_mock()` für eine Zeile (`R/backends.R`).
- BL-163: `?msa_run` nennt die Definition von `prompt_hash`.
- BL-168 Nr. 1: Beispiel für `msa_counts()`. Nr. 7: `backend_ellmer()` endet unter R vor 4.3 schon beim Erzeugen des Backends mit einem benannten Fehler, der R 4.3 nennt; ein Unit-Test prüft das mit einer Attrappe für die Abfrage der Version.
- BL-57: `nonce` und `nonce_header` stehen am Ende ihrer Signaturen und haben Vorgabewerte (`formals()` im Code-Review).

### Nicht in M4c

- Eine Spalte für die Ausfallart und flache Spalten für Felder, die schon in `meta` stehen.
- Die Zahl der Versuche je Aufruf im Store (BL-179).
- Auswertung je Arm in `msa_fit()`, `msa_agreement()` und den übrigen Auswertungen; der Vergleich zweier Arme: M4e.
- Einstellungen je Arm in `backend_ellmer()` und `backend_mock()`.
- Ein Header `Cache-Control` als Vorgabe; Leerzeichen-Variation als Kennung; Seed als Faktor eines Plackett-Burman-Plans.
- Eine Änderung der Vorgabe beim Seed.

### Release-Bedingungen (Betreiber)

- Vor dem Start: M4b ist abgenommen und gepusht, die Prüfung auf drei Betriebssystemen für diesen Stand grün. Die Dokumentation der Anbieter zu Nr. 3.3 ist erneut abgerufen und mit dem Stand vom 12.12.2026 verglichen; bei einer Abweichung entscheidet ein ADR vor dem Start. In `orchestrator/config.env` steht `AUTONOMY_LEVEL=0`.
- Nach DONE: Die Prüfung auf drei Betriebssystemen und der Bau der Dokumentationsseite sind grün (BL-138).
- Vor der nächsten Veröffentlichung: ein Lauf von Hand gegen einen echten Endpunkt mit `nonce = TRUE` zeigt den Header in der Anfrage, den Status 200 und den Hash im Store (wie BL-17 für `backend_ellmer()`).

---

## M4j — Siegel für Testfälle, Pläne und Konfigurationen: `msa_seal()` und `msa_verify_seal()`

Ergebnis in einem Satz: `msa_seal()` hält den Inhalt einer Tabelle mit Testfällen, eines Plans oder einer Konfiguration mit SHA-256 und Zeitpunkt in einer festgelegten kanonischen Form fest, auf Wunsch gesalzen, sodass das Siegel weitergegeben werden kann, ohne den Inhalt preiszugeben, und `msa_verify_seal()` prüft später Inhalt, einzelne Zeilen, die zeitliche Reihenfolge gegenüber einem Lauf und bei einer Konfiguration jeden abweichenden Aufruf.

Vergleichsstand in diesem Abschnitt ist Version 0.3.0 (Commit `8f02cd1`). Betreiberentscheidungen dazu: ADR-069 (gemeinsame Regeln in Nr. 3 bis Nr. 9, dieser Meilenstein in Nr. 13).

- **K-M4j-1:** Für jeden Testvektor aus `ankerRef: ANK-100` gibt `msa_seal()` denselben Gesamthash und, beim Typ `testset`, dieselben Zeilen-Hashes zurück wie der Anker, gesalzen und ungesalzen. (Prüfweg: Test)
- **K-M4j-2:** Eine Permutation der Zeilen oder der Spalten von `x` ändert `sha256` und `row_sha256` des Siegels nicht; die Änderung eines einzelnen Werts, eines Spaltennamens, des Typs oder des Salzes ändert `sha256` (Eigenschaftstest nach §M4j Nr. 1.9). (Prüfweg: Test)
- **K-M4j-3:** Weder das Siegelobjekt noch die mit `path` geschriebene Datei noch eine Meldung, Warnung oder Druckausgabe von `msa_seal()` und `msa_verify_seal()` enthält das Salz. (Prüfweg: Test)
- **K-M4j-4:** Beim Typ `testset` endet `msa_seal()` mit `salt = NULL` mit einem benannten Fehler, der `salt` nennt, und siegelt mit `salt = FALSE` ungesalzen (`salted` ist `FALSE`); ein Salz mit weniger als 16 Bytes ist bei jedem Typ ein benannter Fehler (§M4j Nr. 2). (Prüfweg: Test)
- **K-M4j-5:** `msa_verify_seal()` gibt für unveränderten Inhalt in jeder ausgeführten Prüfung `pass` zurück; nach der Änderung eines Werts ist die Prüfung `content` `fail`, beim Typ `testset` nennt `rows_changed` genau die geänderten Zeilen von `x` und `rows_missing` die Zahl der gesiegelten Zeilen ohne Gegenstück, und mit einem anderen Salz ist `content` `fail` (§M4j Nr. 3). (Prüfweg: Test)
- **K-M4j-6:** Mit `runs` ist die Prüfung `time` `fail`, wenn mindestens ein Aufruf vor `created_at` oder zum selben Zeitpunkt begann, und `runs_before` nennt diese Aufrufe; sie ist `pass`, wenn alle später begannen; Zeitstempel mit verschiedenen Zonenangaben werden als Zeitpunkte verglichen (§M4j Nr. 4). (Prüfweg: Test)
- **K-M4j-7:** Beim Typ `config` nennt `msa_verify_seal(runs = )` in `runs_deviating` jeden Aufruf, der in einer verglichenen Spalte vom gesiegelten Wert seines Schlüssels abweicht oder für dessen Schlüssel es keine gesiegelte Zeile gibt, mit Spalte, gesiegeltem und beobachtetem Wert, und keinen sonst; Spalten von `x` ohne Gegenstück im Lauf stehen als nicht verglichen im Ergebnis (§M4j Nr. 5). (Prüfweg: Test)

### Festlegungen zu den Kriterien

**Nr. 1, Siegelform `llmsa-seal-v1` (K-M4j-1, K-M4j-2).**

1. Signatur: `msa_seal(x, type = c("testset", "plan", "config"), sealed_by, salt = NULL, note = NULL, path = NULL)`.
2. *Eingabe:* `x` ist eine Tabelle (`data.frame`) mit mindestens einer Zeile und einer Spalte. Die Spaltennamen sind belegt und eindeutig. Erlaubte Spaltentypen sind Wahrheitswert, ganze Zahl, Gleitkommazahl, Text und Faktor; jeder andere Typ endet mit einem benannten Fehler, der die Spalte nennt. Pläne aus `msa_design()` und aus späteren Meilensteinen sind solche Tabellen; ihre Klasse und ihre Attribute gehen nicht ins Siegel ein.
3. *Spaltenfolge:* aufsteigend nach den UTF-8-Bytes der Spaltennamen.
4. *Zellen* (wie im Datenhash des Berichts, ADR-053 Nr. 10.3): Wahrheitswert als `TRUE` oder `FALSE`; ganze Zahl in Dezimalziffern; Gleitkommazahl mit `%.17g` und Dezimalpunkt, `NaN` als `NaN`, unendlich als `Inf` und `-Inf`; Faktor über die Beschriftung seiner Stufe als Text; Text in doppelten Anführungszeichen mit verdoppelten inneren Anführungszeichen, in UTF-8, eingebettete Zeilenumbrüche unverändert; ein fehlender Wert jedes Typs als `NA` ohne Anführungszeichen. Text wird nicht normalisiert: Zwei Schreibweisen desselben Zeichens (zusammengesetzt und zerlegt) sind verschiedene Zellen, ebenso `0` und `-0`.
5. *Kopfzeile:* die Spaltennamen als Text nach Nr. 1.4 in der Folge von Nr. 1.3, mit Komma verbunden. *Zeile:* die Zellen einer Zeile in derselben Folge, mit Komma verbunden, ohne Zeilenende.
6. *Zeilen-Hash:* SHA-256 über die UTF-8-Bytes der Zeile, als 64 Hexadezimalziffern in Kleinbuchstaben. Mit Salz: SHA-256 über die UTF-8-Bytes des Salzes, ein Byte 0x0A und die UTF-8-Bytes der Zeile.
7. *Gesamthash:* SHA-256 über die UTF-8-Bytes des Texts aus diesen Zeilen, jede mit LF beendet, auch die letzte: `llmsa-seal-v1`; der Typ (`testset`, `plan` oder `config`); `salted` oder `unsalted`; die Kopfzeile; danach die Zeilen-Hashes aufsteigend sortiert. Gleiche Zeilen zählen so oft, wie sie vorkommen.
8. *Siegelobjekt:* eine Liste der Klasse `msa_seal` mit `seal_version` (`llmsa-seal-v1`), `type`, `sha256`, `n_rows`, `row_sha256` (die aufsteigend sortierten Zeilen-Hashes, nur beim Typ `testset`, sonst `NULL`), `salted`, `created_at` (UTC nach RFC 3339 auf die Sekunde, etwa `2026-12-12T10:15:30Z`), `sealed_by` (eine belegte Zeichenkette, Pflicht), `llmsa_version` und `note` (`NULL` oder eine Zeichenkette). `path` schreibt genau diese Felder als ein JSON-Objekt (UTF-8, LF; `row_sha256` als Liste, fehlende Felder als `null`) und braucht jsonlite; `msa_verify_seal()` nimmt das Objekt oder den Pfad einer solchen Datei.
9. *Eigenschaftstest des Abnahmetests:* Tabellen mit allen fünf Typen, fehlenden Werten, Text mit Komma, Anführungszeichen, Zeilenumbruch und Nicht-ASCII-Zeichen, dem Text „NA“ neben einem fehlenden Wert und Spaltennamen mit Groß- und Kleinbuchstaben; je Tabelle zufällige Permutationen der Zeilen und der Spalten und je eine Änderung an einer Zelle, einem Spaltennamen, dem Typ und dem Salz. Der Test zieht mit Seed; kein Vergleich hängt an der Locale.
10. SHA-256 rechnet `digest` (Suggests); ohne das Paket enden `msa_seal()` und `msa_verify_seal()` mit einem benannten Fehler, der es nennt. Ein Siegel mit fehlendem Hash gibt es nicht.
11. Der Datenhash des Berichts (K-M3d-5, ADR-053 Nr. 10) bleibt, wie er ist, und `prompt_hash` bleibt MD5 (ADR-063 Nr. 4). Die Siegelform ist eine eigene Form, weil sie Zeilen-Hashes braucht und die Zeilenfolge nicht kennen darf; die Zellformate teilt sie mit dem Datenhash (ADR-069 Nr. 13). Neben `msa_seal()` entsteht in späteren Meilensteinen keine weitere Hash-Logik für Pläne und Testfälle.
12. Die Testvektoren (ANK-100) sind mit der Python-Standardbibliothek (`hashlib`) nach Nr. 1.2 bis 1.7 gerechnet und liegen vor dem Start lokal vor (`reference/quellen/data/seal_2026-12-12/`); der Reviewer übernimmt sie in den Anker und rechnet sie mit einer eigenen Umsetzung ohne Code des Pakets nach. Sie decken alle fünf Typen, fehlende Werte, die Sonderfälle aus Nr. 1.4 und beide Arten des Salzes ab.

**Nr. 2, Salz (K-M4j-3, K-M4j-4).**

1. Das Salz ist eine einzelne Zeichenkette mit mindestens 16 Bytes in UTF-8. Das Paket erzeugt kein Salz und speichert keines: Es steht in keinem Feld des Siegels, in keiner Datei und in keiner Ausgabe.
2. Beim Typ `testset` ist die Entscheidung Pflicht: `salt = NULL` ist ein Fehler, `salt = FALSE` siegelt ausdrücklich ungesalzen. Bei `plan` und `config` siegeln `NULL` und `FALSE` ungesalzen. Der Grund für die Pflicht: Aufzählbare Fälle lassen sich aus ungesalzenen Zeilen-Hashes durch Durchprobieren erraten.
3. `msa_verify_seal()` braucht für ein gesalzenes Siegel das Salz; ohne es endet der Aufruf mit einem benannten Fehler, der `salt` nennt. Ein Salz zu einem ungesalzenen Siegel ist ebenfalls ein Fehler.
4. Geprüft wird K-M4j-3 mit einem Salz, das der Test selbst wählt, an der Textform des Objekts (`dput()`), an den Bytes der Datei, an `print()` und an allen Bedingungen der Aufrufe, auch der fehlschlagenden.

**Nr. 3, Prüfung des Inhalts (K-M4j-5).**

1. Signatur: `msa_verify_seal(x, seal, salt = NULL, runs = NULL)`. Die Rückgabe ist eine Liste der Klasse `msa_seal_check` mit der Tabelle `checks` (je Prüfung eine Zeile mit `check`, `result` und `detail`) und den Feldern `rows_changed`, `rows_missing`, `runs_before` und `runs_deviating`. Es gibt immer die vier Prüfungen `content`, `rows`, `time` und `config`; `result` ist `pass`, `fail` oder `not checked`, und `detail` nennt bei `not checked` den Grund. Eine Abweichung ist kein Fehler des Aufrufs, sondern ein `fail`; nichts gilt stillschweigend als geprüft.
2. `content`: Der Gesamthash von `x` mit dem Typ und dem Salzstand des Siegels gleicht `sha256` des Siegels.
3. `rows` (nur beim Typ `testset`, sonst `not checked`): Die Zeilen-Hashes von `x` werden als Menge mit Vielfachheit mit `row_sha256` verglichen. `rows_changed` nennt die Zeilennummern von `x`, deren Hash im Siegel kein Gegenstück hat, `rows_missing` die Zahl der gesiegelten Hashes ohne Gegenstück in `x`. Die Prüfung ist `pass`, wenn beide leer beziehungsweise null sind.
4. Ein Siegelobjekt mit unbekannter `seal_version` oder ohne eines der Felder aus Nr. 1.8 ist ein benannter Fehler.

**Nr. 4, Zeitliche Reihenfolge (K-M4j-6).**

1. `time` (nur mit `runs`, sonst `not checked`): `created_at` liegt vor dem Beginn jedes Aufrufs. Der Beginn ist die Spalte `timestamp` des Laufs; Zeilen ohne belegten Zeitstempel zählen nicht, und ohne die Spalte ist die Prüfung `not checked`. `runs_before` nennt `run_id` und `timestamp` der Aufrufe, die nicht später als `created_at` begannen.
2. Verglichen werden Zeitpunkte: `timestamp` trägt eine Zonenangabe (`%z`), `created_at` ist UTC. Sekundenbruchteile zählen mit.
3. Ein Hash belegt den Inhalt, nicht den Zeitpunkt. `created_at` setzt die Person, die siegelt; es ist eine Selbstauskunft und wird erst belastbar, wenn das Siegel vor dem Lauf bei einer dritten Stelle hinterlegt ist. Das sagt die Hilfeseite, und `detail` der Prüfung `time` enthält bei `pass` den Hinweis `self-declared time`.

**Nr. 5, Konfiguration gegen einen Lauf (K-M4j-7).**

1. `config` (nur beim Typ `config` und mit `runs`, sonst `not checked`): `x` ist die gesiegelte Tabelle. Schlüsselspalten sind die von `item_id`, `prompt_id` und `model_id`, die `x` enthält; ihre Kombinationen sind in `x` eindeutig, sonst ein benannter Fehler. Ohne Schlüsselspalte hat `x` genau eine Zeile, die für jeden Aufruf gilt.
2. Jede weitere Spalte von `x` wird mit dem Lauf verglichen, wenn der Lauf eine Spalte dieses Namens hat oder wenn `meta` ein Feld dieses Namens mit einem einzelnen Wert enthält (`model_snapshot`, `provider`, `temperature`, `seed`, `reasoning_effort` und andere Felder der ersten Ebene); die Spalte des Laufs geht vor. Zahlen werden als Zahlen verglichen, alles andere als Text; ein fehlender Wert gleicht nur einem fehlenden. Spalten ohne Gegenstück stehen mit ihrem Namen in `detail` als nicht verglichen.
3. `runs_deviating` hat je Abweichung eine Zeile mit `run_id`, `column`, `sealed` und `observed`. Ein Aufruf, für dessen Schlüssel `x` keine Zeile hat, steht dort mit `column` gleich `key`. Zeilen des Laufs ohne `meta` (Backendfehler) werden in den Feldern aus `meta` nicht verglichen und nicht gemeldet.
4. Die Prüfung ist `pass`, wenn `runs_deviating` null Zeilen hat. `prompt_hash` ist eine Spalte des Laufs und lässt sich je `item_id` und `prompt_id` siegeln.

### Dokumentation in diesem Meilenstein (Code-Review, kein eigenes Kriterium)

- `?msa_seal`: die Siegelform in den Schritten von Nr. 1, so genau, dass sie sich in einer anderen Sprache nachrechnen lässt; die Regeln zum Salz mit der Anforderung an seine Herkunft (Zufall aus dem Betriebssystem, mindestens 16 Bytes) und dem Satz, dass das Paket es nicht erzeugt und nicht speichert; der Satz zur Selbstauskunft aus Nr. 4.3; der Hinweis, dass das Hinterlegen des Siegels Sache der Anwenderin oder des Anwenders ist.
- `?msa_verify_seal`: die vier Prüfungen mit ihren Ergebnissen und den Gründen für `not checked`.
- `vignettes/llmsa.Rmd`: ein Abschnitt „Sealed test sets“ mit dem Ablauf: Fälle für die Entwicklung getrennt halten, die Testfälle gesalzen siegeln, das Siegel weitergeben, den Lauf ausführen, das Salz danach offenlegen und prüfen.
- `NEWS.md`: je ein Eintrag für die zwei Funktionen. `_pkgdown.yml`: die zwei neuen Exporte.
- Für alle neuen Texte gilt ADR-069 Nr. 5. Kein Text nennt das Siegel einen Beweis oder schreibt ihm die Erfüllung einer Vorschrift zu (ADR-069 Nr. 22).

### Tests und Prüfzeit

- Regeln: ADR-069 Nr. 6 bis Nr. 9.
- Die Tests rechnen ohne Fit und ohne Bericht; kein Block braucht deshalb den Aufruf zum Überspringen, solange er lokal unter 0,05 s bleibt. Blöcke mit digest oder jsonlite prüfen das mit `skip_if_not_installed()`. Die Beispiele der zwei Hilfeseiten laufen nur, wenn digest installiert ist; zusammen mit dem Vignettenabschnitt brauchen sie lokal höchstens rund 1,5 s.
- `print()` für Siegel und Prüfergebnis hat Unit-Tests: Das Siegel zeigt Typ, Zahl der Zeilen, Salzstand, Zeitpunkt und die ersten zwölf Ziffern des Hashes; das Prüfergebnis zeigt die Tabelle `checks`.
- Der Abnahmetest zu K-M4j-1 liest nur den Anker. Kein Test dieses Meilensteins liest geschützte Dateien, baut das Paket oder rechnet eine Simulation.

### Dateien

Unter `R/` entsteht `seal.R`; keine bestehende Datei unter `R/` ändert sich (ADR-069 Nr. 2). Dazu `man/msa_seal.Rd` und `man/msa_verify_seal.Rd` (aus roxygen), `NAMESPACE`, `vignettes/llmsa.Rmd`, `tests/testthat/`, `NEWS.md` und `_pkgdown.yml`. ANK-02 ändert sich nicht: Neue Exporte und neue Argumente am Ende bestehen die Obermengenprüfung ohne Änderung des Snapshots (ADR-069 Nr. 3).

### Backlog in diesem Meilenstein

- Kein Eintrag.

### Nicht in M4j

- Siegel für andere Eingaben als Tabellen (Listen, Dateien, Texte): eine spätere Fassung der Form.
- Das Erzeugen, Speichern oder Verwalten eines Salzes; das Hinterlegen des Siegels bei einer dritten Stelle; ein Zeitstempeldienst.
- Aufrufstellen in anderen Funktionen: Sie kommen mit M4d und M5a.
- Eine Änderung am Datenhash des Berichts oder an `prompt_hash`.

### Release-Bedingungen (Betreiber)

- Vor dem Start: M4c ist abgenommen und gepusht, die Prüfung auf drei Betriebssystemen für diesen Stand grün. Die Testvektoren liegen mit `SHA256SUMS` unter `reference/quellen/data/seal_2026-12-12/`. In `orchestrator/config.env` steht `AUTONOMY_LEVEL=0`.
- Nach DONE: Die Prüfung auf drei Betriebssystemen und der Bau der Dokumentationsseite sind grün (BL-138).

---

## M4d — Kritische Fehler: `msa_critical()`, `msa_critical_plan()`, `msa_critical_acmg()` und der Abschnitt „Critical errors“

Ergebnis in einem Satz: `msa_critical()` gibt je Modell und Konfiguration die Rate vorab festgelegter kritischer Verwechslungen mit einseitiger oberer Grenze und die Sensitivität je Klassengruppe mit einseitiger unterer Grenze aus, mit dem Item als Einheit; `msa_critical_plan()` zieht dafür vor der Auswertung je Item einen Aufruf und siegelt die Auswahl, und der Bericht zeigt das Ergebnis im Abschnitt „Critical errors“.

Vergleichsstand in diesem Abschnitt ist Version 0.3.0 (Commit `8f02cd1`). Betreiberentscheidungen dazu: ADR-069 (gemeinsame Regeln in Nr. 3 bis Nr. 9, dieser Meilenstein in Nr. 15).

- **K-M4d-1:** Jede exakte obere Grenze in `$rates` gleicht `stats::binom.test(x, n, alternative = "less")$conf.int[2]` und der geschlossenen Rechnung nach §M4d Nr. 3.1, jede untere Grenze in `$sensitivity` gleicht `stats::binom.test(x, n, alternative = "greater")$conf.int[1]`, und das Wilson-Intervall gleicht `stats::prop.test(x, n, correct = FALSE)$conf.int`, je innerhalb `ankerRef: ANK-TOL.package_compare`, auch bei null und bei n Ereignissen. (Prüfweg: Test)
- **K-M4d-2:** `msa_critical_plan()` gibt für denselben Seed dieselbe Auswahl zurück, gleich ob es den Plan oder den fertigen Lauf bekommt, in welcher Folge die Zeilen stehen und welche Antworten und Werte der Lauf enthält; die Auswahl enthält je Item und Gruppe genau einen Aufruf, und `msa_critical()` endet mit einem benannten Fehler, wenn die Auswahl nach dem Siegeln geändert wurde (§M4d Nr. 2). (Prüfweg: Test)
- **K-M4d-3:** Auf den Aufrufen des Hauptplans der zwei AP1-Läufe (geschützte Dateien, Auswahl nach `ankerRef: ANK-101`) ergibt `msa_critical(unit = "modal", by = "model", critical = msa_critical_acmg("plp_vs_blb"), nonevaluable = "separate")` je Modell dieselben Werte für `x` und `n` und dieselbe Zahl von Items mit Gleichstand wie der Anker, und mit `msa_critical_acmg("medically_significant")` dieselben Werte für `x`. (Prüfweg: Test)
- **K-M4d-4:** `inst/validation/sim/critical_cov.R` läuft als Kurzlauf nach §M4d Nr. 7.4 innerhalb `ankerRef: ANK-TOL.sim_runtime`, gibt die Einzelschätzer der eingecheckten Kurzlauf-Dateien zeichengleich wieder und schreibt die Ergebnisdatei mit allen Szenarien des Kurzlaufs, allen Kennzahlen aus §M4d Nr. 7.3 und einem Monte-Carlo-Fehler je Zeile. (Prüfweg: Test)
- **K-M4d-5:** Mit `sections = list(z)` für ein Ergebnis `z` von `msa_critical()` enthält der HTML-Bericht einen Abschnitt mit dem Titel „Critical errors“, der die Paare aus `z$critical`, die Einheit, die Angaben zur Auswahl und jede Zahl aus `z$rates` und `z$sensitivity` in den Formaten von §M4d Nr. 6.2 nennt. (Prüfweg: Test)
- **K-M4d-6:** Auf den konstruierten Läufen nach §M4d Nr. 4.6 gleichen `n_items`, `n_not_run`, `n_nonevaluable`, `n` und `x` jedes Schätzers für jede der drei Einstellungen von `nonevaluable` und für beide Paarmengen aus `msa_critical_acmg()` der Zählung von Hand. (Prüfweg: Test)
- **K-M4d-7:** Rate und obere Grenze des Schätzers `all_calls` gleichen der unabhängigen Nachrechnung des Verfahrens aus §M4d Nr. 3.3 mit demselben Seed innerhalb `ankerRef: ANK-TOL.arithmetic`; das Verfahren zieht ganze Items. (Prüfweg: Test)

### Festlegungen zu den Kriterien

**Nr. 1, Eingaben (alle Kriterien).**

1. Signatur: `msa_critical(runs, reference, levels, critical, unit = c("config", "modal"), by = c("model", "prompt"), conf_level = 0.95, nonevaluable = c("exclude", "as_error", "separate"), selection = NULL, groups = NULL, nsim = 2000, seed = NULL)`.
2. `levels` sind die Stufen der Skala (mindestens zwei, eindeutig). Die Ausgabe eines Aufrufs ist `value` als Text.
3. `reference` ist ein benannter Vektor (Namen sind `item_id`) oder eine Tabelle mit `item_id` und `reference`. Jede Referenz ist eine Stufe aus `levels` oder fehlt. Items ohne Referenz liegen außerhalb der Auswertung; ihre Zahl steht in `$settings`. Items der Referenz, die im Lauf nicht vorkommen, bleiben unbeachtet.
4. `critical` ist eine Tabelle gerichteter Paare mit den Spalten `reference` und `value`: Die Ausgabe `value` bei der Referenz `reference` ist eine kritische Verwechslung. Beide Spalten nennen Stufen aus `levels`, kein Paar nennt dieselbe Stufe zweimal, keine Zeile kommt doppelt vor. Welche Verwechslungen kritisch sind, legt fest, wer auswertet; das Paket baut keine Definition fest ein, und der Bericht schreibt sie aus.
5. `msa_critical_acmg(set = c("plp_vs_blb", "medically_significant"), levels = c("Pathogenic", "Likely pathogenic", "Uncertain significance", "Likely benign", "Benign"))` gibt solche Tabellen für die fünfstufige Skala der Variantenklassifikation; `levels` nennt die fünf Stufen von pathogen nach benigne. `plp_vs_blb` sind die acht Paare zwischen den ersten zwei und den letzten zwei Stufen in beiden Richtungen (die Paarmenge des AP1-Endpunkts, ADR-004 Nr. 8). `medically_significant` sind die zwölf Paare zwischen den ersten zwei und den übrigen drei Stufen in beiden Richtungen (Harrison et al. 2017: „medically significant differences“, ANK-44).
6. `by` ist eine Teilmenge von `model` und `prompt`; die leere Menge ergibt eine Gruppe. Ein Lauf mit mehr als einem Versuchsarm (§M4c) ist ein benannter Fehler: Er wird vorher nach `arm` geteilt.
7. Jeder Aufruf wird eingestuft wie in `msa_failures()` (§M4a Nr. 1, dieselbe interne Einstufung, keine zweite): *nicht ausgeführt* (`not_run`, `timeout`, `backend_error`), *auswertbar* (der Wert ist eine Stufe aus `levels`) oder *nicht auswertbar* (alles andere).
8. Jede ungültige Eingabe endet mit einem benannten Fehler, der das Argument nennt.

**Nr. 2, Auswahlplan (K-M4d-2).**

1. Signatur: `msa_critical_plan(x, by = c("model", "prompt"), seed, sealed_by)`. `x` ist ein Plan aus `msa_design()` oder ein Lauf; gebraucht werden nur `block`, `item_id`, `prompt_id`, `model_id` und `rep`, und ihre Kombinationen sind eindeutig. `seed` ist Pflicht.
2. *Ziehung:* Eine Gruppe ist ein Item in einer Kombination der Spalten aus `by`. Die Gruppen werden nach den Spalten aus `by` und `item_id` geordnet, die Aufrufe einer Gruppe nach `prompt_id`, `block` und `rep` (`order(method = "radix")`). Nach `set.seed(seed)` wird in dieser Folge je Gruppe mit `sample.int(k, 1)` einer ihrer k Aufrufe gezogen. Der Zustand des Zufallsgenerators ist nach dem Aufruf wie davor.
3. Das Ergebnis ist eine Liste der Klasse `msa_critical_plan` mit `selection` (die gezogenen Aufrufe mit den fünf Schlüsselspalten), `by`, `seed`, `rng` (die Ausgabe von `RNGkind()`) und `seal`, dem Siegel der Tabelle `selection` vom Typ `plan` (§M4j). Die Ziehung nutzt keine Spalte außer den Schlüsseln; sie hängt deshalb an keiner Ausgabe.
4. `msa_critical(selection = )` prüft den Inhalt der Auswahl gegen ihr Siegel (`msa_verify_seal()`), verlangt dasselbe `by` und zu jedem Item jeder Gruppe einen gezogenen Aufruf; sonst endet der Aufruf mit einem benannten Fehler. Ein gezogener Aufruf, den der Lauf nicht enthält, gilt als nicht ausgeführt.
5. `$selection` des Ergebnisses nennt `sha256`, `created_at`, `sealed_by`, `seed` und `before_first_call`: ob `created_at` vor dem ersten `timestamp` des Laufs liegt (`NA` ohne Zeitstempel). Auch eine Auswahl, die erst nach dem Lauf gezogen wurde, ist nach Nr. 2.3 von den Ausgaben unabhängig; der Bericht nennt den Wert, damit das sichtbar bleibt.
6. Ohne `selection` wird der Schätzer `one_call` nicht gerechnet: Seine Zeile fehlt in `$rates`, `$sensitivity` hat null Zeilen, und `$settings` nennt den Grund. Das Paket wählt nie selbst einen Aufruf je Item.

**Nr. 3, Schätzer und Grenzen (K-M4d-1, K-M4d-7).**

1. *Exakte Grenzen:* Für x Ereignisse unter n Items ist die einseitige obere Grenze `qbeta(conf_level, x + 1, n - x)`, bei x = n ist sie 1, bei x = 0 gleich 1 − (1 − `conf_level`)^(1/n). Die einseitige untere Grenze ist `qbeta(1 - conf_level, x, n - x + 1)`, bei x = 0 ist sie 0. Bei n = 0 sind Anteil und Grenzen `NA`.
2. `unit = "config"` beschreibt den Betrieb mit einem Aufruf je Fall. `$rates` hat je Gruppe bis zu drei Zeilen (`estimator`):
   - `one_call`: je Item der gezogene Aufruf; x ist die Zahl der Items, deren gezogener Aufruf eine kritische Verwechslung ist. Die Items sind unabhängig, die Grenze nach Nr. 3.1 ist exakt. Das ist der Hauptschätzer der Rate je Aufruf.
   - `all_calls`: Mittel der Anteile p_i kritischer Aufrufe je Item über alle betrachteten Aufrufe; obere Grenze nach Nr. 3.3.
   - `any_call`: x ist die Zahl der Items mit mindestens einer kritischen Verwechslung; Grenze nach Nr. 3.1. Dieser Anteil begrenzt die Rate je Aufruf nur von oben.
3. *Grenze für `all_calls`:* Die Items der Gruppe mit mindestens einem betrachteten Aufruf werden nach `item_id` geordnet (`order(method = "radix")`), n ist ihre Zahl. Nach `set.seed(seed)` (einmal, vor der ersten Gruppe; die Gruppen folgen in der Ordnung von `$rates`) wird `nsim`-mal `sample.int(n, n, replace = TRUE)` gezogen und je Ziehung das Mittel der gezogenen p_i gebildet. Die obere Grenze ist `stats::quantile(r, probs = conf_level, type = 7, names = FALSE)` über diese Mittel. Gezogen werden ganze Items; die Aufrufe eines Items bleiben zusammen. Den Helfer dafür stellt `R/resample.R`, M4e nutzt ihn mit. Mit `seed` ist der Zustand des Zufallsgenerators nach dem Aufruf wie davor.
4. `$rates` trägt je Zeile `method` (`exact` oder `cluster bootstrap`) und `status`: `validated` für die exakten Grenzen, `not validated` für `all_calls`, bis die Studie aus Nr. 7 abgenommen ist und ein Betreiber-ADR den Vermerk ändert.
5. `unit = "modal"` beschreibt den Betrieb mit Mehrheitsentscheid. Die Modalantwort eines Items ist der häufigste Wert über alle Aufrufe der Gruppe; ein Aufruf ohne Wert aus `levels` zählt dabei als eigener Wert, gleich aus welchem Grund; bei Gleichstand der häufigsten Werte hat das Item keine Modalantwort. Das ist die Regel des AP1-Endpunkts (`docs/03-anwendungspipeline.md`, Auswertungsregeln); `msa_agreement()` löst einen Gleichstand anders (ADR-052 Nr. 3), und die Hilfeseite nennt den Unterschied. `$rates` hat je Gruppe eine Zeile `modal`: x ist die Zahl der Items, deren Modalantwort eine kritische Verwechslung ist; Grenze nach Nr. 3.1.

**Nr. 4, Nicht ausgeführte und nicht auswertbare Aufrufe (K-M4d-6).**

1. Nicht ausgeführte Aufrufe gehören bei `unit = "config"` in keine Zählung. Ein Item, dessen betrachtete Aufrufe alle nicht ausgeführt sind, fehlt in n und zählt in `n_not_run`.
2. Nicht auswertbare Aufrufe behandelt `nonevaluable`: Mit `exclude` fallen sie weg; mit `as_error` zählen sie als kritische Verwechslung; mit `separate` bleiben sie als nicht kritische Aufrufe in der Zählung. Ein Item, das nach `exclude` keinen betrachteten Aufruf mehr hat, fehlt in n.
3. Betrachtet werden bei `one_call` der gezogene Aufruf, bei `all_calls` und `any_call` alle ausgeführten Aufrufe des Items in der Gruppe.
4. Bei `unit = "modal"` ist ein Item nicht auswertbar, wenn es keine Modalantwort hat oder seine Modalantwort keine Stufe aus `levels` ist. Mit `exclude` fehlt es in n, mit `as_error` zählt es in x, mit `separate` bleibt es in n und zählt nicht in x. `n_not_run` ist hier null.
5. Spalten von `$rates`: die Spalten aus `by`, `estimator`, `n_items` (Items mit Referenz), `n_not_run`, `n_nonevaluable` (Items mit mindestens einem nicht auswertbaren unter den betrachteten Aufrufen, bei `modal` die nicht auswertbaren Items), `n`, `x`, `rate`, `upper`, `method`, `status`. `$items` nennt je Gruppe und Item `reference`, `output` (den Wert des gezogenen Aufrufs oder die Modalantwort, sonst `NA`), `tie` (Gleichstand, nur bei `modal`), `n_calls`, `n_critical_calls`, `n_nonevaluable_calls`, `n_not_run_calls` und `critical`.
6. *Konstruierte Läufe des Abnahmetests:* höchstens zwölf Items mit drei bis sechs Aufrufen je Gruppe; darin jedes Paar beider Paarmengen mindestens einmal in jeder Richtung, ein Item mit lauter nicht ausgeführten Aufrufen, eines mit lauter nicht auswertbaren, eines mit gemischten, eines mit Gleichstand, eines mit einem nicht auswertbaren Wert als häufigstem Wert, eines ohne Referenz und ein gezogener Aufruf, der im Lauf fehlt.

**Nr. 5, Sensitivität (K-M4d-1).**

1. `groups` ist eine benannte Liste von Stufenmengen aus `levels`, die sich nicht überschneiden; ohne Angabe ist jede Stufe ihre eigene Gruppe. Bei einer Skala mit zwei Stufen sind die zwei Zeilen Sensitivität und Spezifität.
2. Je Gruppe aus `by` und je Klassengruppe g: n ist die Zahl der Items mit Referenz in g, x die Zahl davon, deren Ausgabe (`output` aus `$items`) in g liegt. Nicht auswertbare Items fallen mit `exclude` weg und bleiben sonst als nicht erkannt in n; nicht ausgeführte fehlen immer.
3. `$sensitivity` nennt die Spalten aus `by`, `group`, `n`, `x`, `sensitivity`, `lower` (einseitig nach Nr. 3.1), `cp_lower` und `cp_upper` (exaktes zweiseitiges Intervall, Clopper & Pearson 1934) und `wilson_lower` und `wilson_upper` (Wilson 1927), die zweiseitigen zu `conf_level`. Kein Text des Pakets schreibt diese Kennzahlen einer Norm zu (ADR-069 Nr. 22).

**Nr. 6, Bericht (K-M4d-5).**

1. Der Abschnitt kommt über `sections` (§M4a Nr. 6) und heißt „Critical errors“; `R/report.R`, `R/report-sections.R` und die Vorlage ändern sich nicht.
2. Er enthält in dieser Folge: die Paare aus `$critical` als Tabelle, die Einheit mit einem Satz, was sie beschreibt, die Angaben aus `$selection`, die Tabelle `$rates` und die Tabelle `$sensitivity`. Formate: Zählungen als ganze Zahlen ohne Tausendertrennzeichen; Anteile und Grenzen in Prozent mit einer Nachkommastelle (`formatC(100 * x, digits = 1, format = "f")`); `NA` als `NA`; der Hash der Auswahl mit seinen ersten zwölf Ziffern.
3. Für jede Zeile mit exakter Grenze und x = 0 nennt der Abschnitt zusätzlich 3/n als Näherung der oberen Grenze zum Niveau 0,95 (Hanley & Lippman-Hand 1983), im Format der Anteile, und nur bei `conf_level` 0,95.
4. Zeilen mit `status` `not validated` tragen diesen Vermerk in der Tabelle.

**Nr. 7, Simulationsstudie `critical_cov` (K-M4d-4).**

1. Klasse B nach `docs/01-fachspezifikation.md` §8: Skript `inst/validation/sim/critical_cov.R` mit `--n-sim`, `--out` und `--scenarios`, drei Ergebnisdateien, Kurzlauf im Meilenstein, voller Lauf beim Betreiber nach der Abnahme.
2. *Ziel:* Überdeckung der oberen Grenzen für die Rate je Aufruf π. *Datenerzeugung:* je Item ein Anteil p_i aus einer Betaverteilung mit Mittel π und Korrelation ρ innerhalb des Items (Parameter π(1 − ρ)/ρ und (1 − π)(1 − ρ)/ρ), je Item m Aufrufe als unabhängige Ziehungen mit p_i. *Szenarien:* alle 36 Kombinationen, nummeriert `S-crit-1` bis `S-crit-36` in dieser Schachtelung von außen nach innen:

   | Faktor | Stufen |
   |---|---|
   | Items n | 50, 100, 400 |
   | Rate je Aufruf π | 0,005, 0,02, 0,10 |
   | Korrelation ρ | 0,1, 0,6 |
   | Aufrufe je Item m | 3, 6 |

3. *Verfahren und Kennzahlen:* `one_call`, `all_calls` (Cluster-Bootstrap nach Nr. 3.3) und `any_call` aus `msa_critical()` und als Vergleichsverfahren im Skript das Profilintervall eines Beta-Binomial-Modells über alle Aufrufe (`all_calls_bb`). Das Schätzziel heißt in der Ergebnisdatei `rate_per_call`; Kennzahlen sind je Verfahren `coverage_<verfahren>` (Anteil der Wiederholungen mit oberer Grenze ab π) und `mean_upper_<verfahren>`, je mit Monte-Carlo-Fehler.
4. *Kurzlauf:* die Szenarien `S-crit-1` und `S-crit-36` mit `n_sim` gleich `ANK-TOL.n_check`; der Builder checkt `critical_cov_check_results.csv`, `critical_cov_check_replicates.csv` und `critical_cov_check_session.txt` ein. Der Abnahmetest rechnet den Kurzlauf neu und vergleicht die Einzelschätzer nach `format(x, digits = 15)`.
5. Die Studie entscheidet nach dem vollen Lauf, ob der Vermerk `not validated` für `all_calls` fällt (Release-Bedingungen). Für `one_call` ist sie eine Kontrolle der Umsetzung: Die Grenze ist nach Konstruktion exakt.

### Dokumentation in diesem Meilenstein (Code-Review, kein eigenes Kriterium)

- `?msa_critical`: was jeder Schätzer beschreibt und welcher für welchen Betrieb gilt; warum Aufrufe desselben Items nicht als unabhängige Versuche zählen; die Regel der Modalantwort mit dem Unterschied zu `msa_agreement()`; die drei Einstellungen von `nonevaluable`; der Vermerk `not validated`; die Quellen (Clopper & Pearson 1934, Wilson 1927, Hanley & Lippman-Hand 1983, Field & Welsh 2007 für das Ziehen ganzer Einheiten).
- `?msa_critical_plan`: die Ziehung in den Schritten von Nr. 2.2, der Satz, dass die Auswahl vor der Auswertung feststehen soll, und der Verweis auf `msa_seal()`.
- `?msa_critical_acmg`: die zwei Paarmengen mit Quelle.
- `vignettes/llmsa.Rmd`: ein Abschnitt mit Plan, Auswertung und Lesehilfe. `NEWS.md`: je ein Eintrag für die drei Funktionen. `_pkgdown.yml`: die drei neuen Exporte.
- `inst/validation/sim/README.md` nennt die neue Studie.
- Für alle neuen Texte gilt ADR-069 Nr. 5.

### Tests und Prüfzeit

- Regeln: ADR-069 Nr. 6 bis Nr. 9.
- Die Abnahmetestdatei zu K-M4d-4 endet auf `-sim.R` und läuft je Mutant nicht (ADR-069 Nr. 7); die übrigen Abnahmetests laufen im Mutationslauf mit. Der Abnahmetest zu K-M4d-3 liest geschützte Dateien und schlägt ohne sie fehl.
- Blöcke unter `tests/testthat/`, die einen Bericht rendern oder mit `nsim` über 200 rechnen, beginnen mit `skip_in_cran_like_check()`. In einer Prüfung wie auf CRAN laufen die drei Exporte je im Beispiel ihrer Hilfeseite (mit `nsim = 200`) und in mindestens einem Block ohne diesen Aufruf; zusammen mit dem Vignettenabschnitt lokal höchstens rund 1,5 s.
- Tests, die den Zufallsgenerator prüfen, vergleichen die ersten drei Elemente von `RNGkind()` (BL-170, ADR-069 Nr. 8).
- `print()` für Ergebnis und Plan hat Unit-Tests: Das Ergebnis zeigt `$rates`, der Plan die Zahl der gezogenen Aufrufe, den Seed und die ersten zwölf Ziffern des Hashes.

### Dateien

Unter `R/` entstehen `critical.R` und `resample.R`; keine bestehende Datei unter `R/` ändert sich, auch `R/acmg.R` und `R/failures.R` nicht (ADR-069 Nr. 2). Dazu `inst/validation/sim/critical_cov.R` mit den drei Kurzlauf-Dateien, `inst/validation/sim/README.md`, `man/` (aus roxygen), `NAMESPACE`, `vignettes/llmsa.Rmd`, `tests/testthat/`, `NEWS.md` und `_pkgdown.yml`. ANK-02 ändert sich nicht: Neue Exporte und neue Argumente am Ende bestehen die Obermengenprüfung ohne Änderung des Snapshots (ADR-069 Nr. 3).

### Backlog in diesem Meilenstein

- BL-170: Regel für Tests mit Zufallszahlen (siehe Tests und Prüfzeit); der Eintrag bleibt für die bestehenden Tests offen.

### Nicht in M4d

- Schweregrade neben „kritisch“ und eine Matrix als Eingabe für `critical`.
- Ein Verdikt aus der Zahl kritischer Fehler; die Regel des AP1-Endpunkts bleibt in der AP1-Pipeline.
- Eine Änderung am AP1-Endpunkt oder an `R/acmg.R`.
- Das Beta-Binomial-Intervall als Verfahren des Pakets: Es steht nur im Studienskript.
- Die Zeile der README zu Sensitivität und Spezifität (BL-177).
- Faktorweise gestörte Aufrufe und weitere Ziehungen ganzer Items: spätere Meilensteine nutzen den Helfer.

### Release-Bedingungen (Betreiber)

- Vor dem Start: M6a ist abgenommen und gepusht, die Prüfung auf drei Betriebssystemen für diesen Stand grün. Die zwei AP1-Läufe und die Zählung zu ANK-101 liegen mit `SHA256SUMS` unter `reference/quellen/data/ap1/`. In `orchestrator/config.env` steht `AUTONOMY_LEVEL=0`.
- Nach DONE: Die Prüfung auf drei Betriebssystemen und der Bau der Dokumentationsseite sind grün (BL-138). Der Betreiber rechnet den vollen Lauf von `critical_cov` (alle 36 Szenarien, `n_sim` ab ANK-06) und checkt die drei Ergebnisdateien ein.
- Vor der nächsten Veröffentlichung: Ein Betreiber-ADR hält das Ergebnis des vollen Laufs fest. Liegt die Überdeckung von `all_calls` in jedem Szenario nicht weiter als `ANK-TOL.mc_factor` Monte-Carlo-Fehler unter `conf_level`, fällt der Vermerk `not validated` mit einem Folge-Meilenstein; sonst bleibt er, und die Hilfeseite nennt die Szenarien.

---

## M4k — Rückführbarkeits-Übersicht: `msa_traceability()`, `msa_traceability_json()` und der Abschnitt „Metrological traceability summary“

Ergebnis in einem Satz: `msa_traceability()` stellt aus den Eingaben und Ergebnissen einer Validierung die neun Angaben zusammen, die ein öffentlicher Vorschlag für Katalogeinträge zur metrologischen Rückführbarkeit vorsieht, kennzeichnet jede Angabe ohne Beleg als nicht dokumentiert mit Grund, statt sie zu schätzen, und gibt das Ergebnis als Berichtsabschnitt und mit `msa_traceability_json()` als JSON aus.

Vergleichsstand in diesem Abschnitt ist Version 0.3.0 (Commit `8f02cd1`). Betreiberentscheidungen dazu: ADR-069 (gemeinsame Regeln in Nr. 3 bis Nr. 9, dieser Meilenstein in Nr. 17).

- **K-M4k-1:** Für jede Eingabekombination nach §M4k Nr. 7 enthält das Ergebnis genau die neun Felder aus `ankerRef: ANK-107`, jedes mit dem Zustand `given` und einem Wert oder mit dem Zustand `not_documented` und einem Grund, und der Zustand jedes Felds folgt der Tabelle in §M4k Nr. 1.4. (Prüfweg: Test)
- **K-M4k-2:** `traceability_status` ist `documented` genau dann, wenn die sechs Felder aus §M4k Nr. 6 den Zustand `given` haben und jede Stufe von `calibration_chain` eine Unsicherheitsangabe trägt, `none` genau dann, wenn `measurand` oder `reference_definition` nicht dokumentiert ist, und sonst `partial` (Grenzfälle nach §M4k Nr. 7). (Prüfweg: Test)
- **K-M4k-3:** Für einen ordinalen Fit nennt `waypoints` je Schwelle zwischen zwei benachbarten Stufen eine Zeile in der Folge der Stufen, deren Lage der Schwelle des Fits innerhalb `ankerRef: ANK-TOL.invariance` gleicht und deren Standardfehler der Wurzel des zugehörigen Diagonalelements der Kovarianzmatrix des Fits. (Prüfweg: Test)
- **K-M4k-4:** Mit `sections = list(tr)` für ein Ergebnis `tr` von `msa_traceability()` enthält der HTML-Bericht einen Abschnitt mit dem Titel „Metrological traceability summary“, der je Feld Zustand, Wert oder Grund und jede Zahl des Ergebnisses in den Formaten von §M4k Nr. 8.2 nennt. (Prüfweg: Test)
- **K-M4k-5:** Die mit `msa_traceability_json()` geschriebene Datei besteht für jede Eingabekombination nach §M4k Nr. 7 die Prüfung eines Validators für JSON Schema 2020-12 gegen das ausgelieferte Schema `inst/schema/llmsa-traceability-v1.schema.json`. (Prüfweg: Test)
- **K-M4k-6:** Mit `scope = "catalog"` enthalten Ergebnis und JSON-Datei in `decision_rule` weder den Text aus `x$acceptance` noch die Schwellen oder das Verdikt aus `x$grr`. (Prüfweg: Test)

### Festlegungen zu den Kriterien

**Nr. 1, Eingaben und Felder (K-M4k-1).**

1. Signatur: `msa_traceability(x, fit = NULL, reference = NULL, scope = c("report", "catalog"), version = "nist-issue28-2026-11-02")`.
2. `x` ist eine benannte Liste mit beliebig vielen dieser Elemente: `cou` (Text, wie das gleichnamige Argument von `msa_report()`), `question` (Text), `acceptance` (Text), `grr` (aus `msa_grr()`), `bias` (aus `msa_bias()`) und `agreement` (aus `msa_agreement()`). `fit` kommt aus `msa_fit()`. `reference` ist eine benannte Liste mit beliebig vielen der Texte `definition`, `scale` (einer von `nominal`, `ordinal`, `interval`, `ratio`), `realization`, `version`, `date` (ein Datum der Form `JJJJ-MM-TT`) und `uncertainty`. Ein unbekannter Name, ein Objekt falscher Herkunft oder ein Wert falscher Form ist ein benannter Fehler, der das Element nennt. Ein leerer Text gilt als nicht angegeben.
3. Das Ergebnis ist eine Liste der Klasse `msa_traceability` mit `version`, `scope` und `fields`, einer benannten Liste der neun Felder. Jedes Feld ist eine Liste mit `state` (`given` oder `not_documented`), `value` und `reason` (ein englischer Satz; `NA` bei `given`).
4. Zustand und Wert je Feld:

   | Feld | `given` genau dann, wenn | Wert |
   |---|---|---|
   | `measurand` | `x$cou` angegeben ist | `context_of_use`, `question` (oder `NA`) und, mit `x$grr`, `conditions`: die Zahl der Items, Prompts, Modelle und Blöcke aus `x$grr$n` |
   | `reference_definition` | `reference$definition` und `reference$scale` angegeben sind | beide Texte |
   | `reference_realization` | `reference$realization` angegeben ist | der Text |
   | `reference_version_date` | `reference$version` und `reference$date` angegeben sind | beide Texte |
   | `calibration_chain` | ein Vergleich mit der Referenz übergeben ist (Nr. 2) | die Stufen nach Nr. 2 |
   | `measurement_uncertainty` | `x$grr` übergeben ist | die Tabelle nach Nr. 3 |
   | `waypoints` | `fit` ein ordinaler Fit ist | die Tabelle nach Nr. 4 |
   | `decision_rule` | nach Nr. 5 | nach Nr. 5 |
   | `traceability_status` | immer | `none`, `partial` oder `documented` nach Nr. 6 |

5. Das Paket schätzt und ergänzt nichts: Jeder Text im Ergebnis stammt aus den Eingaben oder ist einer der festen Sätze dieses Abschnitts, jede Zahl stammt aus einem übergebenen Objekt.
6. `version` nennt den Stand des Vorschlags, dessen Feldnamen das Ergebnis trägt (`ankerRef: ANK-107`). Bekannt ist in dieser Fassung nur der Vorgabewert; jeder andere ist ein benannter Fehler. Der Vorschlag ist nicht angenommen; kein Text des Pakets nennt ihn einen Standard oder schreibt ihm eine Billigung zu (ADR-069 Nr. 22).

**Nr. 2, Kette zur Referenz (K-M4k-1, K-M4k-2).**

1. Das Paket kalibriert nicht, es vergleicht mit einer Referenz. Die Kette hat deshalb höchstens zwei Stufen.
2. Stufe `pipeline_to_reference` gibt es, wenn `x$bias` übergeben ist oder `x$agreement` mit einer Referenz gerechnet wurde. Ihre Unsicherheitsangabe ist mit `x$bias` das Intervall der Gesamtabweichung (Schätzwert, untere und obere Grenze und Niveau aus `x$bias`); mit `x$agreement` allein nennt die Stufe die Übereinstimmung mit der Referenz und trägt keine Unsicherheitsangabe.
3. Stufe `reference` gibt es, sobald es die erste gibt. Ihre Unsicherheitsangabe ist der Text `reference$uncertainty`; ohne ihn trägt sie keine. Die Unsicherheit der Referenz selbst belegt das Paket nie aus eigenen Daten.
4. Jede Stufe nennt `step`, `description` (ein fester englischer Satz), `uncertainty` und `uncertainty_given`.

**Nr. 3, Messunsicherheit (K-M4k-1).**

1. Die Tabelle hat drei Zeilen (`component`) mit `sources`, `variance` und `sd`, gerechnet aus der Spalte `variance` von `x$grr$table`: `run_to_run` aus der Zeile der Wiederholpräzision; `condition` als Summe der vorhandenen Zeilen zu Prompt, Block und Item × Prompt; `rater` als Summe der vorhandenen Zeilen zu Modell, Item × Modell und Prompt × Modell. Fehlt jede Zeile einer Komponente, sind `variance` und `sd` `NA`.
2. Der Wert nennt dazu `scale`: `observed` bei numerischem Fit, `latent` bei ordinalem und binärem. Bei `latent` trägt die Zeile `run_to_run` den festen Hinweis, dass sie kein Messwert ist (ADR-040); mit `x$agreement` nennt der Wert dann zusätzlich dessen Wiederholbarkeit in Prozent (`agreement_pct`).
3. Mit `x$bias` nennt der Wert die Gesamtabweichung gegen die Referenz mit Intervall (`bias`).

**Nr. 4, Wegpunkte (K-M4k-3).**

1. Die Tabelle hat je Schwelle zwischen zwei benachbarten Stufen von `fit$levels` eine Zeile mit `label` (untere und obere Stufe, getrennt durch ` | `), `position` (die Schwelle des Fits auf der latenten Skala) und `se`. Gelesen wird aus `fit$model`; `R/fit.R` ändert sich nicht.
2. Ist die Kovarianzmatrix des Fits nicht verfügbar, ist `se` `NA`, und der Wert nennt das in `note`. Intervalle aus einem Bootstrap gehören nicht zu M4k.

**Nr. 5, Entscheidungsregel (K-M4k-1, K-M4k-6).**

1. Mit `scope = "report"` ist das Feld `given`, wenn `x$acceptance` angegeben oder `x$grr` übergeben ist. Der Wert nennt `acceptance` (den Text oder `NA`) und, mit `x$grr`, `basis`, die zwei Schwellen, die Regel in einem festen Satz (unter der ersten Schwelle annehmbar, von der ersten bis einschließlich der zweiten bedingt, darüber nicht annehmbar) und das Verdikt.
2. Mit `scope = "catalog"` beschreibt das Feld nur das Verfahren und ist immer `given`: ein fester englischer Text, dass Grenzen vor der Datenerhebung von der auswertenden Stelle festgelegt werden, dass ein Wert auf einer Grenze als bedingt gilt und dass Grenzen und Pläne vor dem Lauf gesiegelt werden können. Er enthält keinen Text und keine Zahl aus `x`.

**Nr. 6, Status (K-M4k-2).**

1. `none`: `measurand` oder `reference_definition` hat den Zustand `not_documented`.
2. `documented`: `measurand`, `reference_definition`, `reference_realization`, `reference_version_date`, `calibration_chain` und `measurement_uncertainty` haben den Zustand `given`, und jede Stufe der Kette hat `uncertainty_given` wahr.
3. `partial`: alles andere. `waypoints` und `decision_rule` ändern den Status nicht.
4. `none` ist ein zulässiges Ergebnis; der Zweck der Übersicht ist Sichtbarkeit.

**Nr. 7, Eingabekombinationen des Abnahmetests.**

Mindestens: leeres `x` ohne `fit` und `reference`; nur `cou`; `cou` und vollständige `reference` ohne Vergleich; dazu `agreement` mit Referenz; dazu `bias` ohne `reference$uncertainty`; alles einschließlich `reference$uncertainty`; je einmal mit numerischem, ordinalem und binärem Fit; je einmal mit `scope = "catalog"`. Für K-M4k-2 dazu je sechs Fälle, in denen genau eines der sechs Felder aus Nr. 6.2 fehlt.

**Nr. 8, Bericht und JSON (K-M4k-4, K-M4k-5).**

1. Der Abschnitt kommt über `sections` (§M4a Nr. 6) und heißt „Metrological traceability summary“; der bestehende Abschnitt 9 „Traceability“ bleibt, wie er ist, und `R/report.R`, `R/report-sections.R` und die Vorlage ändern sich nicht.
2. Der Abschnitt nennt zuerst Status, Geltung (`scope`) und Stand des Vorschlags, dann je Feld Zustand und Wert oder Grund; Tabellenwerte stehen als Tabelle. Formate: Zählungen als ganze Zahlen; Varianzen, Standardabweichungen, Lagen, Standardfehler und Abweichungen mit vier signifikanten Stellen (`formatC(x, digits = 4, format = "g")`); Prozentwerte mit einer Nachkommastelle; `NA` als `NA`. Er endet mit dem Satz „The field names follow a public proposal that has not been adopted.“
3. Signatur: `msa_traceability_json(x, path)`; `x` kommt aus `msa_traceability()`. Die Datei ist ein JSON-Objekt (UTF-8, LF) mit `schema_version` (der Wert `llmsa-traceability-v1`), `proposal_version`, `scope`, `llmsa_version` und den neun Feldern, jedes mit `state`, `value` und `reason`; fehlende Werte sind `null`, Zahlen stehen mit 17 signifikanten Stellen. Der Aufruf braucht jsonlite und gibt `path` unsichtbar zurück.
4. Das Schema `inst/schema/llmsa-traceability-v1.schema.json` (JSON Schema, Entwurf 2020-12) verlangt die neun Felder, je Feld `state`, bei `given` einen Wert der Form aus Nr. 1.4 und bei `not_documented` einen Grund, und für `traceability_status` einen der drei Werte. Der Abnahmetest prüft mit demselben Validator wie in M6a und schlägt ohne `python3` und das Modul `jsonschema` fehl.

### Dokumentation in diesem Meilenstein (Code-Review, kein eigenes Kriterium)

- `?msa_traceability`: je Feld Herkunft und Bedingung nach Nr. 1.4; die Statusregel; der Unterschied zwischen `report` und `catalog`; der Satz, dass nichts geschätzt wird; Herkunft und Stand des Vorschlags mit dem Hinweis, dass er nicht angenommen ist und sich ändern kann.
- `?msa_traceability_json`: Aufbau der Datei und Ort des Schemas.
- `vignettes/llmsa.Rmd`: ein kurzer Abschnitt mit einem konstruierten Beispiel; kein Beispiel mit Studiendaten.
- `NEWS.md`: je ein Eintrag für die zwei Funktionen. `_pkgdown.yml`: die zwei neuen Exporte.
- Für alle neuen Texte gilt ADR-069 Nr. 5.

### Tests und Prüfzeit

- Regeln: ADR-069 Nr. 6 bis Nr. 9.
- Blöcke unter `tests/testthat/`, die einen Bericht rendern oder einen ordinalen oder binären Fit rechnen, beginnen mit `skip_in_cran_like_check()`; Blöcke mit `python3` ebenso, und sie überspringen ohne `python3`. Jeder Aufruf von `python3` setzt die Option `-B`, wie in M6a. In einer Prüfung wie auf CRAN laufen die zwei Exporte je im Beispiel ihrer Hilfeseite und in mindestens einem Block ohne diesen Aufruf, beide mit einem numerischen Fit oder ohne Fit; zusammen mit dem Vignettenabschnitt lokal höchstens rund 1,5 s.
- Fits in Abnahmetests: Verglichen wird innerhalb desselben Fit-Objekts; eine Zahl aus einem ordinalen Fit steht in keinem Test als feste Erwartung (ADR-069 Nr. 8).
- `print()` für das Ergebnis hat Unit-Tests: Es zeigt den Status und je Feld den Zustand.
- Kein Test dieses Meilensteins liest geschützte Dateien, baut das Paket oder rechnet eine Simulation; alle laufen im Mutationslauf mit.

### Dateien

Unter `R/` entsteht `traceability.R`; keine bestehende Datei unter `R/` ändert sich (ADR-069 Nr. 2). Dazu `inst/schema/llmsa-traceability-v1.schema.json`, `man/` (aus roxygen), `NAMESPACE`, `vignettes/llmsa.Rmd`, `tests/testthat/`, `NEWS.md` und `_pkgdown.yml`. Das Schema ist Golden-Datei: Das Gate golden-adr verlangt im selben Diff ein ADR; es ist das ADR des Builders zu diesem Meilenstein. ANK-02 ändert sich nicht: Neue Exporte und neue Argumente am Ende bestehen die Obermengenprüfung ohne Änderung des Snapshots (ADR-069 Nr. 3).

### Backlog in diesem Meilenstein

- Kein Eintrag.

### Nicht in M4k

- Intervalle der Wegpunkte aus einem Bootstrap; Intervalle der drei Komponenten der Messunsicherheit.
- Die modellfreie Wiederholbarkeit aus M4e als Eingabe: ein späterer Meilenstein.
- Ein Beispiel mit Studiendaten; eine Einreichung bei der Stelle, die den Vorschlag führt.
- Eine Prüfung, ob die Texte der Referenz zutreffen: Sie stammen von der auswertenden Stelle.

### Release-Bedingungen (Betreiber)

- Vor dem Start: M5a ist abgenommen und gepusht, die Prüfung auf drei Betriebssystemen für diesen Stand grün. Der Stand des Vorschlags ist erneut abgerufen und mit ANK-107 verglichen; bei geänderten Feldnamen entscheidet ein ADR vor dem Start über Feldnamen und Versionskennung. In `orchestrator/config.env` steht `AUTONOMY_LEVEL=0`.
- Nach DONE: Die Prüfung auf drei Betriebssystemen und der Bau der Dokumentationsseite sind grün (BL-138).

---

## M4e — Modellfreie Wiederholbarkeit: `msa_repeatability()`, `msa_repeatability_compare()` und der Abschnitt „Model-free repeatability“

Ergebnis in einem Satz: `msa_repeatability()` misst die Wiederholbarkeit ohne Modell als Anteil der Zellen mit lauter gleichen Antworten, innerhalb des Blocks und über Blöcke, mit ausgewiesenem Nenner und einer exakten oberen Grenze auf der Ebene der Items, und `msa_repeatability_compare()` vergleicht zwei Versuchsarme gepaart über die Items.

Vergleichsstand in diesem Abschnitt ist Version 0.3.0 (Commit `8f02cd1`). Betreiberentscheidungen dazu: ADR-069 (gemeinsame Regeln in Nr. 3 bis Nr. 9, dieser Meilenstein in Nr. 18).

- **K-M4e-1:** Auf denselben Läufen und mit denselben `levels` gleicht der Anteil identischer Zellen aus `msa_repeatability(cells = "across_blocks")` je Modell und Prompt und über alles der Wiederholbarkeit aus `msa_agreement()` innerhalb `ankerRef: ANK-TOL.invariance`. (Prüfweg: Test)
- **K-M4e-2:** Die obere Grenze für den Anteil der Items mit mindestens einer nicht identischen Zelle gleicht `stats::binom.test(x, n, alternative = "less")$conf.int[2]` innerhalb `ankerRef: ANK-TOL.package_compare`, auch bei null und bei n Items. (Prüfweg: Test)
- **K-M4e-3:** `msa_repeatability_compare()` gibt für zwei Arme die Zahlen der diskordanten Items so zurück, wie sie sich aus den Itemtabellen beider Arme von Hand ergeben, und sein p-Wert gleicht `stats::binom.test(b, b + c)$p.value` innerhalb `ankerRef: ANK-TOL.package_compare`. (Prüfweg: Test)
- **K-M4e-4:** Auf den konstruierten Läufen nach §M4e Nr. 2.6 gleichen für beide Einstellungen von `status_as_value` die Zahl der Zellen, der ausgeschlossenen Zellen je Grund, der gezählten und der identischen Zellen, die mittlere paarweise Übereinstimmung und die Zahlen der Items der Zählung von Hand. (Prüfweg: Test)
- **K-M4e-5:** Für numerische Werte gleichen die Standardabweichung innerhalb der Zellen und die Tabelle der Streuung je Niveau der Rechnung von Hand nach §M4e Nr. 3 innerhalb `ankerRef: ANK-TOL.arithmetic`. (Prüfweg: Test)
- **K-M4e-6:** Auf den Aufrufen des Hauptplans der zwei AP1-Läufe (geschützte Dateien) stimmen die Zahl der gezählten und der identischen Zellen je Modell auf beiden Ebenen mit `ankerRef: ANK-108` überein. (Prüfweg: Test)
- **K-M4e-7:** Mit `sections = list(rp)` für ein Ergebnis `rp` von `msa_repeatability()` enthält der HTML-Bericht einen Abschnitt mit dem Titel „Model-free repeatability“, der jede Zahl aus `rp$summary` in den Formaten von §M4e Nr. 5.2 nennt. (Prüfweg: Test)

### Festlegungen zu den Kriterien

**Nr. 1, Eingaben (alle Kriterien).**

1. Signatur: `msa_repeatability(runs, by = "model", cells = c("across_blocks", "within_block"), status_as_value = FALSE, conf_level = 0.95, levels = NULL, tol = 0, bins = 4)`.
2. `by` ist eine Teilmenge von `model`, `prompt` und `arm` (`arm` nur, wenn `runs` die Spalte hat); die leere Menge ergibt eine Gruppe. `cells` nennt eine oder beide Ebenen; ohne Angabe werden beide gerechnet.
3. Jeder Aufruf wird eingestuft wie in `msa_failures()` (§M4a Nr. 1, dieselbe interne Einstufung). Eine *Antwort* ist ein auswertbarer Aufruf: Sein Wert fehlt nicht und ist, wenn `levels` angegeben ist, eine Stufe daraus. Nicht ausgeführte Aufrufe (`not_run`, `timeout`, `backend_error`) sind nie eine Antwort.
4. Mit `status_as_value = TRUE` gilt auch ein nicht auswertbarer Aufruf als Antwort; sein Wert ist dann sein Ausfallcode. Ein Code gleicht nur demselben Code und nie einer Stufe: Eine Zelle aus lauter Verweigerungen ist identisch.
5. Zwei Antworten sind gleich, wenn ihre Werte als Text gleich sind; bei numerischen Werten, wenn sie sich um höchstens `tol` unterscheiden.

**Nr. 2, Zellen, Nenner, Items (K-M4e-1, K-M4e-2, K-M4e-4).**

1. Eine Zelle ist auf der Ebene `across_blocks` eine Kombination aus Item, Prompt und Modell über alle Blöcke, auf der Ebene `within_block` zusätzlich je Block. Hat der Lauf Versuchsarme, liegt jede Zelle in einem Arm.
2. Eine Zelle mit weniger als zwei Antworten wird nicht gezählt; sie steht in `$excluded` mit dem Grund `fewer_than_two_answers` und der Zahl ihrer Antworten. Eine gezählte Zelle ist *identisch*, wenn alle ihre Antworten gleich sind. Das ist die Definition, nach der `msa_agreement()` die Wiederholbarkeit zählt (ADR-040 Nr. 3, ADR-052 Nr. 4); `R/agreement.R` ändert sich nicht.
3. `$summary` nennt je Gruppe und Ebene: die Spalten aus `by`, `cells`, `n_cells`, `n_excluded`, `n_counted`, `n_identical`, `prop_identical`, `mean_pairwise` (das Mittel über die gezählten Zellen des Anteils gleicher Paare unter allen Paaren von Antworten der Zelle), `sd_within` (Nr. 3; ohne numerische Werte `NA`), `n_items` (Items mit mindestens einer gezählten Zelle), `x_items` (davon Items mit mindestens einer nicht identischen Zelle), `prop_items` und `upper`.
4. `upper` ist die exakte einseitige obere Grenze nach §M4d Nr. 3.1 für `x_items` unter `n_items`. Einheit der Grenze ist das Item: Die Zellen eines Items hängen zusammen, ein Intervall über Zellen wäre zu eng und wird nicht ausgegeben.
5. `$items` nennt je Gruppe, Ebene und Item `n_counted`, `n_identical`, `nonidentical` (mindestens eine nicht identische Zelle) und, bei numerischen Werten, die Summe der Abweichungsquadrate innerhalb der Zellen und ihre Freiheitsgrade.
6. *Konstruierte Läufe des Abnahmetests:* höchstens acht Items, zwei Prompts, zwei Modelle, zwei Blöcke und drei Replikate; darin Zellen mit lauter gleichen Antworten, mit einer abweichenden Antwort, mit genau einer Antwort, ohne Antwort, mit lauter Verweigerungen, mit Verweigerung und Wert gemischt, mit einem Backendfehler neben zwei gleichen Antworten und ein Item, das nur über die Blöcke hinweg abweicht.

**Nr. 3, Numerische Werte (K-M4e-5).**

1. `sd_within` ist die Wurzel aus der Summe der Abweichungsquadrate um das Zellmittel über alle gezählten Zellen, geteilt durch die Summe der um eins verminderten Zahlen numerischer Antworten je Zelle. Ausfallcodes gehen in keine Standardabweichung ein.
2. *Streuung je Niveau* (`$levels_sd`): Je Gruppe werden die Items nach ihrem Mittel über alle numerischen Antworten geordnet (bei Gleichstand nach `item_id`, `order(method = "radix")`) und in `bins` Klassen möglichst gleicher Größe geteilt; die ersten Klassen bekommen die überzähligen Items. Je Klasse und Ebene nennt die Tabelle `class`, `mean_low`, `mean_high`, `n_items`, `n_cells` und `sd_within` nach Nr. 3.1 über die Zellen dieser Items. Hat eine Gruppe weniger Items als `bins`, endet der Aufruf mit einem benannten Fehler. Ohne numerische Werte ist `$levels_sd` `NULL`.
3. Die Tabelle zeigt, ob die Streuung vom Niveau abhängt; ein Test darauf gehört nicht zu M4e.

**Nr. 4, Vergleich zweier Arme (K-M4e-3).**

1. Signatur: `msa_repeatability_compare(x, arms, conf_level = 0.95, nsim = 2000, seed = NULL)`. `x` kommt aus `msa_repeatability()` mit `arm` in `by`; `arms` nennt genau zwei Arme, den Bezug zuerst.
2. Verglichen wird je Kombination der übrigen Spalten aus `by` und je Ebene. Beide Arme müssen dieselben Zellen enthalten (Items, Prompts, Modelle, Blöcke); sonst endet der Aufruf mit einem benannten Fehler. Gepaart werden die Items mit mindestens einer gezählten Zelle in beiden Armen; die übrigen zählen in `n_unpaired`.
3. b ist die Zahl der Items, die nur im Bezugsarm `nonidentical` sind, c die Zahl der Items, die es nur im zweiten Arm sind, n die Zahl der gepaarten Items. `p_value` ist der zweiseitige p-Wert von `stats::binom.test(b, b + c, 0.5)`, bei b + c gleich null `NA`. `diff` ist (c − b)/n mit dem Score-Intervall für gepaarte Anteile aus `R/paired.R` (docs/06 §M5a Nr. 4.7).
4. Bei numerischen Werten nennt das Ergebnis dazu `var_ratio`: das Verhältnis der Varianzen innerhalb der Zellen (zweiter Arm zu Bezugsarm, je Arm Summe der Abweichungsquadrate durch Summe der Freiheitsgrade über die gepaarten Items) mit einem Intervall aus dem Ziehen ganzer Items: Items nach `item_id` geordnet, nach `set.seed(seed)` `nsim`-mal `sample.int(n, n, replace = TRUE)`, je Ziehung das Verhältnis, Grenzen als Quantile (1 − `conf_level`)/2 und 1 − (1 − `conf_level`)/2 (`stats::quantile(type = 7)`); Ziehungen mit Varianz null im Bezugsarm fallen weg und werden gezählt. Der Helfer ist der aus `R/resample.R`. Das Intervall trägt den Vermerk `not validated`, bis eine Simulationsstudie es abgenommen hat.
5. Ob ein Seed oder eine Kennung je Aufruf die Antworten ändert, zeigt dieser Vergleich zweier Arme aus `msa_arms()` (§M4c Nr. 4), nicht ein einzelner Lauf.

**Nr. 5, Bericht (K-M4e-7).**

1. Der Abschnitt kommt über `sections` (§M4a Nr. 6) und heißt „Model-free repeatability“; ein Ergebnis von `msa_repeatability_compare()` ergibt den Abschnitt „Model-free repeatability: comparison of arms“. `R/report.R`, `R/report-sections.R` und die Vorlage ändern sich nicht; Abschnitt 3 des Berichts bleibt, wie er ist (ADR-053 Nr. 17).
2. Der Abschnitt enthält die Tabelle `$summary`, die Zahl der ausgeschlossenen Zellen je Grund und, bei numerischen Werten, die Tabelle `$levels_sd`. Formate: Zählungen als ganze Zahlen ohne Tausendertrennzeichen; Anteile und Grenzen in Prozent mit einer Nachkommastelle; `mean_pairwise` mit drei Nachkommastellen; Standardabweichungen und Klassengrenzen mit vier signifikanten Stellen (`formatC(x, digits = 4, format = "g")`); `NA` als `NA`.
3. Der Abschnitt nennt die Einstellung von `status_as_value` und die Einheit der Grenze in je einem Satz.

### Dokumentation in diesem Meilenstein (Code-Review, kein eigenes Kriterium)

- `?msa_repeatability`: die Definition der Zelle auf beiden Ebenen, der Nenner, `status_as_value`, die Einheit der Grenze, das Verhältnis zur Zeile der Wiederholpräzision bei ordinalen und binären Fits (dort kein Messwert, ADR-040) und der Satz, dass `across_blocks` dieselbe Zahl ergibt wie `msa_agreement()`.
- `?msa_repeatability_compare`: die Paarung, der Test, das Intervall, der Vermerk `not validated`.
- `vignettes/llmsa.Rmd`: ein Abschnitt mit einem Lauf mit zwei Armen und der Lesehilfe. `NEWS.md`: je ein Eintrag für die zwei Funktionen. `_pkgdown.yml`: die zwei neuen Exporte.
- Für alle neuen Texte gilt ADR-069 Nr. 5.

### Tests und Prüfzeit

- Regeln: ADR-069 Nr. 6 bis Nr. 9.
- Blöcke unter `tests/testthat/`, die einen Bericht rendern oder mit `nsim` über 200 rechnen, beginnen mit `skip_in_cran_like_check()`. In einer Prüfung wie auf CRAN laufen die zwei Exporte je im Beispiel ihrer Hilfeseite und in mindestens einem Block ohne diesen Aufruf; zusammen mit dem Vignettenabschnitt lokal höchstens rund 1,5 s.
- Der Abnahmetest zu K-M4e-6 liest geschützte Dateien und schlägt ohne sie fehl. Alle Abnahmetests laufen im Mutationslauf mit.
- Tests, die den Zufallsgenerator prüfen, vergleichen die ersten drei Elemente von `RNGkind()` (BL-170, ADR-069 Nr. 8).
- `print()` für beide Ergebnisse hat Unit-Tests.

### Dateien

Unter `R/` entsteht `repeatability.R`; keine bestehende Datei unter `R/` ändert sich, auch `R/agreement.R`, `R/paired.R` und `R/resample.R` nicht (ADR-069 Nr. 2). Dazu `man/` (aus roxygen), `NAMESPACE`, `vignettes/llmsa.Rmd`, `tests/testthat/`, `NEWS.md` und `_pkgdown.yml`. ANK-02 ändert sich nicht: Neue Exporte und neue Argumente am Ende bestehen die Obermengenprüfung ohne Änderung des Snapshots (ADR-069 Nr. 3).

### Backlog in diesem Meilenstein

- BL-170: Regel für Tests mit Zufallszahlen (siehe Tests und Prüfzeit).

### Nicht in M4e

- Eine Änderung an der Zählung in `msa_agreement()` oder am Bericht in Abschnitt 3.
- Ein Intervall über Zellen; ein Test auf Abhängigkeit der Streuung vom Niveau.
- Ein Vergleich von mehr als zwei Armen in einem Aufruf; ein Vergleich von Armen mit verschiedenen Items oder Blöcken.
- Die Wiederholbarkeit als Eingabe von `msa_traceability()`.

### Release-Bedingungen (Betreiber)

- Vor dem Start: M4k ist abgenommen und gepusht, die Prüfung auf drei Betriebssystemen für diesen Stand grün. Die zwei AP1-Läufe und die Zählung zu ANK-108 liegen mit `SHA256SUMS` unter `reference/quellen/data/ap1/`. In `orchestrator/config.env` steht `AUTONOMY_LEVEL=0`.
- Nach DONE: Die Prüfung auf drei Betriebssystemen und der Bau der Dokumentationsseite sind grün (BL-138). Danach folgt der Pilot nach Block 1.
