# QA — M4p (Red Team)

Rolle: QA / Red Team (keine Verdict-Macht; Schweregrade sind Vorschläge für den Reviewer) · Meilenstein: `M4p` · Stand: 06.12.2026 · Fester, geloggter Seed aller neuen QA-Tests: `20261206` (`set.seed(20261206L)`).

## 1. Kontextmanifest & Prüfumfang

Gelesen wurden:
- `AGENTS.md`, `IMPLEMENTATION-RULES.md`, `contracts/PROTOCOLS.md`, `orchestrator/handoff/SCHEMA.md`
- `orchestrator/handoff/M4p/CRITERIA.json` (`K-M4p-1` bis `K-M4p-7`)
- `docs/05-ausbau-stufe1-2.md` (§M4p, `K-M4p-1` bis `K-M4p-7`), `docs/decisions/ADR-061-betreiberentscheidungen-vor-m4p.md`, `docs/decisions/ADR-062-m4p-reviewer-auslegungen.md`
- `reference/anchors/ANK-02.json`, `reference/anchors/ANK-35.json`, `reference/anchors/ANK-95.json`
- `orchestrator/handoff/M4p/PLAN.md`, `PLAN-REVIEW.md`, `PLAN-UPDATE.md`, `REVIEW-INPUT.md`
- `orchestrator/state/M4p/gates.json` sowie `gate-tests.log`, `gate-lint.log`, `gate-mutgate.log`, `gate-territory.log`, `gate-trace.log`, `gate-golden-adr.log`
- Produkt-, Hilfs-, Dokumentations- und Testdateien seit `plan/M4p`: `R/parse.R`, `R/design.R`, `R/utils.R`, `R/grr.R`, `R/spc.R`, `R/report.R`, `man/parsers.Rd`, `man/msa_design.Rd`, `man/msa_boot.Rd`, `man/msa_control_chart.Rd`, `man/msa_report.Rd`, `NEWS.md`, `PROGRESS.md`, `vignettes/llmsa.Rmd`, `tests/acceptance/setup-m4p.R`, `tests/acceptance/test-m4p-1-parse-number.R` bis `test-m4p-7-report-output-file.R` sowie die neuen Unit-Tests unter `tests/testthat/`.

Territorium & Schutzregeln:
- Keine Git-Kommandos ausgeführt.
- Weder `verifier.sh` noch Gate-Skripte unter `orchestrator/gates.d/` ausgeführt; `orchestrator/state/` nur gelesen.
- Keine Änderungen an Produktcode (`R/`), Unit- oder Abnahmetests (`tests/testthat/`, `tests/acceptance/`), Spezifikationen, Verträgen oder Orchestrator-Dateien.
- Ausschließlich `tests/e2e/test-m4p-qa-e2e.R`, `tests/fuzz/test-m4p-qa-fuzz.R` und `orchestrator/handoff/M4p/QA.md` geschrieben.

## 2. Rote Befunde (Gegenbeispiele)

Keine roten Befunde (`0 FAIL`). Alle untersuchten Nutzerflüsse, Protokollgrenzen, Extremwerte, Kodierungsgrenzen (UTF-8 vs. Latin-1), RNG-Stream-Wiederherstellungen und Kombinationen verhielten sich spezifikations- und vertragskonform.

| ID | Testpfad | Kriterium | Beobachtet | Erwartet | Schwere-Vorschlag |
| :--- | :--- | :--- | :--- | :--- | :--- |
| — | `tests/e2e/test-m4p-qa-e2e.R`, `tests/fuzz/test-m4p-qa-fuzz.R` | `K-M4p-1` bis `K-M4p-7` | Alle 3 E2E-Blöcke (67 Assertions) und 3 Fuzz-Blöcke (5003 Assertions) grün (`0 FAIL`). | Spezifikationskonformes Verhalten gemäß `CRITERIA.json`, `docs/05-ausbau-stufe1-2.md`, `ADR-061` und `ADR-062`. | keine (`none`) |

## 3. Geprüfte Angriffsflächen & Gegenbeispiel-Suche

1. **`K-M4p-1` (`parse_number(decimal = ".", ambiguous = c("warn", "na", "first"))`)**:
   - Gegenbeispiel-Suche an freistehenden vs. angeklebten Zahlenausdrücken, Unicode-Buchstaben (`\p{L}`) und Latin-1-kodierten Eingaben (z. B. `iconv("ä-2.5", "UTF-8", "latin1")`), Vorzeichen (`+`, `-`, `U+2212`) im Exponenten und in der Mantisse, Vergleichszeichen (`<`, `>`, `<=`, `>=`, `≤`, `≥`, `≤=`, `≥=`) mit Leerzeichen (`U+0020`) vs. Tabulatoren/Zeilenumbrüchen (`<	5`, `<
5`), gemischten Trennzeichen (`1.2,3`, `1,000`), führenden Dezimalzeichen (`.5`, `-.5`, `−,5`), Überlauf (`1e309`, `-1e309`), `NA`/Leerstrings/Vektoren der Länge `!= 1` (`character(0)`, `c("1.5", "2.5")`).
   - Ergebnis: `parse_number_strict()` konvertiert über `enc2utf8(x)` vor dem PCRE-Lauf mit `\p{L}`, tokenisiert maximale Läufe aus Ziffern, `.` und `,` mit Endziffer samt Vorzeichen und Exponent und prüft Freistand, Vergleichspräfix und Dezimalzeichen exakt wie die zeichenweise Spezifikations-Referenz; `"warn"` liefert den `"first"`-Wert (wie `v0.2.0`) und warnt genau bei Abweichung zu `"na"` mit Nennung von `ambiguous` und `0.4.0`.
   - Abgesichert in `QA-M4p-E2E-1` (`tests/e2e/test-m4p-qa-e2e.R`) und `QA-M4p-FUZZ-1` (`tests/fuzz/test-m4p-qa-fuzz.R`).

2. **`K-M4p-2` (`parse_choice(levels, aliases = NULL, whole_word = FALSE)` Übergangswarnung)**:
   - Gegenbeispiel-Suche an sämtlichen Aufrufformen (`parse_choice(levels)`, `parse_choice(levels, aliases)`, benannte Reihenfolge `parse_choice(aliases = ..., levels = ...)`, explizites `whole_word = FALSE` und `whole_word = TRUE` positionell und benannt) sowie zufälligen Kombinationen aus Teilwort-Treffern (`subpathogenic`, `B1`, `LP-like`), Mehrfachnennungen verschiedener Labels (`Benign or likely benign`) und Wiederholungen desselben Labels.
   - Ergebnis: `missing(whole_word)` unterscheidet zuverlässig zwischen ausgelassenem und explizit übergebenem Argument; ohne `whole_word` wird der Teilwort-Wert geliefert und genau dann genau einmal mit `whole_word` und `0.4.0` gewarnt, wenn der Wortmodus abweicht; mit übergebenem `whole_word` erscheint nie eine Übergangswarnung.
   - Abgesichert in `QA-M4p-E2E-1` (`tests/e2e/test-m4p-qa-e2e.R`) und `QA-M4p-FUZZ-2` (`tests/fuzz/test-m4p-qa-fuzz.R`).

3. **`K-M4p-3` & `K-M4p-4` (`msa_design(..., placeholders = c("warn", "error", "keep"))` und Einmal-Ersetzung)**:
   - Gegenbeispiel-Suche an Platzhalter-Grammatik (`{Name}` mit Unicode-Buchstaben `\p{L}` am Anfang und `[\p{L}0-9._]` danach) vs. Nicht-Platzhaltern (`{}`, `{1st col}`, `{_bad}`, `{.bad}`, `{with space}`, JSON `{"k": 1}`), doppelten Klammern (`{{text}}`, `{{{extra_col}}}`), Spaltennamen außerhalb der Diagnose-Grammatik (Leerzeichen, führende Ziffern) sowie Feldwerten, die selbst `{item_id}`, `{text}`, `{extra_col}` oder unbekannte `{unbekannt_im_feld}` enthalten, inklusive gemischter UTF-8-/Latin-1-Spaltennamen.
   - Ergebnis: `unknown_placeholders()` prüft ausschließlich die Originalvorlagen; `"error"` bricht ohne Warnung vor der Planerzeugung mit Nennung aller betroffenen `prompt_id` und Namen ab; `"warn"` gibt genau eine Warnung (mit `0.4.0` und allen Paaren) aus und lässt unbekannte Platzhalter stehen; `render_prompt()` ersetzt alle literalen `{spalte}`-Vorkommen der Originalvorlage in einem einzigen Durchgang von links nach rechts und durchsucht eingesetzten Text niemals erneut.
   - Abgesichert in `QA-M4p-E2E-1` (`tests/e2e/test-m4p-qa-e2e.R`) und `QA-M4p-FUZZ-3` (`tests/fuzz/test-m4p-qa-fuzz.R`).

4. **`K-M4p-5` (`msa_boot()` und `msa_design()` Zufallsstrom-Wiederherstellung bei `seed`)**:
   - Gegenbeispiel-Suche mit aktivem `.Random.seed` in `globalenv()`, ohne vorhandenes `.Random.seed` vor dem Aufruf (`rm(".Random.seed", envir = globalenv())`) sowie auf Fehlerpfaden (`msa_boot("not_a_fit", seed = 88L)`).
   - Ergebnis: `.Random.seed` der globalen Umgebung ist vor und nach `msa_design(..., seed = ...)` sowie `msa_boot(..., seed = ...)` bit-identisch (bzw. bleibt abwesend, wenn vorher keiner existierte), auch wenn `msa_boot()` mit einem Eingabefehler abbricht; die Replikate stimmen mit `v0.2.0` überein.
   - Abgesichert in `QA-M4p-E2E-2` (`tests/e2e/test-m4p-qa-e2e.R`).

5. **`K-M4p-6` (`msa_control_chart()` Eingabeprüfung für `rules` und `n_baseline`)**:
   - Gegenbeispiel-Suche an unbekannten und falsch geschriebenen Regelnamen (`r_4s`, `10_X`, leere Strings, Mehrfach-Unbekannte), `n_baseline` unterhalb der Schranke (`1` bei `sd = NULL`, `0` oder negativ bei `center = NULL, sd = 0.02`), Bruchzahlen (`1.5`, `2.0001`), `NA`, `NaN`, `Inf`, `-Inf`, Strings, komplexen Zahlen, Vektoren der Länge `0` oder `> 1`, sowie Ignorieren von `n_baseline` wenn `center` und `sd` beide übergeben sind.
   - Ergebnis: Unbekannte `rules` erzeugen einen Fehler mit Nennung aller betroffenen Einträge; ungültiges `n_baseline` erzeugt bei geschätztem `center` oder `sd` einen Fehler mit Nennung von `n_baseline`; bei beiderseits übergebenen `center` und `sd` wird `n_baseline` wie spezifiziert ignoriert.
   - Abgesichert in `QA-M4p-E2E-3` (`tests/e2e/test-m4p-qa-e2e.R`) und `QA-M4p-FUZZ-3` (`tests/fuzz/test-m4p-qa-fuzz.R`).

6. **`K-M4p-7` (`msa_report()` Vorgabe `output_file = NULL` und temporäres Zielverzeichnis)**:
   - Gegenbeispiel-Suche in einem frischen, leeren Arbeitsverzeichnis (`setwd(work_dir)`) für alle drei Aufrufformen: (1) ohne `output_file`, (2) mit `output_file = NULL`, (3) mit explizitem Dateipfad `output_file = target_file`.
   - Ergebnis: Ohne `output_file` rendert `msa_report()` unter `tempdir()`, gibt den existierenden Pfad zurück, hinterlässt im Arbeitsverzeichnis keine Datei und warnt genau einmal mit `output_file` und dem Zielordner; mit `output_file = NULL` oder explizitem Pfad entsteht keine Übergangswarnung und keine Datei im Arbeitsverzeichnis.
   - Abgesichert in `QA-M4p-E2E-3` (`tests/e2e/test-m4p-qa-e2e.R`).

## 4. Testausführung

Ausgeführt mit `Rscript --vanilla`:

```
tests/e2e/test-m4p-qa-e2e.R: 3 Blöcke, 67 PASS, 0 FAIL, 0 ERROR, 0 SKIP, 0 WARN
tests/fuzz/test-m4p-qa-fuzz.R: 3 Blöcke, 5003 PASS, 0 FAIL, 0 ERROR, 0 SKIP, 0 WARN
Gesamtsuite tests/e2e: 34 Blöcke, 1104 PASS, 0 FAIL, 0 ERROR, 0 SKIP, 0 WARN
Gesamtsuite tests/fuzz: 20 Blöcke, 10758 PASS, 0 FAIL, 0 ERROR, 0 SKIP, 1 WARN
```
