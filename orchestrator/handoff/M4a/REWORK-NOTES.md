# REWORK-NOTES — M4a, Runde 2

Builder, `60-rework`, 13.12.2026. Antwort auf `REVIEW.md` und
`verdict-code.json` aus Runde 1. Gelesen: AGENTS, IMPLEMENTATION-RULES,
PROTOCOLS, Handoff-Schema, LESSONS, PROGRESS (M4a), REVIEW, Verdict,
CRITERIA einschließlich ACC-1 bis ACC-23, `gates.json` und die roten
Gate-Logs, docs/01 und docs/05 §M4a, die sieben M4a-Abnahmedateien sowie
ADR-072 und ADR-073. Für M4a gibt es keine `ARBITER.md`.

Die folgenden Ergebnisse sind lokale Prüffakten, kein Gate-Verdict.
`gates.json` bleibt auf Runde 1 unverändert. E1 ist in den installierten
Validierungsressourcen umgesetzt; E5 ist ebenfalls umgesetzt. E2 bis E4
bleiben wegen des Verbots bestehender Teständerungen OUT-OF-TERRITORY,
E6 als Infrastrukturpunkt ebenfalls. BACKLOG wird vom Builder nicht
geändert; die Reviewer-Zuordnung BL-181 beziehungsweise BL-86 bleibt.

## Antworten auf jede Befund-ID

### E1 — umgesetzt: Ankerkopien und Manifeste

**Ref:** Gates lint, tests und mutgate, jeweils `fail`; ADR-073 Nr. 2–4.
Der korrigierende Reviewer-Beschluss ersetzt die Ausnahme aus ADR-071
Nr. 2.3. Die drei vorhandenen Erzeuger liefen in der vorgeschriebenen
Reihenfolge. Der Planungs-Erzeuger schrieb ausschließlich nach `/tmp`;
aus seinem Manifest wurden genau die zwei ANK-TOL-Hashwerte übernommen.
`generator`, `study`, `provenance`, `results` und alle übrigen Bytes des
Planungsmanifests bleiben erhalten. Kein neuer Simulationslauf erzeugte
Produkt-Ergebnisdateien.

Für E1 ändern sich genau diese sieben Dateien:

- `inst/validation/numeric/anchors/ANK-TOL.json`
- `inst/validation/numeric/SOURCES.json`
- `inst/validation/latent/anchors/ANK-TOL.json`
- `inst/validation/latent/SOURCES.json`
- `inst/validation/m1d/anchors/ANK-TOL.json`
- `inst/validation/m1d/SOURCES.json`
- `inst/validation/planning/SOURCES.json`

Alle drei Kopien sind bytegleich mit `reference/anchors/ANK-TOL.json`,
SHA-256 `5b8e2bd0a54a4481c45caabb578aa3bfc1e590e157479607a1c07e4d32a0f7b2`.
Die 17 bisherigen Einträge unter `value` und `tolerance` sind unverändert.
In allen vier Manifesten ändern sich nur `original_sha256` und
`copied_sha256` dieses Ankers. ANK-89 und alle Ergebnisdateien bleiben
bytegleich. Auch der numerische Erzeuger hat die NIST-Dateien bytegleich
reproduziert. Die gesonderte Änderung an `inst/extdata/` gehört zu E5.

**Rote Ausgangslogs:**

```text
gate-lint.log: Latent validation SHA-256 mismatch: /mnt/c/Users/Danie/dev/Llmsa/llmsa/reference/anchors/ANK-TOL.json
gate-tests.log: [ FAIL 8 | WARN 0 | SKIP 1 | PASS 13041 ]
gate-tests.log: [ FAIL 704 | WARN 8 | SKIP 0 | PASS 19902 ]
gate-tests.log: [ FAIL 2 | WARN 0 | SKIP 0 | PASS 226 ]
gate-tests.log: [ FAIL 2 | WARN 0 | SKIP 0 | PASS 3220 ]
gate-mutgate.log: r-mutation: unmutierter Testlauf: 367.7 s; 929 Tests, davon 19 fehlgeschlagen, 7 abgebrochen
```

Die lokalen Gegenprüfungen stehen unten. Die M4a-Abnahme selbst besteht
weiterhin mit 39 Blöcken und 109 Erwartungen; sie ist Teil der dort
genannten Abnahmeregression.

### E2 — OUT-OF-TERRITORY, nonblocking; am installierten Paket bestätigt

**Ref:** `tests/testthat/test-failures.R:237`,
`tests/testthat/helper-failures.R:33–36`, REVIEW E2, BL-181 Nr. 1 und 2.
Der Rework-Auftrag verbietet Änderungen bestehender Tests. Die Attrappe
auf `system.file` und der Quellstand-Skip der Zerlegungstests sind solche
Teständerungen; es wird keine zusätzliche Produktbindung eingeführt,
um den Test zu bedienen.

Das neu gebaute Paket wurde mit Tests in eine temporäre Bibliothek
installiert und `test-failures.R` mit `load_package = "installed"`,
`NOT_CRAN=true` und ohne `REPO_ROOT` ausgeführt. Dieser getrennte Lauf
stellt den im Review beschriebenen CI-Lademodus nach; die E1-Prüfungen
und beide Paketchecks behalten dagegen `REPO_ROOT`.

```sh
Rscript --vanilla /tmp/llmsa-m4a-rework-r2-0p58ebyi/check-installed.R
```

Echter Output, Exit 1, Log `installed-failures.log`:

```text
Installed package: all three ANK-TOL copies match the repository original.
Error in `local_mocked_bindings(system.file = function(...) "", .package = "llmsa")`: Can't find binding for `system.file`
installed-failures: 18 blocks; 0 failed expectations; 1 error blocks; 0 warnings; 0 skips; 478 passed expectations
```

Der Fehler bleibt offen. Vor dem Push ist die im Review benannte
Betreiberkorrektur an den Tests erforderlich; die drei CI-Betriebssysteme
wurden in dieser Builder-Session nicht ausgeführt.

### E3 — OUT-OF-TERRITORY, nonblocking

**Ref:** REVIEW E3 und Prüflauf F; ADR-069 Nr. 6; ADR-067 Nr. 4;
BL-181 Nr. 3. Die sechs vorhandenen `skip_in_cran_like_check()`-Aufrufe
in `tests/testthat/test-failures.R` bleiben unverändert. Entfernen oder
Umsortieren vorhandener Testanweisungen ist in diesem Rework untersagt.
Die Einstufung des Reviewers wird nicht geändert.

Die Nachprüfung der sechs Fundstellen bestätigte jeweils den Aufruf;
im installierten Lauf mit `NOT_CRAN=true` wurde keiner dieser Blöcke
übersprungen. Gemessene Sekunden dieses Laufs (unter paralleler Last):

```text
line 19: skip_in_cran_like_check present=True; installed NOT_CRAN elapsed=0.048 s; skipped=FALSE; error=FALSE
line 66: skip_in_cran_like_check present=True; installed NOT_CRAN elapsed=0.038 s; skipped=FALSE; error=FALSE
line 138: skip_in_cran_like_check present=True; installed NOT_CRAN elapsed=0.025 s; skipped=FALSE; error=FALSE
line 217: skip_in_cran_like_check present=True; installed NOT_CRAN elapsed=0.069 s; skipped=FALSE; error=TRUE
line 307: skip_in_cran_like_check present=True; installed NOT_CRAN elapsed=0.014 s; skipped=FALSE; error=FALSE
line 326: skip_in_cran_like_check present=True; installed NOT_CRAN elapsed=0.021 s; skipped=FALSE; error=FALSE
```

Die Zeit in Zeile 217 umfasst den Fehler E2. Dieser Lauf ersetzt nicht
die vom Reviewer dokumentierte Zeitmessung zur Auswahl der CRAN-Blöcke.
Pflege wie im Review vor der Einreichung; keine neuen Skips.

### E4 — OUT-OF-TERRITORY, nonblocking

**Ref:** `tests/testthat/test-report-sections.R:118–120`, ADR-019 Nr. 1
und 2, REVIEW E4, BL-181 Nr. 4. Die fehlende Kennzeichnung des eigenen
Wortlauts liegt im bestehenden Test. Die drei Erwartungen bleiben wegen
des Teständerungsverbots unverändert; keine Änderung des richtigen
Produkttexts. Gelesene Fundstellen:

```text
118: expect_match(text, "weighted precision 100.0 %", fixed = TRUE)
119: expect_match(text, "weighted recall 100.0 %", fixed = TRUE)
120: expect_match(text, "4 labelled responses", fixed = TRUE)
```

Das Ergänzen des Kommentars `Own-output contract` bleibt bei BL-181
Nr. 4 für die nächste zugelassene Testpflege.

### E5 — umgesetzt: vollständige Prüfsummenliste

**Ref:** docs/01 §7, REVIEW E5, BL-181 Nr. 5, ADR-072 Nr. 1.
`inst/extdata/llmsa-refusal_2026-12-12/SHA256SUMS` nennt nun zusätzlich
`QUELLE.txt`. `refusal_patterns.csv`, ihre vorhandene Prüfsummenzeile
und `QUELLE.txt` bleiben bytegleich. Die neue Zeile ist die berechnete
SHA-256 der unveränderten Herkunftsdatei; keine Referenzzahl ändert sich.
Das Builder-ADR `docs/decisions/ADR-072-m4a-builder-musterliste-und-umsetzung.md`
begründet diese Golden-Änderung im selben Meilenstein und führt auch die
durch ADR-073 ersetzte Aussage zu den Ankerkopien nach.

Ausgeführt im genannten Datenordner, Exit 0:

```sh
sha256sum -c SHA256SUMS
```

```text
refusal_patterns.csv: OK
QUELLE.txt: OK
```

Die zusätzliche Verzeichnisprüfung bestätigt, dass jede Datei außer
`SHA256SUMS` genau einmal genannt ist und beide Hashwerte stimmen.

### E6 — OUT-OF-TERRITORY, [INFRA], nonblocking

**Ref:** K-M3d-6, `tests/acceptance/test-m3d-6-report-conventions.R:119`,
REVIEW E6, BL-86 und PROGRESS, M3d-BUILD-INFRA-01.
Es gibt keine Produktkorrektur für die lokale Socket-Sperre.
Die vorhandenen Originalbelege wurden in Runde 2 erneut gelesen:

```sh
cat /tmp/llmsa-m4a-build-r1-5il6v77m/logs/replay-diagnostic.log
tail -n 10 /tmp/llmsa-m4a-build-r1-5il6v77m/logs/baseline-report-conventions.log
```

```text
Replay helper result: missing value where TRUE/FALSE needed
Stored call errors only (no response content):
System failure for: socket() (Operation not permitted)
[ FAIL 1 | WARN 0 | SKIP 0 | PASS 33 ]
baseline-report-conventions: 7 blocks; 0 failed expectations; 1 error blocks; 0 warnings; 0 skips; 33 passed expectations; elapsed 5.510 s
```

Dies sind die BUILD-Belege, kein neu ausgegebener Rework-Testlauf.
Im regulären Gate war derselbe Test bereits grün:
`orchestrator/state/M4a/gate-tests.log:8254` zeigt
`52 | m3d-6-report-conventions [2.6s]`. Der Betreiber prüft ihn weiter
im regulären Gate-Umfeld. Kein Backend, Replay oder Test wird angepasst.

## Ausgeführte Erzeugung und Gegenprüfungen

Arbeitsverzeichnis: `/tmp/llmsa-m4a-rework-r2-0p58ebyi`
(nachfolgend `$M4A_REWORK_DIR`); `$REPO_ROOT` bezeichnet
`/mnt/c/Users/Danie/dev/Llmsa/llmsa`. Vor den Änderungen wurden 724
Dateihashes erfasst und `inst/validation/` sowie `inst/extdata/` gesichert.
Die Helferskripte und vollständigen lokalen Logs liegen ausschließlich
im temporären Arbeitsverzeichnis. Die folgenden Pfadabkürzungen stehen
für die bei der Ausführung ausgeschriebenen Pfade.

### Erzeuger und Bytes

Aus der Repositorywurzel, alle vier Befehle mit Exit 0
(`generators.log`):

```sh
Rscript data-raw/make_validation_numeric.R
Rscript data-raw/make_validation_latent.R
Rscript data-raw/make_validation_m1d.R
Rscript data-raw/make_validation_planning.R --out "$M4A_REWORK_DIR/planning-generated"
```

```text
Numeric validation inputs: 11 NIST tables; 5 byte-identical anchors; 224678 stored data bytes
Latent validation inputs: 5 byte-identical anchors; SHA-256 provenance recorded
M1d validation inputs: 11 byte-identical anchors; SHA-256 provenance recorded
Planning inputs: 1 byte-identical anchor; 3 existing anchor copies reused; SHA-256 provenance recorded.
```

`python3 "$M4A_REWORK_DIR/verify-artifacts.py"` prüft die Bytes gegen
die Sicherung, die drei Kopien gegen das Original, alle unveränderten
Werte und die Manifeste einschließlich des erzeugten Planungsblocks.
Exit 0, Auszug des echten Outputs:

```text
inst/validation/numeric/SOURCES.json: only the two ANK-TOL hashes changed.
inst/validation/latent/SOURCES.json: only the two ANK-TOL hashes changed.
inst/validation/m1d/SOURCES.json: only the two ANK-TOL hashes changed.
inst/validation/planning/SOURCES.json: only the two ANK-TOL hashes changed.
inst/validation: 7 changed files; no added or deleted files.
inst/extdata: 1 changed files; no added or deleted files.
E5: SHA256SUMS covers refusal_patterns.csv and QUELLE.txt; both hashes match.
All 17 pre-existing ANK-TOL values, tolerances, other validation inputs and results, and all data files are unchanged.
```

### Tests aus dem Quellstand

Der temporäre Treiber `run-suite.R` setzt `REPO_ROOT` auf das Repository,
`NOT_CRAN=true`, `TZ=Europe/Berlin` und einen temporären Grafikpfad.
Er ruft `testthat::test_dir(load_package = "source")` mit unveränderten
Testdateien auf, speichert Ergebnisse als RDS und CSV und endet bei
Fehlschlägen oder Fehlern mit Exit 1. Alle folgenden abgeschlossenen
Läufe endeten mit Exit 0:

```sh
Rscript --vanilla "$M4A_REWORK_DIR/run-suite.R" "$REPO_ROOT" tests/testthat '^validation-' validation-unit
Rscript --vanilla "$M4A_REWORK_DIR/run-suite.R" "$REPO_ROOT" tests/acceptance '^(m4a-|m1a-(4-nist|7-vignette)$|m1b-7-vignette$|m1c-5-vignette$|m3a-7-vignette$|m3c-6-vignette$)' acceptance-regression
Rscript --vanilla "$M4A_REWORK_DIR/run-suite.R" "$REPO_ROOT" tests/e2e '^(m1b|m3c)-qa-e2e$' qa-regression
Rscript --vanilla "$M4A_REWORK_DIR/run-suite.R" "$REPO_ROOT" tests/testthat '^m1d-findings$' m1d-findings
```

```text
validation-unit: 48 blocks; 0 failed expectations; 0 error blocks; 0 warnings; 0 skips; 923 passed expectations; elapsed 56.495 s
acceptance-regression: 75 blocks; 0 failed expectations; 0 error blocks; 0 warnings; 0 skips; 727 passed expectations; elapsed 64.448 s
qa-regression: 7 blocks; 0 failed expectations; 0 error blocks; 0 warnings; 0 skips; 245 passed expectations; elapsed 45.094 s
m1d-findings: 11 blocks; 0 failed expectations; 0 error blocks; 0 warnings; 0 skips; 112 passed expectations; elapsed 4.735 s
```

Die Logs heißen jeweils `<Laufname>.log`. K-M1d-7 und die beiden
M4q-Bautests enthalten Git-Aufrufe und wurden als vollständige
Abnahmedateien in dieser Rolle nicht gestartet. Die betroffenen
Ressourcen werden durch die Byteprüfung, `m1d-findings`, den vollen
Vignettenbau und die Paketchecks geprüft. Die vollständige Gate-Suite
bleibt Aufgabe des Orchestrators; keine Abnahmeanweisung wurde entfernt,
übersprungen oder umgeschrieben.

Auch die zuvor rote Planungssimulation wurde unverändert ausgeführt,
Exit 0, Log `planning-simulation.log`:

```sh
Rscript --vanilla "$M4A_REWORK_DIR/run-suite.R" "$REPO_ROOT" tests/simulation '^plan-satterthwaite$' planning-simulation
```

```text
planning-simulation: 1 blocks; 0 failed expectations; 0 error blocks; 0 warnings; 0 skips; 59 passed expectations; elapsed 230.826 s
```

Der Lauf rechnet S-plan-1 bis S-plan-4 mit jeweils `n_sim = 1000`
aus ANK-06, Seeds 20261109 bis 20261112 und RNG
`Mersenne-Twister/Inversion/Rejection`. Das Log enthält CV,
Randanteil und MCSE je Szenario sowie den anschließenden erfolgreichen
Vergleich mit der Vignettentabelle. Zusammen bestehen die fünf
Quellstand-Prüfläufe 142 Blöcke mit 2066 Erwartungen, ohne Warnungen
oder Skips. Der separate, erwartungsgemäß rote Diagnose-Lauf zu E2
ist darin nicht enthalten.

### Paketbau, Installation und beide Paketchecks

Die öffentliche Paketstruktur wurde ohne Git nach
`$M4A_REWORK_DIR/package/src` kopiert: Metadaten, R, man, inst, data,
Vignetten und reguläre Unit-Tests samt unveränderter `.Rbuildignore`.
Keine geschützten Quellen, API-Aufzeichnungen oder Harness-Dateien
gelangten in den Tarball. Dies ist eine lokale Nachprüfung der
R-Kommandos aus dem lint-Gate, kein Aufruf oder Ersatz des Gates.

Aus `$M4A_REWORK_DIR/package`, beide Befehle mit Exit 0
(`build.log`, `install.log`):

```sh
env REPO_ROOT="$REPO_ROOT" TZ=Europe/Berlin R CMD build --no-manual src
env REPO_ROOT="$REPO_ROOT" TZ=Europe/Berlin R CMD INSTALL --library=lib --install-tests llmsa_0.3.0.9000.tar.gz
```

Auszüge des echten Outputs:

```text
* creating vignettes ... OK
* building ‘llmsa_0.3.0.9000.tar.gz’
* DONE (llmsa)
```

Aus den getrennten Verzeichnissen `package/check-normal` beziehungsweise
`package/check-depends`, jeweils Exit 0 (`check-normal.log`,
`check-depends.log`):

```sh
env -u NOT_CRAN REPO_ROOT="$REPO_ROOT" TZ=Europe/Berlin _R_CHECK_CRAN_INCOMING_REMOTE_=false R CMD check --as-cran --no-manual ../llmsa_0.3.0.9000.tar.gz
env -u NOT_CRAN REPO_ROOT="$REPO_ROOT" TZ=Europe/Berlin _R_CHECK_CRAN_INCOMING_REMOTE_=false _R_CHECK_DEPENDS_ONLY_=true _R_CHECK_FORCE_SUGGESTS_=false R CMD check --as-cran --no-manual ../llmsa_0.3.0.9000.tar.gz
```

Die beiden echten Abschlusszeilen lauten jeweils:

```text
Status: 2 NOTEs
```

Kein ERROR und keine WARNING im Check-Status. Die NOTEs nennen die
Entwicklungsversion `0.3.0.9000` und `Unable to verify current time.`
im Offline-Umfeld. Die netzabhängige Incoming-Prüfung und der zweite
Modus ohne Suggests entsprechen dem lint-Kommando; die Systemzeitprüfung
wurde nicht abgeschaltet. Im normalen Check sind Beispiele, Tests,
Vignetten und deren Wiederaufbau `OK`. Der volle Modus mit `REPO_ROOT`
bleibt während Bau und Checks aktiv und bestätigt die Beseitigung des
ursprünglichen Hashfehlers. Die installierten drei ANK-TOL-Kopien
wurden zusätzlich byteweise über ihre SHA-256 mit dem Original verglichen.

### Abschließende Dateiprüfung

`python3 "$M4A_REWORK_DIR/verify-scope.py"` vergleicht die Dateihashes
und erfasst auch hinzugekommene oder entfernte Dateien. Zulässig sind
ausschließlich die sieben E1-Dateien, das E5-Manifest, das Builder-ADR,
dieses Handoff und PROGRESS. Nach der PROGRESS-Aktualisierung endete
die Prüfung mit Exit 0 und folgendem echten Output (Dateiliste oben):

```text
Scope audit: 724 baseline files; 11 changed or new files; all changes in the assigned Builder scope.
R/: 17 files byte-identical; no additions or deletions.
tests/: 240 files byte-identical; no additions or deletions.
reference/anchors/: 66 files byte-identical; no additions or deletions.
orchestrator/gates.d/: 32 files byte-identical; no additions or deletions.
orchestrator/lib/: 6 files byte-identical; no additions or deletions.
gates.json and all other captured protected files are unchanged.
```

## Mutation und Zuständigkeit

`reports/mutation/` enthält nur `unmutated.json`, keine `mutation.json`.
Das Gate aus Runde 1 hat keinen der 821 Mutanten gestartet. Damit liegen
keine überlebenden oder äquivalenten Mutanten für neue Tests oder einen
Claim vor. `MUT-EQUIV.json` wird nicht angelegt, und es gibt keine eigene
Approval-Datei. `mutfull` ist laut Gate-Fakten in M4a nicht fällig.

Es wurde kein Git-Kommando ausgeführt. Produktdateien unter `R/`,
bestehende Tests, Abnahmetests, QA-Tests, Originalanker, Spezifikationen,
Gate-Regeln, Schwellen, BACKLOG und Orchestratorzustand bleiben
unverändert. Nur das zugewiesene Builder-Handoff wird unter
`orchestrator/` geschrieben. Mutation, neue Gate-Fakten,
Territoriumsentscheidung, Review und Phasen-Commit folgen durch den
Orchestrator beziehungsweise Reviewer. Kein Gate mit Status `error`
und kein `[QA-PENDING]`-Befund liegt im gelesenen Stand vor.
