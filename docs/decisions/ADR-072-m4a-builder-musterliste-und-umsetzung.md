# ADR-072 — M4a: eingefrorene Verweigerungsmuster und Umsetzung des freigegebenen Plans

## Status

Umgesetzt durch den Builder in BUILD M4a, Runde 1, 13.12.2026; zur Prüfung durch den Reviewer. Grundlage ist der freigegebene PLAN mit ADR-070 und den bindenden Festlegungen von ADR-071. Keine Abweichung vom freigegebenen Plan.

Fortgeschrieben in REWORK M4a, Runde 2, 13.12.2026: Prüfsumme der Herkunftsdatei nach REVIEW E5 ergänzt; die Ankerkopien folgen nach E1 dem Original gemäß ADR-073.

## Kontext

`docs/05-ausbau-stufe1-2.md` §M4a Nr. 2.1 schreibt eine zeichengleiche Musterliste vor. Neue Dateien unter `inst/extdata/` sind Golden-Daten und benötigen nach AGENTS.md und ADR-069 Nr. 9 ein ADR im selben Diff. Die Liste ist eine Festlegung der Spezifikation; sie ist kein unabhängig validiertes Erkennungsverfahren. ANK-97 prüft ihre Anwendung auf die geschützten AP1-Dateien, ANK-98 die gewichtete und ungewichtete Auswertungsformel an einem konstruierten Satz.

## Entscheidung

1. Der Codeblock aus §M4a Nr. 2.1 wird ohne Änderung der Zeichen als `inst/extdata/llmsa-refusal_2026-12-12/refusal_patterns.csv` übernommen: UTF-8 ohne BOM, LF einschließlich Schluss-LF. Die vorgeschriebene SHA-256 ist `f22c6d1e00dbe2e0a832a564060302aad397ce98de058760f9a8830e1b222348`. `SHA256SUMS` und `QUELLE.txt` dokumentieren Prüfsumme und Herkunft. Seit REWORK Runde 2 nennt `SHA256SUMS` nach docs/01 §7 auch die unveränderte `QUELLE.txt` mit SHA-256 `746243a152a908dd6d033a1a1460232a57bcb489141947e32b91b45d185cabc0`; `refusal_patterns.csv`, deren bestehende Prüfsummenzeile und `QUELLE.txt` bleiben bytegleich. Die Ergänzung vervollständigt den Herkunftsnachweis und ändert keine Referenzwerte. Die Datei enthält nur die festgeschriebenen Floskeln, keine AP1-Antworttexte. Eine künftige geänderte Liste benötigt einen neuen Ordner und ein eigenes ADR.
2. `refusal_validation$status` und der Bericht nennen ohne Labels `not validated`. Eigene Labels werden über `run_id` verbunden. In den Quotienten der inversen Auswahlwahrscheinlichkeiten wird je Nenner ein gemeinsamer Faktor herausgekürzt, damit sehr kleine gültige Wahrscheinlichkeiten keinen Überlauf von `1 / prob` verursachen. Dies ist dieselbe Formel aus §M4a Nr. 7.3, keine Änderung der Gewichtung.
3. Der benannte interne Multiplikator `msa_failure_events_per_parameter` stammt ausschließlich aus `reference/anchors/ANK-TOL.json`, `value.decompose_min_events.events_per_parameter`, Wert 10. Der Anker belegt die Betreiberfestlegung ADR-069 Nr. 8 mit dem Zitat „zehn Ereignisse je geschätztem Parameter (Achsenabschnitt und je Faktor eine Varianz), gezählt an der selteneren der zwei Ausprägungen“. Eine unabhängige Literaturbegründung wird nicht behauptet (ADR-071 Nr. 2.3). Der Produktcode liest keine Repository-Anker zur Laufzeit. Gemäß ADR-073 folgen die installierten Ankerkopien und ihre Manifeste dem Original; die zuvor hier festgehaltene Ausnahme gilt nicht mehr.
4. ADR-070 entscheidet die leere Antwort ohne `response`. ADR-071 Nr. 3 bis 7 entscheidet die offenen Planpunkte und E1 bis E4: `min_events` als Gesamtminimum je Ausprägung, importiertes Detail ohne Spalte als `NA`, leere Eingaben, Fehler bei einseitigem `arm`, eindeutige Spalten und feste Zeilenfolge von `calls`, Berichtsformate und Ergebnistypen. Diese Entscheidungen werden nicht neu getroffen; zusätzliche Unit-Tests belegen sie.
5. Die gemeinsame Einstufung liegt im internen Einstieg `msa_failure_calls()` in `R/failures.R`. Zusammengesetzte Schlüssel verwenden längencodierte UTF-8-Felder, um Trennzeichen in Kennungen und fehlende Werte eindeutig zu halten. Alle Aufrufe rechnen auf lokalen Kopien, ohne Store-, Parser- oder Backendänderung.
6. Der interne Berichtsverteiler sucht `msa_report_section_<Klasse>` ausschließlich im Paketnamensraum in der Folge des Klassenvektors. Ein Formatter liefert `title` und geordnete `blocks` mit `type = "paragraph"` und `text` bzw. `type = "table"`, `data` und `caption`. Alle Zahlen sind vorformatiert; die Vorlage gibt nur aus und nummeriert hinter Abschnitt 9. Der Anschluss ist kein öffentlicher Registrierungspunkt.

## Konsequenzen und Prüfgrenze

Unter `R/` bleiben die Änderungen auf `failures.R`, `report-sections.R` und `report.R` begrenzt. ANK-02, bestehende Anker, Abnahmetests, QA-Tests und die ersten neun Berichtsabschnitte bleiben unverändert. Die zugelassenen Testanpassungen betreffen nur den letzten Formals-Eintrag sowie BL-158 und BL-172, wie im PLAN benannt. Tatsächlich ausgeführte Prüfungen und ihre Outputs stehen im M4a-BUILD-Eintrag von `PROGRESS.md`; dieses ADR ersetzt weder Gate-Fakten noch die Reviewer-Abnahme.
