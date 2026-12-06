# REVIEW-INPUT — M4p, BUILD Runde 1

Builder · Phase `40-build` · 06.12.2026.

Der freigegebene PLAN (Runde 2) ist gegen ADR-061 und ADR-062 umgesetzt,
einschließlich der Entscheidungen E4/E5 aus PLAN-REVIEW Runde 2.
Keine zusätzliche Planabweichung und keine neue fachliche Annahme.
Die folgenden Nachweise sind lokale Builder-Belege, kein Abnahme-Verdict.
Vollständige Befehle, echte Outputs, Erstbefunde und Einschränkungen stehen
im neuen M4p-Abschnitt von `PROGRESS.md`.

## Änderungen und kriteriumsbezogene Nachweise

| Vertrag | Umsetzung | Lokaler Beleg |
| --- | --- | --- |
| K-M4p-1 | `parse_number(ambiguous = c("warn", "na", "first"))`; getrennte Altextraktion und allgemeine Prüfung maximaler Zahlenausdrücke. Warnung genau bei abweichendem strikten Wert. | Neue Parser-Unit-Tests; ANK-95 mit 59 Fällen sowie je 10.000 M4p-/M3d-Generatorfälle in vier Stufen, Werte und Warnungszahlen geprüft. |
| K-M4p-2 | `missing(whole_word)` wird in der Fabrik erfasst; explizite Matcher bleiben unverändert, impliziter Modus warnt je abweichendem Parseraufruf. | Fabrik-/Aufruftrennung, genaue Warnungen, wiederholte Aufrufe, benannte/positionale Argumente und `do.call()`; 10.000 Fälle in drei Modi gegen die gehashte Ausgangskopie. |
| K-M4p-3 | Letztes Argument `placeholders`; einmalige Unicode-Diagnose der ursprünglichen normalisierten Vorlagen mit Namen und Prompt-IDs vor Planerzeugung. | Alle drei Stufen, Default, Unicode, genaue gesammelte Diagnosen, JSON und unbenutzte Item-Felder in `test-design-placeholders.R`. |
| K-M4p-4 | Literale Einmal-Ersetzung aller ursprünglichen Stellen anhand der tatsächlichen Spaltennamen; eingesetzter Text wird nicht erneut durchsucht. | Nichtsyntaktische Namen, UTF-8/Latin-1, Backslashes, Dollarzeichen, Zeilenumbrüche, Faktoren, Zahlen/Logik, Spaltenreihenfolge, verschachtelte Klammern und NA; 12.000 generierte Vorlagen, keine Abweichung von der unabhängigen Referenz. |
| K-M4p-5 | Bestehende RNG-Helfer in `msa_boot()` und `msa_design()`; nur bei explizitem Seed Zustand und Abwesenheit auf Erfolg/Fehler wiederherstellen. | Numerische/binäre Fits, Mersenne-Twister und L'Ecuyer-CMRG, Zustand vorhanden/fehlend, echte Ziehung vor injiziertem Fehler, direkte bootMer-Gegenrechnung; Klasse-B-Präfixe bestehen. |
| K-M4p-6 | Regelnamen früh prüfen; `n_baseline` nur bei geschätzten Parametern nach Typ, Länge, Endlichkeit, Ganzzahligkeit und Untergrenze prüfen. | 293 Erwartungen in `test-control-chart-input.R`; 1.000 generierte Karten gegen die Ausgangskopie ohne abweichendes Verhalten, einschließlich 280 dortiger Fehlerfälle. |
| K-M4p-7 | Automatisches eindeutiges temporäres Ziel, formatabhängige Endung, tatsächlicher unsichtbarer Rückgabepfad; Warnung nur bei ausgelassenem Argument nach Validierung und Voraussetzungen. | 69 Erwartungen in `test-report-output-file.R`: echte HTML-/Markdown-Dateien, explizites NULL, absolute/relative Pfade, Warnungszahl/-inhalt, kein Artefakt im Arbeitsverzeichnis, Fehlerpfade und Wiederherstellung von OutDec. Unveränderte Abnahmedatei: 5 Blöcke und 38 Erwartungen ohne Fehler/Warnungen/Skips. |

Zusätzlich umgesetzt: `hash_object()` entfernt; exakte JSON-Feldsuche
gegen `classification` geprüft (BL-142); GRR-Dreifach-Wechselwirkung in
der Hilfe erklärt; Parsergrenzen und jsonlite-Beispiel dokumentiert;
Vignette mit explizitem Wortvergleich und temporärem Berichtspfad; NEWS
einschließlich der Vorgabenwechsel in 0.4.0. Plot mit NA,
Render-Zeitstempel und benannter atomarer Assessment-Eingabe sind getestet
(BL-146 Nr. 1). Der verbleibende GRR-Druckfall mehrerer Quellhinweise mit
Singularitätszeile und abschließenden Zeilenumbrüchen ist exakt geprüft
(GRR-Anteil BL-102).

## Antworten auf PLAN-REVIEW

- **E1 — umgesetzt:** Ersetzung ist unabhängig von der Diagnosegrammatik.
  Die tatsächlichen Spaltennamen bestimmen die wörtlichen Stellen.
- **E2 — umgesetzt:** PCRE-Unicode-Muster auf UTF-8 und normalisierter
  Spaltenabgleich; eigenständige Diagnosefälle.
- **E3 — umgesetzt:** Die zwei neuen Bestandsvertragsdateien liefen vor
  dem Produkteingriff gegen den Bestand (8 Blöcke, 123 Erwartungen,
  ohne Fehler/Warnung/Skip). Ganze Ausgaben, Grenzwerte, Fehlertexte,
  Umwandlungen, Hash und Randomisierung sind geprüft. Sieben neue
  Unit-Gruppen benötigen im vollständigen Lauf jeweils 0,085 bis
  3,821 Sekunden. Keine Änderung an Mutationskonfiguration oder
  Testausschlüssen; keine Äquivalenzfreigabe beantragt.
- **E4 — umgesetzt:** Einmal-Ersetzung auch in `{{text}}` und
  `{a{gene}b}`; Bytegleichheit mit v0.2.0 wird nur im dafür geltenden
  Vorlagenbereich verlangt. Hilfe/NEWS folgen ADR-062 Nr. 13.4.
- **E5 — umgesetzt:** Fehlende Vorlagen werden vor der Mustersuche
  behandelt und bleiben `NA_character_`; verwendete NA-Felder erhalten
  dieselbe Wirkung nach ADR-062 Nr. 12.2/12.3.

## Ausgeführte Prüfungen

- Eingefrorene Abhängigkeiten: lesender deps-Check, Exit 0,
  32 Anforderungen erfüllt, R 4.6.1. Keine Installation/Updates.
- Vollständige Unit-Suite: 442 Blöcke, 9.350 erfolgreiche Erwartungen,
  0 fehlgeschlagene Erwartungen, 0 Fehler, 0 Warnungen, 1 bestehender
  Skip (Abwesenheit von ellmer, das installiert ist), Exit 0.
- Lokale Ausgangskopie: fünf Quellen vor dem Eingriff gegen ANK-35
  SHA-256-geprüft; Parser-/Design-/Regelkarten-/Bootstrap-Gegenrechnungen
  und API gegen ANK-02 bestehen, Exit 0. Kein Tagleser aufgerufen oder
  ersetzt; dies ersetzt nicht den offiziellen Git-Tagvergleich.
- K-M1c-4 und K-M1d-6 unverändert: 25 Blöcke, 4.881 erfolgreiche
  Erwartungen, 0 Fehler/Warnungen/Skips, Exit 0. Vorgeschriebene
  Klasse-B-Präfixe reproduziert; keine neuen Vollergebnisse.
- Unveränderte Abnahmeregressionen: 98 Blöcke, 3.443 erfolgreiche
  Erwartungen, 31 fehlgeschlagene Erwartungen in K-M3d-3 und
  1 Fehlerblock in K-M3d-6 aufgrund des unten belegten Socketproblems,
  6 spezifizierte Choice-Warnungen in K-M2-3, 0 Skips, Exit 1.
  Kein bestandener Gesamtlauf. Alle Fehlerdetails aus dem RDS ausgewertet;
  die anderen ausgewählten Dateien einschließlich K-M4p-7 bestehen.
  Dateiaufschlüsselung, Filter und Fehlermeldungen stehen in PROGRESS.
- Bestehende QA-Fuzz-Suite unverändert: 17 Blöcke, 5.755 erfolgreiche
  Erwartungen, 0 Fehler/Skips, 1 spezifizierte neue Zahlenparser-Warnung
  nach ACC-11, Exit 0.
- Bestehende QA-E2E-Suite unverändert: 31 Blöcke, 992 erfolgreiche
  Erwartungen, 0 fehlgeschlagene Erwartungen, 1 Infrastrukturfehler,
  0 Warnungen/Skips, Exit 1; Fundstelle unten.
- Sechs geplante Rd-Hilfen mit roxygen2 in einer separaten Kopie erzeugt;
  keine Übernahme anderer generierter Dateien oder Metadaten.
- Öffentlicher Paketbau samt Vignetten und
  `R CMD check --as-cran --no-manual`: jeweils Exit 0, 0 ERROR,
  0 WARNING, 2 NOTEs (Entwicklungsversion 0.2.0.9000 und nicht
  überprüfbare Systemzeit). Beispiele, installierte Tests und erneuter
  Vignettenbau bestehen. Installierter Kontext: 9.059 erfolgreiche
  Erwartungen und 10 vorhandene Skips; Ressourcenfälle und der
  On-CRAN-Berichtstest wurden im vollständigen Unit-Lauf oben ausgeführt.
  Der Check liefert keinen PDF-Handbuchbeleg.

Rohlogs, RDS/CSV und Paketartefakte liegen unter
`/tmp/llmsa-m4p-build-ggc1xe2r/`; Berichte wurden ausschließlich temporär
erzeugt. Die Logauszüge in PROGRESS bewahren die Ergebnisse auch
unabhängig von diesem temporären Verzeichnis.

## Übergabe und offene Fremdterritoriumspunkte

- **M3d-BUILD-INFRA-01 / BL-86 — [INFRA], nonblocking.**
  Ref: `tests/e2e/test-m3d-qa-e2e.R:180`, QA-M3d-E2E-2;
  K-M3d-3 (`tests/acceptance/setup-m3d.R:385`) und K-M3d-6
  (`tests/acceptance/test-m3d-6-report-conventions.R:119`), P-M4p-08.
  `httr2::req_dry_run()` verlangt einen lokalen Socket;
  `System failure for: socket() (Operation not permitted)`.
  Die fehlenden Erfolgszeilen/Metadaten verursachen die Folgefehler
  in K-M3d-3 und den JSON-Lesefehler im K-M3d-6-Abnahmehelfer.
  Betreiberlauf erforderlich; keine Produktänderung oder Testumgehung.
- **BL-86 — [INFRA], nonblocking, Zeitprüfung erneut bestätigt.**
  Ref: Paketcheck, `checking for future file timestamps`:
  `Unable to verify current time.` Die Prüfung blieb eingeschaltet;
  keine Änderung an Gate-Regeln. Der nicht erreichbare CRAN-Paketindex
  ist zusätzlich im Konsolenlog dokumentiert.
- **P-M4p-08 — offizieller Abnahmevergleich ausstehend.**
  Die Git verwendenden M4p-Tagleser, der K-M1c-Altversionsvergleich und
  der Git verwendende K-M0-Golden-ADR-Prüfweg bleiben unverändert beim
  Orchestrator. Der Builder führt auch indirekt kein Git aus.
- **P-M4p-04 — QA/Gates ausstehend.**
  M4p-QA und die vollständigen konfigurierten Gates einschließlich
  Mutation über alle sechs R-Dateien stehen aus. Kein eigener
  Mutationsscore und keine Behauptung eines bestandenen Gates.
- **P-M4p-01 / BL-153:** Benannte Fehler für fehlende Felder/Vorlagen
  bedürfen weiterhin einer Betreiberentscheidung mit ADR; Bestand ist
  getestet. **P-M4p-03:** Die dokumentierte ANK-95-Herkunftslücke bleibt
  Betreiberaufgabe. **P-M4p-06 / BL-138:** Windows-/macOS-Belege bleiben
  bei der Betreiber-CI; lokale Prüfungen liefen nur unter Linux.
- Die redaktionelle Ergänzung von docs/05 Nr. 4.4 zu verschachtelten
  Klammern und der Hinweis auf plattformabhängige Prompt-Hashes aus
  PLAN-REVIEW bleiben beim Betreiber/Reviewer. Vollständige
  Suggests-Abwesenheitsprüfung und PDF-Handbuch sind weiterhin die
  gesonderten Releaseaufgaben BL-156/157.
- Zur Prüfung des Backlog-Abschlusses: BL-142 Nr. 1/2, BL-145,
  BL-146 Nr. 1, BL-155 und der GRR-Anteil von BL-102. Die übrigen
  Zuordnungen/Vertagungen der PLAN-Tabelle bleiben unverändert.
  `BACKLOG.md` wurde nicht geschrieben.

Geänderte Produktdateien unter `R/` sind ausschließlich `parse.R`,
`utils.R`, `design.R`, `grr.R`, `spc.R`, `report.R`.
Keine Änderung an Spezifikationen, Ankern, Abnahme-/QA-/Simulationstests,
Fixtures, Berichtsvorlage, Klasse-B-Dateien, DESCRIPTION/NAMESPACE,
Toolchain, Gate-Auswahl oder Orchestrator-Zustand. Der Orchestrator
prüft die Territorien und erzeugt den Phasen-Commit.

Lokale SHA-256-Inventur: 489 Ausgangsdateien, 21 geänderte, keine
gelöschte; 365 geprüfte geschützte Dateien unverändert. Hinzu kommen
sieben geplante Unit-Dateien und dieser zugewiesene Handoff. Die
ausgeführten Produkt-/Unit-/Hilfsquellen in beiden Paketkopien entsprechen
bytegleich dem Arbeitsbaum; die bisherigen PROGRESS-Einträge sind
unverändert. Diese Positivlistenprüfung ersetzt nicht das territory-Gate.
