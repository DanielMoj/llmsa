# REVIEW-INPUT — M4p, REWORK Runde 2

Builder · Phase `60-rework` · 07.12.2026.

Die blocking-Befunde E6 und E7 aus REVIEW Runde 1 sind bearbeitet. Die
vollständigen Antworten auf E6–E13, Kommandos, echten Outputs und
Fremdterritoriumspunkte stehen in `REWORK-NOTES.md`; `PROGRESS.md` hält
sie als neuen Abschnitt fest. Diese Übergabe beansprucht keine Abnahme.

## Änderungen

- **E6 — `R/report.R:129–133`, NEWS:** Die Übergangswarnung nennt den
  angelegten Ordner über `normalizePath(tmp, winslash = "/")`. Damit
  stimmen Warnung und tatsächlicher Rückgabepfad auch bei einem
  symlinkierten TMPDIR oder abschließendem Trenner überein.
  Der REWORK-Auftrag verbietet Änderungen an bestehenden Tests; der
  vorgeschlagene Eingriff in `test-report-output-file.R:46` unterblieb.
  Die Produktlösung ist von ADR-062 Nr. 9.1 gedeckt. Warnungszahl,
  Validierungsfolge, Zielauswahl und Render-Rückgabe bleiben erhalten.
- **E7 — `R/design.R:39–45`, `man/msa_design.Rd`, NEWS:** Die Zusage der
  Bytegleichheit mit v0.2.0 gilt nur bei Feldwerten und Spaltennamen
  ohne geschweifte Klammern und ohne Ersetzungsstelle in weiteren
  Klammern (ADR-062 Nr. 13.4). Dies berichtigt auch die zu weit
  gefasste Aussage zu E4 im BUILD-Handoff. Der ausführbare Design-Code
  ist unverändert. Die Rd-Datei ist mit roxygen2 erzeugt.

Keine Tests wurden geändert oder ergänzt. Unter `R/` ändern sich in
Runde 2 nur `report.R` und die Roxygen-Zeilen in `design.R`, beide schon
im M4p-Mutationsumfang. Keine weitere API-, Daten- oder Logikänderung.

## Lokale Belege

Ausgeführt mit R 4.6.1 auf `x86_64-pc-linux-gnu` in einer
Positivlisten-Kopie unter `/tmp/llmsa-m4p-rework-r2-_z8q2o8k/`.
Alle folgenden abschließenden Prozesse enden mit Exit 0:

| Prüfung | Ergebnis |
| --- | --- |
| Unveränderte Bericht-/Design-Unit-Tests unter symlinkiertem TMPDIR mit `/` | 36 Blöcke, 529 Erwartungen, keine Fehler/Warnungen/Skips |
| Unverändertes M4p-QA-E2E unter demselben Pfadtyp | 3 Blöcke, 67 Erwartungen, keine Fehler/Warnungen/Skips |
| Vollständige unveränderte Abnahme K-M4p-7 unter demselben Pfadtyp | 5 Blöcke, 38 Erwartungen, keine Fehler/Warnungen/Skips |
| `test-report-output-file.R`, echtes TMPDIR ohne und mit `/` | je 3 Blöcke und 69 Erwartungen, keine Fehler/Warnungen/Skips |
| Drei E7-Gegenbeispiele, zwei Spaltenfolgen, vier Platzhaltermodi | 24 Vergleiche gegen die Einmal-Ersetzungsregel; Design-Ausdrücke unverändert |
| Symlink mit Apostroph | Warnungsordner gleich normalisiertem tatsächlichem Ausgabeordner |
| Design-Hilfe | roxygen-Erzeugung, `tools::checkRd()` und `tools::Rd2txt()` erfolgreich |

Vor der Produktänderung wurden E6 und E10 tatsächlich reproduziert:
Unit-Testzeile 46 bzw. QA-Testzeile 314 rot (je Exit 1). Der Unit-
Kontrolllauf ohne abschließenden TMPDIR-Trenner war grün. Die Proben
haben keine Erwartungen ersetzt und keinen Tagleser emuliert.

## Offene und fremde Befunde

- **E8/E9 / BL-158:** nonblocking offen. Die eigenen Meldungstexte sind
  im REWORK-Handoff als solche eingeordnet. Keine Kommentare in den
  bestehenden Tests und keine zusätzlichen Mutationstests; die
  Ausnahme des Auftrags betrifft rote Mutationsgates, beide sind grün.
  Die fünf genannten Überlebenden sind keine Äquivalente. Die lokale
  Warnungsprobe schließt die Lücke der Regressionstests nicht.
- **E10 / BL-159 — OUT-OF-TERRITORY [QA-PENDING]:** Der unveränderte
  QA-Test besteht nach E6 auch mit Symlink. QA-Testpflege und Bewertung
  des Befunds bleiben QA/Reviewer.
- **E11 / BL-160 und E13 / BL-162 — OUT-OF-TERRITORY:** Spec-Wortlaut
  und ADR-Entscheidung zur Hash-Bedeutung bleiben beim Betreiber.
- **E12 / BL-161:** vertagt wie im REVIEW verlangt. Weder die
  vorbestehende Abweichung von `man/llmsa-package.Rd` noch die bei der
  Erzeugung angebotene DESCRIPTION-Metadatenmigration wurden übernommen.
- **M4p-R2-INFRA-TMPDIR / M4p-R2-INFRA-BUS — OUT-OF-TERRITORY [INFRA]:**
  R startet bei einem TMPDIR mit Leerzeichen nicht (separat ohne Paket
  belegt, Exit 2). Die erfolgreichen Diagnoseproben zeigen außerdem
  eine Betriebssystemmeldung zum nicht erlaubten lokalen Buszugriff.
  Beide Befunde sind im REWORK-Handoff mit Rohlog-Belegen dokumentiert;
  keine Scheinreparatur am Produkt oder an Berechtigungen.

`gates.json` bleibt Runde 1, alle acht Gates `pass` (mutgate 94,56 %,
mutfull nicht fällig). Kein neuer Gate- oder Mutationslauf durch den
Builder. Die Git verwendenden Abnahmewege und die Prüfung auf Windows
und macOS bleiben beim Orchestrator/Betreiber. Keine Git-Kommandos,
MUT-EQUIV-Claims, Approvals oder Änderungen an fremden Handoffs.
