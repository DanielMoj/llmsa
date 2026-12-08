# ADR-063 — Betreiberentscheidungen vor M4q: Schnitt, fehlende Feldwerte, Prompt-Hash, Paket ohne Volllauf-Dateien, Zuordnungen

## Status

Angenommen (Betreiber, 08.12.2026). Betreiber-Commit außerhalb des Harness, ohne Mutationslauf. Ändert keine Datei unter `R/`, `inst/`, `man/`, `tests/` oder `vignettes/`. Mit diesem ADR ändern sich die Workflows unter `.github/workflows/` (Nr. 12) und lokal die nicht versionierte `orchestrator/config.env` (Nr. 6, Nr. 10).

## Kontext

- M4p ist abgenommen (Tag `done/M4p`, Commit `b7d4bdf`); die Prüfung auf drei Betriebssystemen ist für diesen Stand grün. Für M4q stehen nach ADR-061 Nr. 11 BL-139, BL-141, der Rest von BL-146, der Vignettentext zu BL-147 und BL-156 an, dazu die Texte und der Abnahmetest zur Größe (ADR-061 Nr. 9) und die Zuordnung von BL-127 bis BL-130 und BL-140. Aus dem Code-Review von M4p sind beim Betreiber offen: BL-153, BL-160 und BL-162 sowie ADR-062 Nr. 10.3 und Nr. 11.2 (ADR-062 Nr. 16.3).
- Das Mutationsgate mutiert jede geänderte Datei unter `R/` ganz, auch bei einer geänderten roxygen-Zeile (ADR-047). Letzte Läufe je Datei, erkannt zu überlebt: `R/plan.R` 232 zu 16 (M3c), `R/design.R` 107 zu 4 und `R/utils.R` 109 zu 5 (M4p, Runde 2), `R/run.R` 126 zu 102 (M3d). Eine Dateimenge aus `R/plan.R`, `R/design.R` und `R/run.R` käme damit auf einen Score von 79,2 und läge unter `MUT_SCORE_MIN`.
- `prompt_hash` (`R/run.R:106`) ist `hash_text()` (`R/utils.R:6–11`). `writeLines()` schreibt unter Windows CRLF; derselbe Prompt hat dort einen anderen Wert. `prompt_hash` wird nur gespeichert (`R/run.R:106`, `:133`); weder `resume` noch die Auswertung lesen ihn.
- Prüflauf des Betreibers am 08.12.2026 auf `b7d4bdf` mit `_R_CHECK_DEPENDS_ONLY_=true` und `_R_CHECK_FORCE_SUGGESTS_=false`: Status 1 NOTE (Versionsnummer der Entwicklungsfassung). In `tests/testthat` bestehen 6.224 Erwartungen, 173 Tests werden übersprungen, weil Suggests-Pakete fehlen, keiner scheitert; Beispiele und Neubau der Vignetten ohne Befund. Größe aus demselben Bau: Quelltarball 1.052.858 Byte, installiertes Paket 2.503.379 Byte (Summe der Dateigrößen); keine der acht Volllauf-Dateien liegt im Tarball.
- Die CRAN Repository Policy (Revision 6985) begrenzt Daten und Dokumentation je auf 5 MB und Quelltarballs nach Möglichkeit auf 10 MB.
- Ohne die Replikatdatei, also im gebauten Paket, zeigt `vignettes/validation.Rmd` statt der Tabelle zur Konvergenz-Sensitivität einen Rückfallsatz (`inst/validation/m1d/findings.R:114–118`).

## Entscheidung

1. **Schnitt von M4q.** Unter `R/` ändern sich nur `R/design.R`, `R/utils.R` und `R/plan.R`. `R/run.R` bleibt unverändert.
2. **BL-139.** Version 0.3.0 nennt die Grenze in `NEWS.md` und in `vignettes/llmsa.Rmd`: Nach `resume = TRUE` aus einem CSV-Speicher wird eine Antwort, die genau „NA“ lautet, als fehlend gelesen; SQLite-Speicher sind nicht betroffen. Die Behebung folgt in M4c, zusammen mit dem Beispiel `parse_choice(lv)` in `?msa_run` und der Beschreibung von `prompt_hash` in `?msa_run` (BL-163). Insoweit ändert dieses ADR ADR-060 Nr. 7 für BL-139.
3. **Fehlende Feldwerte in `msa_design()` (BL-153).** Fehlt eine Vorlage oder der Wert eines Felds, das eine Vorlage nutzt, endet `msa_design()` mit einem benannten Fehler. Das ist eine Eingabeprüfung nach dem Muster von ADR-054 Nr. 18, ohne Übergangsfrist: Ein fehlender Prompt hatte keine sinnvolle Bedeutung, `msa_run()` gab ihn ohne Meldung an das Backend. Die Regel ersetzt ADR-062 Nr. 12.2 und 12.3. Die Schnittstelle und ANK-02 ändern sich nicht.
4. **`prompt_hash` (BL-162).** `prompt_hash` ist auf allen Betriebssystemen die MD5-Prüfsumme der Bytefolge aus dem Prompt in UTF-8 und genau einem angehängten Zeilenvorschub (LF). Unter Linux und macOS ist das der bisherige Wert, unter Windows ändert er sich. Regel für bestehende Laufdateien: Gespeicherte Werte bleiben, wie sie sind; weil weder `resume` noch die Auswertung `prompt_hash` lesen, bricht nichts. `NEWS.md` nennt die Änderung.
5. **Paket ohne Volllauf-Dateien (BL-114).** Die Tabellen der Konvergenz-Sensitivität kommen als zwei kleine Ergebnisdateien ins Paket, berechnet aus der versionierten Replikatdatei. Die Vignette nutzt sie, wenn die Replikatdatei fehlt. Ein Abnahmetest baut das Paket und prüft die Größe gegen ANK-96: 5 MB für das installierte Paket in der strengeren Lesart von 10^6 Byte, 10 MB für den Quelltarball. Damit ist ADR-061 Nr. 9 umgesetzt.
6. **Prüfung ohne Suggests (BL-156).** Das Gate lint ruft `orchestrator/lib/r-check.sh` ab M4q zweimal auf, beim zweiten Mal mit `_R_CHECK_DEPENDS_ONLY_=true` und `_R_CHECK_FORCE_SUGGESTS_=false` (`LINT_CMD`). K-M0-3 gilt für beide Läufe. Nach dem Prüflauf vom 08.12.2026 braucht der Bestand keinen zusätzlichen Schutz; BL-156 ist damit erledigt.
7. **Vignettentext zu BL-147.** `vignettes/validation.Rmd` nennt die Delta-Methode als benanntes Verfahren mit Quelle (van der Vaart 1998, Asymptotic Statistics, Cambridge University Press, Kapitel 3, doi:10.1017/CBO9780511802256; zum Monte-Carlo-Fehler Koehler, Brown und Haneuse 2009, The American Statistician 63(2), 155–162, doi:10.1198/tast.2009.0030, mit dem Verweis auf die Delta-Methode in §4.1) und schreibt die Formeln für den Monte-Carlo-Standardfehler des Variationskoeffizienten und von 1/ARL aus. Der Hinweis auf die offene Entscheidung zu ACC-9 entfällt; eine Bestehensschwelle gibt es weiter nicht. Die Markierung (!) in der Formelsammlung des Betreibers bleibt, bis die Formeln an der Quelle geprüft sind (ADR-061 Nr. 10).
8. **Zuordnung, Abschluss von ADR-061 Nr. 11.**
   - M4q: BL-140 Nr. 2 (Berichtsvorlage); BL-158 für `R/design.R`; BL-161.
   - M4c: BL-139; BL-140 Nr. 1 (`R/report-data.R`) und Nr. 3 (`R/backends.R`); BL-163.
   - M7a: BL-127 bis BL-130 (`R/robustness.R`).
   - M4b und M4g: BL-158 für `R/parse.R` und `R/report.R`, beim nächsten Eingriff in diese Dateien.
   - Release-Bedingung vor dem Tag der Version 0.3.0: BL-157 (Prüfung mit Handbuch).
9. **Wortlaut von `docs/05-ausbau-stufe1-2.md` §M4p Nr. 4.4 (BL-160).** Der Satz folgt der Bedingung aus ADR-062 Nr. 13.4 und nennt den Fall, in dem v0.2.0 mit einem Fehler endete. Sonst ändert sich die Spec von M4p nicht.
10. **Mutationslauf.** Für die Dateimenge von M4q gibt es keine Baseline; es gilt `MUT_SCORE_MIN`. Abnahmetests, die das Paket bauen oder eine Vignette rendern, enden im Dateinamen auf `-build`; `MUT_TEST_EXCLUDE` nimmt sie aus. Die Abnahmetests von M4p laufen weiter je Mutant mit (Abschluss von ADR-062 Nr. 11.2): Zusammen brauchen sie rund 30 s je Durchlauf, und sie decken `R/design.R` ab.
11. **Live-Lauf von `backend_ellmer()` (BL-17).** Release-Bedingung nach M4q, vor dem Tag der Version 0.3.0: drei Aufrufe über OpenRouter mit `ellmer::chat_openrouter()`, Modell und Anbieter wie in der Aufzeichnung `tests/fixtures/api/llama.json` (ANK-94), ohne Ausweichen auf andere Anbieter; Protokoll außerhalb des Repos, kein neues Fixture.
12. **CI.** Die Workflows nutzen `actions/checkout@v5` und `JamesIves/github-pages-deploy-action@v4.9.0`; beide laufen auf Node 24 statt Node 20.
13. **ANK-95 (Abschluss von ADR-062 Nr. 10.3).** Die Nachrechnung außerhalb von R liegt jetzt für alle 59 Fälle vor (Betreiberunterlage vom 08.12.2026); alle Werte stimmen mit dem Anker überein.

## Konsequenzen

- `docs/05-ausbau-stufe1-2.md` erhält den Abschnitt M4q mit K-M4q-1 bis K-M4q-7 und den Wortlaut von §M4p Nr. 4.4 nach Nr. 9; Eintrag M4q in `orchestrator/milestones.json`; Nachträge in `ANKER-TODO.md` (ANK-96), `docs/gates-auswahl.md` (Abschnitt 7), `BACKLOG.md` (BL-163 neu) und im Projektblock von `AGENTS.md`.
- Lokal in `orchestrator/config.env`: `LINT_CMD` nach Nr. 6, `MUT_TEST_EXCLUDE` nach Nr. 10, vor dem Start `AUTONOMY_LEVEL=0`.
- Der Reviewer erhebt ANK-96 in der ACCEPTANCE-Phase; das Gate golden-adr verlangt dazu ein ADR im Diff des Meilensteins.
- Die Regel für `R/agreement.R` aus ADR-061 Nr. 11 gilt unverändert.
