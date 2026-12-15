# REVIEW — M4b, Runde 2

Rolle: Reviewer · Phase: `50-code-review` · Runde: 2 · Stand: 15.12.2026 · Gegenstand: Diff seit `plan/M4b` (Commit `3f8c3c3`) bis HEAD `327ec4b` (Gates r2), darin das Rework `ec5d7f0` → `6647ed7` · Gate-Fakten: `orchestrator/state/M4b/gates.json`, Runde 2, 15.12.2026 22:41, SHA `6647ed7`. Es gibt keine `ARBITER.md`, keine `PLAN-UPDATE.md`, keine `REVIEW-INPUT.md`, keine `ESCALATION-M4b.md` und keine `MUT-EQUIV.json`. Keine Git-Kommandos; den Diff habe ich ohne Git aus den Objekten unter `.git` gelesen (Prüflauf A).

Runde 1 steht in `REVIEW.md` von `ec5d7f0`. Was dort geprüft ist, gilt weiter. Seit Runde 1 haben sich `R/`, `man/`, `NAMESPACE`, `NEWS.md`, `_pkgdown.yml`, `tests/`, `reference/anchors/` und `inst/` nicht geändert (Prüflauf A). Das Rework ändert nur `data-raw/make_items_ap1.R` Z. 18, `PROGRESS.md` und `REWORK-NOTES.md`. Den Produktcode habe ich in dieser Runde trotzdem noch einmal selbst gegen die Spec geprüft (Abschnitt „Prüfung nach Gesichtspunkten“, Prüfläufe C bis E).

## Ergebnis

**Verdict PASS, blocking leer.**

- **Gates:** alle acht `pass`, `result = pass`.
  - lint: beide `R CMD check` „Status: 1 NOTE“ (Versionsnummer; `gate-lint.log` Z. 89, 182).
  - tests: 0 Fehlschläge in allen fünf Ordnern. K-M2-1 ist grün: 149 Erwartungen in 139,3 s (`gate-tests.log` Z. 2091–2103).
  - mutgate: 89,86 bei verlangten 87,86 (Baseline 89,86, Ratchet 2, Floor 80). Der Lauf hat 513 Mutanten und dieselben 50 Überlebenden wie in Runde 1, ohne `NoCoverage`.
- **E1 erledigt.** `data-raw/make_items_ap1.R:18` lädt jetzt auch `parse-lenient.R`; das ist genau die Zeile, die REVIEW r1 vorschlug.
  - K-M2-1 erzeugt `items.csv` und `pilot.csv` in einer Paketkopie neu und vergleicht beide per SHA-256 mit `inst/extdata/items_ap1_2026-10-24/`. Der Test ist im Gate r2 grün.
  - Kein anderes Skript lädt einzelne Dateien unter `R/` (Prüflauf E), die Abhilfe ist also vollständig.
- **Produkt ohne Befund**, unverändert seit Runde 1.
  - Spec- und Vertragstreue zu K-M4b-1 bis K-M4b-5, docs/05 §M4b Nr. 1 bis Nr. 3 sowie „Dateien“, „Dokumentation“ und „Tests und Prüfzeit“, ADR-074 und ADR-075 Nr. 3 bis 8.
  - Beim Vergleich mit der Verkettung der Einzelaufrufe gab es keine Abweichung. Geprüft wurden 300 Zufallsvektoren mit zehn Parsern: Werte, dann Warnungen mit Klasse, Meldung und `conditionCall()` (Prüflauf C).
- **Nonblocking:**
  - E2 und E3 sind unverändert offen (BL-183). Das sind Teständerungen, die das Rework bei grünem mutgate nicht vornehmen durfte.
  - E4 ist für M4b erledigt (durch E1). Die Lehre für `orchestrator/LESSONS.md` bleibt beim Betreiber (BL-184).
  - E5 ist neu: Im Beispiel von `?parsers` erscheint das Ergebnis von `parse_json_field()` nicht mehr (BL-185).
  - E6 [INFRA] ist unverändert (BL-86).
- **Backlog:**
  - Neu: BL-185 (E5).
  - Erledigt: BL-143 und BL-158.
  - Stand nachgetragen: BL-183, BL-184, BL-86.

### An den Betreiber

1. **Lehre für `orchestrator/LESSONS.md` (E4, BL-184).** Weiter offen; die Formulierung steht in BL-184 (a) und (b).
2. **Wer schließt BL-183 und BL-185?**
   - Kein späterer Meilenstein von Block 1 ändert `R/parse.R`, `R/parse-lenient.R` oder `R/parse-sensitivity.R` (REVIEW r1). ADR-060 Nr. 7 greift deshalb nicht.
   - BL-183 betrifft nur Tests. BL-185 ist eine Kommentarzeile in `R/parse.R` (roxygen) und die neu erzeugte `man/parsers.Rd`; keine Codezeile ändert sich.
   - Vorschlag: beide in einem Betreiber-Commit, sonst in einem Plan nach Block 1. Im Harness würde dabei `R/parse.R` ganz mutiert (ADR-047).
3. **Dauer und Anlass des Mutationslaufs r2 (keine Maßnahme verlangt).**
   - mutgate r2 lief nach den Dateizeiten rund 2 h 43 min, von 19:58 (Ende tests-Gate) bis 22:41. Der unmutierte Vorlauf dauerte 416 s (`gate-mutgate.log` Z. 3).
   - Anlass war allein `data-raw` in `MUT_REUSE_PATHS` (`orchestrator/config.env:287`). Das Ergebnis ist gleich dem von Runde 1 (Prüflauf B).
   - Im Mutationslauf liest keine Testdatei `data-raw/`. Vier Dateien nennen das Verzeichnis: `test-m1d-1`, `test-m1d-3` und `test-m2-1` sind nach `MUT_TEST_EXCLUDE` ausgeschlossen. `setup-m1d.R:217–238` definiert nur den Helfer dieser m1d-Tests.
   - Ob `data-raw` in `MUT_REUSE_PATHS` bleibt, entscheidet der Betreiber.
4. **Nach DONE:** Prüfung auf drei Betriebssystemen und Bau der Dokumentationsseite (docs/05 §M4b Z. 532, BL-138).

### Ablauf

PASS: Der Orchestrator schließt M4b ab und hält nach `AUTONOMY_LEVEL=0`.

## Gelesen

- **Rollen und Protokoll:** `AGENTS.md`, `CLAUDE.md`, `IMPLEMENTATION-RULES.md`, `contracts/PROTOCOLS.md`, `orchestrator/handoff/SCHEMA.md`, `orchestrator/LESSONS.md`.
- **Spezifikation und ADRs:**
  - docs/05 §M4b ganz (Z. 452–532);
  - ADR-074 und ADR-075 ganz.
- **Handoff:**
  - `CRITERIA.json` (K-M4b-1 bis K-M4b-5, ACC-1 bis ACC-22);
  - `PLAN.md`, Abschnitt „Dateien“;
  - `PLAN-REVIEW.md` (Einwände, Risiken, Gate-Abdeckung, Hinweise für BUILD) und `verdict-plan.json`;
  - `QA.md`;
  - `REVIEW.md` und `verdict-code.json` aus Runde 1;
  - `REWORK-NOTES.md`.
- **Builder:** `PROGRESS.md`, Abschnitte M4b BUILD r1 und REWORK r2.
- **Gates:**
  - `gates.json` und alle `gate-*.log` unter `orchestrator/state/M4b/` (Runde 2);
  - `reports/mutation/mutation.json` und `report.key`;
  - `orchestrator/state/M4b/shots/` ist leer. M4b erzeugt keine Bilder; die Textausgabe ist in Prüflauf C geprüft.
- **Diff:**
  - jede seit `plan/M4b` geänderte Datei außerhalb von `orchestrator/state/` (Prüflauf A);
  - ganz gelesen: `R/parse-lenient.R`, `R/parse-sensitivity.R`, der Diff von `R/parse.R`, die vier neuen Testdateien unter `tests/testthat/` und der Diff von `test-parser-transitions.R`;
  - dazu `R/run.R:85–109`, `R/failures.R:125–170` und `:248–344` sowie `tests/acceptance/test-m2-1-items.R:217–273`.
- **Backlog:** BL-57, BL-86, BL-143, BL-158, BL-181 bis BL-184.

## Gates (Fakten)

| Gate | Status | Detail |
| --- | --- | --- |
| deps | pass | 32 Anforderungen erfüllt (R 4.6.1) |
| lint | pass | beide `R CMD check` „Status: 1 NOTE“ (Z. 89, 182; Versionsnummer); Beispiele, Tests und Vignetten OK; Zeitprüfung OK (Z. 40, 133) |
| tests | pass | testthat 13.798, 1 übersprungen (`test-backends.R:32`, ellmer installiert; Z. 980–984); acceptance 21.028, 0 Fehlschläge (Z. 2930); simulation 257 (Z. 2968); e2e 3.296 (Z. 3159); fuzz 16.453 (Z. 3569) |
| trace | pass | „alle Kriterien sind wörtlich und beidseitig verknüpft“ |
| territory | pass | letzter Diff sauber (builder, `60-rework`, Runde 2, Basis `ec5d7f0`) |
| mutgate | pass | 89,86 bei verlangten 87,86, Baseline 89,86, Floor 80; 513 Mutanten in den drei Dateien unter `R/` |
| golden-adr | pass | keine Golden- oder Ankeränderung |
| mutfull | pass | in M4b nicht fällig |

- **Warnungen im tests-Gate:** wie in Runde 1, alle aus bestehenden Tests und keine aus M4b.
  - acceptance 8: `test-m1b-4-two-levels.R:41` und `:42` (Z. 1178, 1191); `test-m2-3-prompts-parser.R:57` sechsmal (Z. 2139–2203). Letztere ist die Übergangswarnung von `parse_choice()` ohne `whole_word`, die der Test so aufruft.
  - fuzz 1: `test-m3d-qa-fuzz.R:22` (Z. 3322).
- **Grün mit Bezug zu M4b:**
  - K-M2-1: 149 (Z. 2103);
  - K-M4b-1 bis K-M4b-5: 75, 73, 43, 12 und 14 Erwartungen (Z. 2740, 2750, 2755, 2760, 2764);
  - `m4p-1-parse-number` 317 (Z. 2784) und `m4p-2-parse-choice` 147 (Z. 2795);
  - `m0-api-snapshot` 259 (Z. 995);
  - Unit-Tests: `parse-lenient` 88, `parse-sensitivity-grr` 63, `parse-sensitivity` 134, `parser-transitions` 686 und `parser-vectors` 343 (Z. 628–672);
  - QA: `m4b-qa-e2e` 51 (Z. 3098), `m3d-qa-fuzz` 195 (Z. 3320), `m4b-qa-fuzz` 1.648 (Z. 3417) und `m4p-qa-fuzz` 5.003 (Z. 3509).

## Rework des Builders

- **Umfang (Prüflauf A):**
  - Commit `6647ed7` ändert `data-raw/make_items_ap1.R`, `PROGRESS.md` und `REWORK-NOTES.md`, dazu `STATUS.md` (Orchestrator).
  - Im Skript ändert sich nur Z. 18, `c("utils.R", "backends.R", "parse.R", "parse-lenient.R", "acmg.R")`.
  - `PROGRESS.md` erhält oben einen neuen Abschnitt; die früheren Einträge sind unverändert.
- **Territorium:** `data-raw/**` gehört dem Builder (AGENTS.md Z. 138); das territory-Gate ist `pass`.
  - `data-raw/` steht nicht in `GOLDEN_PATH_REGEX`, und `inst/extdata/` ist unverändert.
  - Die Planliste (PLAN.md Z. 39–53) nennt das Skript nicht. Die Änderung ist die Abhilfe zu REVIEW r1 E1 und berührt keine Datei unter `R/` (docs/05 §M4b „Dateien“).
- **Beleg:**
  - Das Gate ist maßgeblich: K-M2-1 grün, beide Blöcke zum Skript eingeschlossen. Z. 217–250 prüfen die bytegleiche Neuerzeugung, Z. 252–273 den benannten Abbruch ohne `../quellen/daten/`.
  - Die Zahl der Erwartungen in `REWORK-NOTES.md` (149) stimmt mit dem Gate überein (Z. 2103).
- **Antworten:** `REWORK-NOTES.md` beantwortet E1 bis E4 Punkt für Punkt. E2 und E3 bleiben wie verlangt ohne Maßnahme. Zu E4 nennt der Builder Lehre und QA-Korrektur zu Recht als fremdes Territorium.
- **Keine Nebenwirkung:**
  - `parse-lenient.R` definiert in der Hilfsumgebung des Skripts `parse_vector()` und `parse_lenient()`.
  - `parse_lenient()` nutzt `parse_json_field()` aus derselben Umgebung; roxygen-Kommentare sind wirkungslos.
  - Kein weiteres Skript lädt Dateien aus `R/` einzeln (Prüflauf E).

## Einwände (Runde 2)

- [E1] (erledigt) Gate tests r1 und r2; K-M2-1 (`tests/acceptance/test-m2-1-items.R:238`, `:243`); ADR-075 Nr. 8.8 — **Befund:** behoben. `data-raw/make_items_ap1.R:18` lädt `parse-lenient.R` mit. K-M2-1 ist im tests-Gate r2 grün (149 Erwartungen, `gate-tests.log` Z. 2091–2103), alle übrigen Testdateien ebenso. — **Vorschlag:** keiner.
- [E2] (minor) mutgate M4b r2 (pass, 89,86; `reports/mutation/mutation.json`); docs/05 §M4b Nr. 1.2, Nr. 2.2 (a), Nr. 2.3; ADR-075 Nr. 5; BL-183 Nr. 1 und 2 — **Befund:** unverändert seit Runde 1. Dieselben 23 nicht äquivalenten Überlebenden in den neuen Dateien zeigen Testlücken; das Produkt verhält sich an jeder Stelle richtig.
  - Mit Spec-Bezug:
    - `R/parse-lenient.R:62:45` `<non-empty string> → ""`;
    - `:31:54` `|| → &&`;
    - `R/parse-sensitivity.R:107:26`, `:107:41`, `:107:54` je `|| → &&`.
  - Neun `FALSE → TRUE` an `call.` und neun Meldungsteile `<non-empty string> → ""`, Stellen wie REVIEW r1.
  - — **Vorschlag:** wie Runde 1 (BL-183): Tests mit unterscheidenden Eingaben und `expect_null(conditionCall(e))`; nicht im Rework.
- [E3] (minor) mutgate M4b r2; `R/parse.R:224`, `:257`, `:279`; BL-183 Nr. 3 — **Befund:** unverändert; vorbestehende Testlücken auf Zeilen, deren Text seit `plan/M4b` gleich ist.
  - `:224:31` `TRUE → FALSE`;
  - `:257:18` `FALSE → TRUE`;
  - `:279:65` `NA_character_ → NA`.
  - — **Vorschlag:** wie Runde 1 (BL-183 Nr. 3).
- [E4] (minor) Ablauf; BL-184 — **Befund:** Für M4b erledigt durch E1; der Builder hat die ganze Abnahmedatei K-M2-1 laufen lassen (REWORK-NOTES Z. 48–75). Offen bleiben die Lehre in `orchestrator/LESSONS.md` (Betreiber) und die Korrektur von `QA.md` Z. 15–16 (QA). — **Vorschlag:** Betreiber nach BL-184.
- [E5] (minor) `R/parse.R:110–113`, `man/parsers.Rd:145–148`; docs/05 §M4b, Dokumentation Z. 500 — **Befund:** Im Beispiel von `?parsers` zeigt der jsonlite-Block nur noch das Ergebnis des letzten Ausdrucks (Prüflauf C).
  - Bis 0.3.0 stand dort nur `parse_json_field("class")('Result: {"class": "VUS", "criteria": ["PM2"]}')`, und das Beispiel druckte `"VUS"`.
  - M4b setzt das Beispiel zu `parse_lenient()` mit `json` in denselben `if`-Block. Jetzt erscheint nur `"Amber"`; der Aufruf von `parse_json_field()` läuft, sein Ergebnis bleibt unsichtbar, auch auf der Referenzseite.
  - Kein Spec-Verstoß: Die Dokumentation zu §M4b (Z. 500) verlangt je Regel in der Folge von Nr. 2.2 einen Satz und ein Beispiel; das Beispiel zu `json` ist da. Die Vorgabe aus §M4p (Z. 78), dass das Beispiel zu `parse_json_field()` nur mit jsonlite läuft, bleibt erfüllt.
  - — **Vorschlag:** zwei getrennte `if (requireNamespace("jsonlite", quietly = TRUE))`-Blöcke oder `print()` um beide Aufrufe; danach `man/parsers.Rd` mit roxygen neu erzeugen. Zusammen mit BL-183 (BL-185).
- [E6] (minor) [INFRA] `PROGRESS.md` M4b BUILD r1 (M4b-BUILD-INFRA-01); `REWORK-NOTES.md` Z. 87–94; BL-86 — **Befund:** Die Builder-Sandbox sperrt weiter lokale Sockets. Betroffen ist QA-M3d-E2E-2 (`tests/e2e/test-m3d-qa-e2e.R:180`, `:231`, über `httr2::req_dry_run()`). Die lokalen Paketchecks melden „Unable to verify current time“. Im tests-Gate r2 sind `m3d-qa-e2e` (91 Erwartungen, Z. 3086) und K-M3d-6 (52, Z. 2677) grün; im lint-Gate r2 ist die Zeitprüfung OK (Z. 40, 133). — **Vorschlag:** keine Maßnahme am Produkt; Stand bei BL-86.

## Prüfung nach Gesichtspunkten (Runde 2)

### Spec- und Vertragstreue

- **Dateien** (docs/05 §M4b „Dateien“, ADR-069 Nr. 2):
  - unter `R/` neu `parse-lenient.R` und `parse-sensitivity.R`, geändert `parse.R`, keine weitere Datei;
  - dazu die zwei Rd-Dateien, `NAMESPACE`, `NEWS.md`, `_pkgdown.yml` und fünf Dateien unter `tests/testthat/`;
  - aus dem Rework `data-raw/make_items_ap1.R` (oben).
- **Nr. 1, `msa_parse_sensitivity()`:**
  - Signatur wie Nr. 1.1; kein Backend-Argument, kein Schreiben; `runs` bleibt unverändert, weil die Funktion auf einer Kopie arbeitet.
  - Prüffolge:
    - Datenrahmen;
    - Pflichtspalten samt `response` (`stop_if_missing_cols()` nennt die fehlende);
    - `type` vor jedem Parseraufruf (ADR-075 Nr. 4);
    - Namen von `parsers`;
    - Listen je `prompt_id` mit dem Namen des Eintrags und allen fehlenden Kennungen (ADR-075 Nr. 5).
  - **Werte:** wie `R/run.R:98–100`.
    - Bei belegtem `error` (`msa_failure_present()`: nicht `NA`, nicht `""`, wie §M4a Nr. 1.2) oder fehlender Antwort ist der Wert `NA`, ohne Aufruf.
    - Ein Fehler oder eine Länge ungleich 1 ergibt `NA`; gespeichert wird mit `as.character()`.
  - Warnungen werden gezählt und unterdrückt, auch vor einem Fehler (Nr. 1.4).
  - `$values` wird nach Position gebaut (ADR-075 Nr. 3.3).
  - `$failures` kommt aus `msa_failures(..., decompose = FALSE)`; `$counts` hat elf Codes und `n_warnings`.
  - `$resolved` vergleicht zeilenweise über die ersten `nrow(runs)` Zeilen von `$calls`. Das ist richtig, weil `msa_failure_calls()` die Zeilenfolge von `runs` hält und nicht ausgeführte Aufrufe anhängt (`R/failures.R:262–342`).
  - `changed_values` vergleicht nur Zeilen, die unter beiden Parsern `ok` sind, also belegte Werte (`R/failures.R:293–294`, `:305`).
  - `$grr` steht je Parser; an der Stelle eines gescheiterten `msa_grr(msa_fit(...))` steht `conditionMessage()` (Nr. 1.7).
- **Nr. 2, `parse_lenient()`:**
  - prüft beim Erzeugen, auch ungenutzte Argumente (ADR-075 Nr. 1.8);
  - `rules = NULL` und doppelte Regeln sind Fehler, `character()` ist der strenge Bezug (ADR-075 Nr. 3.1);
  - Folge `fences` → `json` → ASCII-Leerraum → Vergleich; der zeichengleiche Treffer kommt vor `case`, das in der Folge von `levels` sucht (ADR-075 Nr. 3.2); Synonyme nach den Stufen;
  - Rückgabe in der Schreibweise von `levels`;
  - jsonlite wird in `parse_lenient()` selbst geprüft, die Meldung nennt jsonlite und `parse_lenient()` (ADR-075 Nr. 8.1);
  - nie Vorgabe: `formals(msa_run)$parse` ist `parse_identity`.
- **Nr. 3, Vektoren:**
  - `parse_vector()` gibt `NULL`, Länge 0 und Länge 1 unverändert an den Skalarweg und verkettet sonst `scalar(text[i])` mit `unname(do.call(c, …))`. Damit gleicht das Ergebnis per Konstruktion der Verkettung der Aufrufe `parser(x[i])` (K-M4b-4, ADR-075 Nr. 1.11).
  - Die Schleife liegt außen um den Vergleich der Suchweisen (ADR-075 Nr. 8.3).
  - Die Formals der vier bestehenden Parser sind unverändert (Nr. 3.5); die Exporte bleiben gewöhnliche Funktionsdefinitionen (ADR-075 Nr. 8.2).
- **Dokumentation** (docs/05 §M4b Z. 499–503): vollständig wie in Runde 1.
  - `?msa_parse_sensitivity`: kein Modellaufruf, kein Schreiben; Abgrenzung der Formatfehler; `changed_values` und `new_failures`; importierter Status; `...` ohne `type`; Position `5 + k`.
  - `?parsers`: vier Regeln in der Folge von Nr. 2.2 je mit Satz und Beispiel; keine Vorgabe; Vektoren für alle Parser.
  - `NEWS.md`: drei Einträge, der zu Vektoren mit dem verlangten Hinweis.
  - `_pkgdown.yml`: beide Exporte, `parse_lenient` über `parsers`.
  - Mangel in der Darstellung des Beispiels: E5.
- **Backlog aus der Spec:**
  - BL-143 ist umgesetzt (K-M4b-4).
  - BL-158 Teil `R/parse.R`: `test-parser-transitions.R:47` und `:93` kennzeichnen die eigenen Texte; `:62` und `:105` prüfen `conditionCall()` auf `NULL`. Die Mutanten sind `Killed` (Prüflauf D).
  - BL-57: kein angehängtes Argument.

### API-Diff

- `NAMESPACE` neu: `export(msa_parse_sensitivity)`, `export(parse_lenient)`, `S3method(print, msa_parse_sensitivity)`.
- Kein neues Argument an einer bestehenden Funktion, kein neuer Import, `DESCRIPTION` unverändert.
- ANK-02 ist unverändert; `m0-api-snapshot` ist grün (259).

### Entkernte Tests

- Seit Runde 1 hat sich keine Testdatei geändert.
- Die Änderungen nach docs/05 §M4b Nr. 3.4 und ADR-074 prüfen jetzt das Ergebnis je Element:
  - `test-parser-transitions.R:82` gegen `unname(vapply(text, parser, numeric(1)))`;
  - `:140` gegen `c(parser("Amber"), parser("Blue"))`.
- Kein anderer Vergleich fällt weg (ADR-069 Nr. 3).
- Die neuen Unit-Tests belegen Verhalten:
  - handabgeleitete Werte aus synthetischen Eingaben;
  - Verkettung der Einzelaufrufe;
  - direkte Aufrufe von `msa_failures()` und `msa_grr(msa_fit(...))` in derselben Sitzung;
  - Aufzeichner statt eingefrorener Ausgaben.
- Die zwei Momentaufnahmen eigener Warntexte sind als „Own-output contract“ gekennzeichnet (BL-158).

### Gelockerte Konfiguration

- Keine. Das Rework ändert weder Gate-, Test- noch Build-Konfiguration.
- `.Rbuildignore`, `DESCRIPTION`, `tests/testthat.R` und `orchestrator/**` sind seit `plan/M4b` durch keine Modellrolle geändert (Prüflauf A).

### Harte Erwartungswerte

- Keine im Produkt.
- Das Rework schreibt keine Werte fest; die Neuerzeugung rechnet aus `../quellen/daten/` mit dem Seed aus ANK-59.

### Erfundene Daten

Keine. Fehlen die Quellen, endet das Skript weiter benannt; K-M2-1 Z. 252–273 ist grün.

### Golden und Anker

- Keine Änderung unter `inst/extdata/`, `inst/schema/` oder `reference/anchors/`; golden-adr ist `pass`.
- Die neu erzeugten Dateien gleichen den eingefrorenen per SHA-256.

### Sichtbare Defekte

- Die Druckausgabe von `print.msa_parse_sensitivity()` ist ohne Defekt (Prüflauf C):
  - Zähltabelle, Leerzeile, „Changes relative to the first parser:“, Tabelle ohne Zeilennamen;
  - unsichtbare Rückgabe des Objekts.
- Im Beispiel von `?parsers` fehlt die Ausgabe von `parse_json_field()` (E5).
- Bilder entstehen in M4b nicht.

## Mutation und MUT-EQUIV

- **mutgate** ist grün: (441 + 2) / (441 + 2 + 50 + 0) = 89,86 %. 20 `RuntimeError` verlassen den Nenner. mutfull ist nicht fällig.
- `report.key` nennt `6647ed7` und die drei Dateien. Die Quelltexte im Bericht sind gleich dem Arbeitsbaum (Prüflauf B).

  | Datei | Killed | Timeout | Survived | RuntimeError |
  | --- | ---: | ---: | ---: | ---: |
  | `R/parse-lenient.R` | 105 | 0 | 10 | 8 |
  | `R/parse-sensitivity.R` | 134 | 0 | 24 | 11 |
  | `R/parse.R` | 202 | 2 | 16 | 1 |

- **Die 50 Überlebenden** sind nach Datei und Zeile dieselben wie in Runde 1. Spalten und `mutatorName` sind die aus REVIEW r1, Abschnitt „Einordnung der 50 Überlebenden“. Die Einordnung gilt weiter:
  - 23 nicht äquivalent in neuem Code (E2);
  - 11 äquivalent oder ohne Wirkung in neuem Code;
  - 13 äquivalent oder ohne Wirkung und 3 nicht äquivalent in `R/parse.R`, alle vorbestehend (E3).
- **Timeouts:** `R/parse.R:200:23` `<= → >=` und `:211:30` `+ → -`; sie zählen als entdeckt.
- Es gibt keine `MUT-EQUIV.json` und keinen Äquivalenzantrag, daher schreibe ich keine `MUT-EQUIV-APPROVED.json`.

## QA

- QA r1 meldet keinen Befund (`QA.md` §4). Kein QA-Test ist rot, also gibt es keinen reproduzierenden Befund.
- Die angepassten [QA-PENDING]-Stellen aus docs/05 §M4b Nr. 3.4 und die neuen QA-Dateien sind im Gate r2 grün (oben).
- In Runde 2 gibt es keine QA-Phase. `QA.md` Z. 15–16 bleibt wie in Runde 1 zu korrigieren (E4, QA-Territorium).

## Eigene Prüfläufe

Alle Proben lagen unter `orchestrator/handoff/M4b/.probe-cr2/` und sind gelöscht.

**A. Diff ohne Git.**
- Eigener R-Leser für lose Objekte und die drei Packdateien:
  - Pack-Index v2, OFS- und REF-Deltas;
  - jedes Objekt gegen seine SHA-1 geprüft.
- Bezug: `refs/tags/plan/M4b` → Commit `3f8c3c3`; HEAD `refs/heads/main` → `327ec4b`. Auf der Kette der ersten Eltern liegen acht Commits, von `approve plan` bis `gates r2`.
- Dateien:
  - Basis 1.201, HEAD 1.232;
  - 31 neu, 0 entfernt, 17 geändert, Dateien des Orchestrators eingeschlossen.
- Je Commit:
  - `68a482e` (BUILD): die 14 Builder-Dateien;
  - `a34b9a0` (QA): `QA.md` und vier Testdateien unter `tests/e2e/` und `tests/fuzz/`;
  - `ec5d7f0` (Review r1): `REVIEW.md`, `verdict-code.json`, `BACKLOG.md`;
  - `6647ed7` (Rework r2): `data-raw/make_items_ap1.R`, `PROGRESS.md`, `REWORK-NOTES.md`;
  - dazu jeweils `STATUS.md`.
- `diff -u` alt gegen neu:
  - `data-raw/make_items_ap1.R`: genau Z. 18;
  - `PROGRESS.md`: ein Hunk, nur hinzugefügte Zeilen oben.
- Arbeitsbaum gegen HEAD:
  - `tests/e2e/test-m4b-qa-e2e.R`, `tests/fuzz/test-m4b-qa-fuzz.R` und `tests/fuzz/test-m3d-qa-fuzz.R` weichen nur durch CRLF ab;
  - `STATUS.md` hat der Orchestrator nach dem Commit geschrieben.

**B. Mutationsbericht.**
- Alle 513 Mutanten aus `reports/mutation/mutation.json` mit Status, Ort, `mutatorName` und Ersetzung ausgelesen.
- Die Multimenge Datei:Zeile der 50 Überlebenden gleicht der Liste aus REVIEW r1; keine `NoCoverage`.
- Score nachgerechnet: 443 / 493 = 89,858.

**C. Beispiele, Druck und Vektoren** (`pkgload::load_all()`, `tools::Rd2ex()`).
- Beispiel `?msa_parse_sensitivity` in 0,208 s:
  - `strict` mit `n_ok` 1 und `n_parse_error` 2, `folded` mit `n_ok` 2 und `n_parse_error` 1;
  - danach `format_errors` 2, `resolved` 1, `prop_resolved` 0,5.
- Beispiel `?parsers` in 0,024 s: Alle Aufrufe laufen. Im jsonlite-Block erscheint nur `[1] "Amber"` (E5).
- Ein Lauf mit vier Antworten, `parse_choice(whole_word = FALSE)` gegen `parse_lenient()`:
  - Druck und unsichtbare Rückgabe wie verlangt;
  - `$values` mit ganzzahligen Schlüsseln und Textspalten, `$resolved` mit ganzen Zahlen und reellem Anteil.
- 300 Zufallsvektoren der Länge 2 bis 9, jeder dritte mit Namen, aus 14 Texten einschließlich `NA`, `""`, Zäunen, JSON und Zahlen mit Komma.
  - Je zehn Parser: `parse_identity()`, `parse_number()` in drei Varianten, `parse_choice()` implizit, mit `FALSE` und mit `TRUE`, `parse_json_field()` und `parse_lenient()` mit allen Regeln und ohne Regel.
  - Verglichen mit `identical()`: Wert und Warnungen (Klasse, Meldung, `conditionCall()`) gegen die Verkettung der Einzelaufrufe. 0 Abweichungen.

**D. BL-158 im Bericht r2.**
- `R/parse.R:137:15`, `:186:10`, `:233:15` `<non-empty string> → ""`: `Killed`.
- `:137:85`, `:186:57`, `:233:80`, `:245:18` `FALSE → TRUE`: `Killed`.

**E. Suchen.**
- `sys.source(` und `source(` in `R/`, `data-raw/`, `inst/`, `vignettes/` und `tests/`:
  - Nur `data-raw/make_items_ap1.R:18` lädt einzelne Dateien aus `R/`.
  - Alle anderen Stellen laden Skripte unter `inst/validation/`. Die Helfer der Abnahme laden alte Stände von `R/` in Umgebungen, deren Elternumgebung der Namensraum ist.
- Kennungen aus dem Arbeitsablauf (ADR-069 Nr. 5) in `R/parse*.R`, `man/parsers.Rd` und `man/msa_parse_sensitivity.Rd`: keine. Die Treffer in `data-raw/make_items_ap1.R` sind vorbestehend und nicht Teil des Pakets.
- `data-raw` in Testdateien: `setup-m1d.R`, `test-m1d-1`, `test-m1d-3` und `test-m2-1`; alle im Mutationslauf ausgeschlossen oder nur Helfer.

## Backlog

- **Neu:** BL-185 (E5): Beispiel von `?parsers` zeigt das Ergebnis von `parse_json_field()` nicht mehr.
- **Erledigt:**
  - BL-143: umgesetzt mit K-M4b-4;
  - BL-158: Teil `R/parse.R` belegt, damit ganz erledigt.
- **Stand nachgetragen:**
  - BL-183: unverändert offen, Bericht r2 gleich r1;
  - BL-184: Abhilfe für M4b erledigt, Lehre offen;
  - BL-86: Socket-Sperre und Zeitprüfung unverändert, Gate grün.
