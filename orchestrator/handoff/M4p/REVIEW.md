# REVIEW — M4p, Runde 1

Rolle: Reviewer · Phase: `50-code-review` · Runde: 1 · Stand: 07.12.2026 · Gegenstand: Diff seit `plan/M4p` (Commit `35d8cec`) bis zum Gate-Stand `2d42d5c` (BUILD r1 und QA r1), Gates vom 07.12.2026, 03:58. Es gibt keine `ARBITER.md` und keine `MUT-EQUIV.json`. Keine Git-Kommandos; den Diff habe ich ohne Git aus den Objekten unter `.git` gelesen (Prüflauf A).

## Ergebnis

**Verdict REWORK.** Alle Gates sind grün (`gates.result = pass`), aber zwei Befunde sind blocking (E6, E7). Beide sind klein und verlangen keine Logikänderung unter `R/`: eine Testzeile, ein Hilfesatz und ein NEWS-Satz.

- **E6 (blocking):** `tests/testthat/test-report-output-file.R:46` sucht den Rückgabepfad von `msa_report()` wörtlich im Warnungstext.
  - Die Warnung nennt das Verzeichnis aus `tempfile()`, also in der Schreibweise von `tempdir()`. `rmarkdown::render()` gibt dagegen einen normalisierten Pfad zurück.
  - Unter macOS (`TMPDIR` mit Schrägstrich am Ende unter dem Symlink `/var` → `/private/var`) und Windows (`\` und kurze Namen in `tempdir()`, `/` im Rückgabepfad, BL-149) passen beide Schreibweisen nicht zusammen, und der Test schlägt fehl. Unter Linux mit symlinkiertem `TMPDIR` habe ich das reproduziert (Prüflauf B).
  - Damit wird die Prüfung auf drei Betriebssystemen nach DONE rot (docs/05 §M4p Release-Bedingungen, BL-138). P-M4p-06 sagt ausdrücklich: „Pfade mit `normalizePath(winslash = "/")` vergleichen, keine feste Tempverzeichnis-Schreibweise voraussetzen.“
  - Das Produkt ist richtig.
- **E7 (blocking):** `?msa_design` und `NEWS.md` versprechen Bytegleichheit mit v0.2.0 unter einer weiteren Bedingung, als ADR-062 Nr. 13.4 zulässt. Fundstellen: `R/design.R:41–44`, `man/msa_design.Rd:73–76`, `NEWS.md:14–18`.
  - Ausgenommen sind dort nur Feldwerte, die `{column}` enthalten. Das ADR verlangt die Ausnahme für alle Feldwerte mit geschweiften Klammern.
  - Drei Gegenbeispiele mit einer einzelnen Klammer im Feldwert ergeben in v0.2.0 und in M4p verschiedene Prompts (Prüflauf F).
  - Das Produkt folgt K-M4p-4; falsch ist nur der Text. REVIEW-INPUT sagt zu E4: „Hilfe/NEWS folgen ADR-062 Nr. 13.4.“ Das trifft nicht zu.
- **Sonst trägt die Umsetzung.** K-M4p-1 bis K-M4p-7 sind spec- und ADR-treu, alle sieben Abnahmedateien sind im Gate grün.
  - Differenzläufe ohne Abweichung: 200.000 Zahlentexte in allen drei Stufen (Prüflauf C); 15.000 Pläne mit 60.035 Prompts für Ersetzung, Diagnose und Warnungszahl (Prüflauf D).
  - Die sechs geänderten Rd-Dateien und `NAMESPACE` gleichen einer Neuerzeugung mit roxygen2 (Prüflauf E).
  - Abnahmetests, Anker, `inst/`, `DESCRIPTION`, `NAMESPACE`, Spezifikation und Konfiguration sind unverändert (Prüflauf A).
- **minor:** E8 (exakte Meldungstexte ohne Kennzeichnung als eigene Ausgabe), E9 (fünf nicht äquivalente Überlebende in neuem Code bei grünem mutgate), E12 (`man/llmsa-package.Rd`, vorbestehend).
- **[QA-PENDING]:** E10, dieselbe Pfadprüfung in `tests/e2e/test-m4p-qa-e2e.R:314`.
- **An den Betreiber:** E11 (Wortlaut von docs/05 §M4p Nr. 4.4) und E13 (`prompt_hash` je Plattform, vorbestehend).
- **Backlog aus BUILD:** Umgesetzt und geprüft sind BL-142 Nr. 1 (Teil `R/parse.R`) und Nr. 2, BL-145, BL-146 Nr. 1 (Teile `R/spc.R` und `R/report.R`), BL-155 und der GRR-Anteil von BL-102. Abschluss mit der Abnahme von M4p; Vermerke in `BACKLOG.md`.

### An den Betreiber

1. **Aufwand der Runde 2.**
   - `MUT_REUSE_PATHS` umfasst `R` und `tests`. Schon die Testkorrektur aus E6 löst deshalb einen vollen Mutationslauf aus. In Runde 1 dauerte er 52.901 s, rund 14,7 Stunden (`gate-mutgate.log` Z. 1082); der Testlauf ohne Mutation dauerte 350 s.
   - Seit diesem Lauf gibt es eine Baseline für die sechs Dateien: `orchestrator/state/mut-baselines.json`, 94,56. Mit `MUT_RATCHET_TOL=2` verlangt mutgate in Runde 2 mindestens 92,56.
2. **E11, Wortlaut von docs/05 §M4p Nr. 4.4 (nonblocking).** Ergänzt den Hinweis aus PLAN-REVIEW Runde 2 Nr. 1.
   - Nr. 4.4 sagt: „Die Änderung betrifft nur Feldwerte, die selbst eine Zeichenfolge `{spalte}` enthalten“. Betroffen sind auch Feldwerte mit einer einzelnen Klammer, etwa `a = "{"` in der Vorlage `"{a}x}"` (Prüflauf F).
   - Kein Widerspruch der Anforderungen, daher kein ESCALATE. ADR-062 Nr. 13.4 nennt die richtige Bedingung („Feldwerte und Spaltennamen frei von geschweiften Klammern“), und K-M4p-4 regelt das Verhalten.
   - Vorschlag für die Spec: „Die Änderung kann nur Prompts betreffen, deren Feldwerte oder Spaltennamen geschweifte Klammern enthalten oder deren Vorlage eine Ersetzungsstelle in weiteren Klammern hat (ADR-062 Nr. 13.4).“
3. **E13, `prompt_hash` je Plattform** (aus PLAN-REVIEW Runde 2, Nr. 4). Jetzt als Backlog-Eintrag geführt. Eine Änderung der Hash-Bedeutung braucht ein ADR.
4. **Weiter offen nach ADR-062 Nr. 16.3:**
   - BL-153 zusammen mit der fehlenden Vorlage (Nr. 12.1, 12.3); der Bestand ist durch Unit-Tests gesichert.
   - Laufzeit der M4p-Abnahme je Mutant (Nr. 11.2, ACC-13).
   - Lücke von ANK-95 (Nr. 10.3).
5. **[INFRA] aus BUILD.** Die Socket-Fehler in der Builder-Umgebung (M3d-BUILD-INFRA-01) traten im Gate nicht auf: `test-m3d-3` 194 und `test-m3d-6` 52 Erwartungen grün, e2e grün. Kein Handlungsbedarf.
6. **Nach DONE.** Die Prüfung auf drei Betriebssystemen (BL-138) setzt die Korrektur aus E6 voraus. E10 läuft nicht in `R CMD check`, weil `tests/e2e` in `.Rbuildignore` steht.

### Ablauf

- Mit REWORK beginnt BUILD Runde 2 (REWORK ≤ 5). Der Builder behebt E6 und E7.
- E8 und E9 empfehle ich in derselben Runde, weil der Mutationslauf ohnehin voll läuft und beide nur Tests betreffen.
- QA kann E10 in seiner Runde 2 beheben.
- Das Code-Review Runde 2 prüft E6 bis E9 und den Diff gegenüber dieser Runde.

## Gelesen

- **Rollen und Protokoll:** `AGENTS.md`, `CLAUDE.md`, `IMPLEMENTATION-RULES.md`, `contracts/PROTOCOLS.md`, `orchestrator/handoff/SCHEMA.md`, `orchestrator/LESSONS.md`.
- **Spezifikation und ADRs:**
  - `docs/05-ausbau-stufe1-2.md` §M4p: K-M4p-1 bis K-M4p-7, Nr. 1 bis 7, Dokumentation, Dateien, Backlog, Release-Bedingungen.
  - ADR-061 und ADR-062 vollständig.
- **Handoff:** `CRITERIA.json`, `PLAN.md` (Runde 2), `PLAN-UPDATE.md`, `PLAN-REVIEW.md` (Runde 2), `REVIEW-INPUT.md`, `QA.md`. Den neuen Abschnitt in `PROGRESS.md` (438 Zeilen vorangestellt, keine entfernt) habe ich nur im Umfang geprüft.
- **Gates:** `orchestrator/state/M4p/gates.json`, alle `gate-*.log`, `reports/mutation/mutation.json`, `orchestrator/state/mut-baselines.json`.
- **Produkt:**
  - `R/parse.R`, `R/utils.R`, `R/design.R`, `R/spc.R`, `R/report.R` vollständig; in `R/grr.R` `msa_boot()` und die Hilfe.
  - Die sechs geänderten Rd-Dateien, `NEWS.md`, `vignettes/llmsa.Rmd`.
  - Aufrufstellen in `R/acmg.R` und `README.md`.
- **Tests:**
  - Alle sieben neuen und sechs geänderten Dateien unter `tests/testthat/`.
  - `tests/acceptance/test-m4p-7-report-output-file.R` und `tests/acceptance/setup-m4p.R` (Mini-Referenz).
  - QA-Tests an den Fundstellen.
- **Sonst:** `.Rbuildignore`, `.github/workflows/R-CMD-check.yaml` (Matrix ubuntu-24.04, windows-latest, macos-latest), `BACKLOG.md` (BL-102, BL-138, BL-141 bis BL-157).
- **Visuelle Artefakte:** `orchestrator/state/M4p/shots/` ist leer. Die Plots prüfen Unit-Tests (Regelkarte mit `NA`), die Vignetten baut das lint-Gate.

## Gates (Fakten)

`gates.json`: `result = pass`, Basis `35d8cec` (`plan/M4p`), Stand `2d42d5c`, R 4.6.1, pandoc 3.7.0.2.

| Gate | Ergebnis | Inhalt |
| --- | --- | --- |
| deps | pass | 32 Anforderungen erfüllt |
| lint | pass | `R CMD check --as-cran --no-manual`: 1 NOTE (Entwicklungsversion 0.2.0.9000); Tests und Vignetten OK, keine Rückstände in `/tmp` |
| tests | pass | `tests/testthat` 9.202 bestanden, 0 Fehler, 1 Skip (vorbestehend); `tests/acceptance` 19.887 bestanden, 0 Fehler, 8 Warnungen; `tests/simulation` 257; `tests/e2e` 1.104; `tests/fuzz` 10.758 mit 1 Warnung |
| trace | pass | alle Kriterien wörtlich und beidseitig verknüpft |
| territory | pass | letzter Diff sauber (qa/45-qa, Runde 1) |
| mutgate | pass | Score 94,56, verlangt 80, Baseline 94,56 |
| golden-adr | pass | keine Golden- oder Ankeränderung |
| mutfull | pass | nicht fällig in M4p |

- **Warnungen in tests:**
  - 2 lme4-Warnungen in `m1b-4` (vorbestehend).
  - 6 Übergangswarnungen von `parse_choice()` an `test-m2-3-prompts-parser.R:57` und 1 von `parse_number()` in QA-M3d-FUZZ-1 (`test-m3d-qa-fuzz.R:22`). Beide sind nach ADR-062 Nr. 11.1 erwartet.
- **M4p-Abnahme**, alle grün:

  | Datei | Erwartungen |
  | --- | ---: |
  | m4p-1 | 286 |
  | m4p-2 | 128 |
  | m4p-3 | 78 |
  | m4p-4 | 39 |
  | m4p-5 | 106 |
  | m4p-6 | 132 |
  | m4p-7 | 38 |
  | m0-api-snapshot | 259 |

- **QA:** `m4p-qa-e2e` 67 und `m4p-qa-fuzz` 5.003 Erwartungen grün.
- **Mutationsbericht:** 1.073 Mutanten über die sechs Dateien, ganz mutiert.
  - 970 Killed, 3 Timeout, 56 Survived, 44 RuntimeError, 0 NoCoverage.
  - Score nach der Gate-Formel (Killed + Timeout) / (Killed + Timeout + Survived + NoCoverage) = 973 / 1.029 = 94,56 %.
  - Das Log nennt mit anderem Nenner 94,8 %.

## Eigene Prüfläufe

Alle Proben lagen unter `orchestrator/handoff/M4p/.probe-review-r1/` und sind gelöscht. Paketstand jeweils über `pkgload::load_all()` aus dem Arbeitsbaum. Bis auf `STATUS.md` und `orchestrator/state/summary.json` gleicht der Arbeitsbaum HEAD (Prüflauf A).

**A. Diff ohne Git.**
- Eigener Leser für lose und gepackte Objekte unter `.git` (zlib, Pack-Index, Deltas). Tag `plan/M4p` → Commit `35d8cec`; Phasen-Commits bis HEAD `4822c0e`.
- Geändert:
  - die sechs Dateien unter `R/`;
  - `man/` mit `msa_boot`, `msa_control_chart`, `msa_design`, `msa_grr`, `msa_report` und `parsers`;
  - `NEWS.md`, `PROGRESS.md`, `vignettes/llmsa.Rmd`;
  - sechs Unit-Tests (`test-control-chart.R`, `test-grr-rework.R`, `test-parser-properties.R`, `test-parsers.R`, `test-report-control-chart.R`, `test-seed-provenance.R`).
- Neu:
  - sieben Unit-Tests: `test-parser-transitions.R`, `test-design-placeholders.R`, `test-design-contracts.R`, `test-utils-contracts.R`, `test-boot-rng.R`, `test-control-chart-input.R`, `test-report-output-file.R`;
  - die QA-Tests `tests/e2e/test-m4p-qa-e2e.R` und `tests/fuzz/test-m4p-qa-fuzz.R`;
  - Handoff- und Zustandsdateien.
- Unverändert: `tests/acceptance/`, `reference/anchors/`, `inst/`, `DESCRIPTION`, `NAMESPACE`, `docs/`, Konfiguration und Mutationsausschlüsse.

**B. Symlinkiertes Tempverzeichnis (E6).** Kindprozesse über `system2(env = "TMPDIR=…")` mit `tests/testthat/test-report-output-file.R` gegen den Arbeitsbaum.
1. `TMPDIR` ist ein echtes Verzeichnis: alle drei Blöcke grün (40, 9 und 20 Erwartungen).
2. `TMPDIR` ist ein Symlink auf dieses Verzeichnis, mit `/` am Ende, wie unter macOS:
   - `tempdir()` ergibt `/tmp/m4p-cr-link//RtmpANvEv4`.
   - Rückgabe von `msa_report()`: `/tmp/m4p-cr-real/RtmpANvEv4/llmsa_report_…/validation_report.html`.
   - Die Warnung nennt `/tmp/m4p-cr-link//RtmpANvEv4/llmsa_report_…`.
   - Block 1 schlägt an Z. 46 fehl: „Expected `got$warnings` to match string "/tmp/m4p-cr-real/RtmpANvEv4/llmsa_report_174f13471e00f0"“.
3. Ursache: `rmarkdown::render()` normalisiert den Ausgabepfad und löst dabei Symlinks auf. Unter Windows liefert es `/` (BL-149: „`dirname()` und `rmarkdown::render()` liefern Pfade mit `/`“), während `tempfile()` mit `\` aus `tempdir()` baut. Den Windows-Fall habe ich gelesen, nicht ausgeführt.
4. Die übrigen Pfadprüfungen der Datei normalisieren beide Seiten (Z. 38–39, 67). Die Abnahme K-M4p-7 vergleicht normalisierte Pfade (`tests/acceptance/test-m4p-7-report-output-file.R:13`, `:26–31`). `test-report-control-chart.R:95` berechnet beide Seiten mit demselben Ausdruck. Eine Suche über `tests/testthat`, `tests/e2e` und `tests/acceptance` fand keine weitere rohe Pfadprüfung dieser Art außer E10.

**C. Zahlenparser, Differenzlauf (K-M4p-1).** 100.000 Zufallstexte je Dezimalzeichen, also 200.000 Fälle, über ein breites Alphabet: Ziffern, Vorzeichen, `−`, Vergleichszeichen, Leerraum, Buchstaben, `ß`, `µ`, Hochzahlen, kyrillisches `е`, Vollbreiten-`Ｅ`, arabisch-indische Ziffer, Kombinationszeichen. Seed 20261207.
- `"na"` gegen die Mini-Referenz der Abnahme (`acc_m4p_na()`, `tests/acceptance/setup-m4p.R:116`): 0 Abweichungen.
- `"first"` gegen `parse_number()` aus v0.2.0: 0 Abweichungen. Die Datei `R/parse.R` stammt aus `plan/M4p`, ihr SHA-256 steht in ANK-35.
- `"warn"`: Wert gleich `"first"`, genau eine Warnung, wenn `"first"` und `"na"` verschieden sind, sonst keine. 0 Abweichungen.

**D. Ersetzung und Diagnose, Differenzlauf (K-M4p-3, K-M4p-4, ADR-062 Nr. 4.2, 12.2, 12.3, 13.1).** 15.000 Zufallspläne über den ganzen Weg `msa_design()`.
- Eingaben:
  - Spaltennamen außerhalb der Grammatik (`gene symbol`, `1st`, `a-b`, `_x`, `x$`, `a\b`, `(p)`, `中` und andere).
  - Feldwerte mit `{spalte}`, einzelnen Klammern, Backslash, `$`, Zeilenumbruch und `NA` in Zeichen-, Zahl-, Logik- und Faktorspalten.
  - Vorlagen mit `{{x}}`, `{a{x}b}`, `{ x}`, `{}`, JSON-Objekt, einzelnem `{` und fehlender Vorlage.
- Ergebnis: 60.035 Prompts, davon 2.495 `NA`; 5.334 Aufrufe mit unbekannten Platzhaltern.
  - Ersetzung gegen eine zeichenweise Umsetzung von ADR-062 Nr. 13.1, 12.2 und 12.3: 0 Abweichungen.
  - Diagnose gegen eine Umsetzung mit ICU-Zeichenklassen (stringi, unabhängig von PCRE): 0 Abweichungen.
  - Warnungszahl (genau eine Warnung, wenn ein unbekannter Platzhalter vorkommt): 0 Abweichungen.

**E. roxygen.** Neuerzeugung mit roxygen2 8.1.1 in einer Kopie.
- `man/msa_boot.Rd`, `msa_control_chart.Rd`, `msa_design.Rd`, `msa_grr.Rd`, `msa_report.Rd`, `parsers.Rd` und `NAMESPACE` sind bytegleich.
- Nur `man/llmsa-package.Rd` weicht ab: Beschreibung, URL-Liste und Autorenangaben aus `DESCRIPTION`. Die Datei ist seit vor M4p unverändert (E12).

**F. Bytegleichheit mit v0.2.0 bei Klammern in Feldwerten (E7).** `R/utils.R` und `R/design.R` aus `plan/M4p`, SHA-256 gegen ANK-35 geprüft.
- In keinem der drei Fälle enthält ein Feldwert `{spalte}`, keine Ersetzungsstelle steht in weiteren Klammern, und kein Spaltenname enthält Klammern.

| Vorlage | Feldwerte | v0.2.0 | M4p |
| --- | --- | --- | --- |
| `"{a}x}"` | `a = "{"`, `x = "SECRET"` | `"SECRET"` | `"{x}"` |
| `"{x{a}"` | `a = "}"`, `x = "SECRET"` | `"SECRET"` | `"{x}"` |
| `"Classify {text}}."` | `text = "{ref"`, `ref = "Pathogenic"` | `"Classify Pathogenic."` | `"Classify {ref}."` |

- M4p ist nach K-M4p-4 richtig: Eingesetzter Text wird nicht erneut durchsucht.
- v0.2.0 bildete aus Feldwert und Vorlagentext eine neue Stelle und ersetzte sie beim nächsten Feld.
- Der Satz in `?msa_design` („Without those cases and without braces in column names, prompt bytes remain unchanged.“) ist damit falsch.

**G. Mutationsbericht.** `reports/mutation/mutation.json` je Datei, Zeile und Status ausgewertet und die 56 Überlebenden gegen den Quelltext eingeordnet (Abschnitt Mutation).

| Datei | Killed | Timeout | Survived | RuntimeError |
| --- | ---: | ---: | ---: | ---: |
| `R/design.R` | 107 | 0 | 4 | 1 |
| `R/grr.R` | 242 | 0 | 6 | 15 |
| `R/parse.R` | 193 | 3 | 24 | 1 |
| `R/report.R` | 89 | 0 | 11 | 10 |
| `R/spc.R` | 230 | 0 | 6 | 13 |
| `R/utils.R` | 109 | 0 | 5 | 4 |

## Einwände (Runde 1)

- [E6] (blocking) `PLAN.md` (Runde 2) Z. 469–470, P-M4p-06 („Pfade mit `normalizePath(winslash = "/")` vergleichen, keine feste Tempverzeichnis-Schreibweise voraussetzen“); docs/05 §M4p Release-Bedingungen Z. 107 („Nach DONE: Die Prüfung auf drei Betriebssystemen ist grün, bevor M4q startet (BL-138).“); `AGENTS.md` Z. 147; BL-149 — **Befund:** `tests/testthat/test-report-output-file.R:46` prüft `expect_match(got$warnings, dirname(path), fixed = TRUE)` und schlägt unter macOS und Windows fehl. — **Vorschlag:** Beide Seiten normalisiert vergleichen. Einzelheiten:
  - `path` ist der Rückgabewert von `msa_report()`, von `rmarkdown::render()` normalisiert. Die Warnung nennt `tmp` aus `tempfile("llmsa_report_")` (`R/report.R:121`, `:129`) in der Schreibweise von `tempdir()`.
  - Unter macOS (`/var/folders/…/T//Rtmp…` gegen `/private/var/folders/…/T/Rtmp…`) und Windows (`\` und kurze Namen gegen `/`) ist `dirname(path)` kein Teilstring der Warnung. Block 1 der Datei schlägt dann fehl (Prüflauf B, unter Linux mit symlinkiertem `TMPDIR` reproduziert).
  - Der Test läuft in der CI auf allen drei Systemen (`NOT_CRAN: true`, pandoc vorhanden). Die Prüfung nach DONE wäre rot, und es bliebe nur ein Betreiber-Commit außerhalb des Harness wie bei BL-149.
  - Das Produkt ist richtig.
  - **Vorschlag im Einzelnen:** Beide Seiten normalisiert vergleichen, ohne die Prüfung abzuschwächen; die Warnung muss weiter das tatsächliche Verzeichnis nennen. Etwa so:

    ```r
    shown <- sub("^[^']*'(.*)'[^']*$", "\\1", got$warnings)
    expect_identical(normalizePath(shown, winslash = "/"),
                     normalizePath(dirname(path), winslash = "/"))
    ```

    Das Muster nimmt alles zwischen dem ersten und dem letzten Apostroph und trägt damit auch einen Apostroph im Pfad.
  - Nach LESSONS.md die Klasse beheben: alle Pfadvergleiche der neuen Tests durchsehen. Nach Prüflauf B ist nur Z. 46 betroffen.
  - Eine Produktänderung ist nicht nötig.
  - Prüfweg für den Builder: `TMPDIR` über `system2(env = …)` auf einen Symlink mit `/` am Ende setzen und die Datei laufen lassen.
- [E7] (blocking) ADR-062 Nr. 13.4, Z. 172 („Sind Feldwerte und Spaltennamen frei von geschweiften Klammern und steht keine Ersetzungsstelle in weiteren Klammern der Vorlage, ist jeder Prompt bytegleich mit v0.2.0“) und Z. 175 („Unit-Tests, `?msa_design` und `NEWS.md` behaupten die Bytegleichheit mit v0.2.0 nur unter dieser Bedingung.“); ADR-062 Konsequenzen („Das Code-Review M4p prüft gegen Nr. 1 bis 14.“); docs/05 §M4p Dokumentation Z. 79, 84 — **Befund:** Die Texte verlangen statt klammerfreier Feldwerte nur Feldwerte ohne `{column}`. Für Feldwerte mit einzelnen Klammern ist das falsch (Prüflauf F: drei Gegenbeispiele). — **Vorschlag:** Nur den Text an ADR-062 Nr. 13.4 angleichen. Einzelheiten:
  - `R/design.R:41–44` (und daraus `man/msa_design.Rd:73–76`): „Results can differ from version 0.2.0 when field values contain `{column}` or a substitution site is inside extra braces. Without those cases and without braces in column names, prompt bytes remain unchanged.“
  - `NEWS.md:14–18` grenzt die Wirkung ebenso ein: „This affects field values containing `{column}` and sites inside extra braces“.
  - **Vorschlag im Einzelnen:** Nur den Text ändern, keine Logik.
    - In `R/design.R` „field values contain `{column}`“ durch „field values contain braces (`{` or `}`)“ ersetzen, `man/msa_design.Rd` mit roxygen neu erzeugen.
    - `NEWS.md` entsprechend: „This can affect field values containing braces, such as `{column}`, and sites inside extra braces, such as `{{text}}`; …“.
    - Empfohlen dazu ein Unit-Test mit einem Gegenbeispiel aus Prüflauf F, Erwartung aus der Regel und nicht aus der Ausgabe abgeleitet: Vorlage `"{a}x}"` mit `a = "{"` und `x = "SECRET"` ergibt `"{x}"`.
- [E8] (minor) Auftrag Code-Review („eine Momentaufnahme der eigenen Ausgabe … muss als solche gekennzeichnet sein“); `PLAN.md` Z. 541–543 („exakte Darstellungs- und Diagnoseerwartungen werden im Test als solche gekennzeichnet“) — **Befund:** Drei Dateien prüfen den vollen eigenen Meldungstext ohne Kennzeichnung:
  - `tests/testthat/test-parser-transitions.R:40–41` (Übergangswarnung `parse_number()`);
  - `test-parser-transitions.R:83–84` (Übergangswarnung `parse_choice()`);
  - `tests/testthat/test-design-placeholders.R:14–16` (Diagnose und Warnung `msa_design()`).

  Die Tests belegen Verhalten (Zahl der Warnungen, Fabrik und Aufruf getrennt, Werte), der volle Wortlaut ist aber eigene Ausgabe ohne unabhängige Referenz. `test-design-contracts.R`, `test-utils-contracts.R` und `helper-m1a-rework.R` kennzeichnen so etwas. — **Vorschlag:** Je Stelle ein Kommentar „Own-output contract: exact message text“. Die Erwartungen bleiben.
- [E9] (minor) mutgate M4p r1 (grün); ADR-035 Nr. 1 — **Befund:** Fünf Überlebende in neuem Code sind nicht äquivalent:
  - `call. = FALSE → TRUE` an `R/design.R:85`, `R/parse.R:86`, `R/parse.R:181` und `R/report.R:131`. Die Übergangswarnungen würden den Aufruf zeigen; kein Test prüft `conditionCall()` der Warnungen. Bei `stop()` in `R/design.R:83` prüft `test-design-placeholders.R:27` es.
  - `R/report.R:129` `<non-empty string> → ""`, der erste Teil der Warnung. Die Tests suchen `output_file`, das auch im dritten Teil steht.

  Äquivalente Überlebende stehen im Abschnitt Mutation. — **Vorschlag:** In den Tests der Übergangswarnungen das Bedingungsobjekt behalten und `expect_null(conditionCall(w))` prüfen. Für `R/report.R:129` den Anfang der Warnung prüfen, gekennzeichnet als eigene Ausgabe (E8). Keine Äquivalenzanträge nötig.
- [E10] (minor) [QA-PENDING] `tests/e2e/test-m4p-qa-e2e.R:314`; P-M4p-06; BL-138 — **Befund:** `expect_match(res_omit$warnings, dirname(res_omit$value), fixed = TRUE)` ist dieselbe Pfadprüfung wie E6 und schlägt unter macOS und Windows fehl. QA-Territorium; `tests/e2e` steht in `.Rbuildignore` und läuft nicht in `R CMD check`, also auch nicht in der CI. — **Vorschlag:** QA vergleicht wie in Z. 308–311 beide Seiten normalisiert (Muster wie bei E6).
- [E11] (minor) docs/05 §M4p Nr. 4.4 Z. 56; ADR-062 Nr. 13.4 und 16.3 — **Befund:** Der Satz „Die Änderung betrifft nur Feldwerte, die selbst eine Zeichenfolge `{spalte}` enthalten“ übersieht neben Ersetzungsstellen in weiteren Klammern (PLAN-REVIEW Runde 2) auch Feldwerte mit einer einzelnen Klammer (Prüflauf F). Kein ESCALATE: ADR-062 Nr. 13.4 nennt die richtige Bedingung, K-M4p-4 regelt. — **Vorschlag:** Betreiber ergänzt Nr. 4.4 wie unter „An den Betreiber“ Nr. 2.
- [E12] (minor) Prüflauf E; docs/05 §M4p „Dateien“ („`man/` (aus roxygen)“) — **Befund:** `man/llmsa-package.Rd` gleicht nicht mehr einer Neuerzeugung aus `DESCRIPTION`: Beschreibung, URL-Liste und Autorenangaben weichen ab. Vorbestehend; M4p ändert die Datei nicht. Der Builder hat richtig nur die sechs geplanten Rd-Dateien übernommen. — **Vorschlag:** Bei der nächsten Änderung an `DESCRIPTION` oder vor der Einreichung bei CRAN nur diese Datei aus roxygen neu erzeugen und gegen `DESCRIPTION` prüfen.
- [E13] (minor) PLAN-REVIEW M4p Runde 2, „An den Betreiber“ Nr. 4; `PLAN.md` Z. 466–468 — **Befund:** `prompt_hash` (`R/run.R:106`) ist `hash_text()` des Prompts. `hash_text()` schreibt über `writeLines()` mit nativen Zeilenenden, CRLF unter Windows. Der Hash desselben Prompts unterscheidet sich daher zwischen Windows und Linux/macOS. `test-utils-contracts.R` schreibt das je Plattform fest. Vorbestehend, nicht Teil von M4p. — **Vorschlag:** Betreiber entscheidet mit ADR, ob der Hash plattformunabhängig wird (etwa über die UTF-8-Bytes mit LF). Bestehende Laufdateien und Hashes bleiben gültig, solange nichts entschieden ist.

## Prüfung nach Gesichtspunkten

### Spec- und Vertragstreue

| Kriterium | Umsetzung | Belege |
| --- | --- | --- |
| K-M4p-1 | `parse_number(decimal, ambiguous = c("warn", "na", "first"))`. `"na"` verlangt genau eine freistehende gültige Zahl ohne vorangestelltes Vergleichszeichen (`R/parse.R:105–122`); `"first"` ist der Algorithmus aus v0.2.0 (`:93–101`); `"warn"` gibt `"first"` zurück und warnt, wenn `"na"` anders entscheidet. Warnungen nur beim Aufruf, nie in der Fabrik. | Prüflauf C; m4p-1 grün |
| K-M4p-2 | `missing(whole_word)` wird in der Fabrik erfasst. Ausdrückliches `FALSE` oder `TRUE` verhält sich wie bisher ohne Warnung. Vignette, README und `R/acmg.R:149` wählen `whole_word = TRUE`. | m4p-2 grün; Bestand K-M2-3 mit den erwarteten Warnungen |
| K-M4p-3 | `placeholders` als letztes Argument. Diagnose einmal über die ursprünglichen Vorlagen, mit Namen und Prompt-IDs, vor dem Plan. Bei `"error"` ein Fehler ohne Aufruf und ohne Plan. | Prüflauf D; m4p-3 grün |
| K-M4p-4 | Alle Stellen `{spalte}` der ursprünglichen Vorlage werden einmal ersetzt, unabhängig von der Diagnosegrammatik. Eingesetzter Text wird nicht erneut durchsucht. Fehlende Vorlage und genutzter fehlender Wert ergeben `NA_character_` (ADR-062 Nr. 12.2, 12.3). | Prüflauf D; m4p-4 grün; E7 betrifft nur den Text |
| K-M4p-5 | Bei gesetztem Seed sichern `msa_boot()` (`R/grr.R:200–203`) und `msa_design()` (`R/design.R:95–99`) den Zufallsstrom mit `.Random.seed_get()` und `.Random.seed_set()` und stellen ihn auch bei Fehler wieder her, einschließlich eines fehlenden Stroms. `seed = NULL` bleibt wie bisher. `lme4::bootMer` bleibt qualifiziert aufgerufen. | m4p-5 grün; `test-boot-rng.R` gegen eine unabhängige GRR-Rechnung aus lme4-Komponenten und ANK-16 |
| K-M4p-6 | Unbekannte Regelnamen enden mit einem benannten Fehler, auch bei falscher Schreibweise. `n_baseline` wird nur geprüft, wenn `center` oder `sd` geschätzt wird: einzelne endliche ganze Zahl, mindestens 2 bei geschätzter SD, sonst 1. | m4p-6 grün; `test-control-chart-input.R` |
| K-M4p-7 | `output_file = NULL` als Vorgabe. `missing()` wird am Anfang erfasst; gewarnt wird erst nach Eingabe-, Paket-, pandoc- und Vorlagenprüfung (`R/report.R:128–132`). Das Ziel liegt in einem eigenen Verzeichnis unter `tempdir()`, die Endung folgt dem Format; zurückgegeben wird der tatsächliche Pfad, unsichtbar. Ausdrückliches `NULL` warnt nicht (ADR-062 Nr. 14). Die Vignette übergibt `tempfile(fileext = ".html")`. | m4p-7 grün; QA-M3c-FUZZ-1 grün; E6 betrifft nur den Unit-Test |

- **Dokumentation (docs/05 §M4p):**
  - `?parsers` nennt die drei Stufen, den angekündigten Wechsel beider Vorgaben und die Grenzen bei Wörtern, Einheiten und Verneinung. Das JSON-Beispiel läuft nur mit jsonlite (`requireNamespace()`).
  - `?msa_boot` hat den Satz zum Zufallsstrom.
  - `?msa_report` nennt Vorgabe, Ablageort und Übergangsfrist.
  - `?msa_grr` hat den Satz zur Dreifach-Wechselwirkung.
  - `NEWS.md` hat je Änderung einen Eintrag und die Vorgabenwechsel in einem eigenen Absatz.
  - Mangelhaft ist allein `?msa_design` zur Bytegleichheit (E7).
- **Dateien:** Unter `R/` sind nur die sechs erlaubten Dateien geändert (Prüflauf A). `test-parsers.R` und `test-seed-provenance.R` sind wie in docs/05 „Dateien“ verlangt umgestellt.

### API-Diff

- Neue Argumente stehen am Ende: `ambiguous` in `parse_number()`, `placeholders` in `msa_design()`.
- Die Vorgabe von `output_file` ist `NULL`, wie in ANK-02 (geändert in der ACCEPTANCE-Phase, ADR-062 Nr. 10.1). m0-api-snapshot ist grün.
- `NAMESPACE` ist unverändert. Entfernt wurde nur das interne `hash_object()` ohne Aufrufer (BL-142 Nr. 2).

### Entkernte Tests

Keine. Die geänderten Bestandstests fügen Erwartungen hinzu:
- `test-control-chart.R`: Plot mit `NA`.
- `test-grr-rework.R`: Druckfall zu BL-102.
- `test-report-control-chart.R`: benannter Atomvektor und Zeitstempel.
- `test-parser-properties.R`: BL-142 Nr. 1.

`test-parsers.R` und `test-seed-provenance.R` stellen die Altverträge wie verlangt um. `test-parsers.R` prüft dabei Warnung und Wert; `test-seed-provenance.R` prüft die Wiederherstellung und das Weiterlaufen ohne Seed.

### Gelockerte Konfiguration

Keine. Unverändert sind Konfiguration, `MUT_TEST_EXCLUDE`, `.Rbuildignore`, `DESCRIPTION` und die Abnahmetests. Der eine Skip in `tests/testthat` ist vorbestehend.

### Harte Erwartungswerte

Zahlen stammen aus unabhängigen Rechnungen:
- Grammatik der Stufen;
- unabhängige Bytes in `test-design-placeholders.R`;
- lme4-Komponenten und ANK-16 mit `ANK-TOL.engine_boot` in `test-boot-rng.R`.

Exakte Meldungstexte sind eigene Ausgabe; drei Stellen ohne Kennzeichnung (E8). Der Hash-Test in `test-utils-contracts.R` rechnet die plattformabhängigen Bytes selbst nach (E13).

### Erfundene Daten

Keine. Die Testeingaben sind synthetisch und als solche erkennbar. Es gibt keine neuen Daten- oder Ankerdateien.

### Golden und Anker

Keine Änderung (Gate golden-adr). ANK-02, ANK-35 und ANK-95 stammen aus der ACCEPTANCE-Phase vor `plan/M4p`.

### Sichtbare Defekte

`shots/` ist leer. Die Vignetten baut das lint-Gate; den Plot mit `NA` prüft ein Unit-Test. Sichtbar sind die Testpanne auf zwei Systemen (E6) und der falsche Hilfesatz (E7).

## Mutation und MUT-EQUIV

- **mutgate** ist grün (94,56, verlangt 80). **mutfull** ist in M4p nicht fällig. Es gibt keine `MUT-EQUIV.json`; daher schreibe ich keine `MUT-EQUIV-APPROVED.json`.
- **Überlebende in neuem Code (19):**
  - **Nicht äquivalent (5):** siehe E9.
  - **Ohne Vertragswirkung (1):** `R/report.R:121` `tempfile("llmsa_report_") → tempfile("")`. Das Präfix ist kein Vertrag; Eindeutigkeit, Ort unter `tempdir()` und Endung bleiben.
  - **Äquivalent (13):**
    - `add = TRUE → FALSE` an `R/design.R:97` und `R/grr.R:202`: jeweils das erste `on.exit()` der Funktion.
    - `R/report.R:122` zweimal: `showWarnings` und `recursive` bei einem frischen Verzeichnis unter einem vorhandenen `tempdir()`.
    - `R/report.R:123` zweimal: Ziel `""` kopiert ins Verzeichnis unter demselben Namen; `overwrite` bei einem leeren Verzeichnis.
    - `R/report.R:125`: erstes `on.exit()`.
    - `fixed = TRUE → FALSE` an `R/parse.R:94`, `:95`, `:106`, `:120`: einzelnes Zeichen ohne Sonderbedeutung als Muster.
    - `perl = TRUE → FALSE` an `R/parse.R:119` und `R/utils.R:46`: Muster ohne PCRE-Besonderheit. Bei `[^{}]*` zwischen festen Klammern gibt es je Startposition nur einen Treffer, und das Token enthält keinen Zeilenumbruch.
- **Vorbestehende Überlebende auf unverändertem Code (37)**, bei grünem Gate nicht blocking (ADR-035 Nr. 1):
  - `R/design.R:110`, `:142`;
  - `R/grr.R:84`, `:92`, `:104` dreimal. Wie unter BL-102 eingeordnet; `0 → -1` bei `grr_v > 0` ist äquivalent, weil `grr_v` nie negativ ist;
  - `R/parse.R:65`, `:70` dreimal, `:71` viermal, `:152`, `:172`, `:190`, `:197`, `:200`, `:201`, `:204`, `:205`, `:226`. `:65` ist das `NULL` hinter dem roxygen-Block und ohne Wirkung; `:70–71` ist `parse_identity()`; `:152` und `:172` liegen im Wort- und Teilstringvergleich von `parse_choice()` (Code aus v0.2.0), die übrigen in `parse_json_field()`;
  - `R/report.R:99` zweimal, `:111`;
  - `R/spc.R:74` zweimal, `:103`, `:134–136` (symmetrisches `abline`);
  - `R/utils.R:2`, `:8`, `:9`, `:98`.
- **Timeouts (3):** `R/parse.R:159` `+ → -` und `R/parse.R:148` `<= → >=` sowie `!(…)`, alle im Wortvergleich von `parse_choice()`. Gezählt als erkannt.
- **BL-Zeilen aus M4p** (alle ohne Überlebende):
  - `R/parse.R:223` `exact = TRUE → FALSE`: Killed (BL-142 Nr. 1).
  - `R/report.R:120` Format von `rendered_at`: Killed.
  - `validate_assessment()`, `R/report.R:141–150`: keine Überlebenden.
  - `R/spc.R:132` `na.rm = TRUE → FALSE`: RuntimeError statt Survived wie in M3c r1 (BL-146 Nr. 1). Mit `na.rm = FALSE` ist `ylim` bei `NA` nicht endlich, und `plot()` endet mit einem Fehler. Diesen Weg ruft der neue Test mit `NA` in `test-control-chart.R` auf.
  - `print.msa_grr()`, `R/grr.R:122–139`: keine Überlebenden (GRR-Anteil BL-102).

## QA

- `QA.md` meldet keinen roten Befund. Die neuen QA-Tests sind im Gate grün (e2e 67, fuzz 5.003 Erwartungen); der Bestand von QA-M3d und QA-M3c ist grün.
- E10 betrifft eine Zeile im QA-Territorium und ist [QA-PENDING]. Kein reproduzierender roter QA-Test liegt vor.

## Backlog

- **Neu:**
  - BL-158 (E8, E9; Builder, Runde 2 empfohlen)
  - BL-159 (E10, QA)
  - BL-160 (E11, Betreiber)
  - BL-161 (E12)
  - BL-162 (E13, Betreiber)
- **Vermerke „Stand 07.12. (M4p REVIEW r1)“:**
  - BL-102, BL-142, BL-145, BL-146 und BL-155: umgesetzt und geprüft; Abschluss mit der Abnahme von M4p.
  - BL-153: weiter beim Betreiber.
  - BL-154: Baseline angelegt.

## Hinweise für REWORK (BUILD Runde 2)

1. **E6:** Z. 46 wie vorgeschlagen; die Prüfung bleibt so streng wie bisher.
2. **E7:**
   - Satz in `R/design.R` ändern und `man/msa_design.Rd` nur für diese Datei mit roxygen neu erzeugen. `man/llmsa-package.Rd` nicht übernehmen (E12).
   - `NEWS.md` anpassen.
   - Empfohlen: Unit-Test mit `"{a}x}"`.
3. **E8 und E9** in derselben Runde, nur Tests.
4. **Sonst nichts ändern.**
   - Jede Änderung unter `R/` oder `tests/` löst ohnehin den vollen Mutationslauf aus (in Runde 1 rund 14,7 Stunden; verlangt mindestens 92,56).
   - Neuer Code unter `R/` würde neue Mutanten erzeugen.
5. **`PROGRESS.md` und `REVIEW-INPUT.md`** nachführen, mit dem Prüfweg für E6 (symlinkiertes `TMPDIR`) und dem Ergebnis des Gegenbeispiels zu E7.
