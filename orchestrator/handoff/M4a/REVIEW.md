# REVIEW — M4a, Runde 1

Rolle: Reviewer · Phase: `50-code-review` · Runde: 1 · Stand: 13.12.2026 · Gegenstand: Diff seit `plan/M4a` (Commit `7132653`) bis HEAD `0f96835` (Gates r1 nach QA) · Gate-Fakten: `orchestrator/state/M4a/gates.json`, Runde 1, 13.12.2026 19:19, SHA `ed45546`. Es gibt keine `ARBITER.md`, keine `PLAN-UPDATE.md`, keine `REVIEW-INPUT.md` und keine `MUT-EQUIV.json`. Keine Git-Kommandos; den Diff habe ich ohne Git aus den Objekten unter `.git` gelesen (Prüflauf A).

## Ergebnis

**Verdict REWORK, ein blocking-Befund (E1).**

- **Gates:** lint, tests und mutgate sind `fail`, deps, trace, territory, golden-adr und mutfull `pass`; `result = fail`.
  - Alle drei roten Gates haben dieselbe Ursache (E1): Die Kopien von ANK-TOL unter `inst/validation/` und ihre Hashwerte stehen noch auf dem Stand vor der ACCEPTANCE von M4a.
  - Code und Tests von M4a sind im Gate grün.
  - mutgate brach vor dem ersten Mutanten ab. Es gibt keinen Mutationsbericht und damit keine Überlebenden zu nennen.
- **Ursache von E1:** ADR-071 Nr. 2.3 aus dem Plan-Review hatte die Kopien für unverändert erklärt. Der Builder hat sich daran gehalten und den Konflikt gemeldet. ADR-073 ersetzt die Festlegung; die Abhilfe liegt in `inst/validation/` und ist im Builder-Territorium.
- **Spec:**
  - K-M4a-1 bis K-M4a-7 sind umgesetzt, ihre Abnahmetests im Gate grün.
  - ADR-070 und ADR-071 Nr. 3 bis 8 sind eingehalten.
  - Die Dokumentationsliste von docs/05 §M4a ist vollständig.
  - BL-57, BL-158 (Teil `R/report.R`) und BL-172 sind umgesetzt.
- **Eigene Belege:**
  - Die Abhilfe nach ADR-073 an einer Kopie des Arbeitsbaums: genau sieben geänderte Dateien (Prüflauf B).
  - Danach ist jede im Gate rote Testdatei grün, `R CMD build` und beide Prüfungen wie im Gate lint enden mit „Status: 1 NOTE“ (Prüflauf C).
  - Die übrigen Tests bleiben grün (Prüflauf D).
- **MUT-EQUIV:** keine Anträge, daher keine `MUT-EQUIV-APPROVED.json`.
- **Nonblocking, alle minor:**
  - E2: Ein Unit-Test ersetzt `system.file` und scheitert am installierten Paket. Die CI wird nach dem Push rot, die Gates zeigen es nicht.
  - E3: Sechs Blöcke unter 0,05 s tragen `skip_in_cran_like_check()`.
  - E4: eigener Wortlaut ohne Kennzeichnung in `test-report-sections.R:118–120`;
  - E5: `SHA256SUMS` des neuen Ordners nennt `QUELLE.txt` nicht.
  - E6: [INFRA] Socket in der Builder-Sandbox.
- **Backlog:**
  - Neu: BL-181 (E2 bis E5).
  - Stand nachgetragen: BL-57, BL-158, BL-172 und BL-86 (E6).

### An den Betreiber

1. **ANK-TOL und seine Kopien (E1, ADR-073).**
   - Die ACCEPTANCE hat einen Anker geändert, von dem drei installierte Kopien mit Hashprüfung im vollen Modus liegen. Weder der Plan noch das Plan-Review haben das bemerkt.
   - ADR-073 Nr. 5 verlangt künftig, dass der Plan die betroffenen Kopien nennt. Ob das zusätzlich in `orchestrator/LESSONS.md` oder in die Prompts gehört, entscheidet der Betreiber.
   - Nach ADR-069 Nr. 3 melde ich: Am Stand vor BUILD waren damit schon Abnahme- und QA-Tests früherer Meilensteine rot (QA-M1b-004, QA-M3c-E2E-3 und die Vignettentests). Geändert werden muss keiner von ihnen.
2. **CI nach dem Push (E2).**
   - `tests/testthat/test-failures.R:237` endet am installierten Paket mit einem Fehler. Die CI prüft mit `NOT_CRAN: true` und wäre auf allen drei Betriebssystemen rot.
   - Die Abhilfe liegt nur im Test; das Rework darf sie nicht vornehmen.
   - Vorschlag: Betreiber-Commit vor dem Push, wie bei BL-167 und BL-170 (BL-181 Nr. 1).
3. **Einstufung von E3.**
   - Nach dem Wortlaut von ADR-067 Nr. 4.4 ist ein Skip, den keine Auswahlregel deckt, ein blocking-Befund.
   - Ich habe herabgestuft: Die Abhilfe liegt nur im Test, alle Blöcke laufen in Gate, Mutationslauf und CI, und ADR-067 Nr. 4.7 sieht die Neuerzeugung der Liste vor jeder Einreichung vor.
   - Will der Betreiber das anders, braucht es eine Entscheidung, wer die Tests ändert.
4. **Dauer des Mutationslaufs.**
   - Nach der Abhilfe läuft mutgate über 821 Mutanten; der Vorlauf dauerte 367,7 s.
   - In M4r brauchten 928 Mutanten 49.478 s. Grob geschätzt sind es hier rund 12 Stunden; das ist nicht gemessen.

### Ablauf

REWORK: Der Builder setzt in Runde 2 ADR-073 Nr. 2 bis 4 um. Danach laufen die Gates einschließlich des Mutationslaufs, dann das Code-Review Runde 2.

## Gelesen

- **Rollen und Protokoll:** `AGENTS.md`, `CLAUDE.md`, `IMPLEMENTATION-RULES.md`, `contracts/PROTOCOLS.md`, `orchestrator/handoff/SCHEMA.md`, `orchestrator/LESSONS.md`.
- **Spezifikation und ADRs:**
  - docs/05 §M4a ganz (Z. 309–448), docs/01 §6 und §7 (Daten).
  - ADR-070, ADR-071 und ADR-072; aus ADR-069 Nr. 3, 5, 6 und 20.
  - Zu Ressourcen, Prüfzeit und Tests: ADR-021, ADR-026 Nr. 2, ADR-049 Nr. 6, ADR-055 Nr. 4, ADR-067 Nr. 4 und ADR-019 Nr. 1 und 2.
- **Handoff:**
  - `PLAN.md`, `PLAN-REVIEW.md` und `verdict-plan.json` (M4a, Runde 1);
  - `CRITERIA.json` mit K-M4a-1 bis K-M4a-7 und ACC-1 bis ACC-23;
  - `QA.md`.
- **Builder:** `PROGRESS.md`, Abschnitt M4a (Z. 3–270), und `NEWS.md`.
- **Gates:**
  - `gates.json` und alle `gate-*.log` unter `orchestrator/state/M4a/`;
  - `reports/mutation/unmutated.json`, das einzige Mutationsartefakt;
  - `orchestrator/state/M4a/shots/` ist leer.
- **Diff:** jede geänderte Datei ganz (Prüflauf A). Dazu die Erzeuger `data-raw/make_validation_{numeric,latent,m1d,planning}.R` und `inst/validation/sim/planning_rule.R`.
- **Backlog:** die Einträge aus docs/05 §M4a „Backlog in diesem Meilenstein“, dazu BL-86, BL-171 und BL-177.

## Gates (Fakten)

| Gate | Status | Detail |
| --- | --- | --- |
| deps | pass | |
| lint | fail | `R CMD build` scheitert an `validation.Rmd` [latent-setup]: „Latent validation SHA-256 mismatch: …/reference/anchors/ANK-TOL.json“ (`gate-lint.log` Z. 18–33). `llmsa.Rmd` mit dem neuen Abschnitt baut (Z. 13–14). |
| tests | fail | siehe unten |
| trace | pass | „alle Kriterien sind wörtlich und beidseitig verknüpft“ |
| territory | pass | letzter Diff sauber (QA, Runde 1, Basis `770f07d`) |
| mutgate | fail | unmutierter Vorlauf rot, kein Mutant gelaufen (`gate-mutgate.log` Z. 3–31) |
| golden-adr | pass | „Änderung und ADR liegen im selben Meilenstein“ |
| mutfull | pass | „nicht fällig in M4a“ |

- **tests** (Erwartungen, `gate-tests.log` Z. 1197, 14526, 14592, 14813, 15170):

  | Ordner | PASS | FAIL | WARN | SKIP |
  | --- | ---: | ---: | ---: | ---: |
  | testthat | 13.041 | 8 | 0 | 1 |
  | acceptance | 19.902 | 704 | 8 | 0 |
  | simulation | 226 | 2 | 0 | 0 |
  | e2e | 3.220 | 2 | 0 | 0 |
  | fuzz | 14.805 | 0 | 1 | 0 |

  - **Rote Dateien**, alle mit „SHA-256 mismatch“ zu ANK-TOL oder einem Folgefehler davon:
    - tests/testthat: `test-validation-bias.R`, `test-validation-latent.R`, `test-validation-numeric.R`;
    - tests/acceptance: die Vignettentests K-M1a-4, K-M1a-7, K-M1b-7, K-M1c-5, K-M1d-7, K-M3a-7 und K-M3c-6 und die Bautests K-M4q-6 und K-M4q-7;
    - tests/simulation: `test-plan-satterthwaite.R`;
    - tests/e2e: QA-M1b-004 und QA-M3c-E2E-3.
  - **M4a im Gate:**
    - Abnahme: K-M4a-1 24, K-M4a-2 9, K-M4a-3 12, K-M4a-4 10, K-M4a-5 17, K-M4a-6 26 und K-M4a-7 11 Erwartungen, alle grün.
    - Unit-Tests: `test-failures.R` 483, `test-failures-decomposition.R` 45, `test-report-sections.R` 205, `test-report-output-file.R` 71, `test-report-provenance.R` 88 und `test-report.R` 36 Erwartungen.
    - QA: `test-m4a-qa-e2e.R` 55 und `test-m4a-qa-fuzz.R` 1.238 Erwartungen.
    - `m0-api-snapshot` (ANK-02) ist grün mit 259 Erwartungen.
  - Der Skip ist wie bisher `test-backends.R:32` (ellmer installiert). Die Warnungen stehen nur in Tests früherer Meilensteine.
- **mutgate:**
  - 821 Mutanten in `R/failures.R`, `R/report-sections.R` und `R/report.R` (Z. 2).
  - Der unmutierte Lauf dauerte 367,7 s, mit 929 Tests, davon 19 fehlgeschlagen und 7 abgebrochen (Z. 3).
  - Abbruch vor dem ersten Mutanten, weil schon unmutiert 26 Tests scheitern (Z. 30). Es sind dieselben Dateien wie im tests-Gate, ohne die nach `MUT_TEST_EXCLUDE` ausgelassenen.

## Einwände (Runde 1)

- [E1] (blocking) Gates lint, tests und mutgate (fail; `gate-lint.log` Z. 18–33, `gate-tests.log` Z. 1197, 14526, 14592, 14813, `gate-mutgate.log` Z. 3–31); ADR-021; ADR-026 Nr. 2; ADR-073 — **Befund:** Alle drei roten Gates haben eine Ursache.
  - `reference/anchors/ANK-TOL.json` hat seit der ACCEPTANCE von M4a die SHA-256 `5b8e2bd0…f7b2` (Eintrag `decompose_min_events`, ACC-3).
  - Die bytegleichen Kopien unter `inst/validation/{numeric,latent,m1d}/anchors/ANK-TOL.json` und die Hashwerte in den vier `SOURCES.json` (numeric, latent, m1d, planning) stehen noch auf `dfa241fe…51fd`.
  - Mit gesetztem `REPO_ROOT` brechen die Leser deshalb benannt ab („Latent validation SHA-256 mismatch“, „Validation SHA-256 mismatch“, „Planning SHA-256 mismatch“): lint im Bau von `validation.Rmd`, tests in 15 Dateien früherer Meilensteine, mutgate im Vorlauf.
  - Der Builder hat ADR-071 Nr. 2.3 befolgt („bleiben unverändert“) und den Konflikt mit Beleg am Stand vor BUILD gemeldet (`PROGRESS.md` Z. 206–238). Die Festlegung war falsch; ADR-073 ersetzt sie.
  - Die Spec schweigt zu `inst/validation/`; ein Widerspruch zwischen Spec-Stellen liegt nicht vor, daher kein ESCALATE.

  — **Vorschlag:** Rework nach ADR-073 Nr. 2 bis 4.
  - Kopien und Manifeste mit `Rscript data-raw/make_validation_numeric.R`, `make_validation_latent.R` und `make_validation_m1d.R` neu erzeugen.
  - In `inst/validation/planning/SOURCES.json` nur die zwei Hashwerte von ANK-TOL übernehmen, aus dem Manifest von `Rscript data-raw/make_validation_planning.R --out <temporäres Verzeichnis>`.
  - Erwartet sind genau sieben geänderte Dateien, in den Manifesten nur die Hashzeilen: latent Z. 32–33, m1d Z. 68–69, numeric Z. 32–33, planning Z. 26–27.
  - Keine Änderung an Tests, Driftprüfungen, Toleranzen, Ankern oder `inst/extdata/`.
  - Beleg in `PROGRESS.md`. An einer Kopie geprüft (Prüfläufe B bis D).
- [E2] (minor) `tests/testthat/test-failures.R:237`; ADR-067 Nr. 4.4 (a); docs/05 §M4a, Release-Bedingungen (Z. 448); `.github/workflows/R-CMD-check.yaml:26`, `:39` — **Befund:** Der Block „custom pattern lists are checked and re-read on every call“ ersetzt `system.file` mit `local_mocked_bindings(system.file = function(...) "", .package = "llmsa")`.
  - Das gelingt nur unter `pkgload::load_all()`, das eine eigene Fassung von `system.file` in die Importumgebung des Pakets legt.
  - Am installierten Paket hat der Namensraum keine solche Bindung. Der Block endet dort mit „Can't find binding for `system.file`“, als einziger Fehler unter 499 Blöcken (Prüflauf E).
  - Test-Gate und Mutationslauf laden aus dem Quellstand; das Gate lint überspringt den Block (`skip_in_cran_like_check()`). Die CI aber prüft mit `NOT_CRAN: true` am installierten Paket und meldet nach dem Push auf allen drei Betriebssystemen „checking tests … ERROR“ (gefolgert aus dem Nachstellen, nicht in der CI beobachtet).
  - Eine Abhilfe nur im Produkt habe ich nicht gefunden. Eine Bindung `system.file <- NULL` im Namensraum heilt das installierte Paket, nimmt aber unter `load_all(export_all = TRUE)` den Hilfsfunktionen der Tests die Fassung von pkgload: Allein in `test-failures.R` werden zwei Blöcke rot (Prüflauf E).
  - Verwandt: Die vier Blöcke in `test-failures-decomposition.R` überspringen außerhalb des Quellstands (`helper-failures.R:33–36`) und laufen deshalb in der CI nicht.

  — **Vorschlag:** Nicht im Rework, denn es ist eine Teständerung.
  - Betreiber-Commit vor dem Push, sonst Builder beim nächsten Eingriff: die Attrappe auf eine interne Funktion richten, über die das Produkt den Pfad der Vorgabeliste holt.
  - Die Zerlegungstests nach E1 auf die installierte Kopie von ANK-TOL zurückgreifen lassen, wie `numeric_anchor()` (`helper-validation-numeric.R:2–9`).
  - Neu BL-181 Nr. 1 und Nr. 2.
- [E3] (minor) ADR-069 Nr. 6; ADR-067 Nr. 4.3, Nr. 4.4 (c), Nr. 4.7; `tests/testthat/test-failures.R:19`, `:66`, `:138`, `:217`, `:307`, `:326` — **Befund:** Diese sechs Blöcke beginnen mit `skip_in_cran_like_check()`, rendern nicht und rechnen keinen Fit.
  - Sie dauern am Tarball 0,008 bis 0,039 s und in einem zweiten Lauf am Quellstand 0,012 bis 0,036 s (Prüflauf F). Die Auswahlregel nach ADR-069 Nr. 6 (ab 0,05 s) deckt sie nicht.
  - Die übrigen geschützten Blöcke sind gedeckt: Sie rendern einen Bericht, rechnen mit `decompose = TRUE` (docs/05 Z. 422) oder liegen mit 0,045 bis 0,095 s an oder über der Schwelle.
  - Nach dem Wortlaut von ADR-067 Nr. 4.4 wäre das blocking. Ich stufe herab:
    1. Die Abhilfe liegt nur im Test.
    2. Alle sechs Blöcke laufen in Test-Gate, Mutationslauf und CI.
    3. ADR-067 Nr. 4.7 lässt den Betreiber die Liste vor jeder Einreichung am Tarball neu messen und neu erzeugen.
    4. Ohne den Aufruf kämen in der Prüfung wie auf CRAN zusammen rund 0,11 s dazu, weit unter 1,5 s.
  - `:217` hält zugleich E2 aus der Prüfung wie auf CRAN heraus.

  — **Vorschlag:** beim nächsten Eingriff in die Datei oder bei der Pflege vor der Einreichung den Aufruf in diesen Blöcken entfernen; in `:217` erst nach der Abhilfe zu E2. Neu BL-181 Nr. 3.
- [E4] (minor) ADR-019 Nr. 1 und Nr. 2; docs/05 §M4a Nr. 6.4; `tests/testthat/test-report-sections.R:118–120` — **Befund:** Die drei Erwartungen suchen den eigenen Wortlaut des Satzes zur Verweigerungserkennung im HTML: „weighted precision 100.0 %“, „weighted recall 100.0 %“, „4 labelled responses“.
  - Die Werte sind unabhängig hergeleitet: eine gelabelte Verweigerung, die erkannt wird, und vier Labels.
  - Für den Wortlaut gibt es keine unabhängige Referenz. Er ist aber nicht als eigene Ausgabe gekennzeichnet, anders als `test-report-output-file.R:52`.
  - Das Produkt ist richtig: Nr. 6.4 verlangt einen Satz mit gewichteter Precision, gewichtetem Recall und der Zahl der gelabelten Antworten.

  — **Vorschlag:** beim nächsten Eingriff Kommentar „Own-output contract“ an Z. 118–120. Neu BL-181 Nr. 4.
- [E5] (minor) docs/01-fachspezifikation.md Z. 75 („`SHA256SUMS` (eine Zeile je Datei)“); `inst/extdata/llmsa-refusal_2026-12-12/SHA256SUMS`; ADR-072 Nr. 1 — **Befund:** `SHA256SUMS` nennt nur `refusal_patterns.csv`. In allen vier übrigen Ordnern unter `inst/extdata/` nennt die Datei auch `QUELLE.txt`.
  - docs/05 §M4a Nr. 2.1 verlangt nur, dass `SHA256SUMS` und `QUELLE.txt` neben der Liste liegen.
  - Der Abnahmetest prüft nur die Zeile der Liste (`test-m4a-1-precedence-calls.R:28–32`).
  - Die Liste selbst ist bytegleich mit der Spec: SHA-256 `f22c6d1e…2348`, 728 Bytes, LF.

  — **Vorschlag:** in Runde 2 empfohlen, weil der Builder ohnehin ändert: die Zeile für `QUELLE.txt` ergänzen und ADR-072 Nr. 1 nachtragen (Golden-Datei, golden-adr). Sonst entscheidet der Betreiber. Neu BL-181 Nr. 5.
- [E6] (minor) [INFRA] `PROGRESS.md` Z. 240–267 (M3d-BUILD-INFRA-01); BL-86 — **Befund:** In der Builder-Sandbox endet `tests/acceptance/test-m3d-6-report-conventions.R:119` (K-M3d-6) mit „System failure for: socket() (Operation not permitted)“, weil `httr2::req_dry_run()` dort keinen Socket öffnen darf. Die Ursache liegt außerhalb des Builder-Territoriums. Im tests-Gate ist K-M3d-6 grün (52 Erwartungen, `gate-tests.log` Z. 8254). — **Vorschlag:** keine Maßnahme am Produkt; Stand bei BL-86 nachgetragen.

## Prüfung nach Gesichtspunkten

### Spec- und Vertragstreue

- **K-M4a-1** (docs/05 Nr. 1, Nr. 2; ADR-070; ADR-071 Nr. 1, 3, 4, 5):
  - **Signatur:** `msa_failures(runs, by = c("model", "prompt"), conf_level = 0.95, decompose = FALSE, refusal_patterns = NULL, levels = NULL, labels = NULL)` (`R/failures.R:129–131`).
  - **Vorrang:**
    - `timeout` nur in Zeilen mit belegtem Fehlertext, der nicht mit `Empty response:` beginnt (ACC-4; `:296–304`). `ok` nie bei einem solchen Fehler (`:305`).
    - Danach `truncated` und `content_filter` aus `finish_reason` (`:306–307`). `empty` auch aus dem Fehlerpräfix ohne Spalte `response` (ADR-070; `:297`, `:308`), mit `finish_reason_unknown` (`:311`).
    - Erste passende Musterzeile in Listenfolge (`:312–317`), dann `out_of_scale` (`:318`).
    - `ambiguous` nur mit `levels` und Spalte `response` (`:319–322`). Die Wortsuche in `msa_failure_ambiguous()` (`:225–247`) zerlegt wie `parse_choice(whole_word = TRUE)` (`R/parse.R:136–163`) in Folgen von Buchstaben und Ziffern nach `tolower()`, nimmt an jeder Position die längste Stufe und verbraucht die Wörter (ACC-8).
  - **Leerraum und „belegt“** nach ACC-6: `msa_failure_present()` (`:169`) und `^[ \t\r\n]*$` (`:308`); eine Stufe nur bei zeichengleichem Text (`:305`).
  - **`finish_reason`** nur als einzelner Text der obersten Ebene, in Kleinbuchstaben, gelesen mit `jsonlite::parse_json()` (ACC-7; `:208–223`). Ohne jsonlite ein benannter Fehler, sobald ein Eintrag belegt ist (Nr. 1.7; `:212–214`).
  - **Import** (ACC-11; ADR-071 Nr. 3.2):
    - Ein belegter `status` ersetzt beide Felder (`:323–324`); ohne Spalte `status_detail` ist das Detail `NA`.
    - Unbekannte Codes und `ok` ohne Wert sind Fehler mit der Zahl der Zeilen (`:291–294`).
    - Mehrfache Aufrufe zählen als verschiedene mehrfache Schlüssel (`:268–270`); die Schlüssel sind längencodiert (`:172–179`).
  - **Arme nur auf einer Seite** sind ein Fehler (ADR-071 Nr. 4; `:276–278`).
  - **`$calls`** nach ADR-071 Nr. 5:
    - `block` wird bei Bedarf mit 1 ergänzt (`:265`); `status` und `status_detail` gibt es genau einmal (`:325–326`).
    - Planaufrufe ohne Zeile folgen in Planfolge, mit `NA` in allen Feldern außer dem Schlüssel (`:327–341`).
- **K-M4a-2** (Nr. 3; ADR-071 Nr. 1.9, 3.3, 7):
  - `$summary` (`:346–379`) ordnet die Gruppen mit `order(method = "radix")` auf dem Text in UTF-8 und hat Zeilen auch für Gruppen nur aus `not_run` oder Backendfehlern.
  - Zählungen sind `integer`, `prop_items` und `upper` sind `double` mit `NA_real_`.
  - `upper` ist 1 bei x = n, `-expm1(log1p(-conf_level) / n)` bei x = 0 und sonst `qbeta(conf_level, x + 1, n - x)`, also die exakte einseitige Grenze.
  - Der leere Lauf hat mit `by = character()` eine Zeile, sonst keine.
- **K-M4a-3** (Nr. 4; ACC-14, ACC-15):
  - Itemzahlen (`:363–367`) und Zerlegung (`:433–437`) sehen nur die inhaltlichen Codes.
  - `$backend` (`:381–399`) hat nur `timeout` und `backend_error`, `window` aus den ersten 13 Zeichen. `first` und `last` sind die Ränder der Bytefolge; eine Gruppe nur aus fehlenden Zeitstempeln ergibt `NA` ohne Warnung (ADR-071 Nr. 8.8).
- **K-M4a-4:** Das Produkt liest keine AP1-Datei; die Abnahme ist im Gate grün (10 Erwartungen).
- **K-M4a-5** (Nr. 7.3; ADR-071 Nr. 1.13, 3.3; ADR-072 Nr. 2):
  - `labels` werden über `run_id` als Text verbunden; jede Kennung steht einmal in `labels` und genau einmal in `runs` (`:410–415`).
  - Erkannt heißt `refusal` (`:416`). Ein Nenner 0 ergibt `NA` (`:419`).
  - Die Gewichte sind `min(prob) / prob` (`:421`). Der gemeinsame Faktor kürzt sich im Quotienten heraus, die Formel ist die aus Nr. 7.3.
  - Leere `labels` ergeben `"validated"`, `n_labelled` 0 und viermal `NA`.
- **K-M4a-6** (Nr. 6; ADR-071 Nr. 6, 8.4, 8.7):
  - `sections = NULL` ist das letzte Argument (`R/report.R:96`) und wird vor Ausgabeziel und Warnung geprüft (`:105`).
  - Der Verteiler (`R/report-sections.R:3–28`) sucht nur im Namensraum in der Folge der Klassen. Er nennt die Position eines ungültigen Elements und lehnt die reservierten Titel nach Nr. 6.5 ab.
  - Die Vorlage gibt nur aus und nummeriert ab 10 (`inst/templates/validation_report.Rmd:289–300`).
  - Der Abschnitt von `msa_failures()` (`R/failures.R:477–510`) hat die Folge aus Nr. 6.4:
    - Aufrufe mit den vorkommenden Codes;
    - Items mit dem Niveau in der Beschriftung;
    - `$backend` nur mit Zeilen;
    - Satz zur Verweigerungserkennung;
    - Satz zur Zerlegung, der nur `n_events`, `n_nonevents` und `min_events` druckt (ADR-071 Nr. 6).
  - Zählungen erscheinen mit `formatC(format = "d", big.mark = "")`, Prozente mit `formatC(…, decimal.mark = ".")`, unabhängig von `OutDec` (`R/report-sections.R:30–39`). Text aus den Daten wird maskiert (`:41–51`).
- **K-M4a-7** (Nr. 5; ADR-071 Nr. 1.15, 3.1, 7):
  - Die Parameterzahl ist 1 plus die Faktoren Item, Prompt und Modell mit mindestens zwei Stufen unter den inhaltlichen Aufrufen; `min_events` ist `10L` mal diese Zahl und steht in jedem Status (`:438–442`).
  - (a) wird vor (b) geprüft (`:445–457`).
  - Der Fit läuft auf den inhaltlichen Zeilen in ursprünglicher Folge ohne Planattribut, mit `type = "binary"` und `levels = c("ok", "non_evaluable")` (`:458–460`).
  - Die Felder stehen in fester Folge. `reason` und `fit` bleiben `NULL`-Elemente (`:440`).
- **Hinweise ADR-071 Nr. 8:**
  - Das Beispiel rechnet ohne `meta` (`:122–127`), der Vignettenabschnitt nur mit jsonlite.
  - Die Vorgabeliste wird mit `encoding = "UTF-8"` gelesen (`:185`).
  - Neue Kommentare nennen keine Kennungen.
  - `sections = f` endet an Position 1; ein doppelter Eintrag in `by` ist ein Fehler (`:132–136`).
- **Dateien** (docs/05 Z. 428):
  - Unter `R/` ändern sich nur `failures.R` (neu, 510 Zeilen), `report-sections.R` (neu, 56 Zeilen) und `report.R`.
  - Die übrigen geänderten Dateien stehen in der Liste; dazu kommen ADR-072, `PROGRESS.md` und die QA-Dateien.
  - `inst/validation/` ist unverändert. Genau das ist E1.

### Dokumentation (docs/05 Z. 410–417)

- **`?msa_failures`** (`R/failures.R:1–121`) nennt:
  - die elf Codes in Vorrangfolge und die inhaltlichen Ausfälle;
  - die Grenze auf Itemebene mit Begründung (abhängige Wiederholungen) und Backendfehler nur beschreibend;
  - Ablageort der Liste und „not validated“ ohne `labels`;
  - die Bedingungen der Zerlegung und Clopper und Pearson (1934);
  - dass nicht auswertbare Antworten weder ersetzt noch geschätzt werden.
- **`?msa_report`** beschreibt `sections` (`R/report.R:69–74`).
- **Vignette:** `vignettes/llmsa.Rmd` hat den Abschnitt „Non-evaluable responses“ mit einem Aufruf und den drei Lesarten, sonst keine Änderung.
- **`NEWS.md`** hat je einen Eintrag für `msa_failures()` und `sections`; `_pkgdown.yml` führt `msa_failures` im Referenzindex.
- **ADR-069 Nr. 5:** Die neuen Texte enthalten keine Wörter aus dem Arbeitsablauf und keine Kennungen. Treffer gibt es nur in älterem Text (`man/msa_report.Rd:87`, `NEWS.md:167`, `:227`; BL-177). Für die Zahl 10 nennen Hilfe und Bericht keine Literaturquelle (ADR-071 Nr. 2.3).

### Backlog in diesem Meilenstein (docs/05 Z. 430–434)

- **BL-172:**
  - `tests/testthat/test-report.R:2` beginnt mit `skip_in_cran_like_check()`, `skip_on_cran()` ist entfernt.
  - Nach `helper-cran-check.R:14–18` läuft der Block im Mutationslauf. Belegt ist das erst mit dem nächsten Mutationsbericht.
- **BL-158, Teil `R/report.R`:**
  - `test-report-output-file.R:51` prüft `conditionCall()` der Warnung auf `NULL`.
  - `:52–53` prüfen den gekennzeichneten Anfang ihres Textes.
  - Nichts wurde entfernt (Prüflauf A).
- **BL-57:** `sections = NULL` steht am Ende mit Vorgabewert. `test-report-provenance.R:117–119` prüft die zwei letzten Formals und `NULL` als Vorgabe.

### API-Diff

- **Exporte:** `NAMESPACE` bekommt `export(msa_failures)` und `S3method(print, msa_failures)`.
- **Argumente:** Nur `msa_report()` bekommt ein Argument, am Ende mit Vorgabe.
- **ANK-02:** Der Anker ist unverändert. Die Obermengenprüfung `m0-api-snapshot` ist im Gate grün (259 Erwartungen).
- **Verhalten:** Ohne `sections` ändert sich am Bericht nichts. Die Abnahme K-M4a-6 vergleicht die Abschnitte 1 bis 9 mit dem Bericht ohne `sections`.

### Entkernte Tests

- **Geänderte bestehende Testdateien** (Prüflauf A):
  - `test-report.R`: Skip-Art wie BL-172 verlangt.
  - `test-report-output-file.R`: nur hinzugefügte Erwartungen und das Sammeln der Bedingungen.
  - `test-report-provenance.R:117–119`: Formals mit `sections`, zusätzlich `expect_null()`.
  - Keine Erwartung ist entfernt oder gelockert.
- Abnahmetests, QA-Tests früherer Meilensteine und Anker sind seit `plan/M4a` unverändert.

### Gelockerte Konfiguration

- `DESCRIPTION`, `.Rbuildignore`, `tests/acceptance/`, `reference/anchors/` und `orchestrator/config.env` sind seit `plan/M4a` unverändert.
- **Neue Skips:**
  - `skip_in_cran_like_check()` in 18 neuen Blöcken; sechs davon deckt die Auswahlregel nicht (E3).
  - Die vier Zerlegungsblöcke überspringen außerhalb des Quellstands (E2).
  - Das Test-Gate zählt einen Skip wie zuvor.

### Harte Erwartungswerte und neue Tests

- **Unabhängige Sollwerte:**
  - Clopper-Pearson gegen `stats::binom.test()` und geschlossene Rechnung;
  - Gewichte von Hand: gewichtet tp 2, fp 4, fn 4, nachgerechnet;
  - Multiplikator der Zerlegung aus ANK-TOL statt als Literal;
  - Toleranzen aus ANK-TOL über `numeric_tolerance()`.
- **Gekennzeichnete eigene Ausgabe:** `test-report-output-file.R:52`. Ungekennzeichnet sind nur `test-report-sections.R:118–120` (E4).
- **Prüfzeit nach ADR-069 Nr. 6 und docs/05 Z. 422:**
  - In einer Prüfung wie auf CRAN laufen `msa_failures()` im Beispiel (0,003 s) und in sieben Blöcken ohne Fit und Bericht. Die aktiven neuen Blöcke brauchen je höchstens 0,014 s (Prüflauf F).
  - Alle Blöcke, die rendern oder mit `decompose = TRUE` rechnen, tragen den Aufruf.
  - `print()` hat seinen Unit-Test (`test-failures.R:379–391`).

### Erfundene Daten

- Alle Fixtures sind synthetisch und als solche benannt (`helper-failures.R:1`). Es gibt keinen Antworttext aus AP1, auch nicht in ADR-072 oder in `QUELLE.txt`.

### Golden und Anker

- `refusal_patterns.csv` ist bytegleich mit dem Codeblock aus Nr. 2.1; ADR-072 begleitet den neuen Ordner (golden-adr `pass`). Zu `SHA256SUMS` siehe E5.
- `reference/anchors/` ist seit `plan/M4a` unverändert. Die Änderung an ANK-TOL stammt aus der ACCEPTANCE (E1, ADR-073).

### Sichtbare Defekte

- **Bericht:** Der neue Abschnitt rendert. Ein Lauf am installierten Paket mit `sections` zeigt Abschnitt 10 mit beiden Tabellen und beiden Sätzen (Abnahme K-M4a-6 und `test-report-sections.R:63–122`, im Gate grün). `orchestrator/state/M4a/shots/` ist leer.
- **CI:** Die CI würde nach dem Push an E2 scheitern.

## Mutation und MUT-EQUIV

- mutgate ist rot, weil der unmutierte Vorlauf scheitert (E1). mutfull ist in M4a nicht fällig.
- **Bericht:** Unter `reports/mutation/` liegt nur `unmutated.json` (13.12.2026 19:19) mit den 26 roten Tests. Ein `mutation.json` gibt es nicht. `gate-mutgate.log` nennt keinen Mutanten.
- **Überlebende:** Keine zu nennen, weder `Survived` noch `NoCoverage`. Die Prüfung der 821 Mutanten folgt im Code-Review Runde 2.
- **MUT-EQUIV:** Es gibt keine `MUT-EQUIV.json`, daher schreibe ich keine `MUT-EQUIV-APPROVED.json`.

## QA

- QA lief einmal (Runde 1) und meldet keinen Befund (`QA.md` Abschnitt 3).
- Die neuen Suiten sind im Gate grün:
  - QA-M4a-E2E-1 bis -3 mit 55 Erwartungen;
  - QA-M4a-FUZZ-1 und -2 mit 1.238 Erwartungen;
  - Seed 20261213.
- Es gibt keinen reproduzierenden roten QA-Test. QA-M1b-004 und QA-M3c-E2E-3 sind rot wegen E1 und nach der Abhilfe grün (Prüflauf C).
- **Zwei Angaben in `QA.md` stimmen nicht (nur zur Kenntnis):**
  - Z. 8 nennt `vignettes/llm-stability.Rmd` als geändert; geändert ist `vignettes/llmsa.Rmd`.
  - Z. 11 führt die roten Gates auf fehlende `.rds`-Dateien unter `inst/validation/` zurück. Die Ursache ist der Hash von ANK-TOL (E1).

## Eigene Prüfläufe

Proben lagen unter `orchestrator/handoff/M4a/.probe-r1/` und in einer Kopie des Arbeitsbaums unter `/tmp` (ohne `.git`, ohne `orchestrator/state` und `reports`; `../quellen` und `reference/quellen` als Verweis). Alle sind gelöscht. Tests liefen mit `REPO_ROOT` auf der Kopie, `NOT_CRAN=true` und `TZ=Europe/Berlin` und, wo nicht anders gesagt, über `testthat::test_dir(load_package = "source")` wie im Test-Gate.

**A. Diff ohne Git.**

- **Leser:** Eigener Leser für lose und gepackte Objekte unter `.git`: zlib, Pack-Index v2, OFS- und REF-Deltas, SHA-1 je Objekt geprüft.
- **Commits:**
  - `plan/M4a` ist ein annotierter Tag auf `7132653`.
  - Erste Eltern ab HEAD: `0f96835` (Gates r1) ← `ed45546` (QA r1) ← `770f07d` (Gates r1 vor QA) ← `a5baef2` (Build r1) ← `7132653`.
  - Der Baum wächst von 1.143 auf 1.171 Dateien.
- **Geändert:**
  - `NAMESPACE`, `NEWS.md`, `PROGRESS.md`, `_pkgdown.yml`;
  - `R/report.R`, `inst/templates/validation_report.Rmd`, `man/msa_report.Rd`, `vignettes/llmsa.Rmd`;
  - `tests/testthat/test-report.R`, `test-report-output-file.R`, `test-report-provenance.R`;
  - Orchestratorzustand.
- **Neu:**
  - `R/failures.R`, `R/report-sections.R`, `man/msa_failures.Rd`;
  - `docs/decisions/ADR-072-…`;
  - drei Dateien unter `inst/extdata/llmsa-refusal_2026-12-12/`;
  - `tests/testthat/helper-failures.R`, `test-failures.R`, `test-failures-decomposition.R`, `test-report-sections.R`;
  - aus der QA `tests/e2e/test-m4a-qa-e2e.R`, `tests/fuzz/test-m4a-qa-fuzz.R` und `QA.md`.
- **Arbeitsbaum:** Er gleicht HEAD bis auf `STATUS.md` und `orchestrator/state/summary.json` (Orchestrator).

**B. Abhilfe zu E1 an der Kopie.**

- **Erzeuger:** Die drei Erzeuger in der Reihenfolge von ADR-073 Nr. 2 endeten mit Exit 0:
  - „Numeric validation inputs: 11 NIST tables; 5 byte-identical anchors; 224678 stored data bytes“;
  - „Latent validation inputs: 5 byte-identical anchors; SHA-256 provenance recorded“;
  - „M1d validation inputs: 11 byte-identical anchors; SHA-256 provenance recorded“.
- **Planung:** `make_validation_planning.R --out <temporär>` meldete „1 byte-identical anchor; 3 existing anchor copies reused“. Sein Block `anchors` gleicht dem im Repo bis auf die zwei Hashwerte von ANK-TOL; die Kopie von ANK-89 ist bytegleich.
- **Dateien:** Geändert sind genau die sieben Dateien aus E1, neu ist keine.
  - In den Manifesten unterscheiden sich nur die Zeilen latent 32–33, m1d 68–69, numeric 32–33 und planning 26–27.
  - Die drei Kopien sind bytegleich mit dem Original; `inst/extdata/nist-strd-anova_2026-10-22/` ist unverändert.
  - In der Probe habe ich das Planungsmanifest mit jsonlite neu geschrieben (gleiche Werte, andere Zeilenumbrüche). Die Abhilfe übernimmt nur die zwei Werte.
- **ANK-TOL alt und neu:** Verschieden sind `title`, `criteria`, `source`, `verification` und der neue Eintrag unter `value`. Die 17 bisherigen Einträge und `tolerance` sind gleich.
- **Hashsuche:** Keine versionierte Datei außer den vier Manifesten hält den alten Hash oder einen Hash der sieben Dateien fest; `PROGRESS.md` zitiert ihn nur.

**C. Die im Gate roten Dateien an der reparierten Kopie** (Blöcke; fehlgeschlagen/Fehler; bestandene Erwartungen):

| Gruppe | Ergebnis |
| --- | --- |
| tests/testthat `^validation-` (48 Blöcke) | 0 / 0; 923 |
| Abnahme K-M1a-4, K-M1a-7, K-M1b-7, K-M1c-5, K-M1d-7, K-M3a-7, K-M3c-6 (45 Blöcke) | 0 / 1; 1.128 — der Fehler ist der Git-Block von K-M1d-7 bei abgeschaltetem Git |
| K-M1d-7 mit nachgebildetem `git cat-file blob` (9 Blöcke) | 0 / 0; 514 |
| tests/simulation `test-plan-satterthwaite.R` (1 Block, 219 s) | 0 / 0; 59 |
| tests/e2e QA-M1b-004 und QA-M3c-E2E-3 (7 Blöcke) | 0 / 0; 245 |
| Abnahme K-M4q-6 und K-M4q-7 mit nachgebildetem `git ls-files -z` und `git cat-file blob` (7 Blöcke) | 0 / 0; 100 |

- **Git-Nachbildung:** `git ls-files -z` und `git cat-file blob <tag>:<pfad>` bildete eine Probedatei unter `tests/acceptance/` der Kopie mit dem Objektleser aus A nach. Andere Git-Aufrufe blieben gesperrt.
- **Gate lint nachgestellt** (`orchestrator/lib/r-check.sh` zweimal wie `config.env:206`):
  - Export der 780 versionierten Dateien der Kopie, `R CMD build --no-manual` mit `REPO_ROOT`: Exit 0.
  - `R CMD check --as-cran --no-manual` mit und ohne Suggests (`_R_CHECK_DEPENDS_ONLY_=true`): je „Status: 1 NOTE“ (Versionsnummer), Exit 0.
  - Die Vignetten wurden im vollen Modus neu gebaut, die Tests liefen 17 s.

**D. Weitere Läufe an der reparierten Kopie.**

| Gruppe | Ergebnis |
| --- | --- |
| tests/testthat ganz (499 Blöcke) | 0 / 0; 13.102; ein Skip (ellmer) |
| tests/e2e ganz (43 Blöcke) | 0 / 0; 3.245 |
| tests/fuzz ganz (28 Blöcke) | 0 / 0; 14.805; eine Warnung wie im Gate |
| Abnahme, die `inst/validation/` liest und im Gate grün war: K-M1b-4, K-M1b-7 (volle Ergebnisse), K-M1c-5 (volle Ergebnisse), K-M1c-8, K-M1d-6, K-M2-5, K-M2-6 (62 Blöcke, 637 s) | 0 / 0; 4.998; zwei Warnungen in K-M1b-4 wie im Gate (`gate-tests.log` Z. 1406, 1419) |
| Abnahme mit Kurzläufen: K-M1b-2, K-M1b-3, K-M1c-3, K-M1c-4 (41 Blöcke, 518 s) | 0 / 0; 6.293 |

**E. Tests am installierten Paket (E2).**

- **Aufbau wie in der CI:** Paket aus dem Tarball von C installiert, alle Unit-Tests des Tarballs in einem Prozess über `load_package = "installed"`, `NOT_CRAN=true`, ohne `REPO_ROOT`.
- **Ergebnis:** 499 Blöcke, 0 fehlgeschlagen, 1 Fehler, 14 übersprungen.
  - Der Fehler: `test-failures.R:237`, „Can't find binding for `system.file`“.
  - Die Skips: die vier Zerlegungsblöcke („The event-count reference is available only in the source checkout“), die Originalvergleiche der Validierung und Tests mit Aufzeichnungen, die nicht im Tarball liegen.
- **Gegenprobe mit `system.file <- NULL` in `R/failures.R`**, nur `test-failures.R`:
  - Installiert: 0 Fehler, 483 Erwartungen bestanden.
  - Unter `load_all()`: 2 Fehler in `:243` und `:328` („Numeric test anchor is missing: ANK-TOL“ aus `numeric_anchor()`). In `package:llmsa` steht dann `NULL` statt der Fassung von pkgload, und die Hilfsfunktion findet `base::system.file`.
  - Ohne die Bindung unter `load_all()`: 0 Fehler.

**F. Prüfzeit.**

- **Zeit je Block am Tarball** (Aufbau wie E) für die geschützten Blöcke von `test-failures.R`:
  - unter 0,05 s: Z. 19 0,010 s, Z. 66 0,021 s, Z. 138 0,017 s, Z. 217 0,039 s (bis zum Fehler), Z. 307 0,008 s, Z. 326 0,015 s;
  - an der Schwelle: Z. 159 0,045 s, Z. 241 0,047 s;
  - darüber: Z. 189 0,095 s, Z. 289 0,010 s und 0,059 s (stark streuend), Z. 355 0,066 s.
- **Zweiter Lauf am Quellstand** (warm, während zweier paralleler Prüfungen): die sechs Blöcke aus E3 0,012 bis 0,036 s.
- **`test-report-sections.R`:** Die geschützten Blöcke dauern 0,058 s, 0,055 s und 1,68 s (Bericht).
- **Prüfung wie auf CRAN** (`_R_CHECK_PACKAGE_NAME_` gesetzt, ohne `NOT_CRAN`):
  - Alle aktiven neuen Blöcke brauchen je höchstens 0,014 s; das Beispiel von `msa_failures()` 0,003 s.
  - Zusammen mit dem Vignettenchunk bleibt das weit unter 1,5 s (ADR-069 Nr. 6).

## Backlog

- **Neu:** BL-181 (E2 bis E5).
- **Stand nachgetragen:**
  - BL-57: `sections` am Ende mit Vorgabe;
  - BL-158: Teil `R/report.R` umgesetzt, Wirkung erst im Mutationslauf belegt;
  - BL-172: umgesetzt, Wirkung erst im Mutationslauf belegt;
  - BL-86 (E6).
- **Nicht im Backlog:** E1 ist blocking und steht in ADR-073.
