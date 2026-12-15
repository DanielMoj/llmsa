# REWORK-NOTES — M4b, Runde 2

Stand: 15.12.2026. Rolle: Builder. Antwort auf REVIEW und
`verdict-code.json` aus Code-Review Runde 1.

## Ausgangslage

Gelesen sind AGENTS.md, IMPLEMENTATION-RULES.md,
contracts/PROTOCOLS.md, orchestrator/handoff/SCHEMA.md, PROGRESS.md
(M4b), REVIEW.md, verdict-code.json, CRITERIA.json, gates.json und
die Fehlschläge samt Abschluss des roten tests-Logs. Ergänzend:
docs/05 §M4b, docs/03 K-M2-1, ADR-075, die betroffene unveränderte
Abnahme mit ihren Helfern, QA.md und orchestrator/LESSONS.md.
Eine ARBITER.md für M4b liegt nicht vor.

Die maßgeblichen Gate-Fakten bleiben Runde 1: `tests = fail`,
die sieben anderen Gates `pass`, `result = fail`, kein `error`.
Die drei fehlgeschlagenen Erwartungen gehören zu demselben
K-M2-1-Testblock. `gate-tests.log:2095–2120` beziehungsweise
`:2938–2963` belegt:

```text
Error in parse_vector(text, word_parser) :
  could not find function "parse_vector"
Calls: main -> <Anonymous> -> data.frame -> vapply -> FUN
Execution halted
```

Die zwei weiteren Fehlschläge melden die deshalb fehlenden Dateien
`items.csv` und `pilot.csv`. Das ist ein Produktfehler, kein
Infrastruktur- oder QA-PENDING-Befund.

## Antworten auf die Befund-IDs

| ID | Antwort, Dateien und Beleg |
| --- | --- |
| E1 — blocking; Gate tests r1, K-M2-1, ADR-075 Nr. 8.8 | **Behoben im Produktcode.** `data-raw/make_items_ap1.R:18` lädt zusätzlich `R/parse-lenient.R` in dieselbe Hilfsumgebung. Damit findet der von `acmg_parser()` verwendete Parser den gemeinsamen Helfer `parse_vector()`. Die vollständige unveränderte Datei `tests/acceptance/test-m2-1-items.R` besteht mit 16 Blöcken und 149 Erwartungen; Befehl und Output unten. |
| E2 — minor; mutgate r1, BL-183 Nr. 1 und 2 | **Weiter offen, nonblocking; gemäß REVIEW keine Maßnahme im Rework.** Der Bericht bestätigt zehn Überlebende in `R/parse-lenient.R` und 24 in `R/parse-sensitivity.R`; REVIEW ordnet davon 23 als Testlücken ein. Das Produkt verhält sich dort laut Review richtig. Das aktuelle mutgate ist mit 89,86 bei verlangten 80 grün, daher greift die Ausnahme für neue Mutationstests nicht. Die Ergänzung der Tests bleibt dem Betreiber oder einem späteren Plan nach Block 1 zugeordnet. |
| E3 — minor; mutgate r1, BL-183 Nr. 3 | **Weiter offen, nonblocking; gemäß REVIEW keine Maßnahme im Rework.** Die vorbestehenden Testlücken zu `fixed`, dem Anfangswert von `escaped` und dem Rückgabetyp im Warnungszweig betreffen `R/parse.R:224,257,279`. Aus demselben Grund wie bei E2 werden dafür keine Tests oder Produktpfade geändert. |
| E4 — minor; Ablauf, BL-184 | **Angenommen.** Die BUILD-Auswahl der Abnahme enthielt K-M2-1 nicht. Diese Runde behebt E1 und führt dessen gesamte Abnahmedatei einschließlich Neuerzeugung und Fehlerpfad bei fehlenden Quellen aus. Die übergreifende Lehre in `orchestrator/LESSONS.md` und die Korrektur der QA-Darstellung sind **OUT-OF-TERRITORY** (Betreiber beziehungsweise QA); BACKLOG.md und QA.md bleiben bei ihren Eigentümern. Der aktuelle Fehlerbeleg steht in `gate-tests.log:2095–2120`; den Befund bereits nach BUILD dokumentiert REVIEW r1, Prüflauf C. |

Die Änderung besteht aus genau einer Ergänzung der Ladeliste.
`R/parse-lenient.R` selbst, der Parseralgorithmus, Auswahl und Seed
bleiben unverändert. Es werden keine Golden-Dateien geändert;
ein neues ADR ist dafür nicht erforderlich. Es gibt in dieser Runde
weder MUT-EQUIV-Claims noch eigene Approvals.

## Tatsächlich ausgeführte Prüfung

Aus dem Repository-Wurzelverzeichnis, Exit 0:

```sh
NOT_CRAN=true TZ=Europe/Berlin /usr/bin/time \
  -f 'K-M2-1 elapsed seconds: %e; exit: %x' \
  Rscript --vanilla -e '
results <- testthat::test_dir("tests/acceptance", filter = "^m2-1-items$", load_package = "source", reporter = testthat::SummaryReporter$new(), stop_on_failure = TRUE)
d <- as.data.frame(results)
cat(sprintf("K-M2-1: %d blocks; %d failed expectations; %d error blocks; %d warnings; %d skips; %d passed expectations.\n", nrow(d), sum(d$failed), sum(d$error), sum(d$warning), sum(d$skipped), sum(d$passed)))
' > /tmp/llmsa-m4b-rework-r2-s5cc6gll/acceptance-m2-1.log 2>&1
```

Tatsächlicher Abschlussoutput:

```text
K-M2-1: 16 blocks; 0 failed expectations; 0 error blocks; 0 warnings; 0 skips; 149 passed expectations.
K-M2-1 elapsed seconds: 143.77; exit: 0
```

Der Test erzeugt `items.csv` und `pilot.csv` mit dem korrigierten
Skript aus den vorhandenen Quellen unter `../quellen/daten/` in
einer temporären Paketkopie und prüft beide SHA-256 gegen die
eingefrorenen Dateien. Auch der benannte Abbruch bei fehlendem
Quellverzeichnis und die dabei unveränderten Ausgabedateien sind
geprüft. Abnahme und Helfer wurden weder verändert noch ersetzt.
Die Erzeugung schreibt nicht in den Golden-Ordner des Arbeitsbaums.

## Infrastruktur und QA

Es gibt im aktuellen Verdict keinen offenen `[INFRA]`- oder
`[QA-PENDING]`-Befund und in gates.json keinen Status `error`.
Die historischen BUILD-Hinweise bleiben außerhalb des Builder-Territoriums:

- **M4b-BUILD-QA-01 — OUT-OF-TERRITORY [QA-PENDING], inzwischen
  durch QA bearbeitet.** QA.md dokumentiert die erlaubten Anpassungen;
  `gate-tests.log:3603` belegt den anschließenden Fuzz-Lauf mit
  `[ FAIL 0 | WARN 1 | SKIP 0 | PASS 16453 ]`.
- **M4b-BUILD-INFRA-01 — OUT-OF-TERRITORY [INFRA], historischer
  Sandboxbefund.** Der BUILD-Beleg in PROGRESS.md und
  `/tmp/llmsa-m4b-build-r1-pargf119/qa-e2e.log:7,23` meldete
  `System failure for: socket() (Operation not permitted)`.
  Im regulären Gate besteht die E2E-Suite laut
  `gate-tests.log:3197` mit
  `[ FAIL 0 | WARN 0 | SKIP 0 | PASS 3296 ]`.
  Dieser Rework ändert keinen Socket-, Backend- oder QA-Pfad.

## Integrität und Übergabe

Vor dem Schreiben wurden 637 Dateien per SHA-256 erfasst und das
Erzeugungsskript sowie PROGRESS.md unter
`/tmp/llmsa-m4b-rework-r2-s5cc6gll/before/` gesichert.
Die abschließende Inventur vergleicht die erfassten Produkt-, Test-,
Anker-, Vertrags- und Gate-Dateien einschließlich neuer und entfernter
Dateien; sie ersetzt nicht das Territoriums-Gate.

Ausgeführt, Exit 0:

```sh
python3 /tmp/llmsa-m4b-rework-r2-s5cc6gll/verify-integrity.py \
  > /tmp/llmsa-m4b-rework-r2-s5cc6gll/integrity.log
```

Tatsächlicher Output:

```text
Inventory: 2 changed baseline files, 1 new file, 0 removed files.
Changed: PROGRESS.md, data-raw/make_items_ap1.R
New: orchestrator/handoff/M4b/REWORK-NOTES.md
Product change: exactly the addition of parse-lenient.R to the source list.
Other baseline files byte-identical: 635/637.
Unchanged: R/ (19 files).
Unchanged: tests/ (252 files).
Unchanged: inst/ (109 files).
Unchanged: reference/anchors/ (68 files).
Unchanged: orchestrator/gates.d/ (32 files).
Unchanged: orchestrator/lib/ (6 files).
All previous PROGRESS entries retained byte for byte.
Gate facts unchanged: round 1, tests fail, result fail.
```

Die vollständigen Gates einschließlich des erneuten mutgate-Laufs
wegen `data-raw/` in `MUT_REUSE_PATHS`, Territoriumsprüfung,
Phasen-Commit und Abnahme bleiben beim Orchestrator und Reviewer.
gates.json und das Verdict wurden nicht geschrieben. Keine
Git-Kommandos, keine Abhängigkeitsinstallation und kein Netzzugriff.
