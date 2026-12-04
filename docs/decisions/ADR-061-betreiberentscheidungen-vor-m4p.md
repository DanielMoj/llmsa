# ADR-061 — Betreiberentscheidungen vor M4p: Schnittstellen, Übergangsfristen, Zuordnungen

## Status

Angenommen (Betreiber, 03.12.2026; Nr. 10 und Nr. 11 ergänzt am 04.12.2026). Betreiber-Commit außerhalb des Harness, ohne Mutationslauf. Ändert keine Datei unter `R/`, `inst/`, `man/`, `tests/` oder `vignettes/`.

## Kontext

- Version 0.2.0 ist veröffentlicht. Vor der ersten Fassung auf CRAN sollen Stellen schließen, an denen exportierte Funktionen ohne Meldung einen falschen oder unbrauchbaren Wert liefern, und Stellen, die den Regeln von CRAN widersprechen.
- Am Stand `f8c1d29` gelesen: `parse_number()` gibt bei Tausendertrennzeichen, Vergleichszeichen, Bereichen und mehreren Zahlen die erste Teilzahl zurück (`R/parse.R:50–64`); `parse_choice()` trifft in der Vorgabe Teilzeichenketten (`R/parse.R:106–115`); `msa_design()` lässt unbekannte Platzhalter stehen und ersetzt nacheinander auf dem wachsenden Text (`R/utils.R:41–47`); `msa_boot()` setzt den Seed, ohne den Zufallsstrom des Aufrufers wiederherzustellen (`R/grr.R:195–221`); `msa_control_chart()` übergeht unbekannte Regelnamen (BL-145); `msa_report()` schreibt in der Vorgabe ins Arbeitsverzeichnis (`R/report.R:82`).
- `docs/01-fachspezifikation.md` §4 verlangt für geänderte Vorgabewerte ein ADR und eine Übergangsfrist von mindestens einer Minor-Version mit `warning()`. ADR-007 bindet die Vorgabe von `whole_word`. ADR-054 Nr. 18 behandelt eine neue Eingabeprüfung nicht als Bedeutungsänderung.
- ADR-060 Nr. 5 ließ die Frage zu ACC-9 (BL-147) offen, längstens bis zur Einreichung bei CRAN. ADR-060 Nr. 7 verlangt eine Zuordnung der zurückgestellten Befunde je Datei.
- Das Mutationsgate mutiert jede geänderte Datei unter `R/` ganz (ADR-047).
- Betreiberprüfung vom 03.12.2026 (Unterlage außerhalb des Repos).

## Entscheidung

1. **Schnitt und Version.** Die Arbeit teilt sich in M4p (`docs/05-ausbau-stufe1-2.md`) und M4q. Der Stand nach beiden wird Version 0.3.0. Die unter Nr. 2 bis 4 angekündigten Vorgabenwechsel folgen in Version 0.4.0.
2. **`parse_number()`.** Neues letztes Argument `ambiguous = c("warn", "na", "first")`. `"first"` ist das Verhalten von v0.2.0. `"na"` gibt nur dann eine Zahl zurück, wenn der Text genau einen freistehenden Zahlausdruck ohne vorangehendes Vergleichszeichen enthält (`docs/05-ausbau-stufe1-2.md` §M4p Nr. 1). `"warn"` gibt den Wert von `"first"` zurück und warnt, wenn `"na"` einen anderen Wert ergäbe. Vorgabe in 0.3.x ist `"warn"`, ab 0.4.0 `"na"`. Zehnerpotenzen in Textform werden nicht gelesen.
3. **`parse_choice()`.** Die Signatur bleibt. Fehlt `whole_word`, warnt der Parser bei jeder Eingabe, für die beide Modi verschiedene Werte liefern, und gibt den Wert des Teilstring-Modus zurück. Ab 0.4.0 ist `TRUE` die Vorgabe. Das ist die Übergangsfrist nach ADR-007.
4. **`msa_design()`.** Neues letztes Argument `placeholders = c("warn", "error", "keep")` für Platzhalter ohne passende Spalte; Vorgabe in 0.3.x `"warn"`, ab 0.4.0 `"error"`. Platzhalter werden genau einmal ersetzt; eingesetzter Text wird nicht erneut durchsucht. Die Einmal-Ersetzung gilt sofort und ohne Übergangsfrist: Sie ändert keine Vorgabe, und das bisherige Verhalten konnte ein Feld eines Items, etwa die Referenz, in den Prompt bringen.
5. **`msa_boot()`.** Mit übergebenem `seed` bleibt der Zufallsstrom des Aufrufers unverändert. Ohne Übergangsfrist: Rückgabewert und Vorgaben ändern sich nicht. `msa_design()` nutzt dieselben Helfer.
6. **`msa_control_chart()`.** Unbekannte Regelnamen und ein unbrauchbares `n_baseline` enden mit einem benannten Fehler. Das ist eine Eingabeprüfung nach dem Muster von ADR-054 Nr. 18, ohne Übergangsfrist.
7. **`msa_report()`.** Die Vorgabe von `output_file` wird `NULL`; ohne Angabe schreibt die Funktion in das temporäre Verzeichnis der Sitzung und gibt den Pfad zurück. Die alte Aufrufform läuft in 0.3.x mit `warning()` weiter. Der Ablageort wechselt sofort, weil das alte Ziel der CRAN Repository Policy widerspricht (Schreiben nur im temporären Verzeichnis der Sitzung). Der API-Snapshot `reference/anchors/ANK-02.json` wird in M4p für dieses Argument geändert (Reviewer, mit ADR im selben Meilenstein).
8. **Vektoreingaben der Parser (BL-143).** Sie bleiben bei M4b. M4p ändert das Verhalten bei Eingaben der Länge ungleich eins nicht.
9. **Größe des Pakets (BL-114).** Die acht Volllauf-Dateien unter `inst/validation/sim/` (je Studie `*_replicates.csv` und `*_session.txt`) kommen in `.Rbuildignore`. Sie bleiben im Repo und in den Tags. K-M1d-6 gilt unverändert für das Repo.
10. **ACC-9 (BL-147), Abschluss von ADR-060 Nr. 5.** Das benannte Verfahren für den Monte-Carlo-Standardfehler des Variationskoeffizienten und von 1/ARL ist die Delta-Methode, wie sie `inst/validation/planning/reference_checks.R` und `tests/simulation/test-westgard-false-alarm.R` schon rechnen. Die Tabelle der Vignette bleibt ohne Bestehensschwelle; ihr Wortlaut wird in M4q angepasst. Die Formeln führt der Betreiber in seiner Formelsammlung (Nachtrag zu §9). Sie tragen dort (!), bis sie an der Quelle geprüft sind. Anders als die DIN-32645-Formeln werden sie im Paket genutzt (Planungsstudie zu K-M3c-6, Klasse-A-Studie zu K-M3c-3). Die Sätze, nach denen nur die DIN-32645-Formeln (!) tragen, werden nachgeführt: `docs/00-vision.md`, `docs/01-fachspezifikation.md` §3 und der Projektblock von `AGENTS.md`.
11. **Zuordnung nach ADR-060 Nr. 7.**
    - M4p: BL-145; BL-142 Nr. 1 für `R/parse.R` und Nr. 2; BL-146 Nr. 1 für `R/spc.R` und `R/report.R`; BL-155.
    - M4q: BL-139; BL-141; BL-146 Nr. 1 für `R/plan.R`, Nr. 2, Nr. 3 und Nr. 4; der Vignettentext zu BL-147; BL-156.
    - M4b: BL-143. M4g: BL-110, BL-115, BL-142 Nr. 3. M4v: BL-117.
    - Ausnahmen von ADR-060 Nr. 7: BL-143 (`R/parse.R`) und BL-142 Nr. 3 (`R/grr.R`, `R/report.R`) liegen in Dateien, die M4p ändert, und bleiben bei M4b und M4g. BL-143 folgt Nr. 8. BL-142 Nr. 3 betrifft die doppelt geführten Konstanten `1.41` und `c(1, 9)` in den Rechenwegen von `R/grr.R` und im Bericht; M4p ändert in `R/grr.R` nur die Behandlung des Zufallsstroms in `msa_boot()` und in `R/report.R` nur Ablageort und Warnung zu `output_file`.
    - BL-127 bis BL-130 und BL-140: M4p ändert keine ihrer Dateien (`R/robustness.R`, `R/report-data.R`, `R/backends.R`, Berichtsvorlage). Was in der Berichtsvorlage liegt, fällt nach ADR-060 Nr. 7 an M4q; die übrige Zuordnung steht mit der Projektierung von M4q an, vor Version 0.3.0.
    - `R/agreement.R` (BL-132, BL-133, BL-134, BL-152): in einem eigenen Meilenstein vor der Einreichung bei CRAN, wenn er vorher abgeschlossen werden kann; sonst mit M4e oder M5a. Insoweit ändert dieses ADR ADR-060 Nr. 7 für BL-132 Nr. 2. Welcher Weg gilt, hält der Betreiber im `BACKLOG.md` fest.
12. **Mutationsschwelle.** Für die Dateimenge von M4p gibt es keine Baseline; es gilt `MUT_SCORE_MIN`.

## Konsequenzen

- `docs/05-ausbau-stufe1-2.md` mit den Kriterien K-M4p-1 bis K-M4p-7; Eintrag M4p in `orchestrator/milestones.json`; Nachträge in `ANKER-TODO.md`, `docs/gates-auswahl.md`, `BACKLOG.md` und im Projektblock von `AGENTS.md`; je eine Nachführung in `docs/00-vision.md` (Satz zu (!)) und `docs/01-fachspezifikation.md` (Aufzählung der Fachspezifikationen; Satz zu (!) in §3).
- `NEWS.md` nennt jede Änderung und kündigt die Vorgabenwechsel an (Builder, M4p).
- K-M3d-2 bleibt erfüllt: Auf den Eingaben seiner Prüfform liefern alle Stufen von `ambiguous` denselben Wert ohne Warnung.
- Der Implementierungshash der Studie `boot_coverage` ändert sich mit dem Körper von `msa_boot()`. Die vorhandenen Sitzungsdateien behalten ihren Hash (ADR-053 Nr. 16); ein neuer Volllauf ist dafür nicht nötig.
- Der Wechsel der Vorgaben in 0.4.0 braucht kein weiteres ADR zur Frage, ob er kommt; der Meilenstein, der ihn umsetzt, führt Tests und Anker nach.
