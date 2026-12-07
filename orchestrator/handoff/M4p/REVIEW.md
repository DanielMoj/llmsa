# REVIEW — M4p, Runde 2

Rolle: Reviewer · Phase: `50-code-review` · Runde: 2 · Stand: 07.12.2026 · Gegenstand: Diff seit `plan/M4p` (Commit `35d8cec`) bis HEAD `874d60d` (Gates r2), darin das Rework `1b5983f` → `22b3480` · Gate-Fakten: `orchestrator/state/M4p/gates.json`, Runde 2, 07.12.2026 20:02, SHA `22b3480`. Es gibt keine `ARBITER.md` und keine `MUT-EQUIV.json`. Keine Git-Kommandos; den Diff habe ich ohne Git aus den Objekten unter `.git` gelesen (Prüflauf A).

Runde 1 steht in `REVIEW.md` von `1b5983f`. Was dort geprüft ist, gilt weiter. Seit Runde 1 ändern sich unter `R/` nur die Übergangswarnung in `R/report.R` (eine Zeile) und der Hilfetext in `R/design.R`; Tests, Abnahme, Anker, Daten und Konfiguration sind unverändert (Prüflauf A).

## Ergebnis

**Verdict PASS, blocking leer.**

- **Gates:** alle acht `pass`, `result = pass`. mutgate 94,47 bei verlangten 92,56 (Baseline 94,56); die Testzahlen gleichen Runde 1.
- **E6 erledigt, im Produkt.** `R/report.R:129–132` nennt in der Warnung `normalizePath(tmp, winslash = "/")`.
  - Der Builder hat das Produkt geändert statt der von mir vorgeschlagenen Testzeile. Der REWORK-Auftrag lässt blocking-Befunde nur am Produktcode zu („niemals an Tests“). Das ist richtig gelesen, und es ist die bessere Lösung: Warnung und Rückgabe nennen jetzt denselben kanonischen Pfad.
  - ADR-062 Nr. 9.1 deckt die Form („den zurückgegebenen Pfad oder sein Verzeichnis (wie zurückgegeben oder normalisiert, `/` als Trenner)“). K-M4p-7 und §M4p Nr. 7.4 bleiben erfüllt: genau eine Warnung, erst nach der Eingabeprüfung.
  - Prüflauf B: In drei `TMPDIR`-Varianten nennt die Warnung genau `dirname()` des Rückgabepfads. Die Varianten sind ein echtes Verzeichnis mit `/` am Ende, ein Symlink mit `/` wie unter macOS und ein Symlink mit Apostroph. Die unveränderten Dateien sind jeweils grün: Unit-Test 69, QA-E2E 67 und Abnahme K-M4p-7 38 Erwartungen.
  - macOS und Windows habe ich gelesen, nicht ausgeführt. rmarkdown 2.32 gibt `xfun::normalize_path()` des erzeugten Pfads zurück, also `normalizePath(…, winslash = "/")` der Datei (Unix) oder ihres Verzeichnisses (Windows). Das ist dieselbe Funktion wie in der Warnung. Den Beleg liefert die Prüfung auf drei Betriebssystemen nach DONE (BL-138).
- **E7 erledigt, im Text.** `R/design.R:41–43`, `man/msa_design.Rd:73–75` und `NEWS.md:15–20` sagen die Bytegleichheit mit v0.2.0 jetzt genau unter der Bedingung von ADR-062 Nr. 13.4 zu.
  - Prüflauf C: 4.000 Zufallsaufrufe gegen `msa_design()` aus v0.2.0. Alle 33.696 Prompts, die die Bedingung erfüllen, sind bytegleich, 12.237 davon aus Vorlagen mit weiteren Klammern. Abweichungen (149) gibt es nur, wenn die Bedingung verletzt ist.
  - Die drei Gegenbeispiele aus Runde 1 ergeben die Werte der Regel.
  - Die Rd-Datei gleicht einer Neuerzeugung mit roxygen2 (Prüflauf D). Der ausführbare Code von `R/design.R` ist unverändert (Prüflauf A).
- **E10 erledigt durch E6.** Der unveränderte QA-Test `tests/e2e/test-m4p-qa-e2e.R:314` ist unter symlinkiertem `TMPDIR` grün (Prüflauf B). Eine QA-Änderung ist nicht mehr nötig.
- **Offen, nonblocking:**
  - E8 und E9 (BL-158): Der REWORK-Auftrag erlaubt neue Tests nur bei rotem Mutationsgate, und der Builder hat das richtig gelesen.
  - E11 und E13 liegen beim Betreiber, E12 ist vertagt.
- **Neu, nonblocking:** E14. Der einzige neue Überlebende ist `R/report.R:130` (`winslash = "/"` → `""`). Er wirkt unter Linux gleich, unter Windows nicht. Kein Auftrag.
- **Backlog:**
  - Erledigt: BL-145, BL-154, BL-155 und BL-159.
  - Abgeschlossen sind die M4p-Teile von BL-102, BL-142 und BL-146.
  - Vermerke zu BL-138, BL-153, BL-158, BL-160, BL-161 und BL-162.

### An den Betreiber

1. **Prüfung auf drei Betriebssystemen nach DONE** (docs/05 §M4p Release-Bedingungen, BL-138), bevor M4q startet. Dort zeigt sich E6 unter macOS und Windows: `tests/testthat/test-report-output-file.R:46` vergleicht weiter roh, und das hält nur, weil Warnung und Rückgabe beide über `normalizePath(winslash = "/")` laufen (Prüflauf B). Unter Windows tötet derselbe Test den Überlebenden aus E14.
2. **Aufwand der Runde 2.** Das Rework war eine Codezeile und Text. Trotzdem lief der Gate-Lauf von 04:45 bis 20:02, rund 15,3 Stunden. Davon entfielen 51.276 s auf die Mutation (1.074 Mutanten, `gate-mutgate.log` Z. 1083). `MUT_REUSE_PATHS` umfasst `R` und `tests`.
3. **Weiter offen nach ADR-062 Nr. 16.3:**
   - Wortlaut von docs/05 §M4p Nr. 4.4 (E11, BL-160, mit einem Randfall aus Prüflauf C);
   - `prompt_hash` je Plattform (E13, BL-162);
   - BL-153 zusammen mit der fehlenden Vorlage (Nr. 12.1, 12.3);
   - Laufzeit der M4p-Abnahme je Mutant (Nr. 11.2, ACC-13);
   - Lücke von ANK-95 (Nr. 10.3).
4. **[INFRA] aus dem Rework** (M4p-R2-INFRA-TMPDIR, M4p-R2-INFRA-BUS):
   - Die Meldungen stammen aus der Builder-Umgebung. R selbst startet nicht mit einem Leerzeichen im Tempverzeichnis („'R_TempDir' contains space“), und die Busmeldung kommt vom Betriebssystem.
   - Die Gates sind davon nicht berührt, in meinen Läufen blieb stderr leer. Kein Handlungsbedarf.

### Ablauf

Mit PASS setzt der Orchestrator `done/M4p`; mit `MAX_MS=1` endet der Lauf danach. Laut docs/05 startet M4q erst nach grüner Prüfung auf drei Betriebssystemen.

## Gelesen

- **Rollen und Protokoll:** `AGENTS.md`, `CLAUDE.md`, `IMPLEMENTATION-RULES.md`, `contracts/PROTOCOLS.md`, `orchestrator/handoff/SCHEMA.md`, `orchestrator/LESSONS.md`; dazu die Prompts von `60-rework` r2 und `50-code-review` r2 unter `orchestrator/logs/`.
- **Spezifikation und ADRs:**
  - `docs/05-ausbau-stufe1-2.md` ganz, darin §M4p mit K-M4p-1 bis K-M4p-7, Nr. 1 bis 7, Dokumentation, Dateien und Release-Bedingungen;
  - ADR-062 ganz.
- **Handoff:**
  - eigene Dateien der Runde 1: `REVIEW.md` und `verdict-code.json`;
  - vom Builder: `REVIEW-INPUT.md` (79 Zeilen) und `REWORK-NOTES.md` (363 Zeilen);
  - `QA.md`;
  - `CRITERIA.json`: alle sieben Kriterien und die 14 Einträge unter `open`, per R ausgewertet;
  - aus `PLAN.md` (Runde 2) P-M4p-05 bis P-M4p-08 und die Nachweistabelle (Z. 455–484, 490–549);
  - den neuen Abschnitt in `PROGRESS.md` ganz: 122 Zeilen nach Z. 2 eingefügt, keine entfernt.
- **Gates:**
  - `gates.json` und alle acht `gate-*.log`. `gate-tests.log` habe ich in den Zusammenfassungen, Warnungen und stderr gelesen, `gate-mutgate.log` im Kopf, in den Überlebenden und im Ergebnis.
  - `reports/mutation/mutation.json` (mtime 20:02:24), `orchestrator/state/mut-baselines.json`, `orchestrator/state/mut-reuse.json` aus Runde 2 und aus `4822c0e` (Runde 1);
  - die CONFIG-Zeilen in `orchestrate.log`.
- **Produkt und Tests:**
  - `R/report.R`, `R/design.R`, `R/utils.R` ganz, `man/msa_design.Rd`, `NEWS.md` (Abschnitt der Entwicklungsversion);
  - `tests/testthat/test-report-output-file.R`, `tests/acceptance/test-m4p-7-report-output-file.R`, aus `setup-m0.R` den Helfer `acc_api_snapshot()`;
  - `rmarkdown::render()` 2.32 mit `abs_path()` und `normalize_path()`, `xfun::normalize_path()` 0.62, `tools::file_path_as_absolute()`;
  - die R-Hilfe zu `normalizePath()`, Argument `winslash`.
- **Backlog:** `BACKLOG.md`, BL-102, BL-138 und BL-142 bis BL-162.
- **Visuelle Artefakte:** `orchestrator/state/M4p/shots/` ist leer. Runde 2 ändert keine Grafik.

## Gates (Fakten)

`gates.json`: `result = pass`, Runde 2, Basis `35d8cec` (`plan/M4p`), SHA `22b3480` (Rework r2), R 4.6.1, pandoc 3.7.0.2.

| Gate | Ergebnis | Inhalt |
| --- | --- | --- |
| deps | pass | 32 Anforderungen erfüllt |
| lint | pass | `R CMD check --as-cran --no-manual` um 04:47: 1 NOTE (Entwicklungsversion 0.2.0.9000); Beispiele, Tests und Vignetten OK, keine Rückstände in `/tmp` |
| tests | pass | `tests/testthat` 9.202 bestanden, 0 Fehler, 1 Skip (vorbestehend); `tests/acceptance` 19.887, 8 Warnungen; `tests/simulation` 257; `tests/e2e` 1.104; `tests/fuzz` 10.758, 1 Warnung; zusammen 1.004 Tests (Z. 2986) |
| trace | pass | alle Kriterien wörtlich und beidseitig verknüpft |
| territory | pass | letzter Diff sauber (builder/60-rework, Runde 2, Basis `1b5983f`) |
| mutgate | pass | Score 94,47, verlangt 92,56, Baseline 94,56, Floor 80 (Z. 1264) |
| golden-adr | pass | keine Golden- oder Ankeränderung |
| mutfull | pass | nicht fällig in M4p |

- **Warnungen in tests**, dieselben neun wie in Runde 1 und alle erwartet:
  - zwei lme4-Warnungen in `m1b-4` (vorbestehend);
  - sechs Übergangswarnungen von `parse_choice()` an `test-m2-3-prompts-parser.R:57`;
  - eine Übergangswarnung von `parse_number()` in QA-M3d-FUZZ-1 (`test-m3d-qa-fuzz.R:22`).

  Die Übergangswarnungen sind nach ADR-062 Nr. 11.1 erwartet.
- **M4p-Abnahme:** `m4p-7-report-output-file` 38 Erwartungen grün (Z. 2551), die übrigen M4p-Dateien wie in Runde 1.
- **mutgate:**
  - unmutierter Vorlauf 350,6 s mit 782 Tests; Zeitlimit 1.754 s je Mutant.
  - Umfang, Testordner und `MUT_TEST_EXCLUDE` gleichen Runde 1 (Prüflauf F).
  - Die muttest-Zusammenfassung nennt „SCORE 94.7%“ mit anderem Nenner (Z. 1259).

## Rework des Builders

- **Geändert** (Prüflauf A):
  - `R/report.R`, eine Zeile mehr ab Z. 130;
  - Roxygen-Text in `R/design.R`, daraus `man/msa_design.Rd`;
  - `NEWS.md`, `PROGRESS.md`, `REVIEW-INPUT.md`;
  - neu ist `REWORK-NOTES.md`.

  Keine Testdatei, kein Anker, kein `DESCRIPTION` oder `NAMESPACE`. Die übrigen Dateien des Rework-Commits schreibt der Orchestrator.
- **REWORK-NOTES** antwortet auf E6 bis E13 einzeln. Nachgeprüft:
  - Der ausführbare Code von `R/design.R` ist unverändert (`parse(keep.source = FALSE)` identisch).
  - In `R/report.R` unterscheidet sich nur der Ausdruck `msa_report()`.
  - Die drei Gegenbeispiele ergeben die Regelwerte (Prüflauf C).
  - Die Symlink-Läufe zu E6 und E10 sind reproduziert (Prüflauf B).
  - Die Inventur „6 changed; 1 new; 0 removed“ stimmt mit meinem Diff überein.
- **Auslegung des REWORK-Auftrags durch den Builder:**
  - Blocking-Befunde behebt er nur am Produkt.
  - Neue Tests schreibt er nur bei rotem mutgate oder mutfull.
  - Beides steht wörtlich im Auftrag.
  - Folge: Mein Vorschlag aus Runde 1 für E6 (Testzeile) war im Rework nicht umsetzbar, die Empfehlungen zu E7 (Unit-Test), E8 und E9 ebenfalls nicht. Das ist kein Mangel des Builders.

## Einwände (Runde 2)

- [E6] (minor) `PLAN.md` (Runde 2) Z. 469–470, P-M4p-06; ADR-062 Nr. 9.1; docs/05 §M4p Release-Bedingungen; BL-138 — **Befund:** **Erledigt** in Runde 2, im Produkt. `R/report.R:129–132` nennt den angelegten Ordner normalisiert, mit `/` als Trenner. Unter Linux ist das in drei `TMPDIR`-Varianten belegt (Prüflauf B). Unit-Test, QA-Test und Abnahme sind unverändert grün; die Warnung nennt genau `dirname()` des Rückgabepfads. — **Vorschlag:** keiner. Den Beleg für macOS und Windows liefert die Prüfung auf drei Betriebssystemen nach DONE (Betreiber, BL-138).
- [E7] (minor) ADR-062 Nr. 13.4 (Z. 172, 175); docs/05 §M4p Dokumentation — **Befund:** **Erledigt** in Runde 2. `?msa_design` und `NEWS.md` sagen die Bytegleichheit jetzt nur zu, wenn Feldwerte und Spaltennamen frei von geschweiften Klammern sind und keine Ersetzungsstelle in weiteren Klammern steht. Prüflauf C findet unter dieser Bedingung keine Abweichung von v0.2.0. Das Rd gleicht roxygen (Prüflauf D). — **Vorschlag:** keiner. Der in Runde 1 empfohlene Unit-Test mit `"{a}x}"` bleibt freiwillig.
- [E8] (minor) `PLAN.md` Z. 541–543; Auftrag Code-Review (Momentaufnahme der eigenen Ausgabe kennzeichnen); BL-158 Nr. 1 — **Befund:** unverändert seit Runde 1. Die Testdateien sind bytegleich. Drei Stellen prüfen exakte eigene Meldungstexte ohne Kennzeichnung:
  - `tests/testthat/test-parser-transitions.R:40–41` und `:83–84`;
  - `tests/testthat/test-design-placeholders.R:14–16`.

  Der Builder ordnet sie in `REWORK-NOTES.md` als „Own-output contracts“ ein. Der REWORK-Auftrag verbot den Kommentar im Test. — **Vorschlag:** wie Runde 1, beim nächsten Eingriff in diese Dateien (BL-158).
- [E9] (minor) Gate mutgate (pass, `gate-mutgate.log` M4p r2 Z. 1089–1091, 1137–1142, 1194–1196, 1203–1205); ADR-035 Nr. 1; BL-158 Nr. 2 — **Befund:** unverändert seit Runde 1, je Mutant gleich (Prüflauf E). Fünf nicht äquivalente Überlebende in neuem Code, die Zeilen in `R/report.R` sind um eins verschoben:
  - `R/design.R:85`, `R/parse.R:86`, `R/parse.R:181` und `R/report.R:132` mit „FALSE → TRUE“ (`call.`);
  - `R/report.R:129` mit „<non-empty string> → ""“.

  Laut REWORK-NOTES haben alle vier Übergangswarnungen `conditionCall() == NULL`; das ist eine Beobachtung, kein Test. — **Vorschlag:** wie Runde 1. `expect_null(conditionCall(w))` und den Anfang der Warnung zu `output_file` prüfen, gekennzeichnet als eigene Ausgabe; beim nächsten Eingriff (BL-158).
- [E10] (minor) [QA-PENDING] `tests/e2e/test-m4p-qa-e2e.R:314`; P-M4p-06; BL-159 — **Befund:** **Erledigt** durch E6. Die unveränderte rohe Pfadprüfung hält jetzt, weil die Warnung denselben normalisierten Ordner nennt wie die Rückgabe. Unter symlinkiertem `TMPDIR` mit `/` sind alle 67 Erwartungen grün (Prüflauf B). Der Test läuft nur im Linux-Gate, weil `tests/e2e` in `.Rbuildignore` steht. — **Vorschlag:** keiner, keine QA-Änderung nötig.
- [E11] (minor) docs/05 §M4p Nr. 4.4 Z. 56; ADR-062 Nr. 13.4 und 16.3; BL-160 — **Befund:** unverändert. Der Wortlaut der Spec nennt als Änderung nur Feldwerte mit `{spalte}`. Hilfe und NEWS folgen jetzt der richtigen Bedingung aus ADR-062 Nr. 13.4.
  - Dazu ein Randfall aus Prüflauf C ohne Befund: Bei einem leeren Spaltennamen endet v0.2.0 mit einem Fehler.
  - M4p ersetzt dort `{}` nach ADR-062 Nr. 13.1. Eine Gleichheitsaussage setzt einen Prompt von v0.2.0 voraus.

  — **Vorschlag:** Betreiber ergänzt Nr. 4.4 wie in Runde 1 vorgeschlagen (BL-160).
- [E12] (minor) Prüflauf D; docs/05 §M4p „Dateien“ („`man/` (aus roxygen)“); BL-161 — **Befund:** unverändert. `man/llmsa-package.Rd` weicht als einzige Rd-Datei von einer Neuerzeugung ab; vorbestehend. Der Builder hat richtig nur `man/msa_design.Rd` übernommen. — **Vorschlag:** wie Runde 1 (BL-161).
- [E13] (minor) PLAN-REVIEW M4p Runde 2, „An den Betreiber“ Nr. 4; `R/run.R:106`, `R/utils.R:9`; BL-162 — **Befund:** unverändert; `R/run.R` und `R/utils.R` sind seit Runde 1 blobgleich. — **Vorschlag:** Betreiber entscheidet mit ADR (BL-162).
- [E14] (minor) Gate mutgate (pass, `gate-mutgate.log` M4p r2 Z. 1197–1199, 1264); `reports/mutation/mutation.json`; ADR-035 Nr. 1 — **Befund:** Der einzige neue Überlebende der Runde ist `R/report.R:130`, Spalte 43, „<non-empty string> → ""“ (`winslash = "/"` → `winslash = ""`). Er kostet den Score 0,09 Punkte.
  - Unter Linux ist er wirkungsgleich, denn `?normalizePath` sagt zu `winslash`: „ignored elsewhere“. `normalizePath(".", winslash = "")` läuft dort ohne Fehler (Prüflauf E).
  - Unter Windows ist er nicht äquivalent („Must be one of c("/", "\\")“). `msa_report()` ohne `output_file` endete dann mit einem Fehler, und `test-report-output-file.R` würde in der CI unter Windows rot. Gelesen, nicht unter Windows ausgeführt.
  - Unter Linux kann ihn kein Verhaltenstest töten. Ein Äquivalenzantrag wäre nicht zu genehmigen, weil das Paket Windows unterstützt.

  — **Vorschlag:** keiner. Die Prüfung auf drei Betriebssystemen deckt ihn ab.

## Prüfung nach Gesichtspunkten (Runde 2)

### Spec- und Vertragstreue

- **K-M4p-7:**
  - Vorgabe, Ablageort, Rückgabe und Warnungszahl sind unverändert.
  - Die Warnung nennt weiter `output_file`, den Ablageort und die Übergangsfrist; neu ist der Ort in normalisierter Form (ADR-062 Nr. 9.1).
  - Sie entsteht weiter erst nach Eingabe-, Paket-, pandoc- und Vorlagenprüfung (§M4p Nr. 7.4).
  - Ausdrückliches `NULL` warnt nicht (ADR-062 Nr. 14.1).
  - Belegt durch das Gate und Prüflauf B.
- **K-M4p-4 (Dokumentation):** `?msa_design` und NEWS stimmen jetzt mit ADR-062 Nr. 13.4 und docs/05 §M4p Dokumentation überein (Prüflauf C, D). Die Ersetzung selbst ist unverändert.
- **K-M4p-1 bis K-M4p-3, K-M4p-5, K-M4p-6:** Die Produktdateien sind seit Runde 1 blobgleich, die Prüfung aus Runde 1 gilt.
- **Dateien:** Unter `R/` sind seit `plan/M4p` weiter nur die sechs erlaubten Dateien geändert.

### API-Diff

Keine Änderung in Runde 2. `NAMESPACE` und die Signaturen gleichen Runde 1; ANK-02 und m0-api-snapshot sind grün.

### Entkernte Tests

Keine. In Runde 2 ist keine Testdatei geändert oder neu.

### Gelockerte Konfiguration

Keine (Prüflauf A und F). Unverändert sind:
- `.Rbuildignore`, `DESCRIPTION`, `NAMESPACE`, `tests/testthat.R` und der CI-Workflow;
- alle 337 Dateien unter `tests/acceptance`, `tests/simulation`, `tests/fixtures`, `reference/anchors`, `inst` und `docs`;
- Umfang und Ausschlüsse von mutgate.

### Harte Erwartungswerte

In Runde 2 gibt es keine neuen Tests. Die Gegenbeispiele hat der Builder nur in einer Probe geprüft, mit Erwartungen aus der Regel.

### Erfundene Daten

Keine.

### Golden und Anker

Keine Änderung (Gate golden-adr).

### Sichtbare Defekte

Keine neuen.
- Die Hilfe gibt den neuen Satz lesbar aus, die Klammern stehen als `{ or }` (Prüflauf D).
- Die Warnung zeigt unter Linux einen aufgelösten Pfad ohne doppelten Schrägstrich (Prüflauf B), unter Windows einen Pfad mit `/`. Das lässt ADR-062 Nr. 9.1 zu.

## Mutation und MUT-EQUIV

- **mutgate** ist grün mit 94,47 bei verlangten 92,56. Die Baseline in `mut-baselines.json` bleibt 94,56. **mutfull** ist in M4p nicht fällig.
- Es gibt keine `MUT-EQUIV.json`, daher schreibe ich keine `MUT-EQUIV-APPROVED.json`.
- **Bericht** (Prüflauf E): 1.074 Mutanten. Score nach der Gate-Formel (Killed + Timeout) / (Killed + Timeout + Survived + NoCoverage) = 973 / 1.030 = 94,47 %.

  | Datei | Killed | Timeout | Survived | RuntimeError |
  | --- | ---: | ---: | ---: | ---: |
  | `R/design.R` | 107 | 0 | 4 | 1 |
  | `R/grr.R` | 242 | 0 | 6 | 15 |
  | `R/parse.R` | 193 | 3 | 24 | 1 |
  | `R/report.R` | 89 | 0 | 12 | 10 |
  | `R/spc.R` | 230 | 0 | 6 | 13 |
  | `R/utils.R` | 109 | 0 | 5 | 4 |

- **Gegenüber Runde 1:**
  - Die 56 Überlebenden aus Runde 1 überleben je Datei, Zeile und Mutator wieder; in `R/report.R` sind die Zeilen ab Z. 130 um eins verschoben.
  - Neu ist allein `R/report.R:130` (E14).
  - NoCoverage 0. Die Timeouts sind dieselben drei im Wortvergleich von `parse_choice()`.
- **Einordnung der 57 Überlebenden**, wie Runde 1 und ohne Approval:
  - 5 nicht äquivalent (E9);
  - 1 nur unter Windows nicht äquivalent (E14);
  - 1 ohne Vertragswirkung (`R/report.R:121`, Präfix von `tempfile()`);
  - 13 äquivalent: `R/design.R:97`, `R/grr.R:202`, `R/report.R:122` zweimal, `:123` zweimal, `:125`, `R/parse.R:94`, `:95`, `:106`, `:119`, `:120` und `R/utils.R:46`;
  - 37 vorbestehend auf unverändertem Code.

## QA

- QA lief in M4p einmal (Runde 1) und meldet keinen roten Befund.
- Die QA-Tests sind im Gate r2 grün: e2e 1.104 und fuzz 10.758 Erwartungen, darunter `m4p-qa-e2e` und `m4p-qa-fuzz`.
- Es gibt keinen reproduzierenden roten QA-Test. E10 ist durch E6 erledigt.

## Eigene Prüfläufe

Alle Proben lagen unter `orchestrator/handoff/M4p/.probe-review-r2/` und sind gelöscht, ebenso die Verzeichnisse und Symlinks unter `/tmp`. Paketstand jeweils über `pkgload::load_all()` aus dem Arbeitsbaum.

**A. Diff ohne Git.**
- Eigener Leser für lose und gepackte Objekte unter `.git` (zlib, Pack-Index v2, OFS- und REF-Deltas, SHA-1 je Objekt geprüft).
- Erste Eltern ab HEAD: `874d60d` (Gates r2) ← `22b3480` (Rework r2) ← `1b5983f` (Review r1) ← `4822c0e` (Gates r1 nach QA) ← `2d42d5c` (QA r1) ← `88d128e` (Gates r1 vor QA) ← `a64d0c8` (Build r1) ← `35d8cec` (`plan/M4p`, Tag-Objekt `4db381b`).
- Rework `1b5983f` → `22b3480`:
  - vom Builder geändert: `R/report.R`, `R/design.R`, `man/msa_design.Rd`, `NEWS.md`, `PROGRESS.md`, `REVIEW-INPUT.md`;
  - neu: `REWORK-NOTES.md`;
  - übrige Dateien vom Orchestrator: `current-phase`, `rework-r2.done`, `round`, `territory-ok`, `summary.json`, `STATUS.md`.
- Gates r2 `22b3480` → `874d60d`: nur Zustandsdateien und Gate-Logs.
- `parse(keep.source = FALSE)`: `R/design.R` vorher und nachher identisch. In `R/report.R` unterscheidet sich nur der erste Ausdruck (`msa_report()`).
- Seit `plan/M4p` unverändert:
  - `.Rbuildignore`, `DESCRIPTION`, `NAMESPACE`, `tests/testthat.R`, `.github/workflows/R-CMD-check.yaml`;
  - 337 von 337 Dateien unter den geschützten Pfaden;
  - keine Datei entfernt.
- Arbeitsbaum gleich HEAD, mit drei Ausnahmen:
  - `STATUS.md` und `orchestrator/state/summary.json` (Orchestrator);
  - zwei M3d-QA-Dateien, die sich nur in CRLF unterscheiden.

**B. E6 unter drei `TMPDIR`-Varianten.**
- Je ein Kindprozess über `system2(env = "TMPDIR=…")`:
  - `/tmp/m4p-cr2-real/` (echtes Verzeichnis mit `/`);
  - `/tmp/m4p-cr2-link/` (Symlink mit `/`);
  - `/tmp/m4p-cr2-q'link/` (Symlink mit Apostroph und `/`).
- `msa_report(grr)` ohne `output_file` ergab in allen drei Varianten genau eine Warnung. Der Ordner zwischen den Apostrophen ist identisch mit `dirname()` der Rückgabe und liegt unter dem normalisierten `tempdir()`.
- Beispiel Symlink: `tempdir()` ist `/tmp/m4p-cr2-link//Rtmp3rGMQW`. Warnung und Rückgabe nennen `/tmp/m4p-cr2-real/Rtmp3rGMQW/llmsa_report_27bccb18f9ba35`.
- Unverändert ausgeführt, je Variante 0 fehlgeschlagen, 0 Fehler, 0 Warnungen, stderr leer:

  | Datei | Blöcke | Erwartungen |
  | --- | ---: | ---: |
  | `tests/testthat/test-report-output-file.R` | 3 | 69 |
  | `tests/e2e/test-m4p-qa-e2e.R` | 3 | 67 |
  | `tests/acceptance`, Filter `^m4p-7-` | 5 | 38 |

- **Gelesen (macOS, Windows):**
  - `rmarkdown::render()` 2.32 gibt `invisible(output_file)` nach `output_file <- abs_path(output_file)` zurück.
  - `abs_path()` ruft `xfun::normalize_path(x, resolve_symlink = FALSE)` (0.62). Für eine reguläre Datei heißt das unter Unix `normalizePath(x, winslash = "/")`, unter Windows `normalizePath(dirname(x), winslash = "/")` plus Dateiname.
  - Das Verzeichnis der Rückgabe ist damit auf allen drei Systemen `normalizePath(<Ordner>, winslash = "/")`, wie in der Warnung.

**C. E7 gegen v0.2.0.**
- `R/design.R` und `R/utils.R` aus `plan/M4p`; ihre SHA-256 gleichen ANK-35.
- Beide per `sys.source()` in eine Umgebung unter dem Paketnamensraum geladen.
- Eingaben: 4.000 Aufrufe mit je fünf Vorlagen und drei Items, Seed 20261207.
  - Spaltennamen auch außerhalb der Grammatik, darunter `gene symbol`, `1st`, `a-b`, `_x`, `x$`, `a\b`, `(p)`, `中`, `Größe` und `""`.
  - Feldwerte als Zeichen, Zahl, ganze Zahl, Logik und Faktor, mit Backslash, `$`, Zeilenumbruch und Spaltennamen als Wert; je Spalte mit 5 % Wahrscheinlichkeit ein `NA`.
  - In den Vorlagen Ersetzungsstellen, unbekannte Platzhalter, einzelne `{` und `}`, `{}`, ein JSON-Objekt, `{{spalte}}` und `{a{spalte}b}`; in 3 % der Aufrufe eine fehlende Vorlage.
- Die Bedingung aus ADR-062 Nr. 13.4 habe ich zeichenweise und unabhängig von `R/utils.R` umgesetzt. Ein Prompt erfüllt sie, wenn Feldwerte und Spaltennamen keine Klammer enthalten und bei keiner Ersetzungsstelle die nächste fremde Klammer davor ein `{` und die nächste fremde Klammer danach ein `}` ist. Fremd heißt: nicht Teil einer Ersetzungsstelle.
- **Ergebnis:**
  - 33.696 Prompts erfüllen die Bedingung, alle bytegleich mit v0.2.0. Darunter sind 760 `NA` und 12.237 Prompts aus Vorlagen mit weiteren Klammern.
  - Von 23.919 Prompts, die die Bedingung verletzen, weichen 149 ab.
  - In 159 Aufrufen endet v0.2.0 mit „invalid 'replacement' argument“, alle mit einer Spalte namens `""` (`fields[[""]]` ist `NULL`). Diese Aufrufe zählen oben nicht mit. M4p ersetzt dort `{}` nach ADR-062 Nr. 13.1. Kein Befund, Hinweis in BL-160.
- **Gegenbeispiele aus Runde 1**, M4p jeweils gleich dem Wert der Regel:

  | Vorlage | M4p | v0.2.0 |
  | --- | --- | --- |
  | `"{a}x}"` | `"{x}"` | `"SECRET"` |
  | `"{x{a}"` | `"{x}"` | `"SECRET"` |
  | `"Classify {text}}."` | `"Classify {ref}."` | `"Classify Pathogenic."` |

**D. roxygen.**
- Neuerzeugung von `rd` und `namespace` mit roxygen2 8.1.1 in einer Kopie.
- `man/msa_design.Rd` ist bytegleich, `NAMESPACE` unverändert. Einzige abweichende Rd-Datei ist `man/llmsa-package.Rd` (E12).
- `tools::checkRd()` meldet nichts. `tools::Rd2txt()` zeigt den neuen Satz mit „contain no braces ({ or })“.

**E. Mutationsbericht.**
- `reports/mutation/mutation.json` je Datei, Zeile, Spalte und Status ausgewertet (Tabelle im Abschnitt Mutation).
- Die Überlebenden aus `mut-reuse.json` von `4822c0e` (Runde 1) habe ich mit denen der Runde 2 je Datei, Zeile und Mutator verglichen, mit der Verschiebung in `R/report.R` ab Z. 130. Sie sind gleich bis auf `R/report.R:130`.
- `?normalizePath` zu `winslash`: „the separator to be used on Windows – ignored elsewhere. Must be one of c("/", "\\")“. Unter Linux liefert `normalizePath(".", winslash = "")` den Pfad ohne Fehler.

**F. Gate-Logs gegen Runde 1.**
- Kopfzeile von `gate-mutgate.log` aus `4822c0e` gegen Runde 2: Umfang, Testordner und ausgelassene Dateien nach `MUT_TEST_EXCLUDE` sind gleich.
- Der unmutierte Vorlauf hat in beiden Runden 782 Tests.
- tests-Gate: dieselben Zahlen je Ordner und dieselben Warnungsstellen wie in Runde 1.

## Backlog

- **Erledigt** (Vermerk „M4p REVIEW r2“):
  - BL-145: unbekannte Regelnamen und `n_baseline`;
  - BL-154: die Baseline besteht und greift;
  - BL-155: Zufallsstrom von `msa_design()`;
  - BL-159: durch E6.
- **Abgeschlossene M4p-Teile:**
  - BL-102: GRR-Anteil;
  - BL-142: Nr. 1 für `R/parse.R` und Nr. 2;
  - BL-146: Nr. 1 für `R/spc.R` und `R/report.R`.

  Der Rest bleibt wie zugeordnet.
- **Vermerke:**
  - BL-138: E6 nur unter Linux belegt;
  - BL-153: unverändert beim Betreiber, 760 `NA`-Prompts bytegleich mit v0.2.0 (Prüflauf C);
  - BL-158: Stand Runde 2, Zeilen und E14;
  - BL-160: Hilfe und NEWS berichtigt, Randfall leerer Spaltenname;
  - BL-161 und BL-162: unverändert.
- Keine neuen Einträge; E14 braucht keine Maßnahme.
