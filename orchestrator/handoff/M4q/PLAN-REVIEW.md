# PLAN-REVIEW — M4q, Runde 1

Rolle: Reviewer · Phase: `30-plan-review` · Runde: 1 (von `MAX_ROUNDS_PLAN=2`) · Stand: 09.12.2026 · Gegenstand: `orchestrator/handoff/M4q/PLAN.md` (Runde 1, 658 Zeilen). Es gibt keine `ARBITER.md` und keine `PLAN-UPDATE.md`. Keine Git-Kommandos.

## Ergebnis

**Verdict PASS.** Kein blocking-Befund; sechs minor-Befunde (E1 bis E6), alle in ADR-064 entschieden. Der Plan muss dafür nicht geändert werden: Wo `PLAN.md` und ADR-064 abweichen, gilt das ADR.

- **Der Plan trägt:**
  - Schnitt unter `R/` nach ADR-063 Nr. 1;
  - Vorprüfung in `msa_design()` vor Diagnose, Grid, Ersetzung und Zufallsstrom (K-M4q-1);
  - Hash über die UTF-8-Bytes und ein LF nur in `hash_text()` (K-M4q-2);
  - Wegfall von `is.complex(nsim)` ohne geänderten Rechenweg (K-M4q-3);
  - die zwei Eingriffe in die Berichtsvorlage (K-M4q-4, K-M4q-5);
  - Ergebnisdateien mit Schreibfunktion und Leserfolge (K-M4q-6), Bau und Größe (K-M4q-7);
  - die Dokumentationsliste aus docs/05 und die 108 offenen Backlog-Einträge.
- **Minor, in ADR-064 festgelegt:**
  - **E1:** Der Rückfallsatz behält den Anfang, den QA-M1d-FUZZ-2 verlangt; Tests schreiben Ergebnisdateien nie unmittelbar nach `tempdir()`.
  - **E2:** Unit-Tests, die die echte Replikatdatei brauchen, überspringen im Gate lint mit benanntem Grund.
  - **E3:** „Zahlen mit `format(x, digits = 15)`“ heißt wie bei den übrigen Ergebnisdateien: Zahlspalten schreibt `write.csv()` selbst; kein vorheriges `format()` auf ganze Spalten; `scipen` fest auf 0.
  - **E4:** Sortierung mit `method = "radix"`.
  - **E5:** Der Leser gibt aus den Ergebnisdateien dieselben Tabellen zurück wie aus der Replikatdatei, die Prüfsumme als eigenes Feld; er prüft das Dateipaar.
  - **E6:** Ein Faktor mit fehlender Stufe (`addNA()`) ist ein fehlender Feldwert.
- **Neu in dieser Phase:**
  - `docs/decisions/ADR-064-m4q-reviewer-auslegungen.md`: das ADR, das ACC-1 ankündigt. Es enthält die Auslegungen ACC-2 bis ACC-9 (Nr. 1 bis 8), die Anker ANK-36 und ANK-96 (Nr. 9), die Hinweise ACC-10 und ACC-11 (Nr. 10) und die Festlegungen zum Plan (Nr. 2.4, 11 bis 13).
  - `CRITERIA.json`: Status von ACC-1 und ACC-8 nachgeführt, ACC-12 neu (Hinweise an Builder und QA nach ADR-064 Nr. 2.4 und 11 bis 13). Die sieben Kriterien und alle übrigen Felder sind unverändert (Prüflauf I).

### An den Betreiber

1. **CRAN Repository Policy (ACC-1, nonblocking).**
   - Wortlaut und Revision 6985 hat der Reviewer auch in dieser Phase nicht am Original gelesen; der Abruf der Seite wurde in der Sitzung abgelehnt.
   - ANK-96 stützt sich auf ADR-063 Nr. 5, auf die Lesung des Betreibers und auf zwei Belege aus R 4.6.1 (ADR-064 Nr. 9.2).
   - Bitte die Seite gegenlesen und Wortlaut und Revision in ANK-96 nachtragen. Eine andere Lesart ändert nur den Anker.
2. **Faktoren mit fehlender Stufe (E6).**
   - §M4q Nr. 1.2 definiert „fehlend“ als `is.na()` des Feldwerts. Bei `addNA()` ist `is.na()` FALSE, der eingesetzte Text aber `NA`; done/M4p gibt dafür den Prompt `NA` ohne Meldung (Prüflauf E).
   - ADR-064 Nr. 2.4 legt den Feldwert eines Faktors als seine Stufe aus. So gilt das Ziel „`msa_design()` erzeugt keinen fehlenden Prompt mehr“, und es entsteht ein benannter Fehler.
   - Kein Widerspruch der Anforderungen, daher kein ESCALATE: Nr. 1.2 nennt Faktorspalten, sagt aber nicht, ob bei ihnen der Code oder die Stufe zählt.
   - Vorschlag für die Spec: Nr. 1.2 um „bei Faktoren auch eine fehlende Stufe“ ergänzen.
3. **Chunk `counts` (vorbestehend, nicht M4q).**
   - Abschnitt 2 der Berichtsvorlage (`inst/templates/validation_report.Rmd:70–75`) hat wie `boot` vor M4q kein `results = 'asis'`. Ohne `params$runs` steht der Satz „Not assessed in this validation.“ also in einem Ausgabeblock (Prüflauf F).
   - §M4q Nr. 4.1 weist nur `boot` zu. Vorschlag: Backlog-Eintrag im Code-Review M4q (ADR-064 Nr. 15.3).

### Ablauf

- Mit PASS gibt der Orchestrator den Plan frei, committet und setzt `plan/M4q`.
- BUILD folgt `PLAN.md` (Runde 1) und ADR-064; wo beide abweichen, gilt das ADR.
- Das Code-Review prüft gegen ADR-064 Nr. 1 bis 13, ausdrücklich gegen Nr. 11 (Sortierung und Zahlformat), weil die Abnahmetests beides nicht prüfen (ACC-8).

## Gelesen

- **Rollen und Protokoll:** `AGENTS.md`, `CLAUDE.md`, `IMPLEMENTATION-RULES.md`, `contracts/PROTOCOLS.md`, `orchestrator/handoff/SCHEMA.md`, `orchestrator/LESSONS.md`.
- **Orchestrator:**
  - `orchestrate.sh`: `path_allowed` ab Z. 551 (Pfade dieser Phase Z. 556), `verdict` ab Z. 899, `arbiter` ab Z. 1004, Planschleife um Z. 1127;
  - `config.env`: `TEST_CMD` und `LINT_CMD` Z. 205–206, `MAX_ROUNDS_PLAN` Z. 214, Mutation Z. 228–285;
  - `orchestrator/lib/r-check.sh`, `orchestrator/lib/r-tests.R`, `orchestrator/lib/r-mutation.R`; die Liste der Gates unter `orchestrator/gates.d/`.
- **Spezifikation:** `docs/05-ausbau-stufe1-2.md` §M4q vollständig (Z. 111–213).
- **ADRs:** ADR-063 vollständig, ADR-062 vollständig (Vorbild und ersetzte Nr. 12.2 und 12.3).
- **Handoff:** `CRITERIA.json` und `PLAN.md` vollständig.
- **Abnahmetests:** `setup-m4q.R` und `test-m4q-1` bis `test-m4q-7`, soweit für die Prüfungen nötig, darunter `acc_m4q_expect_reference_table()` (`setup-m4q.R:646–`).
- **Anker:** ANK-36, ANK-96, `ANKER-TODO.md` Zeile 150.
- **Produktcode und Bestand:**
  - die fünf Dateien aus ANK-36 (`R/design.R`, `R/utils.R`, `R/plan.R`, `inst/templates/validation_report.Rmd`, `inst/validation/m1d/findings.R`) an allen Stellen, die der Plan ändert;
  - `inst/validation/sim/simulation_helpers.R` Z. 396–419 und die Sortierstellen Z. 165, 267, 369, 386 und 388; `inst/validation/sim/README.md` Z. 74–80;
  - `inst/validation/planning/reference_checks.R` Z. 107–134 und `tests/simulation/test-westgard-false-alarm.R` Z. 159–161 (Delta-Methode);
  - `vignettes/validation.Rmd` Z. 264–291, 447 und 504–509;
  - `.Rbuildignore` Z. 41.
- **Bestandstests an den geänderten Stellen:**
  - `tests/testthat/test-design-placeholders.R` Z. 14–31 und 100–116, `test-utils-contracts.R` Z. 58–66, `test-m1d-findings.R` Z. 1–12 und 79–110;
  - `tests/fuzz/test-m1d-qa-fuzz.R` Z. 155–184;
  - `tests/e2e/test-m1d-qa-e2e.R` Z. 222–231, `test-m3c-qa-e2e.R` Z. 172–174, `test-m3d-qa-e2e.R` Z. 369.

## Eigene Prüfläufe

Rahmen:

- Drei Probe-Skripte und das Skript zur Nachführung von `CRITERIA.json` (I) unter `orchestrator/handoff/M4q/.probe-plan-review/`, aufgerufen mit `Rscript --vanilla`; R 4.6.1, Locale C.UTF-8. Das Verzeichnis ist danach gelöscht.
- Das Paket ist mit `pkgload::load_all()` aus dem Arbeitsbaum geladen. Der Arbeitsbaum ist in den fünf Dateien done/M4p (A), so dass `msa_design()`, `render_prompt()` und `hash_text()` die Funktionen von done/M4p sind.
- Kein Git-Aufruf; Produktcode, Tests und Anker bleiben unverändert.

A. **Stand.** Die SHA-256 und Größen der fünf Dateien aus ANK-36 gleichen dem Arbeitsbaum (5 von 5). Die Replikatdatei hat die SHA-256 `03e64d7f…b5f4` und 3.548.216 Byte; die zwei Ergebnisdateien fehlen noch. Das stimmt mit `PLAN.md` Z. 615–631 überein.

B. **Hash (K-M4q-2).**
   - Der geplante Weg gleicht unter Linux `hash_text()` aus done/M4p: UTF-8-Bytes nach `paste(x, collapse = "\n")`, ein Byte 0x0A, `writeBin()`, `tools::md5sum()`.
   - Übereinstimmung in 12 von 12 festen Fällen (latin1, CRLF, CR, leerer Text, Vektor, `NA`) und in 2.000 von 2.000 Zufallsprompts.
   - `digest::digest(serialize = FALSE)` über den Rohvektor gleicht dem Dateiweg.

C. **AP1 (K-M2-5).** Die Vorlagen main (100 Items), pilot (10) und pb01 bis pb12 nutzen nur gene und hgvs, und keiner dieser Werte fehlt. Die Vorprüfung ändert diese Pläne nicht.

D. **Zahlformat und Sortierung (E3, E4).**

   | Weg | Zellen für 1, 10,5, `NA`, 0,1234…, 1e-20 | gelesen mit `read.csv()` |
   | --- | --- | --- |
   | `format(x, digits = 15)` auf die ganze Spalte, dann `write.csv()` | „1.00000000000000e+00“, „1.05000000000000e+01“, „                  NA“, … in Anführungszeichen | Zeichenspalte; „NA“ bleibt Text |
   | Zahlspalte, `write.csv()` schreibt selbst | 1, 10.5, NA, 0.123456789012346, 1e-20 | Zahlspalte; jede Zelle gleich `format()` des einzelnen Werts |

   - `options(scipen = 100)` macht aus „1e-20“ „0.00000000000000000001“; `scipen = -5` ändert fast jede Zelle. `OutDec = ","` ändert die Ausgabe von `write.csv()` nicht.
   - Szenarien S-ord-1 bis S-ord-4, Schätzziele block, grr_pct_study_var, icc_items, item, item:model, model und prompt: `order()` gleicht in C und C.UTF-8 der Folge mit `method = "radix"`.

E. **Faktor mit fehlender Stufe (E6).**
   - `addNA(factor(c("a", NA)))`: `is.na()` ergibt FALSE, FALSE; `as.character()` ergibt „a“, `NA`.
   - Items mit dieser Spalte `grp`, Vorlage „G={grp} T={text}“: `msa_design()` aus done/M4p gibt „G=a T=t1“ und `NA`, ohne Warnung oder Meldung. `render_prompt()` gibt für das zweite Item `NA` (`R/utils.R:53`).

F. **Berichtsvorlage.** Ohne `results = 'asis'` geben zwei Chunks `cat(na_text)` aus: `counts` (Z. 70–75, Abschnitt 2) und `boot` (Z. 114–121, Abschnitt 3). Der Chunk zur Regelkarte druckt `params$control_chart` als Tabelle (Z. 220). Die Bedingung aus `PLAN.md` Z. 200–201 liest deren Spalte `Rule`, also die Tabelle des Berichts (§M4q Nr. 5.1). Die Attrappe aus ACC-11 mit dieser Bedingung war grün.

G. **Bestand am Leser (E1, E5).**
   - QA-M1d-FUZZ-2 (`tests/fuzz/test-m1d-qa-fuzz.R:163–165`) verlangt bei `tempfile(fileext = ".csv")` den Rückfall mit „not available: ordinal_recovery_replicates.csv is missing“ (`fixed = TRUE`). `tests/testthat/test-m1d-findings.R:102–105` verlangt dasselbe unter `tempdir()`.
   - `orchestrator/lib/r-tests.R` ruft alle Testverzeichnisse nacheinander in einem R-Prozess auf (Z. 29–42), zuerst `tests/testthat`, zuletzt `tests/fuzz`; `tempdir()` ist also gemeinsam.
   - `tests/e2e/test-m1d-qa-e2e.R:225–229` nutzt die Vorgabe des Pfads im Replikatmodus (50 Tabellenzeilen, 4 Diagnosezeilen); das ändert der Plan nicht.
   - `acc_m4q_expect_reference_table()` verlangt nur die nötigen Spalten und wandelt mit `as.numeric()`. Eine zusätzliche Spalte `replicates_sha256` oder Zahlen als Text fielen dem Abnahmetest nicht auf.
   - Die Vignette druckt `sensitivity$tables` und `$diagnostics` ganz (`vignettes/validation.Rmd:283–288`). Eine Prüfsummenspalte stünde dort in jeder Tabelle.
   - Kein Test zählt die Dateien unter `inst/validation/sim/` auf.

H. **Gate lint (E2).** `orchestrator/lib/r-check.sh` prüft den Tarball, und `.Rbuildignore:41` nimmt die Replikatdatei aus. In `R CMD check` laufen die Tests unter `tests/testthat` also gegen ein installiertes Paket ohne Replikatdatei. Die bestehenden Tests in `test-m1d-findings.R` nutzen synthetische Dateien unter `tempdir()` und die installierten Ressourcen unter `validation/m1d`.

I. **`CRITERIA.json`.**
   - Vorher gab `jsonlite::toJSON(auto_unbox = TRUE, pretty = TRUE, null = "null")` mit abschließendem LF die Datei byte-gleich wieder.
   - Danach ist sie gültiges JSON mit abschließendem LF. Die sieben Kriterien sind unverändert (`identical()`), ebenso ACC-2 bis ACC-7 und ACC-9 bis ACC-11; geändert sind nur die Felder `status` von ACC-1 und ACC-8, und ACC-12 ist neu.

Keine eigene Mutationsschätzung, weil der neue Code noch nicht existiert. Letzte Gate-Läufe stehen in ADR-063, Kontext; über das Bestehen entscheidet das Gate (ADR-064 Nr. 15.1).

## Antworten auf die Einwand-IDs

- **Runde 1:** Es gibt noch keine Einwand-IDs.
- **ACC-1:** ADR-064 Nr. 9 (ANK-36, ANK-96). Offen bleibt die Lesung der CRAN Repository Policy am Original (An den Betreiber, Nr. 1). `PLAN.md` Z. 45–52 und P-M4q-01 behandeln ACC-1 richtig: nonblocking, keine Ankeränderung durch den Builder.
- **ACC-2 bis ACC-9:** ADR-064 Nr. 1 bis 8, mit den Notizen der ACC-Einträge übereinstimmend. Der Plan nimmt sie auf:
  - ACC-2 und ACC-3: Z. 103 und 109–145;
  - ACC-4: Z. 149–164;
  - ACC-5: Z. 168–187, mit `grr_stats()` als Schätzweg (Z. 169);
  - ACC-6 und ACC-7: Z. 191–204;
  - ACC-8: Z. 210–268;
  - ACC-9: Z. 270–288;
  - Abnahmedateien: Z. 515–523.
  - Neu ist nur ADR-064 Nr. 2.4 (E6).
- **ACC-10:** Z. 595–598; die Namen der zwei `-build`-Dateien passen auf `MUT_TEST_EXCLUDE` (`config.env:268`).
- **ACC-11:** erledigt in ACCEPTANCE (Z. 51–52).
- **P-M4q-01 bis P-M4q-13:** ADR-064 Nr. 14.
- **BACKLOG:** Die Tabelle (`PLAN.md` Z. 360–479) führt die 108 offenen Einträge. Die Zuordnung der M4q-Einträge stimmt mit docs/05 §M4q, „Backlog in diesem Meilenstein“, überein:
  - BL-153, BL-162, BL-141, BL-114;
  - BL-146 Nr. 1 bis 4, BL-147, BL-140 Nr. 2, BL-161, BL-158 für `R/design.R`.
  - Die Einträge, die zu M4c, M4b, M4g, M4v und M7a gehören, sind nach ADR-061 Nr. 11 und ADR-063 Nr. 8 zugeordnet.

## Einwände (Runde 1)

- [E1] (minor) `tests/fuzz/test-m1d-qa-fuzz.R:163–165` (QA-M1d-FUZZ-2); docs/05 §M4q Nr. 6.3; `orchestrator/lib/r-tests.R:29–42`; `PLAN.md` Z. 244–253 und 531–532 — **Befund:** Der Plan schreibt den Rückfallsatz neu („informativer reason“, Z. 249–251), ohne den Anfang „not available: ordinal_recovery_replicates.csv is missing“ zu erhalten, den QA-M1d-FUZZ-2 mit `fixed = TRUE` verlangt. Der Test liegt im QA-Territorium; fehlt der Anfang, sind das Gate tests und der Vorlauf des Mutationsgates rot. Dazu sucht der Leser bei einem ausdrücklichen Pfad die Ergebnisdateien in dessen Verzeichnis (Z. 244–245). QA-M1d-FUZZ-2 und `test-m1d-findings.R:102–105` erwarten ihren Rückfall unter `tempdir()`, und das Gate tests ruft alle Testverzeichnisse in einem R-Prozess auf. Schreibt ein Unit-Test ein Dateipaar unmittelbar nach `tempdir()`, kippen beide Tests auf `available` TRUE (Prüflauf G). — **Vorschlag:** ADR-064 Nr. 12.3 und 12.4: Der Rückfallsatz beginnt unverändert wie in done/M4p und nennt danach Repository und Zenodo-Archiv mit Concept-DOI. Tests schreiben Ergebnisdateien nur in neue Verzeichnisse (`tempfile()` plus `dir.create()`).
- [E2] (minor) Gate lint (K-M0-3; `orchestrator/lib/r-check.sh`; `.Rbuildignore:41`); `PLAN.md` Z. 527–529 — **Befund:** `R CMD check` führt `tests/testthat` gegen das aus dem Tarball installierte Paket aus, und dort fehlt die Replikatdatei (Prüflauf H). Der geplante Unit-Test „Vergleich mit der einmal für das Paket erzeugten Fassung“ braucht sie; ohne Schutz endet er im Gate lint mit einem Fehler. Ebenso erhielte ein Unit-Test, der mit der Vorgabe des Pfads den Replikatmodus erwartet, im installierten Paket die Ergebnisdateien. — **Vorschlag:** ADR-064 Nr. 13: Solche Tests überspringen mit benanntem Grund, wenn `system.file()` die Replikatdatei nicht findet; im Gate tests und im Mutationslauf laufen sie. Alle übrigen Tests zum Leser arbeiten mit kleinen synthetischen Dateien.
- [E3] (minor) docs/05 §M4q Nr. 6.1 („Geschrieben wie die übrigen Ergebnisdateien: … Zahlen mit `format(x, digits = 15)`“); `inst/validation/sim/README.md:76–79`; `inst/validation/sim/simulation_helpers.R:402–416`; ACC-8; `PLAN.md` Z. 231–234 — **Befund:** Der Plan formatiert die Zahlen „vor dem Schreiben“ und verlangt zugleich, dass `NA` beim Einlesen `NA` bleibt. `format()` auf eine ganze Spalte ergibt gemeinsame Breite und Exponentenform. `write.csv()` setzt diese Zellen in Anführungszeichen, und das eingerückte „NA“ bleibt beim Lesen Text (Prüflauf D). Die übrigen Ergebnisdateien schreiben Zahlspalten unverändert mit `write.csv()` und prüfen die Zellen einzeln nach `format(x, digits = 15)`. Die Ausgabe hängt außerdem von `options(scipen)` ab. Der Abnahmetest erkennt keine dieser Abweichungen (ACC-8). — **Vorschlag:** ADR-064 Nr. 11.2: Zahlspalten bleiben Zahlen, kein vorheriges `format()` auf ganze Spalten, `options(scipen = 0)` für die Dauer des Schreibens mit Wiederherstellung; danach Rücklesen und Zellprüfung wie `format_cells()`.
- [E4] (minor) docs/05 §M4q Nr. 6.1 („deterministisch sortiert“); `PLAN.md` Z. 230 — **Befund:** `order()` sortiert Zeichenschlüssel nach dem Sortier-Locale. Die Bytes der Ergebnisdateien hingen dann davon ab, wo sie erzeugt werden; die heutigen Werte sortieren nur in C und C.UTF-8 nachweislich gleich (Prüflauf D). — **Vorschlag:** ADR-064 Nr. 11.1: `order(…, method = "radix")`.
- [E5] (minor) docs/05 §M4q Nr. 6.1 und 6.3 („Die Prüfsumme prüft der Abnahmetest, nicht die Vignette.“); K-M4q-6 („zeigt diese Tabellen“); `vignettes/validation.Rmd:283–288`; `PLAN.md` Z. 255–261 und 531–532 — **Befund:** Der Plan lässt offen, ob `tables` und `diagnostics` aus den Ergebnisdateien die Spalte `replicates_sha256` tragen und welche Klassen die Spalten haben. Die Vignette druckt die Tabellen ganz; mit der Spalte stünde die Prüfsumme in jeder Tabelle. `read.csv()` allein leitet die Klassen aus den Werten ab, sodass sie von der Rückgabe aus der Replikatdatei abweichen können. Dass beide Dateien aus derselben Replikatdatei stammen, prüft der Plan nicht, und bei nur einer vorhandenen Datei sagt der Rückfall nicht, welche fehlt. Der Abnahmetest erkennt nichts davon (Prüflauf G). — **Vorschlag:** ADR-064 Nr. 12.1 und 12.2:
  - Rückgabe mit den Spalten, der Folge und den Klassen wie aus der Replikatdatei; die Prüfsumme als eigenes Feld;
  - ein benannter Fehler, wenn die zwei Dateien verschiedene `replicates_sha256` tragen;
  - bei nur einer Datei nennt der Rückfallsatz die fehlende.
- [E6] (minor) docs/05 §M4q Nr. 1.2; K-M4q-1; docs/05 §M4q, Ergebnis in einem Satz („`msa_design()` erzeugt keinen fehlenden Prompt mehr“); ADR-063 Nr. 3; `PLAN.md` Z. 118–122 — **Befund:** Der Plan prüft `is.na()` am typisierten Feldwert. Bei einem Faktor mit fehlender Stufe (`addNA()`) ist `is.na()` FALSE, der eingesetzte Text aber `NA`. `msa_design()` gäbe also weiter einen fehlenden Prompt ohne Meldung zurück, wie in done/M4p (Prüflauf E). — **Vorschlag:** ADR-064 Nr. 2.4: Bei Faktoren fehlt der Feldwert auch, wenn seine Stufe fehlt (`is.na(as.character(x))`). Eine genutzte Spalte mit einer solchen Stufe gibt den benannten Fehler. Ein Unit-Test mit `addNA()` in einer genutzten und einer nicht genutzten Spalte sichert das. Kein Abnahmetest enthält diesen Fall.

## Prüfung nach Gesichtspunkten

- **Spec-Treue:**
  - **K-M4q-1:** Die Vorprüfung folgt nach der Kanonisierung (Kennungen I001 und P1) und liegt vor Diagnose, Grid, Ersetzung und Zufallsstrom (Nr. 1.1). Die genutzten Spalten bestimmt die Ersetzungsregel nach ADR-062 Nr. 13, nicht die engere Diagnosegrammatik (Nr. 1.3). Die Meldung folgt ACC-2 mit Nr. 1.4. Die Bestandstests ändert der Builder (Nr. 1.6; `PLAN.md` Z. 75). Faktoren: E6.
  - **K-M4q-2:** Nur `hash_text()` ändert sich, `R/run.R` nicht (Nr. 2.2). Die Vektorverkettung bleibt (Prüflauf B), der Test ist plattformgleich (Nr. 2.4; Z. 76).
  - **K-M4q-3:** Nur `is.complex(nsim)` entfällt. `is.numeric()` ist für komplexe Werte FALSE; die Meldung zu `nsim` bleibt (Nr. 3.4). Die Formeln aus Nr. 3.2 stehen unverändert in Z. 175–178.
  - **K-M4q-4:** `results = 'asis'` und `print(knitr::kable(…))` mit derselben Beschriftung (Nr. 4.1).
  - **K-M4q-5:** Die Bedingung liest die Spalte `Rule` der Tabelle im Bericht (Nr. 5.1; Prüflauf F); `R/report.R` und `R/report-data.R` bleiben.
  - **K-M4q-6:**
    - Schreibfunktion in `findings.R` aus der versionierten Replikatdatei, ohne Simulation (Nr. 6.2);
    - Leserfolge Replikatdatei, Ergebnisdateien, Rückfallsatz mit DOI (Nr. 6.3); Wortlaut des Rückfallsatzes: E1;
    - Format und Rückgabe: E3 bis E5.
  - **K-M4q-7:** Die Dateinamen treffen kein Muster in `.Rbuildignore`, die acht Volllauf-Dateien sind schon ausgenommen (Nr. 6.4 und 7.2); eine Änderung an `.Rbuildignore` ist nicht nötig.
  - **Delta-Methode** (`PLAN.md` Z. 303–313): Gradient und Kovarianz gleichen `inst/validation/planning/reference_checks.R:107–134`, die Formel zu 1/ARL gleicht `tests/simulation/test-westgard-false-alarm.R:159–161`. Nachgerechnet ist ∂CV/∂m1 = −c·m2/(m1²·√v) und ∂CV/∂m2 = c/(2·m1·√v).
- **Architektur:**
  - Unter `R/` ändern sich nur die drei Dateien aus ADR-063 Nr. 1.
  - Keine neuen Exporte, Importe oder Suggests. `digest` steht in Suggests und wird nur nach `requireNamespace()` genutzt; der Leser braucht es nicht (Z. 236–238, P-M4q-11).
  - Die Vorprüfung liegt in `R/design.R`. `render_prompt()` bleibt unverändert, weil sich in `R/utils.R` nur `hash_text()` ändert (Nr. 2.2). Dieselbe Regel steht damit an zwei Stellen; ADR-064 Nr. 15.2 verlangt dazu einen Unit-Test.
- **Verträge:**
  - Signatur, Vorgaben und ANK-02 bleiben (Z. 104, 145, 292–294).
  - Der Fehler ersetzt ADR-062 Nr. 12.2 und 12.3 ohne Übergangsfrist (ADR-063 Nr. 3; Z. 141–145).
  - `prompt_hash` ändert sich unter Windows, gespeicherte Werte bleiben (ADR-063 Nr. 4; Z. 160–163). `NEWS.md` nennt beides (Z. 72).
  - Die Rückgabe von `m1d_convergence_sensitivity()` bleibt im Replikatmodus gleich und erhält nur zusätzliche Felder (Z. 212–216 und 255–258; E5). Kein Test legt die Namen der zurückgegebenen Liste fest.
- **Vollständigkeit:**
  - Die Dokumentationsliste aus docs/05 §M4q (Z. 175–183) steht vollständig in der Dateitabelle (Z. 61–79): `?msa_design` und `man/msa_design.Rd`, `NEWS.md`, beide Vignetten, der Satz zu fehlenden Werten im Bericht, beide READMEs und `man/llmsa-package.Rd`.
  - Die Unit-Tests nach Nr. 1.6, 2.4 und BL-146 Nr. 1 (`R/plan.R` Z. 113, 140, 151) sind geplant (Z. 75–78), ebenso BL-158 (Z. 544–548).
  - Neu kommen die Tests nach ADR-064 Nr. 2.4, 11.4, 12 und 15.2 hinzu.
- **Risiken:**
  - P-M4q-01 bis P-M4q-13 decken die Hauptwege ab.
  - Hinzu kommen der QA-Bestand am Rückfallsatz und das gemeinsame `tempdir()` (E1), das Gate lint ohne Replikatdatei (E2), Zahlformat und Sortierung, die kein Abnahmetest prüft (E3, E4), die Rückgabeform des Lesers (E5) und Faktoren mit fehlender Stufe (E6).
  - **LESSONS:** Der Plan prüft Fehlerklassen ganz: Spaltentypen, Spaltennamen außerhalb der Grammatik, Byteklassen des Hashs, Rand- und Fehlerwerte von `msa_plan()` (Z. 24–26, 517–523). E6 ergänzt die Typklasse.
  - Die AP1-Pläne ändern sich nicht (Prüflauf C).
- **Gate-Abdeckung:**

  | Gate | Abdeckung |
  | --- | --- |
  | tests | alle sieben M4q-Abnahmedateien, dazu Bestand, Klasse A, E2E und Fuzz, einschließlich QA-M1d-FUZZ-2 (E1) |
  | lint | zweimal (ADR-063 Nr. 6, `config.env:206`); `tests/testthat` läuft dort ohne Replikatdatei (E2) |
  | mutgate, mutfull | `R/design.R`, `R/utils.R` und `R/plan.R` ganz; `MUT_SCORE_MIN` 80 ohne Baseline (ADR-063 Nr. 10). Je Mutant laufen `test-m4q-1` bis `test-m4q-5`, die M4p-Abnahme und die Unit-Tests; die zwei `-build`-Dateien nicht (ACC-10) |
  | trace | jede K-M4q-Nummer hat ihre Abnahmedatei |
  | territory | Dateiliste in `PLAN.md` Z. 59–81 |
  | deps | keine neue Abhängigkeit |
  | golden-adr | ANK-36, ANK-96 und ADR-064 liegen vor `plan/M4q`; BUILD ändert keinen Anker |

## Hinweise für BUILD

- **Vertrag:** `PLAN.md` (Runde 1) und ADR-064 Nr. 1 bis 13; bei Abweichung gilt das ADR.
- **Vorprüfung (K-M4q-1):**
  - `is.na()` am typisierten Feldwert; bei Faktoren zusätzlich `is.na(as.character(x))` (E6).
  - Genutzte Spalten nach der Ersetzungsregel, mit einem Unit-Test gegen `render_prompt()` auf Zufallsvorlagen (ADR-064 Nr. 15.2).
  - Fehler wie die übrigen Eingabeprüfungen mit `call. = FALSE`; `conditionCall()` von Fehler und Warnung prüfen.
- **Ergebnisdateien (K-M4q-6):**
  - Sortieren mit `method = "radix"` (E4).
  - Zahlspalten unverändert an `write.csv()`, `scipen = 0` mit Wiederherstellung, danach Rücklesen und Zellprüfung (E3).
  - Rückgabe ohne Prüfsummenspalte und mit festen Klassen, Prüfsumme als eigenes Feld, Paarprüfung (E5).
  - Rückfallsatz mit dem Anfang von done/M4p (E1).
- **Tests:**
  - Ergebnisdateien nur in neue Verzeichnisse schreiben, nie unmittelbar nach `tempdir()` (E1).
  - Tests mit der echten Replikatdatei überspringen ohne sie, mit benanntem Grund (E2).
  - Direkte Unit-Tests der NA-Wächter in `R/utils.R` Z. 34, 44 und 53 sind zulässig und halten das Verhalten fest (ADR-064 Nr. 15.1).
- **Prüfumfang** laut Testplan (`PLAN.md` Z. 568–611). Abnahmewege, die Git verwenden, bleiben beim Orchestrator (P-M4q-10).
