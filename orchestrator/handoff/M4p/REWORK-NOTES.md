# REWORK-NOTES — M4p, Runde 2

Builder · Phase `60-rework` · 07.12.2026.

Die blocking-Befunde E6 und E7 sind im Produkt bzw. seiner Dokumentation
bearbeitet und mit den unten ausgeführten Prüfungen belegt. Dies ist kein
Abnahme-Verdict. E8/E9 bleiben nonblocking offen; Fremdterritorium und
lokale Infrastrukturgrenzen sind getrennt ausgewiesen.

## Grundlage und Gate-Fakten

Gelesen: AGENTS.md, IMPLEMENTATION-RULES.md, contracts/PROTOCOLS.md,
orchestrator/handoff/SCHEMA.md, PROGRESS.md, LESSONS.md, REVIEW.md,
verdict-code.json, CRITERIA.json, PLAN/PLAN-UPDATE/PLAN-REVIEW und
REVIEW-INPUT/QA für M4p, docs/01 (Querschnitt), docs/05 §M4p, ADR-061,
ADR-062 und die sieben M4p-Abnahmedateien samt einschlägigen Helfern.
Für M4p existiert keine ARBITER.md und keine MUT-EQUIV.json.

`orchestrator/state/M4p/gates.json` nennt weiterhin **Runde 1** und
`result: pass`. Alle acht Gates sind `pass`, keines `fail` oder `error`.
Die jeweiligen Log-Enden wurden gelesen; rote Gate-Logs liegen nicht vor.
Insbesondere steht in `gate-mutgate.log:1260`:

```text
mutgate: pass (score=94.56 required=80 baseline=94.56 floor=80)
```

`gate-mutfull.log:5` endet ebenfalls mit `exit=0 status=pass`; mutfull ist
laut Gate-Zusammenfassung in M4p nicht fällig. Der volle Mutationslauf und
die übrigen Gates der Runde 2 bleiben beim Orchestrator. Der Builder hat
weder einen Gate-Status geschrieben noch einen neuen Score behauptet.

## Antworten auf sämtliche Befund-IDs des Code-Reviews

### E6 — behoben im Produkt

Ref: P-M4p-06, docs/05 §M4p Release-Bedingungen (BL-138), BL-149;
ergänzend K-M4p-7 und ADR-062 Nr. 9.1.

`R/report.R:129–133` gibt das bereits angelegte temporäre Verzeichnis in
der Warnung über `normalizePath(tmp, winslash = "/")` aus. Damit nennt die
Diagnose den realen Ordner in derselben kanonischen Schreibweise wie der
Rückgabepfad von rmarkdown. Auch `NEWS.md` beschreibt diese Ausgabe.
Zielauswahl, Render-Aufruf, Rückgabe, Warnungszahl und Validierungsfolge
bleiben unverändert.

Der REWORK-Auftrag sagt ausdrücklich: „Bestehende Tests … änderst du
nicht“. Daher wurde die im REVIEW vorgeschlagene Änderung von
`test-report-output-file.R:46` nicht vorgenommen. Die gewählte
Produktänderung ist durch ADR-062 Nr. 9.1 gedeckt: Die Warnung darf das
normalisierte Verzeichnis mit `/` als Trenner nennen. Kein neuer Vertrag
und kein weiteres ADR sind nötig.

Vor dem Eingriff scheitert der unveränderte Test sowohl an einem echten
TMPDIR mit abschließendem `/` als auch an dessen Symlink mit `/`. Ohne
abschließenden Trenner besteht der Kontrolllauf. Nach dem Eingriff
bestehen alle drei Konstellationen. Zusätzlich wurde ein Symlinkpfad mit
Apostroph geprüft. Befehle und Outputs stehen unten.

### E7 — behoben in Hilfe und NEWS

Ref: ADR-062 Nr. 13.4; docs/05 §M4p Dokumentation.

`R/design.R:39–45`, daraus erzeugt `man/msa_design.Rd:70–78`, und
`NEWS.md:14–22` nennen jetzt die vollständige Bedingung: Feldwerte und
Spaltennamen enthalten keine geschweiften Klammern, und keine
Ersetzungsstelle steht in weiteren Klammern. Auch einzelne `{` oder `}`
in Feldwerten sind damit von der Gleichheitszusage ausgenommen.

Die ausführbaren Ausdrücke von `R/design.R` sind gegenüber dem
Rundenanfang identisch (`parse(..., keep.source = FALSE)`). Die drei
Gegenbeispiele aus REVIEW, Prüflauf F, wurden mit beiden Spaltenfolgen
und allen vier Aufrufformen von `placeholders` geprüft: 24 erfolgreiche
Vergleiche gegen aus K-M4p-4 abgeleitete Zeichenfolgen. Dies sind keine
Momentaufnahmen der eigenen Ausgabe und kein neuer v0.2.0-Tagvergleich.

### E8 — offen, minor / BL-158

Ref: PLAN.md Z. 541–543; REVIEW E8.

Die vollen Meldungstexte an den folgenden Stellen sind **Own-output
contracts: exact message text**, ohne unabhängige Referenz für den
Wortlaut:

- `tests/testthat/test-parser-transitions.R:40–41`: Zahlparser-Warnung;
- dieselbe Datei, `:83–84`: Choice-Warnung;
- `tests/testthat/test-design-placeholders.R:14–16`: Diagnose und Warnung.

Diese Einordnung wird hier festgehalten. Die gewünschten Kommentare in
den bestehenden Testdateien bleiben wegen des ausdrücklichen
Änderungsverbots offen; die Erwartungen wurden nicht angefasst. E8 wird
nicht als abgeschlossen beansprucht.

### E9 — offen, minor / BL-158

Ref: mutgate M4p Runde 1, ADR-035 Nr. 1; REVIEW E9.

`reports/mutation/mutation.json` bestätigt die fünf genannten
`Survived`-Einträge (Zeilen des Berichts vor diesem REWORK):

```text
R/design.R:85:23:FALSE → TRUE
R/parse.R:86:85:FALSE → TRUE
R/parse.R:181:80:FALSE → TRUE
R/report.R:129:13:<non-empty string> → ""
R/report.R:131:21:FALSE → TRUE
```

Sie sind keine Äquivalente. Die lokale Diagnoseprobe bestätigt den
aktuellen Produktzustand: vier Warnungen mit `conditionCall() == NULL`
und vorhandener Meldungsanfang beim Bericht. Sie ergänzt jedoch keine
Erwartung in der Regressionstest-Suite und schließt diese Lücke nicht.

Die im Auftrag genannte Ausnahme für neue Mutationstests gilt bei rotem
mutgate/mutfull; beide Gates sind grün. Deshalb keine neuen
Mutationstests in dieser Runde, keine Produktänderung zur Anpassung an
diese Mutanten und kein MUT-EQUIV-Claim. E9 bleibt zur im BACKLOG
genannten Folgearbeit offen.

### E10 — OUT-OF-TERRITORY [QA-PENDING] / BL-159

Ref: `tests/e2e/test-m4p-qa-e2e.R:314`, P-M4p-06; REVIEW E10.

Der QA-Test bleibt bytegleich. Sein Fehler wurde vor der Produktänderung
mit symlinkiertem TMPDIR reproduziert (`before-qa-linked.log`, Exit 1,
eine fehlgeschlagene und 66 erfolgreiche Erwartungen). Nach E6 besteht
dieselbe unveränderte Datei unter derselben Pfadkonstellation mit 67
Erwartungen (Exit 0). Der lokale Fehler ist damit durch die
Produktkorrektur beseitigt. Eine Änderung des QA-Pfadvergleichs und die
Bewertung des QA-Befunds gehören weiterhin QA/Reviewer; der Builder
schreibt weder QA-Tests noch QA.md oder BACKLOG.md.

### E11 — OUT-OF-TERRITORY / BL-160

Ref: `docs/05-ausbau-stufe1-2.md:56`, ADR-062 Nr. 13.4 und 16.3.

Die Spec enthält weiterhin „Die Änderung betrifft nur Feldwerte, die
selbst eine Zeichenfolge `{spalte}` enthalten“. Die drei ausgeführten
E7-Gegenbeispiele belegen die fehlende Erwähnung einzelner Klammern.
Der Betreiber ergänzt den Spec-Text; K-M4p-4 und ADR-062 Nr. 13.4 bleiben
die Grundlage der Produktdokumentation. Kein Widerspruch und kein
ESCALATE laut REVIEW; keine Spec-Änderung durch den Builder.

### E12 — vertagt, minor / BL-161

Ref: REVIEW, Prüflauf E; docs/05 §M4p Dateien.

Die isolierte roxygen-Erzeugung bestätigt erneut die Abweichung von
`man/llmsa-package.Rd`. Übernommen wurde ausschließlich
`man/msa_design.Rd`. Die vorbestehende Paket-Hilfeseite bleibt wie vom
Reviewer verlangt bis zur nächsten DESCRIPTION-Änderung bzw. bis vor
der CRAN-Einreichung zurückgestellt. Auch die von roxygen angebotene
Metadatenmigration `RoxygenNote` nach `Config/roxygen2/version` wurde
nur in der temporären Kopie erzeugt und verworfen; DESCRIPTION und
NAMESPACE im Repo bleiben unverändert.

### E13 — OUT-OF-TERRITORY / BL-162

Ref: PLAN-REVIEW Runde 2, Betreiberpunkt 4; REVIEW E13.

Lesebeleg: `R/run.R:106` verwendet `prompt_hash = hash_text(row$prompt)`;
`R/utils.R:9` schreibt über `writeLines(..., useBytes = TRUE)`. Beide
Dateien sind in dieser Runde unverändert. Die Entscheidung über eine
andere Hash-Bedeutung samt Bestandsdatenregel und ADR bleibt beim
Betreiber. Kein Windows-Lauf und keine neue Behauptung über eine
plattformübergreifende Hashgleichheit.

## Ausgeführte Prüfkommandos und echter Output

Arbeitsverzeichnis der Proben:

```bash
M4P_REWORK_DIR=/tmp/llmsa-m4p-rework-r2-_z8q2o8k
```

Die Positivlisten-Kopie unter `package/` enthält Produkt und unveränderte
Testdateien, keine Git- oder Schlüsseldateien. `run-suite.py` startet
`Rscript --vanilla run-suite.R`; der R-Treiber setzt `REPO_ROOT` auf das
Originalrepo, `NOT_CRAN=true`, `TZ=Europe/Berlin`, öffnet `pdf(NULL)` und
ruft `testthat::test_dir(..., load_package = "source", reporter =
"summary", stop_on_failure = FALSE)` auf. Fehlschläge oder Fehlerblöcke
ergeben Exit 1. RDS, CSV und vollständige Rohlogs liegen unter `logs/`.
Modus `plain`: echtes TMPDIR ohne abschließenden Trenner; `real`:
dasselbe mit `/`; `linked`: Symlink darauf, ebenfalls mit `/`.

### E6/E10: vor der Änderung

Die Paketkopie trug bei diesen Läufen noch den gesicherten
Ausgangsstand; `before/R/report.R` bewahrt ihn.

```bash
python3 "$M4P_REWORK_DIR/run-suite.py" before-unit-plain tests/testthat '^report-output-file$' plain
python3 "$M4P_REWORK_DIR/run-suite.py" before-unit-real tests/testthat '^report-output-file$' real
python3 "$M4P_REWORK_DIR/run-suite.py" before-unit-linked tests/testthat '^report-output-file$' linked
python3 "$M4P_REWORK_DIR/run-suite.py" before-qa-linked tests/e2e '^m4p-qa-e2e$' linked
```

```text
before-unit-plain: 3 blocks; 0 failed expectations; 0 error blocks; 0 warnings; 0 skips; 69 passed expectations; elapsed 3.302 s
Process exit: 0
before-unit-real: 3 blocks; 1 failed expectations; 0 error blocks; 0 warnings; 0 skips; 68 passed expectations; elapsed 4.241 s
Process exit: 1
before-unit-linked: 3 blocks; 1 failed expectations; 0 error blocks; 0 warnings; 0 skips; 68 passed expectations; elapsed 4.241 s
Process exit: 1
before-qa-linked: 3 blocks; 1 failed expectations; 0 error blocks; 0 warnings; 0 skips; 66 passed expectations; elapsed 5.387 s
Process exit: 1
```

Konkreter Fehler aus `before-qa-linked.log`:

```text
Failure ('test-m4p-qa-e2e.R:314:3')
Expected `res_omit$warnings` to match string "/tmp/llmsa-m4p-rework-r2-_z8q2o8k/real-tmp/RtmpNNeNeU/llmsa_report_31c10d0b9".
Actual text:
x | No `output_file` supplied; writing the report to the temporary directory '/tmp/llmsa-m4p-rework-r2-_z8q2o8k/linked-tmp//RtmpNNeNeU/llmsa_report_31c10d0b9'. Supply `output_file` explicitly; this warning applies during the 0.3.x transition.
```

### E6/E7: nach der Änderung, alle Exit 0

```bash
python3 "$M4P_REWORK_DIR/run-suite.py" after-unit-linked tests/testthat '^(report|design)' linked
python3 "$M4P_REWORK_DIR/run-suite.py" after-qa-linked tests/e2e '^m4p-qa-e2e$' linked
python3 "$M4P_REWORK_DIR/run-suite.py" after-acceptance-linked tests/acceptance '^m4p-7-' linked
python3 "$M4P_REWORK_DIR/run-suite.py" after-unit-plain tests/testthat '^report-output-file$' plain
python3 "$M4P_REWORK_DIR/run-suite.py" after-unit-real tests/testthat '^report-output-file$' real
```

```text
after-unit-linked: 36 blocks; 0 failed expectations; 0 error blocks; 0 warnings; 0 skips; 529 passed expectations; elapsed 10.545 s
after-qa-linked: 3 blocks; 0 failed expectations; 0 error blocks; 0 warnings; 0 skips; 67 passed expectations; elapsed 5.305 s
after-acceptance-linked: 5 blocks; 0 failed expectations; 0 error blocks; 0 warnings; 0 skips; 38 passed expectations; elapsed 1.660 s
after-unit-plain: 3 blocks; 0 failed expectations; 0 error blocks; 0 warnings; 0 skips; 69 passed expectations; elapsed 3.411 s
after-unit-real: 3 blocks; 0 failed expectations; 0 error blocks; 0 warnings; 0 skips; 69 passed expectations; elapsed 3.501 s
```

### Regelbeispiele, Warnungsobjekte und Apostroph im Pfad

```bash
python3 "$M4P_REWORK_DIR/run-probe.py" linked
python3 "$M4P_REWORK_DIR/run-probe.py" quoted
```

Beide Prozesse enden mit Exit 0. Die 24 Regelvergleiche laufen in beiden
Prozessen; es sind dieselben Fälle, keine 48 verschiedenen Referenzen.
Aus `probe-rework-quoted.log`:

```text
E7: R/design.R executable expressions unchanged
E7: "{a}x}" -> "{x}"
E7: "{x{a}" -> "{x}"
E7: "Classify {text}}." -> "Classify {ref}."
E7: 24 rule-derived prompt checks passed
E6: normalized warning directory equals the actual report directory
tempdir: /tmp/llmsa-m4p-rework-r2-_z8q2o8k/linked-tmp's//RtmpTnq4hP
Warning: No `output_file` supplied; writing the report to the temporary directory '/tmp/llmsa-m4p-rework-r2-_z8q2o8k/real-tmp's/RtmpTnq4hP/llmsa_report_3524d6539'. Supply `output_file` explicitly; this warning applies during the 0.3.x transition.
Report: /tmp/llmsa-m4p-rework-r2-_z8q2o8k/real-tmp's/RtmpTnq4hP/llmsa_report_3524d6539/validation_report.md
E9 observation: all four transition warnings have NULL conditionCall; report prefix present
Probe exit: 0
Process exit: 0
```

Der zusätzlich ausgegebene Infrastrukturtext dieser Probe steht unten
vollständig; er wurde im Rohlog nicht unterdrückt. Der Meldungsanfang
wird im temporären Prüfskript ausdrücklich als eigener Ausgabevertrag
gekennzeichnet. Diese Beobachtung ist kein Mutationslauf.

### Erzeugte Hilfe

```bash
python3 "$M4P_REWORK_DIR/prepare-docs.py"
Rscript --vanilla -e 'tools::checkRd("man/msa_design.Rd"); tools::Rd2txt("man/msa_design.Rd", out = "/tmp/llmsa-m4p-rework-r2-_z8q2o8k/msa_design.txt"); cat("msa_design.Rd: checkRd and Rd2txt passed\n")'
```

Der Erzeuger ruft `roxygen2::roxygenise(package, roclets = "rd")` in der
Kopie auf. Ein erster Wrapperlauf meldete die unerwartete zusätzliche
DESCRIPTION-Migration per Assertion; kein fremdes Artefakt wurde ins
Repo übernommen. Nach explizitem Verwerfen dieser Metadatenänderung
endet der abschließende Erzeugungslauf mit folgendem Output (Exit 0):

```text
Generated Rd differences: llmsa-package.Rd, msa_design.Rd
Copied back: man/msa_design.Rd
Deferred E12: man/llmsa-package.Rd restored in the temporary copy; repository unchanged
Discarded DESCRIPTION migration: RoxygenNote -> Config/roxygen2/version
DESCRIPTION and NAMESPACE: restored byte-identical to the repository
Process exit: 0
msa_design.Rd: checkRd and Rd2txt passed
```

## OUT-OF-TERRITORY: Infrastruktur und ausstehende Betreiberprüfungen

- **M4p-R2-INFRA-TMPDIR — [INFRA], nonblocking.** Eine zusätzliche Probe
  mit Leerzeichen im TMPDIR endet bereits beim R-Start, bevor Produktcode
  geladen wird (`logs/probe-space-startup.log`). Zur Abgrenzung wurde
  `python3 "$M4P_REWORK_DIR/probe-r-startup.py"` ausgeführt: Es startet
  unter demselben TMPDIR nur `Rscript --vanilla -e
  'cat("R startup completed\n")'`, ohne llmsa. Echter Output aus
  `logs/probe-r-startup.log`, Exit 2:

  ```text
  Fatal error: 'R_TempDir' contains space
  Process exit: 2
  ```

  Dies ist eine Grenze der lokalen R-Laufzeit, kein fehlgeschlagener
  Produkttest. Keine Produkt-, Test- oder Berechtigungsänderung dafür.
- **M4p-R2-INFRA-BUS — [INFRA], nonblocking.** Beide separaten
  Diagnoseproben schreiben bei der Berichtserzeugung folgenden
  Betriebssystemtext nach stderr (`probe-rework-linked.log:6`,
  `probe-rework-quoted.log:6`):

  ```text
  Failed to connect to system scope bus via local transport: Operation not permitted (consider using --machine=<user>@.host --user to connect to bus of other user)
  ```

  Beide Proben liefern den Bericht und enden mit Exit 0; keine ihrer
  Erwartungen scheitert. Der Text bleibt im Log; keine Berechtigungs-
  oder Produktänderung zur Unterdrückung.
- **Historisches M3d-BUILD-INFRA-01:** Laut REVIEW:41 im regulären Gate
  nicht aufgetreten; `gate-tests.log:3147` endet mit `status=pass`.
  Kein erneut offener fachlicher Gate-Befund und kein Scheinfix.
- **BL-138 / P-M4p-06:** Alle lokalen Läufe stammen von R 4.6.1,
  `x86_64-pc-linux-gnu`. Die Symlink-Probe ist kein Windows-/macOS-Lauf.
  Die Prüfung auf drei Betriebssystemen bleibt Betreiberaufgabe.
- **P-M4p-08:** Die übrigen M4p-Abnahmedateien rufen den Git-Tagleser auf.
  Sie und die vollständigen Gates wurden vom Builder nicht gestartet.
  Keine Testhelfer ersetzt und keine Git-Kommandos, auch nicht indirekt.
  K-M4p-7 wurde vollständig und unverändert ausgeführt.

## Integrität und Übergabe

Geändert: `R/report.R`, der Hilfetext in `R/design.R`, daraus
`man/msa_design.Rd`, `NEWS.md`, `PROGRESS.md` und der Builder-Handoff
`REVIEW-INPUT.md`. Neu: diese `REWORK-NOTES.md`. Bestehende Tests,
Abnahme-/QA-/Simulationstests, Anker, Golden-Daten, Spezifikationen,
BACKLOG, Gates und Schwellen bleiben unverändert. Keine neuen Tests,
keine MUT-EQUIV-Claims oder Approvals. Territoriumsprüfung, Phasen-Commit
und Abnahme erfolgen durch Orchestrator und Reviewer.

Die SHA-256-Inventur wurde ohne Git ausgeführt:

```bash
python3 "$M4P_REWORK_DIR/integrity.py"
```

```text
Inventory: 518 baseline files; 6 changed; 1 new; 0 removed
Changed: NEWS.md, PROGRESS.md, R/design.R, R/report.R, man/msa_design.Rd, orchestrator/handoff/M4p/REVIEW-INPUT.md
New: orchestrator/handoff/M4p/REWORK-NOTES.md
Other baseline files unchanged: 512/512
Existing test files unchanged: 202/202; no new tests
Tested package sources, help, tests and metadata match the repository: 227/227
Earlier PROGRESS entries: byte-identical UTF-8 text
Gate facts: still round 1; all eight gates pass; gate logs unchanged
MUT-EQUIV.json: absent; no claims or approvals
Workspace root: no Rplots.pdf, .RData, package archive or Rcheck directory
Integrity exit: 0
```

Die Inventur ersetzt nicht das Territoriums-Gate. Der genannte Umfang
enthält die Produkt- und Testpfade, Dokumentation, Anker, die M4p-Handoffs
sowie die gelesenen M4p-Gate-Dateien; er behauptet keine Inventur der
Git-Metadaten oder geheimen Betreiberdateien.
