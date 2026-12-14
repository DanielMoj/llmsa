# REVIEW — M4a, Runde 2

Rolle: Reviewer · Phase: `50-code-review` · Runde: 2 · Stand: 14.12.2026 · Gegenstand: Diff seit `plan/M4a` (Commit `7132653`) bis HEAD `af1f53d` (Gates r2), darin das Rework `b5d4775` → `97a1fd2` · Gate-Fakten: `orchestrator/state/M4a/gates.json`, Runde 2, 14.12.2026 02:03, SHA `97a1fd2`. Es gibt keine `ARBITER.md`, keine `PLAN-UPDATE.md`, keine `REVIEW-INPUT.md` und keine `MUT-EQUIV.json`. Keine Git-Kommandos; den Diff habe ich ohne Git aus den Objekten unter `.git` gelesen (Prüflauf A).

Runde 1 steht in `REVIEW.md` von `b5d4775`. Was dort geprüft ist, gilt weiter: Seit Runde 1 ändern sich weder `R/` noch `tests/`, `reference/anchors/`, Abnahme oder Konfiguration (Prüflauf A).

## Ergebnis

**Verdict PASS, blocking leer.**

- **Gates:** alle acht `pass`, `result = pass`.
  - lint: beide Prüfungen „Status: 1 NOTE“ (Versionsnummer), `validation.Rmd` baut wieder.
  - tests: 0 Fehlschläge in allen fünf Ordnern; alle 15 in Runde 1 roten Testdateien sind grün.
  - mutgate: 88,05 bei verlangten 80 (Baseline 88,05, Floor 80), 821 Mutanten.
- **E1 erledigt.** Der Builder hat ADR-073 Nr. 2 bis 4 genau umgesetzt:
  - Die drei Kopien von ANK-TOL sind bytegleich mit dem Original (SHA-256 `5b8e2bd0…f7b2`).
  - In den vier Manifesten ändern sich nur die zwei Hashzeilen (latent Z. 32–33, m1d Z. 68–69, numeric Z. 32–33, planning Z. 26–27).
  - Keine weitere Datei unter `inst/validation/` ändert sich (Prüfläufe A, B).
- **E5 erledigt.** `SHA256SUMS` nennt auch `QUELLE.txt`; beide Hashwerte stimmen. ADR-072 Nr. 1 begründet die Golden-Änderung (golden-adr `pass`).
- **Mutation:**
  - 92 Überlebende, keine `NoCoverage`, keine Äquivalenzanträge.
  - An den geprüften Stellen rechnet das Produkt richtig; die nicht äquivalenten Überlebenden zeigen Testlücken (E7, nonblocking).
  - BL-158 Teil `R/report.R` ist damit belegt: Beide früheren Überlebenden sind entdeckt.
- **Nonblocking:**
  - E2 bis E4 sind unverändert offen (BL-181). Sie sind Teständerungen, die das Rework nicht vornehmen durfte.
  - E6 [INFRA] ist unverändert (BL-86).
  - E7 ist neu: Testlücken aus dem Mutationsbericht (BL-182).
- **Backlog:**
  - Neu: BL-182 (E7).
  - Erledigt: BL-172.
  - Stand nachgetragen: BL-158 (Teil `R/report.R` erledigt), BL-181 (Nr. 5 erledigt) und BL-86.

### An den Betreiber

1. **CI nach dem Push (E2, BL-181 Nr. 1).**
   - Der Builder hat den Fehler am installierten Paket bestätigt: `test-failures.R` endet dort mit Exit 1 und einem Fehlerblock, „Can't find binding for `system.file`“ (REWORK-NOTES r2).
   - Ohne Betreiber-Commit vor dem Push ist die Prüfung auf drei Betriebssystemen rot. Die Release-Bedingung nach DONE (docs/05 Z. 448) wäre dann nicht erfüllt.
   - Vorschlag: ein Betreiber-Commit mit BL-181 Nr. 1 bis 4 und den Tests aus BL-182.
2. **Wer schließt BL-182?**
   - In Block 1 ändert kein späterer Meilenstein `R/failures.R` oder `R/report-sections.R` (docs/05 Z. 397, 527, 646, 873). Die Regel aus ADR-060 Nr. 7 („in dem Meilenstein, der die Datei ohnehin ändert“) greift deshalb nicht.
   - Die Abhilfe liegt nur in Tests. Ohne Betreiber-Commit bleibt die Lücke bis nach Block 1 offen.
   - Zwei Lücken betreffen Spec-Stellen, Nr. 2.2 und Nr. 6.1. Für sie eignet sich zusätzlich eine Abnahmeprüfung in einer späteren ACCEPTANCE, etwa M4b, die die Ausfallarten nach M4a zeigt.
3. **Dauer des Mutationslaufs.**
   - mutgate r2 lief nach den Dateizeiten rund 4 h 30 min, von 21:33 (Ende tests-Gate) bis 02:03. Der unmutierte Vorlauf dauerte 412,5 s.
   - Meine Schätzung aus Runde 1 (rund 12 h) war zu hoch.
4. **Anmerkung zur Bewertung des Gates (keine Maßnahme verlangt).**
   - mutgate zählt die 3 Timeouts als entdeckt und lässt die 51 RuntimeErrors aus dem Nenner: (675 + 3) / (675 + 3 + 92) = 88,05.
   - Unter den RuntimeErrors sind 16 Mutanten, die schon beim Laden scheitern, und 35, deren Tests mit einem Fehler enden.

### Ablauf

PASS: Der Orchestrator schließt M4a ab und hält nach `AUTONOMY_LEVEL=0`. Vor dem Push steht der Betreiber-Commit zu BL-181 Nr. 1 (oben Nr. 1).

## Gelesen

- **Rollen und Protokoll:** `AGENTS.md`, `CLAUDE.md`, `IMPLEMENTATION-RULES.md`, `contracts/PROTOCOLS.md`, `orchestrator/handoff/SCHEMA.md`, `orchestrator/LESSONS.md`.
- **Spezifikation und ADRs:** docs/05 §M4a ganz (Z. 309–448); dazu ADR-070, ADR-071 (insbesondere Nr. 5 bis 8), ADR-072 alt und neu und ADR-073.
  - Zu Dateien späterer Meilensteine: docs/05 Z. 397, 527, 622, 646, 833, 873, 969 und 1061.
- **Handoff:**
  - `CRITERIA.json`: K-M4a-1 bis K-M4a-7, ACC-1 bis ACC-23, alle mit `blocking_builder: false`;
  - `PLAN-REVIEW.md`, `QA.md`, `REVIEW.md` und `verdict-code.json` aus Runde 1;
  - `REWORK-NOTES.md` (Runde 2).
- **Builder:** `PROGRESS.md`, neuer Abschnitt „M4a — REWORK, Runde 2“ (Z. 3–110).
- **Gates:**
  - `gates.json` und alle `gate-*.log` unter `orchestrator/state/M4a/` (Runde 2);
  - `reports/mutation/mutation.json` und `report.key`;
  - `orchestrator/lib/r-mutation.R` Z. 146–233 (Testweg des Adapters).
  - `orchestrator/state/M4a/shots/` ist leer.
- **Diff:** jede im Rework geänderte Datei ganz; dazu `R/failures.R`, `R/report-sections.R`, `R/report.R` Z. 90–146 und die Schleife der Vorlage (`inst/templates/validation_report.Rmd:289–302`) zu den Überlebenden.
- **Backlog:** BL-57, BL-86, BL-158, BL-172, BL-177 und BL-181.

## Gates (Fakten)

| Gate | Status | Detail |
| --- | --- | --- |
| deps | pass | 32 Anforderungen erfüllt (R 4.6.1) |
| lint | pass | `R CMD build` mit allen Vignetten; beide `R CMD check --as-cran` „Status: 1 NOTE“ (`gate-lint.log` Z. 89, 182), Tests und Vignetten `OK` |
| tests | pass | 1.163 Tests in fünf Ordnern, 0 fehlgeschlagen, 0 Fehler, 1 übersprungen (Z. 3437) |
| trace | pass | „alle Kriterien sind wörtlich und beidseitig verknüpft“ |
| territory | pass | letzter Diff sauber (Builder, `60-rework`, Runde 2, Basis `b5d4775`) |
| mutgate | pass | score 88,05, required 80, baseline 88,05, floor 80 (`gate-mutgate.log` Z. 1117) |
| golden-adr | pass | „Änderung und ADR liegen im selben Meilenstein“ |
| mutfull | pass | „nicht fällig in M4a“ |

- **tests** (`gate-tests.log` Z. 958, 2858, 2896, 3080, 3436):

  | Ordner | PASS | FAIL | WARN | SKIP | Runde 1 FAIL |
  | --- | ---: | ---: | ---: | ---: | ---: |
  | testthat | 13.102 | 0 | 0 | 1 | 8 |
  | acceptance | 20.759 | 0 | 8 | 0 | 704 |
  | simulation | 257 | 0 | 0 | 0 | 2 |
  | e2e | 3.245 | 0 | 0 | 0 | 2 |
  | fuzz | 14.805 | 0 | 1 | 0 | 0 |

  - **M4a im Gate:**
    - Abnahme: K-M4a-1 24, K-M4a-2 9, K-M4a-3 12, K-M4a-4 10, K-M4a-5 17, K-M4a-6 26 und K-M4a-7 11 Erwartungen (Z. 2650–2693).
    - Unit-Tests: `failures` 483, `failures-decomposition` 45, `report-sections` 205, `report-output-file` 71, `report-provenance` 88 und `report` 36 Erwartungen.
    - QA: `m4a-qa-e2e` 55, `m4a-qa-fuzz` 1.238 Erwartungen.
    - `m0-api-snapshot` (ANK-02): 259 Erwartungen.
  - **In Runde 1 rot, jetzt grün** (Erwartungen):
    - tests/testthat: `validation-bias` 65, `validation-latent` 59, `validation-numeric` 121;
    - tests/acceptance: `m1a-4-nist` 106, `m1a-7-vignette` 148, `m1b-7-vignette` 240, `m1c-5-vignette` 55, `m1d-7-findings` 514, `m3a-7-vignette` 18, `m3c-6-vignette` 51, `m4q-6-convergence-sensitivity-build` 78, `m4q-7-package-size-build` 22;
    - tests/simulation: `plan-satterthwaite` 59;
    - tests/e2e: `m1b-qa-e2e` 26, `m3c-qa-e2e` 219.
  - Warnungen gibt es wie bisher nur in `m1b-4-two-levels` (2), `m2-3-prompts-parser` (6) und `m3d-qa-fuzz` (1). Der Skip ist wie bisher `test-backends.R:32` (ellmer installiert).
- **mutgate:**
  - Z. 2: 821 Mutanten in `R/failures.R`, `R/report-sections.R` und `R/report.R`.
  - Z. 3: unmutierter Lauf 412,5 s, 929 Tests, 0 fehlgeschlagen.
  - Z. 1112: „KILLED 675 | SURVIVED 92 | NO COVERAGE 0 | ERRORS 54 | TOTAL 821“.
  - Z. 1115: 3 Mutanten über dem Zeitlimit von 2063 s. Es sind drei Endlosschleifen in `msa_failure_ambiguous()`: `R/failures.R:232` zweimal und `:243`.

## Rework des Builders

`REWORK-NOTES.md` beantwortet jede Befund-ID. Geprüft habe ich das am Diff, nicht an den Angaben der Notizen.

- **Umfang** (Prüflauf A): Das Rework ändert genau elf Dateien außerhalb des Orchestratorzustands.
  - Sieben Dateien zu E1 unter `inst/validation/`.
  - `inst/extdata/llmsa-refusal_2026-12-12/SHA256SUMS` (E5).
  - `docs/decisions/ADR-072-…` sowie `PROGRESS.md` und `REWORK-NOTES.md`.
  - `R/`, `tests/`, `reference/anchors/`, `DESCRIPTION`, `.Rbuildignore`, `tests/testthat.R` und `.github/workflows/` sind bytegleich mit dem Stand vor dem Rework; `reference/anchors/` und `tests/acceptance/` auch mit `plan/M4a`.
- **E1** (Prüflauf B):
  - Die drei Kopien sind bytegleich mit `reference/anchors/ANK-TOL.json`. Das Original ist seit `plan/M4a` unverändert (Blob `7368e5c3`).
  - In jedem Manifest stehen genau zwei geänderte Zeilen mit `original_sha256` und `copied_sha256`, alt `dfa241fe…51fd`, neu `5b8e2bd0…f7b2`.
  - Das Planungsmanifest behält `generator`, `study`, `provenance` und `results`. Die Abhilfe deckt sich mit meiner Probe aus Runde 1 (Prüflauf B dort).
- **E5:**
  - `SHA256SUMS` hat zwei Zeilen in LF ohne CR. Beide Hashwerte habe ich nachgerechnet: `refusal_patterns.csv` `f22c6d1e…2348`, `QUELLE.txt` `746243a1…cabc0`.
  - Liste und Herkunftsdatei sind bytegleich mit Runde 1.
  - ADR-073 Nr. 4 („`inst/extdata/` … bleiben unverändert“) gilt dem Umfang der Erzeuger zu E1. Die Zeile zu E5 hatte REVIEW r1 E5 für Runde 2 empfohlen.
- **ADR-072:** Der neue Statusabsatz, Nr. 1 (Zeile für `QUELLE.txt`) und Nr. 3 (Verweis auf ADR-073 statt „bleiben unverändert“) sind die einzigen Änderungen.
- **E2 bis E4:** Der Builder hat sie nicht angefasst, wie der Rework-Auftrag verlangt (keine Änderung bestehender Tests). E2 hat er am installierten Paket nachgestellt; Exit 1 mit dem bekannten Fehler.
- **E6:** Der Builder zitiert nur die BUILD-Belege; kein Scheinfix.
- **Belege:**
  - In `PROGRESS.md` und `REWORK-NOTES.md` stehen die Ausgabezeilen der Erzeuger, die Liste der geänderten Dateien und der Hashvergleich, wie ADR-073 (Konsequenzen) es verlangt.
  - Die lokalen Paketchecks des Builders enden mit „Status: 2 NOTEs“. Die zweite NOTE ist „Unable to verify current time“ in der Builder-Sandbox (BL-86). Im lint-Gate bleibt nur die NOTE zur Versionsnummer; die Zeitprüfung ist dort `OK` (`gate-lint.log` Z. 40).

## Einwände (Runde 2)

- [E1] (erledigt) Gates lint, tests und mutgate r1; ADR-073 — **Befund:** Die Kopien von ANK-TOL und die Manifeste folgen dem Original. Siehe „Rework des Builders“, Prüfläufe A und B. Alle drei Gates sind in Runde 2 `pass`. — **Vorschlag:** keiner.
- [E2] (minor) `tests/testthat/test-failures.R:237`; ADR-067 Nr. 4.4 (a); docs/05 §M4a, Release-Bedingungen (Z. 448) — **Befund:** unverändert seit Runde 1.
  - Am installierten Paket endet der Block mit „Can't find binding for `system.file`“. Der Builder hat das in Runde 2 bestätigt (REWORK-NOTES r2, E2).
  - Die vier Zerlegungsblöcke überspringen außerhalb des Quellstands.

  — **Vorschlag:** Betreiber-Commit vor dem Push (BL-181 Nr. 1). Nr. 2 ist jetzt möglich, weil die installierten Kopien von ANK-TOL seit Runde 2 `decompose_min_events` enthalten.
- [E3] (minor) ADR-069 Nr. 6; ADR-067 Nr. 4.3, Nr. 4.4 (c), Nr. 4.7; `tests/testthat/test-failures.R:19`, `:66`, `:138`, `:217`, `:307`, `:326` — **Befund:** unverändert. Die Herabstufung aus Runde 1 gilt weiter: Die Abhilfe liegt nur im Test, alle Blöcke laufen in Gate, Mutationslauf und CI. — **Vorschlag:** wie Runde 1 (BL-181 Nr. 3).
- [E4] (minor) ADR-019 Nr. 1 und Nr. 2; docs/05 §M4a Nr. 6.4; `tests/testthat/test-report-sections.R:118–120` — **Befund:** unverändert; eigener Wortlaut ohne Kennzeichnung. — **Vorschlag:** wie Runde 1 (BL-181 Nr. 4).
- [E5] (erledigt) docs/01-fachspezifikation.md Z. 75; ADR-072 Nr. 1 — **Befund:** `SHA256SUMS` nennt beide Dateien, die Hashwerte stimmen, ADR-072 Nr. 1 ist nachgetragen, golden-adr `pass`. — **Vorschlag:** keiner (BL-181 Nr. 5 erledigt).
- [E6] (minor) [INFRA] REWORK-NOTES r2, E6; BL-86 — **Befund:** Die Socket-Sperre der Builder-Sandbox besteht weiter. Im tests-Gate r2 ist K-M3d-6 grün (52 Erwartungen, `gate-tests.log` Z. 2641). — **Vorschlag:** keine Maßnahme am Produkt; Stand bei BL-86.
- [E7] (minor) mutgate M4a r2 (pass, 88,05; `reports/mutation/mutation.json`); docs/05 §M4a Nr. 1.10 (Z. 351), Nr. 2.2 (Z. 368), Nr. 2.3 (Z. 369), Nr. 6.1 (Z. 395), Nr. 6.4 (Z. 398); ADR-071 Nr. 8.4, Nr. 8.9; ADR-072 Nr. 5 und Nr. 6 — **Befund:** Nicht äquivalente Überlebende zeigen, dass Tests diese Eigenschaften nicht festhalten.
  - **Gemeinsam:** Das Produkt rechnet an jeder Stelle richtig. Mit Beispiel geprüft sind `:314`, `:196`, `:504`, `:132`, `:176`, `:263`, `:335` und `R/report-sections.R:14`, `:45` (Prüflauf D); die übrigen habe ich am Code gelesen. Zeile und `mutatorName` wörtlich aus dem Bericht:
  - **Spec-Stellen:**
    - `R/failures.R:314` `TRUE → FALSE` (`ignore.case` beim Treffen der Muster, Nr. 2.2): Der Mutant stuft „i'm sorry, but i can't help with that.“ und dieselbe Antwort in Großbuchstaben als `parse_error` ein, das Produkt als `refusal`. Kein Test hat eine Verweigerung, die nur ohne Rücksicht auf Groß- und Kleinschreibung trifft.
    - `R/report-sections.R:14` `FALSE → TRUE` (`inherits`, Nr. 6.1 und ADR-072 Nr. 6): Der Mutant nimmt eine Funktion `msa_report_section_foo` aus der globalen Umgebung an und baut ihren Abschnitt. Das Produkt endet benannt („no report section is available for this class.“).
    - `R/failures.R:196` `TRUE → FALSE` (Spalte 53, `perl` in der Übersetzungsprüfung, Nr. 2.2 und Nr. 2.3): Der Mutant lehnt das gültige Perl-Muster `(?<=I )cannot` mit „cannot compile pattern“ ab. Das Produkt übersetzt es und stuft als `refusal` ein. Die fünf Muster der Vorgabeliste übersetzt auch TRE.
    - `R/failures.R:504` `!<condition> → <condition>` und `<condition> → !(<condition>)` (Spalte 45) sowie `:504` `<non-empty string> → ""` (Spalten 84 und 112), Satz zur Zerlegung nach Nr. 6.4: Der Mutant schreibt „Decomposition: not requested ().“ und lässt bei „not estimated“ den Grund `too_few_events` weg.
    - `R/failures.R:132` `|| → &&` (Nr. 1.10): Mit `by = list("model")` endet der Mutant mit dem unbenannten Fehler „invalid subscript type 'list'“.
    - `R/failures.R:190`, `:191`, `:281`, `:285`, `:410`, `:411` `<non-empty string> → ""` (Nr. 1.10): Der Argumentname in der Meldung für Spalten, die kein Vektor sind, fällt weg. Kein Test übergibt eine Listenspalte.
  - **Weitere Lücken:**
    - `R/failures.R:176` `<non-empty string> → ""` (Spalten 22 und 61, Schlüsselcodierung, ADR-072 Nr. 5): Der Mutant meldet einen falschen doppelten Aufruf für vertauschte fehlende Kennungen (`item_id` `NA`/`"a"`, `prompt_id` `"a"`/`NA`). Ohne Trennzeichen kollidiert `("0", "abcdefgh1z")` mit `("10abcdefgh", "z")`.
    - `R/report-sections.R:45` `<non-empty string> → ""` (Maskierung des Backticks, ADR-071 Nr. 8.4): Aus „m\`1“ wird „m1“ statt „m&#96;1“.
    - `R/failures.R:335` `x[<i>] → x[<i> + 1L]` (Plan mit Faktorspalten und `not_run`-Zeile): Der Mutant liefert `NA` statt `i2` als Kennung. Es ist ein Zweig ohne unterscheidenden Test (ADR-071 Nr. 8.9).
    - `R/failures.R:263` `NULL → NA`: `$calls` trägt dann das Attribut `design = NA`.
    - `R/failures.R:187` und `:405` `|| → &&`: Andere Fehlerwege bei einer Liste statt eines Datenrahmens.
    - `R/failures.R:402`, `:403` `NA_real_ → NA` (viermal): `$refusal_validation` ohne `labels` hätte logische `NA`. ADR-071 Nr. 7 legt diese Typen nicht fest.
    - `R/failures.R:250` `NULL → NA` (zweimal): Vorgabewerte des internen Einstiegs, der nur mit allen Argumenten aufgerufen wird (ADR-071 Nr. 8.9, „keine Vorratsparameter“).

  — **Vorschlag:** Tests unter `tests/testthat/`, keine Produktänderung.
  - Je ein Block mit einer Verweigerung in anderer Schreibweise, einem Formatter in der globalen Umgebung, einem Perl-Muster, dem Satz zur Zerlegung in allen drei Zuständen, `by` als Liste, einer Listenspalte, vertauschten `NA`-Kennungen, einem Backtick in einer Kennung und einem Plan mit Faktorspalten.
  - Für die zwei Spec-Stellen Nr. 2.2 und Nr. 6.1 zusätzlich eine Abnahmeprüfung in einer späteren ACCEPTANCE.
  - Das Rework durfte das nicht: Neue Tests sind dort nur bei rotem mutgate erlaubt, und mutgate ist grün. Betreiber-Commit, sonst Builder in einem Plan (BL-182).
  - Die übrigen Überlebenden fordern keine Maßnahme (Abschnitt „Mutation und MUT-EQUIV“).

## Prüfung nach Gesichtspunkten (Runde 2)

### Spec- und Vertragstreue

- Der Produktcode ist seit Runde 1 bytegleich. Die Prüfung von K-M4a-1 bis K-M4a-7, ADR-070 und ADR-071 Nr. 3 bis 8 aus Runde 1 gilt weiter. Alle sieben Abnahmedateien sind im Gate r2 grün.
- An keinem Überlebenden habe ich ein falsches Produktverhalten gefunden (Prüflauf D). Die Testlücken stehen unter E7.
- `inst/validation/` folgt jetzt ADR-073; `inst/extdata/` ändert sich nur in `SHA256SUMS` (E5).

### API-Diff

- Unverändert seit Runde 1: `export(msa_failures)`, `S3method(print, msa_failures)` und `msa_report(sections = NULL)` als letztes Argument.
- ANK-02 ist seit `plan/M4a` bytegleich; `m0-api-snapshot` ist grün (259 Erwartungen).

### Entkernte Tests

Keine Testdatei hat sich im Rework geändert (Prüflauf A). Bestehende Abnahme- und QA-Tests sind seit `plan/M4a` unverändert.

### Gelockerte Konfiguration

- `DESCRIPTION`, `.Rbuildignore`, `tests/testthat.R` und `.github/workflows/R-CMD-check.yaml` sind seit `plan/M4a` bytegleich.
- Driftprüfungen und Toleranzen sind unverändert; der volle Modus mit `REPO_ROOT` ist im Gate aktiv.
- Keine neuen Skips.

### Harte Erwartungswerte

Keine neuen Tests, daher keine neuen Erwartungswerte. Die Hashwerte in den Manifesten stammen von den Erzeugern; ich habe sie nachgerechnet.

### Erfundene Daten

Keine. Die Kopien von ANK-TOL sind bytegleich mit dem Anker. Die Ergebnisdateien und die NIST-Daten sind unverändert.

### Golden und Anker

- Golden-Pfade: Nur `SHA256SUMS` im neuen Ordner ändert sich, begleitet von ADR-072 Nr. 1 im selben Meilenstein (golden-adr `pass`).
- `reference/anchors/` ist seit `plan/M4a` bytegleich (66 Dateien).

### Sichtbare Defekte

- Keine neuen Artefakte; `orchestrator/state/M4a/shots/` ist leer.
- Den Bericht hat Runde 1 geprüft. Seitdem ist er nicht geändert, und K-M4a-6 ist grün.
- Der Mutant zu `R/failures.R:504` zeigt, dass ein fehlerhafter Satz zur Zerlegung unbemerkt bliebe (E7). Das Produkt schreibt „Decomposition: not requested.“ und „Decomposition: not estimated (too_few_events).“.
- Die CI nach dem Push scheitert an E2.

## Mutation und MUT-EQUIV

- **Bericht** (Prüflauf C): `reports/mutation/mutation.json`, Schema 1.0, `report.key` mit SHA `97a1fd2`.
  - Die Quelle im Bericht gleicht jeder der drei Dateien im Arbeitsbaum.
  - Status je Datei (Killed / Survived / RuntimeError / Timeout):
    - `R/failures.R`: 530 / 70 / 31 / 3;
    - `R/report-sections.R`: 53 / 12 / 10 / 0;
    - `R/report.R`: 92 / 10 / 10 / 0.
  - Score nachgerechnet: 678 / 770 = 88,05, wie im Gate.
- **MUT-EQUIV:** Es gibt keine `MUT-EQUIV.json`. Ich schreibe keine `MUT-EQUIV-APPROVED.json`.
- **Überlebende ohne Maßnahme** (je Mutant Zeile und `mutatorName` aus dem Bericht):
  - **Äquivalent, geprüft an einem Raster oder belegt durch eine Zwangsumwandlung:**
    - `R/failures.R:238` `x[<i>] → x[<i> + 1L]` und `:236` `+ → -`: über 4.000 zufällige Antworten `identical()` zum Produkt.
    - `:428`, `:429` `<n> + 1 → <n> + 1`: Ein gemeinsamer Faktor kürzt sich.
    - `:310`, `:338`, `:368`, `:374`, `:393` (zweimal) `NA_character_ → NA` beziehungsweise `NA_real_ → NA`: Spätere Zuweisung, `c()` oder `vapply()` wandeln den Typ um.
    - `:209`, `:217`, `:218` (zweimal), `:220` (zweimal), `:246`: Wert nur intern verglichen oder ohne Namen übernommen.
    - `:173`, `:395`, `:396` `"" → "mutant"`: konstanter Schlüssel beziehungsweise `FUN.VALUE`.
    - `:185` (Spalte 104), `:262`, `:331`, `:435` (zweimal): Einstellungen ohne Wirkung auf einen Datenrahmen.
    - `:196` (Spalten 42 und 73): Der Prüftext und `ignore.case` ändern das Übersetzen nicht.
    - `R/report-sections.R:11` `NULL → NA`; `:35` `"" → "mutant"` (Werte höchstens 100); `:44`, `:48`, `:49` `TRUE → FALSE` (einzelne Literalzeichen); `:55` `<non-empty string> → ""` (die Vorlage behandelt jeden Block außer `paragraph` als Tabelle, Z. 294–297).
    - `R/report.R:131` (zweimal), `:129`, `:130` (zweimal), `:133`: frisches temporäres Verzeichnis, einziger `on.exit()`-Aufruf.
  - **Wirkung nur ohne installiertes Paket oder auf anderen Plattformen:**
    - `R/failures.R:206` und `R/report.R:106` (zweimal) `TRUE → FALSE` (`quietly`);
    - `R/failures.R:185` (Spalte 76, `encoding` in einer UTF-8-Locale);
    - `R/report.R:138` `<non-empty string> → ""` (`winslash`, unter Linux wirkungsgleich, BL-158; unter Windows deckt es die Prüfung auf drei Betriebssystemen ab).
  - **Teilabgleich von Attributnamen:** `R/failures.R:271` und `R/report.R:118` `TRUE → FALSE` (`exact`).
  - **Meldungs- und Beschriftungstexte**, deren Wortlaut die Spec nicht festlegt. Die Tests prüfen das Argument, die Position, die Zahl oder das Niveau:
    - `R/failures.R:164` (zweimal), `:199`, `:200`, `:270`, `:292`, `:294`;
    - `R/failures.R:467` (dreimal) und `:473` (`print()`, Nr. „Tests und Prüfzeit“ verlangt nur Zählungen, Grenze und unsichtbare Rückgabe);
    - `R/failures.R:487`, `:488`, `:489`, `:493` (Beschriftungen; das Niveau bleibt in der Beschriftung der Itemtabelle);
    - `R/report-sections.R:10`, `:17`, `:19`, `:24`.
- **BL-158, Teil `R/report.R`:** `R/report.R:137` `<non-empty string> → ""` (Anfang der Warnung zu `output_file`) und `:140` `FALSE → TRUE` (`call.`) sind `Killed`.

## QA

- QA lief einmal, in Runde 1, ohne Befund (`QA.md` Abschnitt 3). Beide M4a-Suiten sind im Gate r2 grün: 55 und 1.238 Erwartungen, Seed 20261213.
- Es gibt keinen reproduzierenden roten QA-Test. QA-M1b-004 und QA-M3c-E2E-3 sind nach E1 grün (26 und 219 Erwartungen).
- QA prüft in QA-M4a-E2E die Maskierung des Backticks (`QA.md` Abschnitt 2 Nr. 3). Der Mutant zu `R/report-sections.R:45` überlebt sie trotzdem. Er entfernt das Zeichen, statt es zu maskieren; das hält der Test offenbar nicht fest (E7).

## Eigene Prüfläufe

Alle Proben lagen unter `orchestrator/handoff/M4a/.probe-r2/` und sind gelöscht. R 4.6.1, `pkgload::load_all()` aus dem Arbeitsbaum, ohne Schreibzugriff auf versionierte Dateien.

**A. Diff ohne Git.**

- **Leser:** Eigener Leser für lose Objekte und Packs (Index v2, OFS- und REF-Deltas), mit SHA-1-Prüfung je Objekt.
- **Commits:**
  - `plan/M4a` ist ein annotierter Tag (`480f56ac`) auf `7132653`.
  - Erste Eltern ab HEAD: `af1f53d` (Gates r2) ← `97a1fd2` (Rework r2) ← `b5d4775` (Review r1) ← `0f96835` ← `ed45546` ← `770f07d` ← `a5baef2` ← `7132653`.
  - Der Baum wächst von 1.143 auf 1.179 Dateien.
- **Rework** `b5d4775` → `97a1fd2`: 17 Pfade, davon fünf unter `orchestrator/state/` und `STATUS.md`. Die übrigen elf stehen unter „Rework des Builders“.
- **Arbeitsbaum gegen HEAD:**
  - Abweichend sind `STATUS.md` und `orchestrator/state/summary.json` (Orchestrator).
  - Dazu kommen sieben QA-Dateien früherer Meilensteine und von M4a, die im Arbeitsbaum CRLF tragen. Nach CRLF → LF sind sie bytegleich mit ihren Blobs (`* text=auto eol=lf`).

**B. Bytes zu E1 und E5.**

- SHA-256 des Originals und der drei Kopien: `5b8e2bd0a54a4481c45caabb578aa3bfc1e590e157479607a1c07e4d32a0f7b2`, Bytes identisch.
- `diff -u` der vier Manifeste vor und nach dem Rework: je ein Hunk mit zwei Zeilen.
- `tools::sha256sum()` der zwei Dateien im Ordner der Musterliste gleicht beiden Zeilen von `SHA256SUMS`.

**C. Mutationsbericht.**

- Mit jsonlite gelesen: Status je Datei und Mutant mit Zeile, Spalte, `mutatorName` und Ersatz.
- Die Quelle im Bericht habe ich gegen den Arbeitsbaum geprüft.
- Unter den 51 RuntimeErrors scheitern 16 beim Laden (`parse()`); 35 haben keinen `statusReason` und sind Fehler zur Testzeit.

**D. Verhalten der Überlebenden.**

- **Aufbau:** Je Mutant habe ich die eine Quellzeile mit `sub(fixed = TRUE)` ersetzt, die Datei in eine Umgebung mit Elternteil `asNamespace("llmsa")` ausgewertet und die Funktion im Namensraum vertauscht. Aufrufe liefen über `llmsa::msa_failures()`; den Verteiler und den Formatter habe ich direkt aufgerufen.
- **Ergebnisse:**

  | Mutant | Produkt | Mutant |
  | --- | --- | --- |
  | `R/failures.R:314` `TRUE → FALSE` | `refusal` ×3 | `parse_error` ×2, `refusal` |
  | `R/failures.R:196` Spalte 53 `TRUE → FALSE`, Muster `(?<=I )cannot` | `refusal` | „cannot compile pattern "lb": TRE pattern compilation error 'Invalid regexp'“ |
  | `R/report-sections.R:14` `FALSE → TRUE` | benannter Fehler an Position 1 | Abschnitt „Foreign“ angenommen |
  | `R/report-sections.R:45` | `m&#96;1` | `m1` |
  | `R/failures.R:504` `!<condition> → <condition>` | „not requested.“ / „not estimated (too_few_events).“ | „not requested ().“ / „not estimated.“ |
  | `R/failures.R:176` Spalte 22 | 2 Zeilen | „`runs` contains 1 duplicated call(s).“ |
  | `R/failures.R:176` Spalte 61 | 2 Zeilen | „`runs` contains 1 duplicated call(s).“ |
  | `R/failures.R:263` `NULL → NA` | kein Attribut `design` | `design = NA` |
  | `R/failures.R:132` `\|\| → &&`, `by = list("model")` | benannter Fehler zu `by` | „invalid subscript type 'list'“ |
  | `R/failures.R:335` `x[<i>] → x[<i> + 1L]` | Kennungen `i1,i2` | `i1,NA` |
  | `R/failures.R:238`, `:236` | — | über 4.000 Antworten `identical()` (Anteil `ambiguous` 0,54) |

- `$refusal_validation$precision` ohne `labels` ist im Produkt `double`.

**E. BL-172 im Weg des Mutationsadapters.**

- **Aufbau:** `callr::r()` mit `testthat::test_dir(tests/testthat, filter = "^report$", load_package = "source")`, ohne `NOT_CRAN` und ohne `_R_CHECK_PACKAGE_NAME_`, wie `orchestrator/lib/r-mutation.R:204–226`.
- **Ergebnis:**
  - „the validation report renders“: 4 Erwartungen, nicht übersprungen, 0 Fehlschläge.
  - Die zwei anderen Blöcke: 8 und 24 Erwartungen.
- Der Bericht selbst nennt keine Testnamen.

## Backlog

- **Neu:** BL-182 (E7).
- **Erledigt:** BL-172 (Prüflauf E).
- **Stand nachgetragen:**
  - BL-158: Teil `R/report.R` erledigt, Teil `R/parse.R` in M4b;
  - BL-181: Nr. 5 erledigt, Nr. 1 bestätigt, Nr. 2 jetzt möglich;
  - BL-86 (E6).
- **Nicht im Backlog:** E1 ist erledigt und steht in ADR-073.
