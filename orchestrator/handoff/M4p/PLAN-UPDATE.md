# PLAN-UPDATE — M4p, Runde 2

Builder · Phase `20-plan` · Runde 2 von 2 · 06.12.2026.
Planungsstand für BUILD; keine Implementierung und keine Abnahmebehauptung.

## Ziel

Der Plan zu K-M4p-1 bis K-M4p-7 wird anhand von PLAN-REVIEW Runde 1 und
ADR-062 fortgeschrieben. Alle drei Einwände werden akzeptiert. `PLAN.md`
enthält den zusammengeführten Arbeitsplan einschließlich der vollständigen
Backlog-Zuordnung; dieses Update dokumentiert die Antworten und Änderungen
der zweiten Runde. Der Dateischnitt unter `R/` und die Versionsgrenzen
0.3.x/0.4.0 aus ADR-061 bleiben maßgeblich.

Gelesen wurden AGENTS, IMPLEMENTATION-RULES, PROTOCOLS, PROGRESS mit der
Parser-, Bootstrap-, Berichts- und Infrastrukturhistorie, BACKLOG, LESSONS,
das Handoff-Schema, CRITERIA samt ACC-1 bis ACC-14, PLAN, PLAN-REVIEW und
`verdict-plan.json` der Runde 1. Die sieben M4p-Abnahmedateien und
`setup-m4p.R` wurden mit `docs/05` einschließlich aller Festlegungen zu
K-M4p-1 bis K-M4p-7, `docs/01` und ADR-061/062 abgeglichen; zusätzlich
wurden der API-Abnahmetest und die betroffenen Design-/Hilfsfunktionen
sowie Bestandstests gelesen. `ARBITER.md` ist nicht vorhanden.

Präzedenz: Spec > Reviewer > Builder. Die Auslegungen bei schweigender Spec
sind bereits in ADR-062 dokumentiert und werden übernommen; das umfasst
auch die Korrektur der alten ASCII-Notiz zu ACC-5. Ein zusätzlicher
Builder-ADR ist dafür nicht erforderlich. Die Hinweise aus LESSONS werden
durch Tests ganzer Fehlerklassen berücksichtigt.

### Antworten auf jede Einwand-ID

- [E1] akzeptiert: Ersetzungsstellen werden unabhängig von der
  Diagnosegrammatik aus allen wörtlichen Vorkommen von `{` + tatsächlichem
  Spaltennamen + `}` in der ursprünglichen Vorlage bestimmt, von links
  nach rechts ohne Überlappung. Jede Stelle erhält einmal den mit
  `as.character()` umgewandelten Feldwert; eingesetzter Text wird nicht
  erneut durchsucht. Dadurch bleiben auch `gene symbol`, `1st`, `a-b`,
  `_x`, `Größe` und `Gewebe.ä` verwendbar. Das Muster aus Nr. 3.1 dient
  allein der Meldung unbekannter Platzhalter. `?msa_design` und die
  Unit-Tests mit `check.names = FALSE` sichern die Regel, unabhängige
  UTF-8-Byte-Erwartungen, Bedingungsfreiheit in allen Stufen, wiederholte
  Stellen und Spaltenumordnung. Zusätzliche Feldwerte mit `{a-b}` oder
  `{gene symbol}` bleiben wörtlich erhalten.
  Ref: `docs/05` §M4p Nr. 4.4, K-M4p-4; `docs/01` §4; ADR-062 Nr. 13.
  Nachgeführt: PLAN „Dateien“, „K-M4p-3 und K-M4p-4: Vorlagen“,
  „Reihenfolge“ und „Testplan“.
- [E2] akzeptiert: Die Diagnose unbekannter Platzhalter verwendet
  `\{\p{L}[\p{L}0-9._]*\}` mit `perl = TRUE` auf UTF-8-Text.
  Buchstaben sind Unicode-Kategorie L, Ziffern 0–9; Groß-/Kleinschreibung
  zählt. Tests mit `{Größe}`, `{Gewebe.ä}` und `{µg}` verlangen ohne
  passende Spalte die stufengerechte Diagnose samt Prompt-Kennung und
  mit passender Spalte die bedingungsfreie Ersetzung. Die Hilfe nennt
  diese Grammatik. Vor Suche und Teilstringbildung wird die Kodierung
  vereinheitlicht; Positionsangaben bleiben durchgehend Zeichenpositionen.
  Ref: `docs/05` §M4p Nr. 3.1; ADR-062 Nr. 4.2; ACC-5, Statusfeld.
  Nachgeführt: dieselben PLAN-Abschnitte wie E1 und P-M4p-06.
- [E3] akzeptiert: Vor dem ersten Gate-Lauf werden kurze Bestandstests
  für die vollständig mutierten Dateien `R/design.R` und `R/utils.R`
  ergänzt. Sie prüfen vollständige Summary-/Print-Ausgaben einschließlich
  Kürzungsgrenzen und unsichtbarer Rückgabe, die einzelnen Eingabefehler
  mit vollständigem Meldungstext und `conditionCall() = NULL`, erzeugte
  Kennungen und Typen, `as_named()`, `stop_if_missing_cols()`, einen
  unabhängigen MD5 sowie unabhängige `sample.int()`-Permutationen pro
  Block. RNG-Erfolg/Fehler und alle neuen Parser-/Baseline-/Regelprüfungen
  werden ebenfalls einzeln angesprochen. Der PLAN-Testabschnitt zu E3
  ordnet alle zehn Teilpunkte des Reviews konkreten Dateien zu.
  Ref: Gate mutgate; ADR-061 Nr. 12; ADR-062 Nr. 16.1; PLAN-REVIEW E3.
  Die Namen der neuen Testdateien liegen außerhalb von `MUT_TEST_EXCLUDE`.
  Laufzeiten werden im BUILD gemessen; über grün/rot entscheidet das Gate.
  Äquivalenzkandidaten bleiben ohne Einzelbeweis und Reviewer-Freigabe im
  Nenner. Es gibt keine Score-getriebenen Codeumbauten oder Ausschlüsse.

### Nachführung der bereits entschiedenen Planpunkte

| Punkt | Stand nach PLAN-REVIEW Runde 1 |
| --- | --- |
| ACC-1, P-M4p-03, BL-25 | ADR-062 Nr. 10 dokumentiert ANK-02 und die neuen Anker ANK-35/95. Die fehlende weitere Nachrechnung des Betreiber-Skripts außerhalb von R bleibt sichtbar und beim Betreiber. |
| ACC-2 bis ACC-10 | ADR-062 Nr. 1–9 ist Planbasis; Nr. 4.2 berichtigt das ASCII-Muster aus der alten ACC-5-Notiz. Nr. 13 und 14 ergänzen die Verträge zu Ersetzung und Berichtsablage. |
| ACC-11, P-M4p-05 | Die benannten Altverträge in `test-parsers.R` und `test-seed-provenance.R` werden im BUILD gezielt angepasst. Bestehende Tests zu fehlenden Renderabhängigkeiten bleiben erhalten; die Übergangswarnung kommt erst nach deren Prüfung. |
| ACC-12, P-M4p-01, BL-153 | Der Reviewer hat am Produkt bestätigt: Ein verwendetes NA-Feld macht den Gesamtprompt `NA_character_`, ein ungenutztes nicht. Dieser Prüfauftrag ist erledigt; über einen benannten Fehler entscheidet weiter der Betreiber mit eigenem ADR. Bis dahin Bestandserhaltung nach ADR-062 Nr. 12, vor dem Zusammensetzen der Segmente geprüft. |
| ACC-13, P-M4p-04 | Die M4p-Abnahme läuft weiterhin je Mutant. Betreiberentscheidungen über Laufzeit/Konfiguration werden nicht vorweggenommen; E3 ergänzt die Tests des Builders. |
| ACC-14 | Die Reviewer-Probe und ihre Attrappe sind keine ausgeführte Builder-Abnahme und kein aktueller Mutationsscore. |
| P-M4p-02 | ADR-062 Nr. 14 bestätigt explizites `output_file = NULL` ohne Warnung, temporäres Ziel und formatabhängige Endung. |
| P-M4p-06 | Unicode-Positionen, wörtliche Ersetzung, Pfade und native Zeilenenden sind ausdrücklich im Testplan berücksichtigt. |
| P-M4p-07 | ADR-062 Nr. 15.4 bestätigt den neuen künftigen Implementierungshash von `msa_boot()` bei Erhalt der historischen Sitzungsdateien; kein neuer Volllauf. |
| P-M4p-08 | Git verwendende Abnahmewege bleiben beim Orchestrator. Lokale Quellenvergleiche wären Zusatzdiagnosen, ohne Ersetzen oder Emulieren des Abnahmehelfers. |

## Dateien

In dieser PLAN-Phase werden ausschließlich diese beiden Dateien geschrieben:

- `orchestrator/handoff/M4p/PLAN-UPDATE.md`: dieses Update.
- `orchestrator/handoff/M4p/PLAN.md`: konsistente Fortschreibung der
  betroffenen Abschnitte, wie im PLAN-REVIEW verlangt. Die Nachweise aus
  Runde 1 sind ausdrücklich als historische Outputs gekennzeichnet.

Für BUILD bleiben `R/parse.R`, `R/design.R`, `R/utils.R`, `R/grr.R`,
`R/spc.R` und `R/report.R` die einzigen Produktdateien unter `R/`.
Die vollständige Liste der Hilfen, Tests, Vignette, NEWS und Handoffs steht
im PLAN, Abschnitt „Dateien“. E3 ergänzt dort zwei neue Unit-Dateien:
`tests/testthat/test-design-contracts.R` und
`tests/testthat/test-utils-contracts.R`. E1/E2 erweitern die bereits geplante
`test-design-placeholders.R`; RNG- und Eingaberaster bleiben in den dafür
geplanten Unit-Dateien. Abnahmetests, Specs, Anker und Orchestrator-Zustand
sind ausschließlich gelesene Grundlagen.

## Schnittstellen

| Kriterium | Vertrag für BUILD |
| --- | --- |
| K-M4p-1 | Letztes Argument `ambiguous = c("warn", "na", "first")`; alter Wert in `"first"`, strikter allgemeiner Rechenweg in `"na"`, Warnung genau bei abweichenden Ergebnissen. Längenverhalten wie v0.2.0. |
| K-M4p-2 | Signatur mit `whole_word = FALSE` unverändert. Die Fabrik erfasst `missing(whole_word)`; nur bei fehlendem Argument und abweichenden Modusergebnissen warnt der Parser. |
| K-M4p-3 | Letztes Argument `placeholders = c("warn", "error", "keep")`; Diagnose nach Unicode-Grammatik ausschließlich auf ursprünglichen Vorlagen, gesammelt je Aufruf und mit Namen/Prompt-Kennungen. |
| K-M4p-4 | Einmal-Ersetzung aller tatsächlichen Spaltennamen unabhängig von der Diagnosegrammatik; kein erneutes Durchsuchen eingesetzter Werte. Kein neuer Vertrag für Spaltennamen mit geschweiften Klammern nach ADR-062 Nr. 13.4. |
| K-M4p-5 | Signatur unverändert; vorhandene RNG-Helfer sichern bei nicht-NULL-Seed Zustand oder Abwesenheit in Bootstrap und Design, auch nach Fehlern. `seed = NULL` rückt den Strom wie bisher weiter. |
| K-M4p-6 | Signatur unverändert; exakte Regelnamen und `n_baseline` nur bei geschätztem `center`/`sd` prüfen, Grenzen 1 bzw. 2. Sonstige Rückgaben bleiben wie v0.2.0. |
| K-M4p-7 | Vorgabe `output_file = NULL`. Fehlendes Argument: temporäres Ziel und genau eine Warnung nach den Prüfungen. Explizites NULL: temporäres Ziel ohne Warnung; expliziter Pfad: vorgegebener Ort ohne Warnung. Tatsächlich erzeugten Pfad unsichtbar zurückgeben. |

Die Warnphase gilt für 0.3.x; die angekündigten Vorgabenwechsel folgen
erst in 0.4.0. Es kommen keine neuen Imports, Suggests oder Exporte hinzu.
Die Ankeränderung zu `msa_report()` ist bereits in ADR-062 Nr. 10 belegt.

## Reihenfolge

1. Zu Beginn von BUILD das neue PLAN-REVIEW und etwaige spätere bindende
   Direktiven lesen; Ausgangsquellen sichern und gegen ANK-35 prüfen.
2. E3-Bestandstests zunächst gegen den unveränderten Ausgangsstand prüfen.
   Dann die E1/E2-Tests und die geplanten Parser-/RNG-/Eingabetests ergänzen.
3. Die im PLAN beschriebene Umsetzung ausführen: Parser, getrennte
   Vorlagendiagnose und Einmal-Ersetzung, Design-RNG/BL-155, Bootstrap-RNG,
   Regelkartenprüfung und Berichtsablage. BL-142 Nr. 1/2 und BL-146 Nr. 1
   im zugewiesenen Umfang mitbehandeln.
4. Hilfen, Einstiegsvignette und NEWS nachführen; genaue Diagnosen und
   Darstellungsbehauptungen in den Tests kennzeichnen.
5. Gezielte Tests einschließlich E3 mit Laufzeiten, vollständige Unit-Suite,
   zugängliche Regressionen und Paketchecks ausführen und echte Outputs
   dokumentieren. Der Orchestrator übernimmt kumulative Gates samt
   Git verwendenden Abnahmewegen, QA und den Mutationslauf nach QA.
6. Nach DONE erfolgt die Prüfung auf drei Betriebssystemen durch den
   Betreiber vor M4q (BL-138).

### Vollständige Backlog-Zuordnung

Die Tabelle „Behandlung des Backlogs“ in `PLAN.md` führt weiterhin jeden
der **108 nicht gestrichenen Einträge** einzeln mit Behandlung oder
begründeter Vertagung und Zuständigkeit. Auch Dauerhinweise und bereits
im Maßnahmentext erledigte Historie bleiben darin erfasst. Die 49
gestrichenen Befundzeilen werden nicht neu geöffnet. Der ID-Abgleich wird
unten mit echtem Output belegt; `BACKLOG.md` wird nicht geschrieben.

In Runde 2 werden BL-25 und BL-153 nach ADR-062 präzisiert. BL-13/85/154
werden durch die konkreten E3-Tests und die unveränderte Gate-Zuständigkeit
berücksichtigt. In M4p verbleiben BL-145, BL-142 Nr. 1 für `R/parse.R`
und Nr. 2, BL-146 Nr. 1 für `R/spc.R`/`R/report.R` sowie BL-155;
BL-102 wird für die beobachtbare GRR-Drucklücke wie geplant geprüft.
Die Vertagungen nach ADR-061 Nr. 11 gelten weiter: insbesondere BL-143
nach M4b und BL-142 Nr. 3 nach M4g trotz des Eingriffs in dieselben
R-Dateien; die Berichts-/Vignetten-/Run-Aufträge für M4q werden nicht
vorgezogen. Die übrigen Einzelbegründungen stehen vollständig im PLAN.

## Risiken

- **E1/E2:** Die Abnahme verwendet nur Namen innerhalb ihrer ASCII-Grammatik.
  Deshalb sichern ergänzende Unit-Tests die übrigen Spaltennamen und die
  Unicode-Diagnose. Wörtliche Teilstrings und Zeichenpositionen verhindern
  Ersatztextinterpretation oder verschobene UTF-8-Segmente (P-M4p-06).
- **E3:** Die Reviewer-Probe zeigt Lücken in unverändertem Bestandscode.
  Ihre Zahlen werden nicht als eigener Nachweis übernommen. Neue Tests
  müssen vor dem ersten Gate-Lauf vorliegen; MIN/Floor 80, Ratchet 2,
  14 Worker, vollständiger Dateiscope und Ausschlusskonfiguration bleiben
  wie konfiguriert. Eine Hochrechnung entscheidet kein Gate (P-M4p-04).
- **Plattformen:** Der MD5-Test aus E3 verwendet im Linux-Gate die Bytes
  `a\nb\n`; unter Windows berücksichtigt er die dokumentierten nativen
  CRLF-Zeilenenden. Eine Änderung der Produkt-Hash-Semantik ist dafür
  nicht vorgesehen. Pfade werden normalisiert verglichen; Drei-System-
  Belege bleiben Betreiberaufgabe (P-M4p-06, BL-138).
- **Nonblocking beim Betreiber:** BL-153 braucht für eine künftige
  Abweisung eine Betreiberentscheidung; die weitere externe Nachrechnung
  zu ANK-95 und das Laufzeitbudget der M4p-Abnahme je Mutant bleiben
  ebenfalls dort (P-M4p-01/-03/-04, ADR-062 Nr. 16.3). Bis dahin gelten
  die dokumentierten Regeln, ohne Scheinfix im Builder-Territorium.
- **Historische Regressionen:** Seed-Provenienz und Bootstrap-Replikate
  bleiben geprüft, historische Studien-Hashes erhalten. Bestehende
  Warnungs- und Fehlerpfade werden gezielt unterschieden; Git-Verbot und
  lokale Infrastrukturgrenzen aus PROGRESS gelten weiter (P-M4p-05/-07/-08).

## Testplan

Die kriteriumsbezogene Tabelle des PLAN bleibt vollständig für
K-M4p-1 bis K-M4p-7: Originalanker und Reviewer-Mini-Referenzen, Vergleich
mit v0.2.0, Warnungszahl/-inhalt, unveränderte Längenpfade, UTF-8-Bytes,
RNG-Zustand/Abwesenheit/Fehler, Baseline-Raster und echte Berichtsdateien.
Die sieben Abnahmedateien bleiben unverändert. E1/E2 ergänzen die im
PLAN genannten Spalten-/Unicode-Fälle; der neue Abschnitt „E3:
Bestandstests für die vollständig mutierten Dateien“ konkretisiert die
acht Testgruppen einschließlich aller zehn Teilpunkte des Reviews.

Vorgesehene Ausführung im BUILD: `REPO_ROOT`, `NOT_CRAN=true`, dokumentierte
Locale/Zeitzone und `options(testthat.progress.max_fails = Inf)`; kurze
gezielte Tests vor der vollständigen Suite, dann die im PLAN benannten
Regressionen und Paketchecks. Die regulären Gates und ihre unveränderten
Prüfwege verbleiben beim Orchestrator. Kein Produkt-, Abnahme- oder
Mutationslauf wird durch eine Dokumentprüfung ersetzt.

### Tatsächlich ausgeführte Prüfungen dieser Runde

Zur portablen Planung des Hash-Tests wurde ausschließlich die installierte
R-Hilfe gelesen, Exit 0:

```sh
Rscript --vanilla -e 'tools::Rd2txt(utils:::.getHelpFile(utils::help("writeLines", package = "base")))'
```

Ihr Abschnitt Details nennt „LF on Unix/Linux, CRLF on Windows“ für
Textverbindungen; `useBytes = TRUE` betrifft die Umkodierung von Zeichen.
Dies ist eine Dokumentationsabfrage, kein Lauf des Produkts.

Die Python-Prüfung liest Schemaabschnitte, Review-/Kriteriums-IDs, die
Backlog-Tabellen und die letzte `MUT_TEST_EXCLUDE`-Zuweisung, gleicht die
Dateien aus ANK-35 per SHA-256 ab und vergleicht die Inventur vor/nach dem
Schreiben. Die Inventur umfasst 495 Ausgangsdateien aus Produkt, Tests,
Dokumentation, Ankern, Vorgaben und den M4p-Handoffs. Ausgeführter Output:

```text
PLAN sections: 6/6
PLAN-UPDATE sections: 6/6
Review answers: 3/3 accepted (E1, E2, E3)
Criteria in both plans: 7/7
Backlog: 108/108 non-struck entries
Closed backlog rows excluded: 49
Missing/extra/duplicate backlog entries: []/[]/[]
Planned R files: 6/6 specified files
New unit files outside MUT_TEST_EXCLUDE: 7/7
M4p acceptance files referenced: 7/7
ANK-35 source hashes: 5/5 MATCH
ARBITER.md: not present
Conflict markers: none
Validation scope: document structure and file hashes only
Inventory: 495 baseline files; 494 unchanged; 1 changed; 1 added; 0 removed
Changed: orchestrator/handoff/M4p/PLAN.md
Added: orchestrator/handoff/M4p/PLAN-UPDATE.md
Other inventoried baseline files: 494/494 byte-identical
Unexpected changes: []
```

Diese Prüfungen belegen die Vollständigkeit der Planantworten und die
Unverändertheit der inventarisierten übrigen Dateien. Es wurden keine
Produkt- oder Abnahmetests, Gates, Mutationsläufe oder Git-Kommandos
ausgeführt. Die Freigabe des Plans und der Phasen-Commit liegen bei
Reviewer und Orchestrator.
