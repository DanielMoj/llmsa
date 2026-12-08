<!-- projektierung_llmsa/ausbau/m4q/repo/docs/05-ausbau-stufe1-2.md -->
# 05 — Fachspezifikation Ausbau, Stufe 1 und 2 (M4)

Gilt zusammen mit `01-fachspezifikation.md` (Prüfstandard §2, Schnittstellenregel §4, Konventionen §5) und ADR-061, für M4q zusätzlich ADR-063. Die Meilensteine dieser Datei folgen M3d in der Reihenfolge des Manifests. In dieser Fassung sind M4p und M4q beschrieben; weitere Abschnitte kommen mit ihrer Projektierung dazu. Der Stand nach M4p und M4q wird als Version 0.3.0 veröffentlicht; die in M4p angekündigten Vorgabenwechsel folgen in 0.4.0 (ADR-061 Nr. 1).

Vergleichsstand in dieser Datei ist das Tag `v0.2.0`. „Wie v0.2.0“ heißt: derselbe Rückgabewert, verglichen mit `identical()`, wo nichts anderes steht.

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
2. Fehlend heißt `is.na()` des Feldwerts, für Zeichen-, Zahl-, Logik- und Faktorspalten. Eine leere Zeichenkette fehlt nicht.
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
