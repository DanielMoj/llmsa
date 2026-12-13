# M4a — PLAN, Runde 1

Stand: 13.12.2026. Rolle: Builder, Phase `20-plan`. Diese Phase schreibt ausschließlich dieses Handoff. Die folgenden Produktänderungen und Prüfungen sind für BUILD geplant; sie sind weder ausgeführt noch als bestanden erklärt. Der Orchestrator übernimmt Territoriumsprüfung und Phasen-Commit.

## Ziel

`msa_failures()` erhält eine einzige, nachvollziehbare Einstufung jedes ausgeführten oder nur geplanten Aufrufs. Das Ergebnis trennt inhaltliche Ausfälle von Backendfehlern und nicht ausgeführten Aufrufen, berechnet die exakte obere Grenze auf Itemebene, prüft die Verweigerungserkennung an übergebenen Labels und bietet die spezifizierte optionale binäre Zerlegung. Der neue Anschluss `msa_report(sections = NULL)` stellt Ergebnisobjekte hinter den bisherigen neun Abschnitten dar.

Maßgeblich sind `AGENTS.md`, `IMPLEMENTATION-RULES.md`, `contracts/PROTOCOLS.md`, das Handoff-Schema, `docs/01-fachspezifikation.md` insbesondere §§2, 4, 5 und 7, `docs/05-ausbau-stufe1-2.md` §M4a vollständig, ADR-069 und ADR-070. Die sieben Kriterien aus `orchestrator/handoff/M4a/CRITERIA.json`, ihre Abnahmetests einschließlich `setup-m4a.R`, der aktuelle Stand und die Prüfgrenzen in `PROGRESS.md`, `BACKLOG.md` und `orchestrator/LESSONS.md` bestimmen Umfang und Nachweise. Zahlenquellen sind ANK-97, ANK-98, ANK-69 und die benannten Einträge von ANK-TOL; ANK-02 bleibt der bestehende API-Anker.

Vergleichsstand ist 0.3.0 (`8f02cd1`); `DESCRIPTION` nennt bereits 0.3.0.9000. M4a ergänzt einen Export. Es verändert weder die Speicherung noch die Parser oder statistischen Engines. Die Klassifikation ist eine reine Auswertung übergebener Daten. Nicht auswertbare Antworten werden weder ersetzt noch geschätzt. Ohne Labels bleiben Erkennung und Bericht ausdrücklich `not validated`.

## Dateien

Die Tabelle beschreibt den späteren BUILD-Diff. In PLAN wird davon nur `orchestrator/handoff/M4a/PLAN.md` geschrieben.

| Datei | Geplante Änderung und Zweck |
| --- | --- |
| `R/failures.R` (neu) | Öffentliche Funktion, interne Prüfung und Klassifikation, Planabgleich, Zusammenfassungen, Backendübersicht, Labelauswertung, Zerlegungsregel, `print.msa_failures()` sowie der klassenspezifische Berichtsformatter. Die Klassifikation erhält einen wiederverwendbaren internen Einstieg für spätere Meilensteine. |
| `R/report-sections.R` (neu) | Interner Verteiler, Prüfung von `sections`, gemeinsames Ausgabeformat für Absätze und Tabellen, Zahlenformatierung. Kein Export. |
| `R/report.R` | `sections = NULL` hinter `control_chart`, frühe Prüfung und Übergabe fertig aufbereiteter Abschnitte an die Vorlage, roxygen zum neuen Argument. Bestehende Berechnungen und Warnungssemantik bleiben erhalten. |
| `inst/templates/validation_report.Rmd` | Neuer Parameter und eine Ausgabeschleife hinter Abschnitt 9. Abschnitte 1 bis 9 bleiben in Nummerierung, Titel und Inhalt erhalten. |
| `inst/extdata/llmsa-refusal_2026-12-12/refusal_patterns.csv` (neu) | Zeichengleiche Übernahme des Codeblocks aus §M4a Nr. 2.1, UTF-8, LF einschließlich Schluss-LF, ohne BOM. |
| `inst/extdata/llmsa-refusal_2026-12-12/SHA256SUMS`, `QUELLE.txt` (neu) | Prüfsumme und Herkunft der festgeschriebenen Musterliste; Quelle Spezifikation, Stand 12.12.2026. Keine Antworttexte aus AP1. |
| Neues Builder-ADR unter `docs/decisions/` | Im selben BUILD-Diff wie die Golden-Dateien: Herkunft, exakte Übernahme und SHA-256 der Musterliste, begrenzte Aussage der Erkennung, Herkunft der Zerlegungsschwelle und die angenommenen Detailentscheidungen dieses Plans. Nummer nach dem Reviewer-ADR als nächste freie Nummer vergeben. ADR-070 wird referenziert, seine Entscheidung nicht neu getroffen. |
| `NAMESPACE`, `man/msa_failures.Rd`, `man/msa_report.Rd` | Mit roxygen erzeugen: ein neuer Export, Registrierung der Druckmethode, vollständiger Vertrag und Dokumentation von `sections`. Nur erwartete erzeugte Änderungen übernehmen. |
| `tests/testthat/helper-failures.R`, `test-failures.R`, `test-failures-decomposition.R`, `test-report-sections.R` (neu) | Kleine synthetische Daten, Randfälle und Invarianzen, fehlende optionale Abhängigkeit, Druckmethode, Weitergabe von Fit-Bedingungen und echte Berichtsausgabe. Umfang und Laufzeitschutz siehe Testplan. |
| `tests/testthat/test-report-provenance.R` | Den ausdrücklich benannten Vergleich anpassen: `sections` statt `control_chart` als letztes Argument, `control_chart` unmittelbar davor, alle bisherigen Argumente und Vorgaben weiter prüfen. |
| `tests/testthat/test-report-output-file.R` | BL-158: Warnungsbedingung einschließlich `conditionCall()` erfassen; den Anfang der Warnung als gekennzeichneten eigenen Ausgabe-Vertrag prüfen. Bestehende Pfad-, Format- und Warnungsprüfungen erhalten. |
| `tests/testthat/test-report.R` | BL-172: `skip_on_cran()` durch `skip_in_cran_like_check()` ersetzen; alle Erwartungen erhalten. |
| `vignettes/llmsa.Rmd` | Nur einen kurzen Abschnitt mit einem Aufruf ohne Fit und den drei Lesarten ergänzen: eigene Kategorie, Fehler im schlechtesten Fall, Weitergabe an einen Menschen. Vorhandene Berichtsaufrufe behalten ihr explizites temporäres `output_file`. |
| `NEWS.md` | Je ein englischer Eintrag für `msa_failures()` und `sections` im Entwicklungsstand. |
| `_pkgdown.yml` | Ausschließlich `msa_failures` im Referenzindex ergänzen, innerhalb des erweiterten Builder-Territoriums nach ADR-069 Nr. 21. |
| `PROGRESS.md` und zugewiesene Builder-Handoffs für M4a | Im BUILD tatsächliche Befehle, Outputs, Grenzen und Antworten auf den Plan-Review dokumentieren; keine vorweggenommenen Gate-Verdicts. |

Unter `R/` bleibt es genau bei den drei freigegebenen Dateien. Insbesondere bleiben `parse.R`, `run.R`, `backends.R`, `report-data.R`, `fit.R`, `grr.R` und `agreement.R` unberührt. `DESCRIPTION`, Versionsnummer, Abnahmetests, QA-Tests, Anker, Spezifikationen, `BACKLOG.md`, Gate-Auswahl und Orchestrator-Zustand gehören nicht zu diesem BUILD-Diff. Es werden keine Abhängigkeiten ergänzt oder heruntergeladen.

## Schnittstellen

### Öffentliche Funktion und Ergebnis

```r
msa_failures(runs, by = c("model", "prompt"), conf_level = 0.95,
             decompose = FALSE, refusal_patterns = NULL,
             levels = NULL, labels = NULL)
```

Geplant ist ein Listenobjekt der S3-Klasse `msa_failures` mit `calls`, `summary`, `backend`, `refusal_validation` und `decomposition`. Zusätzlich hält es `by` und `conf_level` für Darstellung und Beschriftung fest. Die Druckmethode zeigt je Summary-Zeile Zählungen und obere Grenze und gibt dasselbe Objekt unsichtbar zurück.

`runs` ist ein Datenrahmen, gegebenenfalls der Klasse `msa_runs`, mit `item_id`, `prompt_id`, `model_id`, `rep` und `value`. Freiwillige Spalten werden nur gelesen. Die Eingabeprüfung benennt das fehlerhafte Argument; alle Fehler von `msa_failures()` verwenden `conditionCall() = NULL`. `conf_level` ist eine endliche einzelne Zahl strikt zwischen 0 und 1, `decompose` ein einzelnes nicht fehlendes Logical. `by` enthält die erlaubten Gruppierungsnamen; `arm` setzt die entsprechende Spalte in `runs` voraus. `by = character()` ist gültig. `levels` wird als Text verglichen, enthält weder fehlende noch doppelte Einträge; auch `character()` ist gültig. Die Prüfung erzeugt keine Übergangswarnung der bestehenden Parser.

### Aufrufmenge, Klassifikation und Importe

Ein interner Helfer in `R/failures.R` übernimmt Eingabeprüfung, Planabgleich und Statusermittlung unabhängig von Konfidenzgrenze und Zerlegung. Er ist die gemeinsame Quelle der Inhalts- und Fehlercodes; spätere Meilensteine können ihn aufrufen, ohne die Logik zu duplizieren.

Der Schlüssel besteht aus `block`, `item_id`, `prompt_id`, `model_id`, `rep`, mit vorhandener Spalte `arm` zusätzlich aus `arm`. Schlüssel werden als Text abgeglichen, fehlendes `block` bedeutet 1. Zusammengesetzte Schlüssel dürfen bei Trennzeichen in Kennungen nicht kollidieren. `calls` enthält die Zeilen aus `runs` und die noch nicht ausgeführten eindeutigen Aufrufe des Attributs `design`. Zusätzliche Zeilen außerhalb des Plans sind zulässig. Ohne Design gibt es keine erzeugten `not_run`-Zeilen. Mehrere Zeilen desselben Aufrufs in `runs` sind ein benannter Fehler; gezählt werden die mehrfach vorhandenen Aufrufe, nicht die Zahl zusätzlicher Zeilen. Für ausgeführte Aufrufe bleibt die ursprüngliche Zeilenfolge verfügbar, insbesondere für den späteren Fit.

Die erste zutreffende Tabellenzeile bestimmt den automatisch ermittelten Status:

| Rang | Status | Umsetzung |
| --- | --- | --- |
| 0 | `not_run` | Aufruf ausschließlich im Plan; Detail `NA`. |
| 1 | `timeout` | Belegter Fehler ohne Präfix `Empty response:` **und** entweder `timed out`/`timeout` ohne Beachtung der Großschreibung oder HTTP-Status 408/504. Das ist die Lesart von ACC-4. |
| 1 | `backend_error` | Sonstiger belegter Fehler ohne das Präfix für eine leere Antwort. |
| 2 | `ok` | Belegter Wert, bei übergebenen `levels` zeichengleich mit einer Stufe. Kein Trimmen oder Umschreiben der Werte. |
| 3 | `truncated` | Gelesenes `finish_reason` gleich `length`. |
| 4 | `content_filter` | Gelesenes `finish_reason` gleich `content_filter`. |
| 5 | `empty` | Präfix `Empty response:` oder vorhandene Spalte `response` mit `NA`/nur Leerraum. Der Präfixfall gilt gemäß ADR-070 auch ohne die Spalte. |
| 6 | `refusal` | Erstes treffendes Muster der geprüften Liste; dessen Kennung wird Detail. |
| 7 | `out_of_scale` | Noch nicht zugeordneter belegter Wert. |
| 8 | `ambiguous` | Mit `levels` und Antworttext mindestens zwei verschiedene passende Stufen. |
| 9 | `parse_error` | Übrige Aufrufe. |

„Belegt“ bedeutet bei `error`, `value`, `meta` und `status` ausschließlich ungleich `NA` und ungleich `""`. Leerraum in einem solchen Feld wird nicht pauschal entfernt. Die Leerraumprüfung der Antwort deckt Leerzeichen, Tabulator, CR und LF ab (ACC-6). Ein Fehlertext, der das Präfix nur später enthält, bleibt ein Backendtext. Ein gültiger Wert hat auch bei Verweigerungstext, gemeldeter leerer Antwort, `length` oder `content_filter` Vorrang, soweit kein Backendfehler vorliegt.

`meta` wird als JSON-Text gelesen, nicht als Datei oder URL. Nur ein einzelner Text im Feld `finish_reason` der obersten Objektebene zählt, nach Umwandlung in Kleinbuchstaben. Fehlendes, unlesbares JSON, `null`, nichttextuelle oder nur verschachtelte Felder ergeben unbekannt. Andere gelesene Anbieterwerte werden nicht übersetzt. Gibt es mindestens einen belegten `meta`-Eintrag, verlangt der Aufruf `jsonlite` und meldet dessen Fehlen benannt; ohne belegte Einträge funktioniert die Auswertung ohne dieses Suggests-Paket. `status_detail = "finish_reason_unknown"` gilt nur für `empty` mit unbekanntem Grund; sonst gilt automatisch `NA`, außer bei `refusal`.

Die Suche nach Stufen verwendet in der neuen Datei denselben Wortbegriff und dieselbe Folge von links nach rechts wie `parse_choice(whole_word = TRUE)`: maximale Folgen von Buchstaben/Ziffern, ohne Beachtung der Großschreibung, an jeder Position längere Wortfolgen zuerst, belegte Wörter werden verbraucht. Mehrere Treffer derselben Stufe zählen einmal. Damit zählt etwa `likely pathogenic` nicht zusätzlich als `pathogenic`. Die bestehende Parserdatei und ihre Übergangsregeln ändern sich nicht.

Belegte importierte `status`-Werte ersetzen die automatische Einstufung zeilenweise. Es werden alle elf Codes akzeptiert, auch `not_run`; ein importiertes `ok` braucht einen belegten Wert, aber keine erneute Übereinstimmung mit `levels`. Unbekannte Codes und `ok` ohne Wert führen zu Fehlern mit Argumentname und Zahl betroffener Zeilen. Bei einem Import wird ein vorhandenes `status_detail` übernommen; fehlt die Spalte, ist als Detail `NA` vorgesehen (P-M4a-02). Zeilen mit unbelegtem importiertem Status werden regulär eingestuft.

Die Vorgabeliste wird über `system.file()` aus dem installierten Paket geladen. Die SHA-256 lautet gemäß §M4a Nr. 2.1 `f22c6d1e00dbe2e0a832a564060302aad397ce98de058760f9a8830e1b222348`. Eigene Listen brauchen mindestens eine Zeile, belegte eindeutige `pattern_id` und übersetzbare, nicht fehlende `regex`; weitere Spalten werden ignoriert. Kompilierfehler nennen `refusal_patterns` und die Musterkennung. Treffer verwenden `grepl(regex, enc2utf8(response), perl = TRUE, ignore.case = TRUE)` in Listenreihenfolge. Es gibt keinen laufübergreifenden Cache veränderlicher Eingabedaten.

### Itemgrenze, Backendübersicht und Labels

`summary` verwendet die Spaltennamen `model_id`, `prompt_id`, `block`, `arm` entsprechend `by`. Die Gruppierungsfolge ist die Reihenfolge von `by`; die Zeilen sortieren nach UTF-8-Text mit `order(method = "radix")`. Jede Gruppe erhält `planned`, alle elf `n_<code>`, `items`, `items_nonevaluable`, `prop_items`, `upper`. Die elf Zählungen summieren sich exakt zu `planned`, einschließlich zusätzlicher Aufrufe außerhalb des Plans.

Die inhaltlichen Status sind `ok` sowie die sieben Ausfallcodes der Ränge 3 bis 9. Pro Gruppe zählt jedes `item_id` mit mindestens einem solchen Aufruf einmal; ein Item mit mindestens einem inhaltlichen Ausfall zählt einmal im Zähler. Wiederholungen, Blöcke und Arme vervielfachen kein Item innerhalb derselben Gruppe. Gruppen nur aus Backendfehlern oder `not_run` bleiben mit Itemzahlen 0 und Anteils-/Grenzwerten `NA` erhalten. Für einen leeren Lauf liefert die leere Gruppierung eine Gesamtzeile mit Zählungen 0; eine nichtleere Gruppierung hat keine beobachtete Gruppe (P-M4a-03).

Für `x = items_nonevaluable`, `n = items` gilt: `upper = stats::qbeta(conf_level, x + 1, n - x)` bei `0 < x < n`, 1 bei `x = n > 0`, `1 - (1 - conf_level)^(1/n)` bei `x = 0 < n`, `NA` bei `n = 0`. Für den Nullereignisfall kann die rechnerisch gleiche stabile Form mit `log1p()`/`expm1()` verwendet werden. `prop_items` bleibt ein Anteil, erst die Darstellung rechnet in Prozent um. Beide unabhängigen Belege der Grenze kommen aus der unveränderten Abnahme: `stats::binom.test(alternative = "less")` und geschlossene Gegenrechnung.

`backend` enthält ausschließlich `timeout` und `backend_error`, gruppiert nach Block, Stunde und Code. Die sechs Spalten heißen `block`, `window`, `status`, `n`, `first`, `last`. `window` nimmt die ersten 13 Zeichen des gespeicherten Zeitstempels; es erfolgt keine Zeitzonenumrechnung. `first` und `last` sind Textminimum und Textmaximum mit Byteordnung. Ohne Zeitstempelspalte sind alle drei Zeitfelder `NA`; ohne Backendfehler bleibt ein typisierter Datenrahmen mit null Zeilen und denselben Spalten. Für Backendfehler entstehen keine Intervalle.

Labels werden über `run_id` als Text verbunden, nicht über die Reihenfolge. Jede gelabelte Kennung muss genau einmal in `labels` und genau einmal in `runs` vorkommen. `refusal` ist nicht fehlend und logisch, `prob` endlich und größer 0 sowie höchstens 1. Nur gelabelte Aufrufe zählen. Mit `w = 1/prob` und erkanntem Status `refusal` werden gewichtete Precision und Recall aus den gewichteten Summen berechnet; die ungewichteten Varianten setzen `w = 1`. Jeder Nullnenner ergibt `NA`. Die sechs Felder sind `status`, `n_labelled`, `precision`, `recall`, `precision_unweighted`, `recall_unweighted`. Ohne Labels gilt `not validated`, mit gültigen Labels `validated`. Eine gültige leere Labeltabelle ist als `validated` mit `n_labelled = 0` und viermal `NA` vorgesehen (P-M4a-03). ANK-98 belegt die Formel, nicht die Qualität der Vorgabeliste.

### Optionale binäre Zerlegung

`decomposition` enthält in jedem Fall `status`, `reason`, `fit`, `n_events`, `n_nonevents`, `min_events`. Zählgrundlage sind die inhaltlichen Aufrufe insgesamt, unabhängig von `by`. Ereignisse sind die sieben Ausfallcodes, Nichtereignisse `ok`.

Die Parameterzahl ist 1 für den Achsenabschnitt plus je 1 für Item, Prompt und Modell mit mindestens zwei beobachteten Stufen unter den inhaltlichen Aufrufen. Block gehört nicht zu dieser Schwellenregel. Der Multiplikator stammt aus `ANK-TOL.decompose_min_events.events_per_parameter`, derzeit 10; er wird als benannte, im Builder-ADR belegte Konstante umgesetzt. Produktcode liest keine Repository-Anker zur Laufzeit. Die installierten älteren ANK-TOL-Kopien enthalten diesen neuen Eintrag nicht und werden für M4a nicht verändert. Der Abnahmetest liest den maßgeblichen Anker unabhängig vom Produkt.

`min_events` soll die erforderliche Gesamtzahl je Ausprägung, also Multiplikator mal Parameterzahl, angeben (P-M4a-01). Bei `decompose = FALSE` ist der Status `not requested`, `fit = NULL`; die Zählungen und Schwelle bleiben verfügbar. Bei `TRUE` wird zuerst geprüft, ob **beide** Ausprägungen die Schwelle erreichen. Sonst: `not estimated`, Grund `too_few_events`. Erst danach wird vollständige Trennung geprüft: Bei keinem der drei Faktoren darf jede Stufe ausschließlich Ereignisse oder ausschließlich Nichtereignisse enthalten. Eine einzelne reine Stufe reicht für Trennung nicht. Vollständige Trennung ergibt `not estimated`, Grund `separation`, `fit = NULL`.

Im übrigen Fall entsteht genau dieser Fit, mit den übrigen Argumenten auf Vorgabe:

```r
msa_fit(content_runs, type = "binary", levels = c("ok", "non_evaluable"))
```

`content_runs` enthält die ausgewählten ursprünglichen Zeilen in ihrer ursprünglichen Folge, mit `value` durch `ok` bzw. `non_evaluable` ersetzt und ohne `design`-Attribut; Zeilennamen werden konsistent zurückgesetzt. Weitere Spalten einschließlich Block bleiben erhalten. Der Status ist `estimated`, `reason = NULL`. Fit-Warnungen und -Meldungen werden durchgereicht; Optimierer, Formel, Interaktionen, Link und Fehlerbehandlung des statistischen Kerns werden nicht umdefiniert. `msa_grr()` des Fits wird in derselben Sitzung mit dem direkten Aufruf auf denselben Daten mittels `identical()` verglichen.

### Erweiterbarer Berichtsanschluss

`msa_report()` hängt `sections = NULL` hinter `control_chart` an. `NULL` und eine leere Liste erzeugen keine Zusatzabschnitte. Andernfalls wird vor dem Rendern und vor der Anlage eines Ausgabeziels jedes Element geprüft. Ein ungültiges Element nennt `sections` und seine Position ab 1. Die bisherige Bedeutung von `assessment$sections` bleibt eigenständig.

Der geplante interne Verteiler sucht einen Formatter nach der Konvention `msa_report_section_<Klasse>` ausschließlich im Paketnamensraum, in Reihenfolge des Klassenvektors. Für `msa_failures` liegt dieser Formatter in `R/failures.R`. Das ist kein öffentlicher Registrierungspunkt und kein neuer Export. Künftige Klassen liefern ihren Formatter in ihrer eigenen neuen Datei; dafür müssen weder `report.R`, `report-sections.R` noch die Vorlage erneut angefasst werden.

Ein Formatter liefert einen Titel und eine geordnete Liste von Blöcken: Absatz mit fertigem Text oder Tabelle mit fertig formatierten Textzellen und Beschriftung. Gemeinsame Formathelfer liegen in `report-sections.R`; Berechnung, Spaltenauswahl und Zahlenformatierung bleiben in `R/`. Die Vorlage erzeugt nur Überschriften `## <n>. <Titel>` ab 10 und gibt die Blöcke über `cat()` bzw. `print(knitr::kable(...))` mit `results = 'asis'` aus. Die Liste darf dieselbe Ergebnisklasse mehrfach enthalten und behält ihre Reihenfolge.

Der Formatter für `msa_failures` liefert den Titel `Non-evaluable responses` und genau diese Folge:

1. Aufruftabelle mit Gruppenspalten, `planned` und nur jenen Codes, deren Summe im Ergebnis größer 0 ist.
2. Itemtabelle mit Gruppenspalten, `items`, `items_nonevaluable`, `prop_items`, `upper`; das Konfidenzniveau steht in der Beschriftung.
3. Backendtabelle genau dann, wenn sie Zeilen enthält.
4. Absatz `not validated` oder gewichtete Precision, gewichteter Recall und `n_labelled` aus dem Ergebnis.
5. Absatz mit dem Stand der Zerlegung und gegebenenfalls dem gespeicherten Grund.

Zählungen erscheinen ganzzahlig ohne Tausendertrennzeichen. Anteile, Grenzen, Precision und Recall erscheinen mit einer Nachkommastelle als Prozent, fehlende Werte als `NA`. Der Dezimalpunkt wird unabhängig von `OutDec` sichergestellt und Benutzeroptionen bleiben erhalten. Jede Zahl stammt aus dem übergebenen Ergebnis oder dessen Konfidenzniveau; die Quellenangabe mit Jahreszahl gehört in die Hilfe, nicht in diesen Abschnitt. Die Titelregeln aus §M4a Nr. 6.5 gelten im Verteiler. Bestehende neun Abschnitte, Rückgabepfad und Bedingungen ohne `sections` bleiben im Vertrag von 0.3.0.

## Reihenfolge

1. Im BUILD zunächst PLAN-REVIEW und gegebenenfalls bindende ARBITER-Direktiven lesen. Angenommene Entscheidungen und die endgültige Dateiliste festhalten. Die vorliegenden ACCEPTANCE-Auslegungen werden nach der unten beschriebenen Präzedenz behandelt.
2. Golden-Musterliste, Prüfsumme, Herkunftsdatei und Builder-ADR zusammen vorbereiten. Den exakten Hash prüfen, ohne die Muster an Testausgaben anzupassen.
3. In `failures.R` zuerst Validierung, Aufrufschlüssel/Planmenge, Metadaten, Muster und Vorrangfolge implementieren. Importpfad und ADR-070 mit gezielten Unit-Tests absichern, bevor Zusammenfassungen darauf aufbauen.
4. Summary und Itemgrenze, Backendübersicht und Labelauswertung ergänzen. Zählinvarianten, Reihenfolge, Nullfälle und Unabhängigkeit von Backendaufrufen prüfen; danach die Zerlegungsregel und den unveränderten direkten Fit verdrahten.
5. Druckmethode und interne Formatter implementieren; Verteiler, Argument und Vorlagenschleife anschließen. BL-158 und BL-172 sowie den ausdrücklich benannten Formals-Test im selben Schritt bearbeiten. Tatsächliches HTML mit und ohne neue Abschnitte prüfen.
6. Hilfe, kurzen Vignettenabschnitt, NEWS und Referenzindex ergänzen. Die neue Hilfe nennt alle elf Codes mit Vorrangfolge, die sieben inhaltlichen Ausfallarten, die Itemgrenze und den Grund gegen ein Intervall über abhängige Aufrufe, die rein beschreibenden Backendzahlen, Musterliste samt Ablageort, notwendige eigene Labels zur Validierung, Zerlegungsbedingungen und Clopper und Pearson (1934). Sie sagt ausdrücklich, dass keine Antwort ersetzt oder geschätzt wird. Roxygen-Ergebnis, öffentliche Sprache, installierte Ressourcen und Beispiele prüfen. Keine neuen Arbeitsablauf-Kennungen oder entsprechenden Rollenwörter in ausgelieferten Texten und Kommentaren (ADR-069 Nr. 5).
7. Gezielte Prüfungen, vollständige Unit-Regression und die unveränderten sieben M4a-Abnahmedateien durchführen; anschließend die unten benannten Berichts-, API- und Paketregressionen. Tatsächliche Laufzeiten und Bedingungen festhalten. Erforderliche Gate-Läufe bleiben beim Orchestrator; Mutation einmal je Runde nach QA.
8. BUILD-Handoff und `PROGRESS.md` mit echten Befehlen und Outputs, Dateiumfang und verbliebenen Grenzen schreiben. Der Reviewer beurteilt Vertrag und Diff; deterministische Gates liefern die Prüffakten. Release-Prüfungen auf drei Betriebssystemen und pkgdown folgen durch den Betreiber nach DONE.

### Behandlung sämtlicher nicht gestrichener Backlog-Zeilen

Grundlage ist `BACKLOG.md` am Planstand: 111 nicht gestrichene Zeilen. Darunter sind einzelne bereits ausdrücklich erledigte historische Einträge; sie werden hier als solche behandelt und nicht wieder eröffnet. Gestrichene Einträge bleiben erledigt. Die folgende Disposition ändert keine Zuständigkeit und schreibt `BACKLOG.md` nicht. Maßgeblich für Terminverschiebungen sind die jüngsten Zuweisungen, insbesondere ADR-069 Nr. 20.

| ID | Maßnahme in M4a oder begründete Vertagung |
| --- | --- |
| BL-01 | Betreiber: Termin-/Publikationsplanung außerhalb des Produktmeilensteins. M4a folgt der inzwischen freigegebenen Reihenfolge aus ADR-069; keine neue Terminentscheidung. |
| BL-02 | Betreiber/Forschungsarbeit: Neuheits- und Literaturbewertung für die Veröffentlichung; die spezifizierten Ausfallkennzahlen benötigen keine neue Neuheitsbehauptung. |
| BL-03 | Zwei-Stufen-Frage ordinaler Zufallseffekte: Die vorhandenen Volllaufbefunde sind in M1d berichtet, ohne allgemeine Unverzerrtheit zu behaupten; mögliche spätere Ersatzmodelle brauchen eine eigene Entscheidung. M4a nutzt den geprüften binären Pfad und verändert dessen Modellannahmen nicht. |
| BL-04 | Bootstrap-Überdeckung bei wenigen Stufen: Die vorhandenen Befunde aus M1c/M1d bleiben maßgeblich, die Forschungsfrage AP5 bleibt offen. M4a berechnet eine exakte Itemgrenze und führt keine neue Bootstrap-Studie durch. |
| BL-05 | Memorisation/AP1-Datenwahl beim Betreiber vor Auswertung/Publikation; die eingefrorenen AP1-Dateien und Anker werden in M4a nur gelesen. |
| BL-06 | Betreiber prüft Modellzugänge und Reviewer-Logs auf Umleitung nach RUNBOOK; Territoriumsprüfung bleibt Schutz. M4a benötigt keine Live-Anfrage und keine Schlüssel. |
| BL-07 | Anbieter-/Zugangsfrage beim Betreiber; keine Änderung an Backends oder Routing in diesem Meilenstein. |
| BL-08 | AP7-/Partnerdatenfrage später durch Betreiber und Fachpartner; für die Lesart gespeicherter Läufe nicht erforderlich. |
| BL-09 | Jetzt beachten: geschützte Bücher, Normen, PDFs und INSAID-TSV bleiben außerhalb des öffentlichen Repos; Ankerzitate bleiben Reviewer-Prüfauftrag. AP1-Dateien nur lesend verwenden, keine Antworttexte in neue Artefakte übernehmen. |
| BL-10 | Historische Terminplanung durch die aktuelle Meilensteinfreigabe überholt; fortbestehende Publikationstermine entscheidet der Betreiber, nicht dieser PLAN. |
| BL-11 | Kosten-/Dashboard-Erweiterung im Harness bzw. Betreiberwerkzeug vertagen; M4a hat keine Erhebungskosten und ändert keine Infrastruktur. |
| BL-12 | Im Eintrag bereits als erledigt dokumentiert; kein neuer Klasse-B-Volllauf in M4a. |
| BL-13 | Laufzeitbudget beachten: keine neue Simulation, kurze Beispiele und Messung der zusätzlichen Prüfzeit. Allgemeine Gate-/Simulationsplanung bleibt beim Betreiber. |
| BL-14 | Historischer Auftrag zur unabhängigen Kern-/Bootstrap-/Latentprüfung gehört zu den abgenommenen M1a–M1c und ihren Gate-Belegen. Die bestehende Abnahme läuft weiter; M4a erweitert sie um Ausfallkennzahlen und Fit-Verdrahtung, ohne den Backlog eigenmächtig zu schließen. |
| BL-15 | Fleiss-Kappa ist bereits umgesetzt; verbliebene Projektierungs-/Dokumentationsarbeit beim Betreiber. Keine neue Kappa- oder Standardfehlerrechnung in M4a. |
| BL-17 | Betreiber-Live-Prüfung von ellmer nach M4q vor dem Tag 0.3.0 bleibt gemäß ADR-063 Nr. 11 beim Betreiber, mit den dort festgelegten drei OpenRouter-Aufrufen. M4a ersetzt diesen Beleg nicht und verwendet keine Live-Backends. |
| BL-20 | Bestehende Engine-/Wine-Prüfung im zugeordneten Statistikpfad belassen. M4a führt keine neuen Kovariaten oder ordinalen Modelle ein. |
| BL-21 | Fehlende unabhängige Referenz für verschachtelte Pläne beim Reviewer/Betreiber; kein entsprechendes M4a-Kriterium und keine Änderung an `fit.R`. |
| BL-22 | AIAG-Interaktions-/Poolingprüfung bleibt bei der vorhandenen Statistikvalidierung; direkte binäre Fits werden in M4a ohne Änderung der Vorgaben verglichen. |
| BL-23 | StRD-/Präzisionsfragen beim nächsten freigegebenen Eingriff in den numerischen Kern; M4a ändert keine numerische Schätzung. |
| BL-25 | Jetzt beachten: neuer Golden-Ordner nur gemeinsam mit Builder-ADR und exaktem Hash; vorhandene Anker bleiben Reviewer-Eigentum. |
| BL-28 | Anbieterzugang und Routing durch Betreiber vor Live-Erhebung; ohne Bezug zur lokalen Klassifikation. |
| BL-29 | INFEVERS-/Datenanfrage beim Betreiber; M4a braucht ausschließlich die bereits bereitgestellten AP1-Dateien und synthetischen Labels. |
| BL-30 | Pages/About/Zenodo und Release-Veröffentlichung beim Betreiber; hier nur den zulässigen Referenzindex ergänzen. |
| BL-31 | Git-Identität durch Betreiber/Orchestrator; der Builder führt keine Git-Kommandos aus. |
| BL-33 | CLI-Routen, Ordnerkontext und Sandbox-Voraussetzungen durch Betreiber/PREFLIGHT prüfen; keine Änderung der CLI-Konfiguration oder Berechtigungsmodi durch den Builder. |
| BL-34 | Betriebsverfügbarkeit und RUNBOOK beim Betreiber; kein Änderungsvorschlag an Orchestrator-Zustand aus diesem Produktplan. |
| BL-35 | Benachrichtigungen im Harness-Template durch Betreiber; unveränderte Konfiguration verwenden. |
| BL-36 | WSL-/Dateisystemleistung und Textspiegel beim Betreiber; keine Verschiebung geschützter Quellen während der Phase. |
| BL-37 | Kostenübersicht/Erhebungsbudget beim Betreiber bzw. Template; keine neue Kostenfunktion in M4a. |
| BL-38 | Im Eintrag mit Template v1.1.1 bereits als erledigt dokumentiert; nicht wieder eröffnen. |
| BL-39 | Quellenbeschaffung beim Betreiber; keine neue Quelle für die freigegebenen M4a-Formeln notwendig. |
| BL-40 | Konkordanzstudien und ergänzende Vergleichswerte sind laut Eintrag im Katalog vorhanden; ihre Verwendung gehört zur ACMG-/Publikationsauswertung. M4a benötigt daraus keinen zusätzlichen Anker. |
| BL-41 | Weitere Quellen-/Prüfunterlagen durch Betreiber und Reviewer zum zugehörigen Statistikauftrag; kein M4a-Produktfix. |
| BL-42 | Bereitstellung geschützter Daten vor der jeweiligen Phase beim Betreiber. Die zwei M4a-Dateien sind vorhanden; nach Start werden keine Dateien unter `reference/` ergänzt. |
| BL-43 | Anbieter-/Routingentscheidung beim Betreiber vor API-Erhebung; `backends.R` wird erst in M4c wieder bearbeitet. |
| BL-45 | Externe Projektierungsunterlagen beim Betreiber fortschreiben; M4a erfüllt die freigegebene lokale Spezifikation. |
| BL-46 | Laufzeitbudget jetzt bei neuen Tests, Beispiel und Vignette messen; allgemeine Zeitplanung und bestehende Klassen-B-Läufe bleiben außerhalb des Diffs. |
| BL-47 | Bei künftiger Veröffentlichung Basharat et al. (2025) als Autoren nennen, nicht gleichnamige GitHub-Projekte; M4a zitiert VariantBench nicht. |
| BL-48 | Gate-/Kriterienzuordnung durch Betreiber/Reviewer. Dieser Plan ordnet K-M4a-1 bis -7 ihren Tests zu, ändert aber kein Gate. |
| BL-49 | Bestehende REML-Toleranz-/Enginefrage beim Statistikpfad; M4a vergleicht binäre Fits am selben Stand und erhöht keine Toleranz. |
| BL-51 | Exportentscheidung für `acmg_*` nach AP1 per ADR; M4a exportiert ausschließlich `msa_failures()`. |
| BL-52 | Im Eintrag am 11.11.2026 bereits als erledigt dokumentiert; keine Wiederaufnahme der AP1-Endauswertung. |
| BL-55 | Jetzt beachten: kein Eingriff in Daten, Gates oder Umgebung während einer Modellphase. Verbliebene Betriebsmaßnahmen gehören zum Betreiber. |
| BL-57 | In M4a: `sections = NULL` exakt ans Ende von `msa_report()`, bisherige Formals unverändert; API-Obermenge und Formals-Test prüfen. |
| BL-64 | Kopplung des Pilotquantils an das Kappa-Bootstrap-Planfeld beim nächsten Eingriff in `R/acmg.R` entkoppeln oder ausdrücklich entscheiden; diese Datei bleibt in Block 1 unverändert. |
| BL-68 | Verbliebene Pilotdarstellung im ACMG-Pfad später dort bearbeiten; keine Änderung an Auswertung oder Text von `acmg_print_pilot()` in M4a. |
| BL-71 | Memorisation und Auswahl des Publikationsdatensatzes beim Betreiber vor der Endauswertung; Golden-Daten werden nicht nachträglich passend gemacht. |
| BL-72 | Plattformhinweis beachten: normalisierte Pfade vergleichen, UTF-8-Byteordnung verwenden und Toleranzschlüssel auf Vorhandensein prüfen. Bestehende Engine-/REML-Invarianzklassen nicht vermischen; keine erneute Änderung der bereits korrigierten M2-Tests. |
| BL-73 | Pilot-Kosten-/Metadatenspalten beim ACMG-/Erhebungsauftrag; M4a ergänzt keine Store-Spalte. |
| BL-74 | Erhebungsdauer und Verfügbarkeit beim Betreiber; M4a verarbeitet vorhandene Läufe offline. |
| BL-75 | Vor dem AP1-Bericht Netzwartezeit aus Latenzkennzahlen herausrechnen, sobald sie auftritt; zuständig bleibt der zugehörige ACMG-/Berichtsauftrag. M4a berechnet keine Latenzkennzahl. |
| BL-77 | QA-/Prompt- und Referenzdisziplin beachten; neue Befunde brauchen reproduzierbare Belege und `ref`. Änderungen am Rollenprompt bleiben Betreiber-Sache. |
| BL-79 | Archivierung und Zugänglichkeit der Gate-Berichte beim Betreiber; Builder protokolliert seine eigenen tatsächlichen Prüfungen. |
| BL-80 | Betreiber berichtigt die Größenordnung der SmLs04–SmLs06-Daten in docs/02; Kriterium, Tests und Anker sind laut Eintrag nicht betroffen. Keine Änderung am Fit in M4a. |
| BL-81 | Laut Eintrag nicht unabhängig nachgeprüfter QA-Hinweis zu fehlenden Gruppierungswerten, ursprünglich M1b zugeordnet. Beim nächsten freigegebenen Eingriff in `fit.R` den Stand nachprüfen; M4a übernimmt die bestehende Engine und erklärt den historischen Hinweis nicht ohne Beleg als neuen Produktfehler. |
| BL-84 | Zusätzliche Mutationsfälle des numerischen Fits beim nächsten Eingriff in `fit.R`; die Datei gehört nicht zum M4a-Scope. |
| BL-85 | Äquivalenzprüfung bleibt beim Reviewer. Etwaige neue M4a-Anträge nur einzeln mit tatsächlichem Mutantenbeleg; keine pauschale Übernahme alter Freigaben. |
| BL-86 | Sandbox-/Prozess-/Socketgrenzen sind Infrastruktur. Einschränkungen benannt dokumentieren, keine Gate- oder Testumgehung und kein lokaler paralleler Mutationsersatz. |
| BL-87 | Numerische Wiederholbarkeit/Randfälle im Fit später im zugeordneten Kernpfad; keine neue Schätzmethode in M4a. |
| BL-89 | Im Eintrag durch ADR-039 bereits als erledigt dokumentiert; keine neue Maßnahme. |
| BL-91 | Verbliebene Permutations-/Toleranzprüfung beim Reviewer im latenten Statistikpfad; für M4a gilt der direkte Vergleich desselben binären Fits. |
| BL-93 | Reviewer-eigene Anpassung der Abnahme an veraltete Engine-Helfer später dort; Abnahmetests werden vom Builder nicht bearbeitet. |
| BL-100 | Teilmengen-/Konfundierungsprüfung des numerischen Fits beim nächsten Eingriff in `fit.R`, außerhalb Block 1. |
| BL-101 | Der verlangte Dokumentationshinweis zu Nullgewichten ist laut Eintrag seit Runde 5 vorhanden. Eine andere Termauswahl änderte die Engine-Daten und braucht einen eigenen Auftrag gegen ADR-033 Nr. 7; kein stiller Modellwechsel in M4a. |
| BL-102 | Verbliebene `fit.R`-Mutanten beim nächsten Eingriff dort; bereits erledigten GRR-Teil aus M4p nicht erneut öffnen. |
| BL-105 | Fehlende lokale Abnahmequellen bleiben `[INFRA]` beim Betreiber. Für M4a Verfügbarkeit/Hash prüfen; bei Verlust schlägt die Abnahme fehl, ohne Skip oder Ersatzfixture. |
| BL-106 | Prüfung der Territorien/Betreiber-Commits durch Orchestrator und Reviewer; kein Schreiben von Phasenmarkern oder eigener Commit. |
| BL-107 | Verbliebene Absicherung leerer Mutationsbereiche im Harness-Template beim Betreiber; vorhandene Wiederverwendungsregeln bleiben unverändert. |
| BL-108 | Robuste Absicherung extremer Fit-Szenarien beim nächsten Statistikauftrag. Die Lehre aus LESSONS gilt für Testklassen, legitimiert aber keine Änderung des Kerns in M4a. |
| BL-109 | Druckteil bereits in M1c bearbeitet; verbliebene AP1-Auswertung mit Interaktionen beim Betreiber. M4a ruft `msa_fit()` mit unveränderten Vorgaben auf. |
| BL-110 | M4g: Härtung der Bootstrap-Ergebnis-CSV und der Zusammenfassungs-/Merge-Helfer. Diese Simulationsartefakte werden in M4a nicht bearbeitet. |
| BL-115 | M4g: Locale-Abhängigkeit von `boot_implementation()` beseitigen oder festlegen; bis dahin die bestehende UTF-8-Laufumgebung verwenden. Keine Änderung an Studienhash oder Studienergebnissen in M4a. |
| BL-116 | Im Eintrag am 04.11.2026 bereits als erledigt dokumentiert; Plattformprüfung weiter durch Betreiber/CI. |
| BL-117 | M4v: Härtung der Befunddateien; keine Änderung an `inst/validation/m1d/findings.R` in M4a. |
| BL-119 | Salienz-/Extraktionsauswahl der LLM-Stabilitätsdaten vor Publikation beim Betreiber mit gegebenenfalls neuem ADR/Golden-Stand; diese Daten und Vignette bleiben unberührt. |
| BL-122 | Im Eintrag am 05.11.2026 bereits als erledigt dokumentiert; keine erneute Änderung der Mutationssteuerung. |
| BL-124 | Laplace-/Hochvarianz- und Recovery-Fragen später im Fit-/Studienauftrag; keine Anpassung von Engine, Ankern oder Studienergebnissen in M4a. |
| BL-125 | Erweiterte Kontraste im Robustheitspfad nach der zugehörigen Projektierung; kein Teil der Ausfallklassifikation. |
| BL-126 | Kalibrierung der Lenth-Auswertung im späteren Robustheitsauftrag; bestehende Grenzwerte werden in M4a nicht geändert. |
| BL-127 | M7a gemäß ADR-063 Nr. 8; `robustness.R` bleibt in M4a unverändert. |
| BL-128 | Verbliebene Robustheits-/Plotprüfung in M7a; erledigte Teilaspekte nicht erneut bearbeiten. |
| BL-129 | M7a gemäß bestehender Zuweisung; keine Erweiterung der Robustheitsauswertung über `sections`. |
| BL-130 | M7a: verbliebene Logit-/Skalenangaben, auch im Bericht. Obwohl die Vorlage in M4a erweitert wird, bleiben die Abschnitte 1 bis 9 nach §M4a Nr. 6.2 unverändert. |
| BL-134 | Verbliebene Agreement-Prüfungen ausdrücklich nicht in Block 1 (ADR-069 Nr. 20), beim nächsten Eingriff in `agreement.R`; bereits erledigte M4r-Teile bleiben erledigt. |
| BL-136 | Dauerhinweis zu `irr::kripp.alpha()`: Bei vollständigen Daten mit mehr als zwei Bewertern leere Bewerterzeile oder unabhängige Paarzählung im Reviewer-/QA-Test verwenden. M4a nutzt dieses Orakel nicht; M5a braucht laut ADR-069 nur `irr::stuart.maxwell.mh()`. |
| BL-138 | Betreiber nach DONE: R-CMD-check auf drei Betriebssystemen und pkgdown grün. Lokale Builder-Prüfungen ersetzen diese Freigabebedingung nicht. |
| BL-139 | M4c: Unterscheidung von unquoted `NA` und quoted `"NA"` beim CSV-Lesen; `run.R` bleibt hier unverändert. |
| BL-140 | Nr. 1 und 3 in M4c: Modellmetadaten und `content: null`; Nr. 2 bereits M4q. M4a liest vorhandene Fehlerzeilen und ändert weder Backend noch alte Berichtstabellen. |
| BL-142 | Verbliebene Nr. 1 für `run.R`, `backends.R`, `report-data.R` in M4c; Parser-/Helferteile bereits M4p. Nr. 3 (gemeinsame AIAG-Konstanten) ausdrücklich nicht Block 1, auch nicht anlässlich der Änderung von `report.R`. |
| BL-143 | M4b: Parser ab Länge 2 elementweise. Die für M4a benötigte Wortsuche entsteht separat, ohne bestehende Parser zu verändern. |
| BL-149 | Erledigte CI-Korrekturen nicht erneut öffnen; verbleibende verlustfreie CSV-/Bitreproduktion beim späteren zugehörigen Datenauftrag prüfen, keine Toleranzlockerung in M4a. |
| BL-150 | Zusammenführung der AP1-/ACMG-Entwicklungsarbeit beim Betreiber; keine Branch- oder Git-Aktion und keine ACMG-Änderung in M4a. |
| BL-151 | Späterer Ubuntu-/CI-Wechsel beim Betreiber; Toolchain und Workflows bleiben fest. |
| BL-157 | PDF-Handbuch-/Releaseprüfung von 0.3.0 beim Betreiber; M4a behauptet dafür keinen neuen Beleg. |
| BL-158 | In M4a den Teil `report.R` erledigen: `conditionCall()` der Übergangswarnung und deren Anfang prüfen, eigene Ausgabe kennzeichnen. Parserteil M4b; Designteil bereits M4q. |
| BL-163 | M4c: Dokumentation von `prompt_hash` zusammen mit `run.R`; hier bleibt der Hash unverändert. |
| BL-165 | Nr. 1 zu Designmeldungen ausdrücklich nicht in Block 1; Nr. 4 bei der nächsten Änderung an `inst/validation/m1d/findings.R`. Beide Dateien sind außerhalb M4a. Die in M4r erledigten Nr. 2/3 bleiben erledigt. |
| BL-166 | Verbliebene Prüfung des Originalkapitels beim Betreiber/Reviewer; bereits erledigte M4r-Teile unverändert, keine Ersatzquelle aus Modellgedächtnis. |
| BL-168 | Nr. 1 und 7 in M4c (Beispiel `msa_counts()`, ellmer vor R 4.3); Nr. 2 M7a; Nr. 3 beim nächsten Eingriff in `validation.Rmd` samt VignetteBuilder; Nr. 4/5 bei den jeweiligen ACMG-Dateien. Nr. 6 folgt ADR-067/ADR-042 und bleibt Betreiber-/Reviewthema. Neue M4a-Beispiele schützen Suggests; keine neuen Fremdnamensraum-Manipulationen. |
| BL-169 | Nr. 1 bis 3 ausdrücklich nicht Block 1, beim nächsten Eingriff in `agreement.R`; Nr. 4 (NEWS-Leerzeile) ist laut Versions-Commit erledigt. |
| BL-170 | Neue RNG-Prüfungen beachten die ersten drei Elemente von `RNGkind()` und stellen den gespeicherten vollständigen Zustand wieder her. Bestehende Abnahme-/Simulationsstellen beim Reviewer vor R 4.7 bzw. beim nächsten Eingriff; M4a selbst braucht keinen Zufall. |
| BL-171 | In M4a die Auswahlregel nach ADR-069 Nr. 6 anwenden und Zeiten messen. Fit-/Renderblöcke geschützt, mindestens ein schneller Exporttest und Beispiel ohne Fit; Gates und Mutation bleiben vollständig. Win-builder-/Release-Zeitmessung beim Betreiber. |
| BL-172 | In M4a den bestehenden Renderblock auf `skip_in_cran_like_check()` umstellen, damit er im Mutationslauf ausgeführt wird. |
| BL-174 | Windows/R-devel-/win-builder-Befund beim Betreiber gemäß ADR-069 Nr. 20; keine Workflow- oder Toolchainänderung aus diesem PLAN. |
| BL-175 | Bestehende R-/Engine-Fassungen verwenden; binäre Vergleiche in derselben Sitzung. Engine-Pinning, getrennte Release-Umgebung, Migration von Studien und Release-Checkliste bleiben beim Betreiber; keine Neuberechnung eingefrorener Ergebnisse. |
| BL-176 | Bericht über den ersten tötenden Test im nächsten Harness-Template beim Betreiber; keine Änderung am Mutationsadapter. |
| BL-177 | Jetzt auf alle neuen öffentlichen Texte/Kommentare anwenden: Englisch, keine internen Kennungen/Rollenwörter oder unbelegte Normaussage. Bereinigung älterer README-/NEWS-/Vignettentexte bleibt der Betreiber-Commit nach CRAN-Annahme mit ADR. |
| BL-178 | Wortlautkorrektur von §M4r Nr. 1.4 beim Betreiber; nicht durch Produktänderungen in M4a lösen. |
| BL-179 | Retry-Anzahl in `meta` erst beim nächsten Backend-Eingriff **nach Block 1**, ausdrücklich nicht M4c. M4a erfindet keine Versuchszahl aus vorhandenen Zeilen. |
| BL-180 | Funktion für sämtliche Paare fester Stufen nach dem Pilot für einen späteren Block entscheiden, einschließlich Regel zum mehrfachen Testen; nicht M4a und nicht M5a. |

## Risiken

| Kennung | Befund, Entscheidung und Absicherung |
| --- | --- |
| P-M4a-01 | §M4a Nr. 5.2 und ACC-19 lassen offen, ob `min_events` den Multiplikator oder dessen Produkt mit der Parameterzahl bezeichnet. Vorschlag: erforderliche Gesamtzahl je Ausprägung, auch bei `not requested`; Hilfe und Unit-Test legen diese Bedeutung fest. Der Ankerwert und die Annahmeregel bleiben unverändert. |
| P-M4a-02 | ACC-11/ACC-20 lassen das Detail importierter Status ohne Spalte `status_detail` offen. Vorschlag: `NA`, damit kein Detail einer überstimmten automatischen Klassifikation fälschlich als importiert erscheint. Mit vorhandener Spalte wird deren Wert übernommen. |
| P-M4a-03 | Leere, ansonsten gültige Eingaben sind in der Abnahme nicht vollständig festgelegt. Vorschlag gemäß Zählvertrag: `by = character()` liefert auch dann genau eine Gesamtzeile; andere Gruppierungen null Zeilen; leere Labels ergeben die beschriebenen Nullnenner. Keine Mindestzahl über die Spec hinaus einführen. |
| R-M4a-01 | ACC-4 und ACC-6 bis ACC-19 kündigen Reviewer-Auslegungen an. Der Plan übernimmt die dokumentierten Lesarten; ihre bindende Fassung folgt in PLAN-REVIEW per Reviewer-ADR. ACC-5 ist durch ADR-070 entschieden, keine offene Builder-Auslegung mehr. ACC-1 bis ACC-3 sind vorhandene Anker, ACC-20 bis ACC-22 Hinweise bzw. fremde Prüfläufe, keine eigenen Prüferfolge. |
| R-M4a-02 | Die Abnahme lässt den ADR-070-Fall aus und prüft die fehlende Installation von `jsonlite`, die Druckmethode und Teile der Dokumentation nicht. Eigene Unit-Tests und Dokumentationsprüfung schließen diese Lücken, ohne Reviewer-Dateien anzupassen. |
| R-M4a-03 | Wortsuche, importierte Status und überlappende Vorrangbedingungen können unauffällige Fehlzählungen erzeugen. Raster über gültigen/ungültigen/fehlenden Wert, Fehlermeldungen, fehlende Spalten und Metadaten; Wiederholungs-, Überschneidungs- und Permutationsfälle statt einzelner Reparaturbeispiele. Das setzt die Lehre aus LESSONS innerhalb des freigegebenen Scopes um. |
| R-M4a-04 | Unzureichende Ereigniszahlen und vollständige Trennung sind verschiedene Bedingungen. Mindestzahl zuerst, Faktorstufen nur aus inhaltlichen Aufrufen, kein Blockparameter in der Schwelle; Fit-Datensatz und Bedingungen gegen den direkten Aufruf prüfen. Weitere Engineprobleme werden nicht durch Optimiererwechsel oder unterdrückte Meldungen verdeckt. |
| R-M4a-05 | AP1-Dateien und optionale Werkzeuge müssen im Gate vorhanden sein. Hashfehler/fehlende Dateien beenden die Abnahme benannt. Infrastruktur bleibt sichtbar; weder Ersatzdaten noch zusätzliche Dateien unter `reference/` während der Phase. |
| R-M4a-06 | Berichtstests prüfen echtes HTML, Zahlenfolge und bestehende Abschnitte. Formatierung vor dem Rendern muss auch bei `OutDec = ","` stimmen. Keine neue Statistik in der Vorlage, keine Neuberechnung aus `runs` statt aus dem Ergebnisobjekt. |
| R-M4a-07 | Alle drei geänderten R-Dateien werden ganz mutiert, auch `report.R`. Bestehende Tests behalten ihre Erwartungen; BL-158/BL-172 schließen bekannte Lücken. Die Laufzeitangabe der ACCEPTANCE-Attrappe in ACC-21 ist kein Budgetnachweis des Produkts. Keine Auslagerung der M4a-Tests in ausgeschlossene `-build`-/`-sim`-Dateien. |
| R-M4a-08 | Paketprüfung ohne Suggests und ohne Repository darf am neuen Export nicht scheitern. Kein `reference/`-Zugriff im Produkt, Musterliste im installierten Paket, Beispiel ohne `meta`, Fit oder Rendern; optionale Funktionen durch `requireNamespace()`/`skip_if_not_installed()` schützen. |

Die drei Vorschläge P-M4a-01 bis P-M4a-03 sind zur konkreten Prüfung im PLAN-REVIEW benannt. Es besteht kein durch den Builder ungelöst gelassener Widerspruch der M4a-Spec: Der bekannte Widerspruch zu leeren Antworten ist mit ADR-070 aufgelöst. Schweigt die Spec nach den Planrunden, gilt die Reviewer-Entscheidung und wird als ADR dokumentiert.

## Testplan

### Nachweise je Kriterium

Alle sieben vorhandenen Abnahmedateien werden unverändert ausgeführt; gemeinsame Hilfen bleiben `tests/acceptance/setup-m4a.R` und die vorhandenen Setups.

| Kriterium | Abnahmedatei unter `tests/acceptance/` | Nachweis und ergänzende Builder-Prüfung |
| --- | --- | --- |
| K-M4a-1 | `test-m4a-1-precedence-calls.R` | Unabhängige Vorrangtabelle und Generator, Umfang/Seed aus `ANK-TOL.parser_cases`; Varianten mit/ohne HTTP, Plan, optionale Spalten, Arme, Importe und eigene Muster. Golden-Datei bytegleich und mit exaktem SHA-256. Ergänzung: ADR-070, unbekannte JSON-Formen, fehlendes jsonlite, drei und mehr Wiederholungen desselben Schlüssels, Details importierter Status ohne Detailspalte, unveränderte Eingabe. |
| K-M4a-2 | `test-m4a-2-summary-bound.R` | Grenze sowohl gegen `stats::binom.test()` als auch geschlossene Rechnung, Toleranz `ANK-TOL.package_compare`; Quotient mit `ANK-TOL.arithmetic`. `x = 0`, `x = n`, `0 < x < n`, `n = 0`, `n = 1`, mehrere Niveaus/Gruppierungen, UTF-8-Radixfolge und exakte Zählsumme. Ergänzung: leere Läufe und Permutationen, keine zusätzliche Itemzählung durch Wiederholungen. |
| K-M4a-3 | `test-m4a-3-backend-calls.R` | Itemfelder nach Entfernung der drei nichtinhaltlichen Codes und des Design-Attributs identisch; Zerlegungsfelder identisch, Fits über `msa_grr()` identisch. Gruppen ausschließlich mit Backendfehlern, Stunden/Blöcke, gespeicherte Zeitzonen, erste/letzte Zeit, fehlender Zeitstempel und leere Backendtabelle. Ergänzung: kein Einfluss von `by` auf die Zerlegung. |
| K-M4a-4 | `test-m4a-4-ap1-counts.R` | Zwei Dateien mit ANK-97-Hash, SQLite nur `SQLITE_RO`, fünf Stufen aus ANK-69, Vorgabeliste. Alle Aufruf- und Itemgruppen exakt gegen ANK-97, weder fehlende noch zusätzliche Gruppe. Keine Klartextantwort in neuen Artefakten; fehlende Datei ist Fehlschlag. |
| K-M4a-5 | `test-m4a-5-refusal-validation.R` | Konstruierte Antworten/Labels/Muster und handgerechnete Brüche aus ANK-98, Vergleich mit `ANK-TOL.arithmetic`; gewichtete und ungewichtete Ergebnisse, Verweigerung mit gültigem Wert, alle Nullnenner und ungültige Labels. Ergänzung: Labels/Zeilen permutieren, nur gelabelte Zeilen zählen, leere Labeltabelle. |
| K-M4a-6 | `test-m4a-6-report-section.R` | Tatsächlich gerendertes HTML: Abschnitt 10 bzw. 10/11, Tabellen und Absätze in vorgeschriebener Reihenfolge, jede Zahl aus Ergebnis/Niveau, Zählung ohne Tausendertrennzeichen, Prozent mit einer Nachkommastelle, `NA`, optionale Backendtabelle. Ohne `sections` nur neun Abschnitte; bisherige Inhalte erhalten. Ergänzung: `NULL`, leere Liste, ungültiges Element mit Position, Druckmethode, `OutDec` und BL-158/BL-172. |
| K-M4a-7 | `test-m4a-7-decomposition.R` | Minimum aus ANK-TOL: genau an und unmittelbar unter beiden Schwellen, weniger Faktoren, vollständige Trennung durch verschiedene Faktoren, Minimum vor Trennung. Direkter binärer Fit und `msa_grr()` mittels `identical()` in derselben Sitzung; Warnungen/Meldungen durchgereicht. Ergänzung: einzelne reine Faktorstufe ohne vollständige Trennung, unveränderte Zeilenfolge, kein Fit bei `FALSE`. |

Die Gegenrechnungen kommen aus Quellen/Orakeln oder der unabhängigen Mini-Referenz der Abnahme. Produktcode ruft keine `acc_*`-Helfer auf und kennt weder ANK-97-Zählungen noch ANK-98-Erwartungen. Eigene Tests verwenden vorhandene Anker-Lesehilfen für Toleranzen; die neue Mindestschwelle wird in der Abnahme aus dem maßgeblichen Repository-Anker geprüft. Keine neue Simulation, kein geschätzter MCSE und keine neue Toleranz sind für M4a erforderlich.

### Unit-Tests und Regression

- Die ungetestete Fehlerklasse aus ADR-070 vollständig kreuzen: alle vier `Empty response:`-Texte ohne `response`, mit fehlendem/gültigem/ungültigem Wert und unbekanntem/`length`/`content_filter`-Grund. Dieselbe Priorität gilt mit vorhandener Antwortspalte. Abnahmefälle und Erwartungen werden dafür nicht geändert.
- Benannte Fehler prüfen Argumentname und `conditionCall() = NULL`, bei ungültigem Muster zusätzlich dessen Kennung. Den Pfad ohne `jsonlite` über eine lokal begrenzte Attrappe des eigenen Abhängigkeitschecks prüfen, ohne installierte Pakete zu entfernen oder Fremdnamensräume zu ändern. Ohne belegtes `meta` muss die Funktion weiterhin laufen. Malformed JSON bleibt der ausdrücklich erlaubte unbekannte Grund; ein fehlendes Paket bleibt ein Fehler.
- Status- und Gruppierungstests verwenden kleine deklarierte synthetische Daten mit Unicode, überlappenden Mehrwortstufen, wiederholten Stufennennungen, Kennungen mit Trennzeichen, Plan-only-/Run-only-Zeilen und importierten Status. `identical()` auf Eingabe einschließlich Attributen vor/nach dem Aufruf; der normale Auswertungspfad darf Zufallsstrom und Optionen nicht ändern.
- `print()` mit mehreren Gruppen und `NA`-Grenze über `capture.output()` sowie `withVisible()` prüfen: relevante Zählungen/Grenzen erscheinen, Rückgabe identisch und unsichtbar. Es wird keine interne Objektstruktur statt der fachlichen Ausgabe als alleiniger Beleg geprüft.
- BL-158 durch Erfassung echter Warnungsbedingungen im vorhandenen Berichtstest schließen: genau die bestehende Warnung beim fehlenden `output_file`, `conditionCall()` gleich `NULL`, unveränderter Anfang als `Own-output contract`, Pfad und übriger Inhalt weiter geprüft. Explizites `NULL`/expliziter Pfad bleiben warnungsfrei.
- Den bestehenden Formals-Test ausschließlich an der von der Spec benannten Stelle anpassen; alle bisherigen Argumente und Vorgaben erhalten. Die übrigen Unit-Dateien zu Berichten, M4q/M4r, Provenienz, Kontrollkarten und Ausgabezielen laufen unverändert mit.
- Rückwärtskompatibilität über K-M0-7 (API-Obermenge), vorhandene M2-/M3-Prüfungen der Läufe sowie K-M3d-4/-6, K-M4p-7, K-M4q-4/-5 und K-M4r-5 absichern. Datenhash, Modellmetadaten, Bootstrap- und Kontrollkartenabschnitte nicht neu formatieren. Bei Abschnitt 9 variable Zeit-/Sitzungsfelder unterscheiden, fachlichen Inhalt erhalten; kein Bytevergleich kompletter HTML-Dateien mit unterschiedlicher Renderzeit.

### Ausführung und Prüfzeit im BUILD

Zuerst gezielt die neuen und betroffenen Unit-Tests, dann die M4a-Abnahme und anschließend die vollständige Unit-Suite ausführen. Beispielbefehle aus der Repositorywurzel; dies sind geplante Befehle, keine ausgeführten Nachweise:

```sh
REPO_ROOT="$PWD" NOT_CRAN=true Rscript --vanilla -e 'testthat::test_dir("tests/testthat", filter = "^(failures|report)", load_package = "source", stop_on_failure = TRUE)'
REPO_ROOT="$PWD" NOT_CRAN=true Rscript --vanilla -e 'testthat::test_dir("tests/acceptance", filter = "^m4a-", load_package = "source", stop_on_failure = TRUE)'
REPO_ROOT="$PWD" NOT_CRAN=true Rscript --vanilla -e 'testthat::test_dir("tests/testthat", load_package = "source", stop_on_failure = TRUE)'
```

Die sieben M4a-Dateien benötigen keine Git-Aufrufe. Historische Differenztests, deren vorhandene Treiber intern Git verwenden, und der vollständige Gate-Lauf werden durch den Orchestrator ausgeführt; der Builder startet keine solchen Treiber und erzeugt keine Git-Attrappe oder Ersatzbasis. Die API kann zusätzlich aus den vorhandenen ANK-02-Daten und den geladenen Formals geprüft werden.

Paketbau und Prüfungen erfolgen in einer temporären Paketkopie außerhalb des Arbeitsbaums nach der bestehenden Ausschlussregel für Harness-/Privatdateien. Das tatsächlich gebaute und installierte Paket wird auf Beispiel, Musterressource, S3-Methode, Formals und Hilfe geprüft. `R CMD check --as-cran` läuft im bestehenden Verfahren normal und mit `_R_CHECK_DEPENDS_ONLY_=true`; keine neue Check-Ausnahme. Roxygen-Erzeugung wird gegen die drei vorgesehenen Artefakte abgeglichen. Der kurze Vignettenabschnitt muss offline funktionieren. Beispiel, neue nicht übersprungene Unit-Blöcke und dieser Abschnitt werden gemeinsam zeitlich gemessen, Ziel höchstens rund 1,5 s lokal.

Jeder neue Fit-/Renderblock beginnt mit `skip_in_cran_like_check()`; weitere neue Blöcke ab 0,05 s folgen ADR-069 Nr. 6, ausgenommen der eine schnelle Test des neuen Exports. Das Beispiel und mindestens ein Test rufen `msa_failures()` ohne Fit und Bericht auf. Suggests-Aufrufe werden geschützt. Im Test-Gate, im Mutationslauf und in der CI bleiben diese Blöcke aktiv; die Auswahl ist keine Erlaubnis, einen roten Test auszulassen.

Alle sieben M4a-Abnahmedateien laufen je Mutant; keine erhält den Suffix `-build` oder `-sim`. Das Orchestrator-Gate mutiert `R/failures.R`, `R/report-sections.R` und ganz `R/report.R`, mit bestehender Schwelle/Floor 80 %, Ratchet 2 und 14 Workern, einmal je Runde nach QA und mit bestehendem Fail-fast. Für diese Dateimenge besteht nach ADR-069 Nr. 7 noch keine Baseline. Der Builder schreibt weder Mutationsbaseline noch Gate-Fakten und entscheidet keine Äquivalenzfreigabe. Größengrenzen, Golden-ADR, Territorium und alle übrigen aktivierten Gates bleiben unverändert maßgeblich.

### In dieser PLAN-Phase ausgeführte Vorprüfung

Nur die lokalen Voraussetzungen wurden gelesen und die zwei AP1-Hashes nachgerechnet. Reproduzierbarer Befehl, in der Repositorywurzel ausgeführt:

```sh
python3 - <<'PY'
import hashlib
import json
from pathlib import Path
anchor = json.loads(Path('reference/anchors/ANK-97.json').read_text())
for run in anchor['value']['runs']:
    path = Path(run['file'])
    digest = hashlib.sha256(path.read_bytes()).hexdigest()
    print(f"{run['run']}: bytes={path.stat().st_size}; sha256={digest}; matches_anchor={digest == run['sha256']}")
print('SHA256SUMS present=' + str(Path('reference/quellen/data/ap1/SHA256SUMS').is_file()))
print(next(line for line in Path('DESCRIPTION').read_text().splitlines() if line.startswith('Version:')))
PY
```

Echter Output, Exit 0:

```text
en: bytes=27734016; sha256=e43926bdd919f708c90898023311748711198984189cf782734461553c6a9a25; matches_anchor=True
de: bytes=28061696; sha256=d4874511583a9f2ed70210ebb7c160a506214fa161bfb3f748360ada0003b759; matches_anchor=True
SHA256SUMS present=True
Version: 0.3.0.9000
```

Das belegt Dateiverfügbarkeit, Übereinstimmung der SHA-256-Werte und die gesetzte Entwicklungsversion, keine Erfüllung von K-M4a-4 oder eines anderen Produktkriteriums. In dieser PLAN-Phase wurden keine R-Tests, Paketchecks, Gates oder Git-Kommandos ausgeführt. Vorbedingungen zu Push, CI und Konfiguration bleiben Betreiberbelege; sie werden aus dieser Dateiprüfung nicht abgeleitet.
