<!-- projektierung_llmsa/ausbau/runde1/docs/05-ausbau-stufe1-2.md -->
# 05 — Fachspezifikation Ausbau, Stufe 1 und 2 (M4)

Gilt zusammen mit `01-fachspezifikation.md` (Prüfstandard §2, Schnittstellenregel §4, Konventionen §5) und ADR-061. Die Meilensteine dieser Datei folgen M3d in der Reihenfolge des Manifests. In dieser Fassung ist nur M4p beschrieben; weitere Abschnitte kommen mit ihrer Projektierung dazu. Der Stand nach M4p und M4q wird als Version 0.3.0 veröffentlicht; die in M4p angekündigten Vorgabenwechsel folgen in 0.4.0 (ADR-061 Nr. 1).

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
4. Die Änderung betrifft nur Feldwerte, die selbst eine Zeichenfolge `{spalte}` enthalten: v0.2.0 ersetzte sie beim nächsten Feld, jetzt bleiben sie stehen.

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
