# M4q — PLAN, Runde 1

Rolle: Builder. Datum: 09.12.2026. Status: Vorschlag zur Planprüfung, keine
Implementierung und keine Abnahme. In dieser Phase wird ausschließlich diese
Handoff-Datei geschrieben. Es werden keine Git-Kommandos ausgeführt.

## Ziel

M4q setzt die sieben Kriterien aus `docs/05-ausbau-stufe1-2.md`, Abschnitt
„M4q — CRAN-Vorbereitung, Teil 2“, und
`orchestrator/handoff/M4q/CRITERIA.json` um. Maßgeblich sind insbesondere
ADR-063 Nr. 1–8 und Nr. 10; die noch geltenden Zuordnungen aus ADR-061 bleiben
bestehen. Vergleichsstand ist `done/M4p`, Commit `b7d4bdf`, mit den fünf
Datei-Prüfsummen aus ANK-36. „Wie nach M4p“ wird entsprechend der Spec als
`identical()` verstanden, soweit kein anderes Vergleichsverfahren festgelegt ist.

Gelesene Grundlage: AGENTS.md, IMPLEMENTATION-RULES.md,
contracts/PROTOCOLS.md, PROGRESS.md einschließlich der einschlägigen
M1d-/M3c-/M4p-Nachweise, BACKLOG.md, orchestrator/handoff/SCHEMA.md,
orchestrator/LESSONS.md, CRITERIA.json einschließlich ACC-1 bis ACC-11,
alle sieben M4q-Abnahmetestdateien und setup-m4q.R. Hinzu kommen
docs/01-fachspezifikation.md, die M4p-/M4q-Regeln in docs/05, ADR-060,
ADR-061, ADR-062 insbesondere Nr. 12–16, ADR-063 sowie der betroffene
Produkt-, Test- und Dokumentationsbestand. Die Lehre aus LESSONS.md wird durch
systematische Randfall- und Invarianzprüfungen berücksichtigt; sie eröffnet
keinen zusätzlichen Eingriff in den Fit-Kern.

| Kriterium | Geplantes Ergebnis |
| --- | --- |
| K-M4q-1 | Fehlende Vorlagen und fehlende Werte tatsächlich genutzter Felder führen vor Ersetzung und Platzhalterdiagnose zu einem benannten Fehler; gültige Pläne bleiben wie nach M4p. |
| K-M4q-2 | prompt_hash ist überall MD5 über die UTF-8-Bytes des Prompts mit genau einem zusätzlich angehängten LF. |
| K-M4q-3 | Bestehendes Randverhalten von msa_plan() wird gezielt belegt; die unerreichbare Prüfung is.complex(nsim) entfällt. |
| K-M4q-4 | Abschnitt 3 des HTML-Berichts zeigt ohne Bootstrap einen kursiven Absatz; mit Bootstrap bleiben Tabelle, Beschriftung und Rundung erhalten. |
| K-M4q-5 | Der Satz zur jeweils gewählten R_4s-Lesart erscheint genau dann, wenn die übergebene Regelkarte R_4s enthält. |
| K-M4q-6 | Zwei reproduzierbar abgeleitete Ergebnisdateien liefern die Konvergenz-Sensitivität auch im installierten Paket ohne Volllauf-Replikate; die Vignette nennt die tatsächliche Quelle. |
| K-M4q-7 | Ein frischer Bau mit Vignetten enthält die beiden Ergebnisdateien, keine der acht ausgeschlossenen Volllauf-Dateien und hält beide Grenzen aus ANK-96 ein. |

Zum Ziel gehören alle im M4q-Abschnitt verlangten Dokumentationsänderungen:
CSV-Resume-Grenze, fehlende Metadaten im Bericht, Laufzuordnung, Delta-Methode
und MCSE-Formeln, Paket-/Archivinhalt, regenerierte Pakethilfe sowie die
BL-158-Prüfung der Platzhalterwarnung. Die Produktdokumentation, Testnamen,
Kommentare und Meldungen werden auf Englisch geschrieben; Handoff und
spätere PROGRESS-Einträge auf Deutsch.

ACC-2 bis ACC-9 werden in diesem Plan als konkrete Prüfauslegungen
berücksichtigt. ACC-1 enthält eine verbleibende Quellen- und ADR-Aufgabe für
Reviewer/Betreiber: Originalprüfung der CRAN Repository Policy sowie das
Reviewer-ADR zu ANK-36, ANK-96 und den Auslegungen. Sie ist ausdrücklich
`blocking_builder = false`. Die Größenwerte tragen bereits ADR-063 Nr. 5;
der Builder ergänzt weder Anker noch Quellenbehauptungen. ACC-10 bestimmt
die Laufaufteilung. ACC-11 ist ein protokollierter Prüflauf des Reviewers,
kein eigener Ausführungsbeleg dieses Plans.

## Dateien

Die folgende Liste beschreibt den vorgesehenen BUILD-Diff. Die einzige
Änderung in PLAN Runde 1 ist `orchestrator/handoff/M4q/PLAN.md`.

| Datei | Geplante Änderung und Zweck |
| --- | --- |
| R/design.R | Vorprüfung fehlender Vorlagen/Feldwerte einschließlich vollständiger Zuordnung und begrenzter Itemliste; roxygen-Text zur sofortigen Eingabeprüfung. |
| R/utils.R | Ausschließlich hash_text() auf binäres Schreiben der festgelegten Bytefolge umstellen. render_prompt(), unbekannte Platzhalter und andere Helfer behalten ihr Verhalten. |
| R/plan.R | Unerreichbares is.complex(nsim) aus der vorhandenen Argumentprüfung entfernen; keine Änderung des Rechenwegs. |
| inst/templates/validation_report.Rmd | boot-Chunk mit results = 'asis' und explizit gedruckter Tabelle; Bedingung auf die Rule-Spalte für R_4s; zutreffender Satz zu „not reported“. |
| inst/validation/m1d/findings.R | Schreibfunktion für die zwei Konvergenzdateien, Rückfall-Leser und Quellenangabe; bestehende Berechnung aus Replikaten erhalten. |
| inst/validation/sim/ordinal_recovery_convergence.csv | Neue, deterministisch erzeugte Ergebnistabelle mit replicates_sha256. |
| inst/validation/sim/ordinal_recovery_convergence_diagnostics.csv | Neue, deterministisch erzeugte Diagnosetabelle mit replicates_sha256. |
| inst/validation/sim/README.md | Paketinhalt, Repository/Zenodo als Ort der Vollläufe, Abgrenzung von Auswertung und Simulation. |
| inst/validation/m1d/README.md | Reproduktionsaufruf, Dateischemata, Sortierung, Zahlformat, Provenienz und Leserreihenfolge. |
| vignettes/validation.Rmd | Dynamische Quellenangabe und Tabellenrückfall, „must ensure“ zur Laufzuordnung, benannte Delta-Methode und ausgeschriebene MCSE-Formeln mit Quellen. |
| vignettes/llmsa.Rmd | Bekannte Grenze von CSV mit resume = TRUE und einer Antwort genau „NA“; SQLite ist davon nicht betroffen. |
| NEWS.md | Alle genannten Verhaltens-/Dokumentationsänderungen; alten Satz zum fehlenden Prompt ersetzen; Windows-Hash und bestehende gespeicherte Hashes erklären. |
| man/msa_design.Rd | Aus dem geänderten roxygen-Vertrag neu erzeugen. |
| man/llmsa-package.Rd | Aus vorhandenem _PACKAGE-Block und DESCRIPTION regenerieren und abgleichen, insbesondere URL und Paketbeschreibung. |
| tests/testthat/test-design-placeholders.R | Alte NA-Prompt-Erwartungen durch den neuen Vertrag ersetzen; Typen, Ersetzungsstellen, Fehlerpriorität, Itemgrenze und Invarianzen ergänzen; eigene Meldungstexte kennzeichnen und conditionCall() prüfen. |
| tests/testthat/test-utils-contracts.R | Systemabhängigen Hash-Test durch denselben binären Vertrag auf allen Plattformen ersetzen; bestehenden Vektorvertrag erhalten. |
| tests/testthat/test-plan.R | Endpunkte, ungültige Schätzwerte, nsim = 1/2, komplexes nsim und einzeiligen Druck gezielt prüfen. |
| tests/testthat/test-m1d-findings.R | Reproduzierbares Schreiben, Quellenpriorität, Lesen ohne Replikate, fehlendes Dateipaar und benannte Lesefehler prüfen; bestehende unabhängige Formeltests erhalten. |
| tests/testthat/test-report-m4q.R | Neuer kompakter Unit-Test für Bootstrap-Absatz/-Tabelle, beide R_4s-Lesarten mit/ohne Regel und die Metadaten-Erklärung; vorhandene Berichtstests bleiben Regression. |
| PROGRESS.md | Erst in BUILD: tatsächliche Befehle, Ausgaben, Ergebnisdateien und verbleibende Befunde dokumentieren. |
| Zugewiesene Handoffs unter orchestrator/handoff/M4q/ | Nur die jeweilige Builder-Datei der laufenden Phase; keine Reviewer-, QA-, Kriterien- oder Verdict-Dateien. |

Unter `R/` sind genau die drei in ADR-063 Nr. 1 genannten Dateien
vorgesehen. Insbesondere bleiben `R/run.R`, `R/report.R`,
`R/report-data.R`, `R/backends.R`, `R/robustness.R` und
`R/agreement.R` außerhalb des Diffs. Für die kleine Vorprüfung wird kein
neues R-Modul eröffnet; der konkrete Dateischnitt der M4q-Spec ist maßgeblich.

Abnahmetests, Klasse-A-Simulationen, Fixtures, Anker, Specs, BACKLOG.md,
IMPLEMENTATION-RULES.md, Verträge, Toolchain, Konfiguration und Gate-Auswahl
werden ausschließlich gelesen. Die vorhandene .Rbuildignore-Regel schließt
bereits alle acht Volllauf-Dateien aus und lässt die zwei neuen Dateinamen zu;
ein Eingriff in diese Betreiberdatei ist nicht vorgesehen. Bestehende
Klasse-B-Ergebnis-, Replikat- und Sessiondateien bleiben bytegleich.
DESCRIPTION, NAMESPACE, Version und öffentliche Exporte werden nicht geändert.
Roxygen wird kontrolliert in einer temporären Paketkopie ausgeführt; nur die
zwei vorgesehenen Rd-Ergebnisse werden übernommen.

## Schnittstellen

### K-M4q-1: fehlende Vorlagen und genutzte Werte

Die Meldungszuordnung und Fallabdeckung folgen ACC-2 und ACC-3.
Die Signatur und Vorgaben von `msa_design()` bleiben erhalten. Die neue
Prüfung folgt der Kanonisierung von Items und Vorlagen, damit auch automatisch
vergebene Kennungen wie I001 und P1 in der Meldung stimmen. Sie liegt vor
Platzhalterdiagnose, Grid-Aufbau, Ersetzung und Zufallsverwendung.

Die Vorprüfung ermittelt Ersetzungsstellen ausschließlich im Originaltemplate
mit demselben Verfahren wie `render_prompt()`: nicht überlappende
`{Spaltenname}`-Stellen, exakter Namensabgleich nach UTF-8-Konvertierung.
Die engere Grammatik von `unknown_placeholders()` entscheidet nicht über
genutzte Spalten. Leerzeichen, Ziffern/Unterstrich am Anfang, Bindestriche,
Unicode, JSON-Beispiele und zusätzliche äußere Klammern werden entsprechend
der bestehenden Ersetzung behandelt. Eingesetzte Feldinhalte werden niemals
erneut als Vorlage untersucht. Der Renderer selbst bleibt unverändert.

Fehlend ist `is.na()` am typisierten Feldwert vor seiner Umwandlung in Text:
Zeichen-, Double-, Integer-, Logik- und Faktorspalten sowie NaN. Leere
Zeichenketten und der Text „NA“ sind gültig. Fehlende Werte ungenutzter Spalten
haben keine Wirkung. Es erfolgt keine Umdeutung zu Leertext und keine
unbemerkte Entfernung betroffener Items.

Ein gemeinsamer benannter Fehler der Klasse error mit englischem Text nennt:

1. Alle Prompt-Kennungen mit fehlender Vorlage.
2. Für jede weitere betroffene Vorlage deren Prompt-Kennung, sämtliche
   tatsächlich genutzten Spalten mit fehlenden Werten und die Vereinigung der
   betroffenen Item-Kennungen in der ursprünglichen Item-Reihenfolge.
3. Pro Prompt höchstens die ersten zehn betroffenen Items; bei mehr als zehn
   zusätzlich die Gesamtzahl dieser Items als eigenständige Zahl. Die
   Begrenzung gilt nicht für die Liste fehlender Vorlagen oder Spalten.

Unbetroffene Prompts/Items, ungenutzte fehlende Spalten und überzählige
Item-Kennungen werden nicht mit ausgegeben. Fehlende Werte in einer Vorlage
werden auch dann zuerst gemeldet, wenn eine andere Vorlage unbekannte
Platzhalter enthält. Vor diesem Fehler entstehen weder Warnungen noch
messages, auch nicht bei fehlendem placeholders-Argument oder bei
`"warn"`, `"error"`, `"keep"`. Es entsteht kein Plan.

Für alle übrigen Eingaben bleiben Ergebnis, Attribute, Reihenfolge,
Warnungen/Meldungen und Seed-Verhalten wie nach M4p. Die bisherige
Warnphase zum künftigen placeholders-Standard bleibt gültig; ausschließlich
die fehlenden Vorlagen/genutzten Werte werden gemäß ADR-063 Nr. 3 ohne
Übergangsfrist zurückgewiesen. ANK-02 wird nicht geändert.

### K-M4q-2: plattformunabhängige Prompt-Bytes

ACC-4 konkretisiert die Bytefälle und die Zuordnung zum gesendeten Prompt.
`hash_text()` behält seinen internen Argument-/Rückgabevertrag. Für seinen
bisherigen Vektoreingang bleibt zunächst die Zusammenfügung mit LF erhalten.
Anschließend werden die UTF-8-Rohbytes gebildet, genau ein Byte 0x0A angehängt
und mittels `writeBin()` binär in eine temporäre Datei geschrieben.
`tools::md5sum()` liefert weiterhin einen unbenannten MD5-Zeichenwert;
Datei und gegebenenfalls Verbindung werden auch bei Fehlern aufgeräumt.

Vorhandene LF, CRLF, einzelne CR, Steuerzeichen und abschließende
Zeilenumbrüche werden nicht normalisiert oder abgeschnitten. Auch ein leerer
Prompt und ein Prompt, der bereits mit LF endet, erhalten das eine zusätzliche
LF. R/run.R nutzt den Helfer unverändert. Unter Linux/macOS bleibt der
bisherige Wert erhalten, unter Windows ändert er sich gemäß ADR-063.
Bestehende gespeicherte Hashes werden nicht migriert; Resume und Auswertung
lesen sie laut ADR-063 Nr. 4 nicht. Der Datenhash des Berichts bleibt SHA-256.
Es entsteht kein neuer Import.

### K-M4q-3: unveränderter Planungsvertrag

ACC-5 legt den echten Grenzfall, die Attrappe und die Vergleichsrechnungen fest.
Der bestehende Schätzweg über `grr_stats()` bleibt erhalten. Jeder endliche
%GRR-Schätzwert im geschlossenen Intervall [0, 100] ist gültig; ein Wert
außerhalb oder NA/NaN/Inf führt weiterhin zur bisherigen Meldung
`Planning scenario %d, simulation %d: invalid %%GRR estimate.`
mit tatsächlichem Szenario- und Simulationsindex.

Mit nsim = 2 bleiben empse = stats::sd(Schätzwerte),
mcse_bias = empse / sqrt(nsim) und
mcse_empse = empse / sqrt(2 * (nsim - 1)).
Mit nsim = 1 bleiben die bisher undefinierten Standardfehler NA.
Ein einzeiliger Plan druckt grr_true einmal mit einer Nachkommastelle bei
„true %GRR (study variation)“. Entfernt wird allein die unerreichbare
Teilprüfung `is.complex(nsim)`; komplexe Werte werden weiterhin durch die
bestehende Nicht-numerisch-Prüfung mit exakt dem bisherigen benannten
nsim-Fehler aus ANK-36 zurückgewiesen.

Die neuen Tests sollen bestehendes Verhalten belegen. Sie rechtfertigen weder
eine numerische Sonderbehandlung ihrer Eingaben noch Änderungen an Fit,
Simulationsengine, Schätzformeln oder Planungsstudien.

### K-M4q-4 und K-M4q-5: Berichtsvorlage

ACC-6 bestimmt die HTML-Strukturprüfung, ACC-7 die Regelkartenfälle.
Der boot-Chunk erhält `results = 'asis'`; die bestehende Tabelle wird mit
`print(knitr::kable(...))` ausgegeben. Ohne Bootstrap steht
„Not assessed in this validation.“ genau einmal als kursiver Absatz in
Abschnitt 3, ohne Code-/Ausgabeblock oder sichtbare Markdown-Sterne.
Mit Bootstrap bleiben Spalten, Beschriftung und Rundung nach ANK-93 erhalten.
Die Leser aus K-M1c-3 und K-M3d-4 müssen weiterhin funktionieren.

Die Vorlage umschließt ausschließlich den bestehenden Satz zur jeweiligen
R_4s-Lesart mit der Bedingung
`"R_4s" %in% params$control_chart$Rule`. Der Wortlaut beider Lesarten bleibt
unverändert; ohne R_4s oder bei einer leeren Regelliste erscheint keiner der
Sätze. Ohne Regelkarte bleibt Abschnitt 7 wie nach M4p. Änderungen an der
Aufbereitung der Regeltabelle oder an report-data sind dafür nicht nötig.

Für BL-140 Nr. 2 erklärt die Vorlage, dass „not reported“ für Aufrufe ohne
Wert steht und neben beobachteten Werten erscheinen kann. Aggregation und
Darstellung der Metadaten werden nicht umgebaut.

### K-M4q-6: abgeleitete Konvergenzdateien

Die Funktion `m1d_convergence_sensitivity(path = ...)` behält ihr vorhandenes
Argument und dessen Bedeutung. Ist die Replikatdatei vorhanden, gilt weiterhin
die heutige Auswertung: alle endlichen Schätzwerte bzw. die endlichen Werte
mit converged TRUE; Singularität ist kein Ausschlusskriterium. Tabellen,
Diagnosen, Statusbezeichnungen und Formeln werden nicht verändert.

Eine neue interne Schreibfunktion in findings.R, geplant als
`m1d_write_convergence_sensitivity(path, out_dir)`, verlangt ausdrücklich
Quellpfad und Zielverzeichnis. Sie liest die versionierte Replikatdatei,
nutzt die bestehende Auswertung, berechnet deren SHA-256 und schreibt:

- ordinal_recovery_convergence.csv: scenario, estimand, selection, n, bias,
  bias_mcse, rel_bias, rel_bias_mcse, empse, empse_mcse, status,
  replicates_sha256.
- ordinal_recovery_convergence_diagnostics.csv: scenario, n, nonconverged,
  convergence_unknown, nonconverged_share, nonconverged_mcse, singular,
  singular_unknown, singular_share, singular_mcse, replicates_sha256.

Die erste Datei wird nach scenario, estimand, selection sortiert, die zweite
nach scenario; die Schlüssel sind eindeutig. Zahlen werden vor dem Schreiben
deterministisch mit `format(x, digits = 15)` formatiert, NA bleibt beim
Einlesen NA. Geschrieben wird mit `write.csv(row.names = FALSE)`.
Eventuell gesetzte lokale Formatoptionen werden wiederhergestellt.
replicates_sha256 steht in jeder Zeile und wird aus den tatsächlichen
Eingabebytes berechnet, nicht als Konstante hinterlegt. Für SHA-256 kann das
bereits unter Suggests geführte Paket digest nach `requireNamespace()` genutzt
werden; neuere, unter R 4.1 fehlende tools-Funktionen werden nicht vorausgesetzt.

Die Leserreihenfolge lautet:

1. Vorhandene Replikatdatei: wie bisher auswerten. Ein vorhandener ungültiger
   Eingang endet benannt; er wird nicht durch die Ergebnisdateien verdeckt.
2. Sonst das vollständige Paar der beiden Ergebnisdateien im zugehörigen
   sim-Verzeichnis lesen. Bei einem expliziten path ist das dessen Verzeichnis;
   beim leeren system.file-Ergebnis des installierten Pakets wird dessen
   installiertes validation/sim-Verzeichnis verwendet. Es gibt keine Suche
   nach einem zufällig erreichbaren Repository oder REPO_ROOT.
3. Fehlen Replikate und das Dateipaar, bleibt available FALSE mit einem
   informativen reason: Volllauf-Dateien liegen im Repository und im
   Zenodo-Archiv, Concept-DOI 10.5281/zenodo.24143758, nicht im Paket.
   Unlesbare oder ungültige vorhandene Ergebnisdateien ergeben benannte
   Lesefehler; fehlende Ergebnisse werden nie als Nullwerte erfunden.

Der Leser kontrolliert das neue Dateischema und eindeutige Schlüssel. Die
bestehenden Tabellenfelder und ihre numerischen Typen bleiben nutzbar;
additive Rückgabefelder wie source und source_files dürfen der Vignette die
Quelle mitteilen. Die Vignette prüft die Replikat-Prüfsumme nicht, sondern
nennt die verwendete Quelle: Replikatdatei bei direkter Auswertung, beide
Ergebnisdateinamen beim Rückfall. Das Prüfen der Provenienz gegen die
Replikatdatei ist Aufgabe der Abnahmetests.

Die Erzeugung ist ausschließlich eine erneute Auswertung vorhandener Daten.
Es werden keine Modelle gefittet, keine Zufallszahlen gezogen, keine
Klasse-B-Vollläufe gestartet und keine bestehenden Volllauf-Artefakte
überschrieben. BL-117 bleibt nach ADR-061 Nr. 11 bei M4v: Die neue
Dateischnittstelle ist kein Anlass, den bestehenden Replikat-/M1d-Leser
umfassend zu härten oder seine bisher akzeptierten Eingaben umzudefinieren.

### K-M4q-7: Paketinhalt und Größe

Der Bau mit Vignetten und die Installation erfolgen aus einer frischen
temporären Paketkopie außerhalb des Arbeitsbaums. Der amtliche Abnahmelauf
verwendet die versionierten Dateien nach §M4q Nr. 7.1 und kann seinen Bau
zwischen den beiden -build-Testdateien teilen.

Keine der Kombinationen aus binary_recovery, boot_coverage,
ordinal_recovery, two_level mit den Suffixen _replicates.csv und _session.txt
darf im Tarball liegen. Sie bleiben im Repository erhalten. Beide neuen
Konvergenzdateien müssen im Tarball und bytegleich im installierten Paket
vorhanden sein.

Gemessen werden die tatsächliche Tarballdatei mit file.size() und die Summe
aller Dateigrößen des installierten Pakets einschließlich versteckter Dateien.
Verglichen wird einschließlich Gleichheit mit
ANK-96.value.tarball_max_bytes = 10000000 und
ANK-96.value.installed_max_bytes = 5000000. Dateisystembelegung mit du und
historische Messwerte sind keine Ersatznachweise.

### Dokumentations- und API-Vertrag

Es gibt keine neuen Exporte, keine geänderten Argumentreihenfolgen/-vorgaben
und keine Änderung an ANK-02. Die für 0.4.0 angekündigten Vorgabenwechsel von
parse_number(), parse_choice() und msa_design() bleiben bestehen.
CSV-Resume wird in NEWS und Einstiegsvignette zutreffend begrenzt; die
Codekorrektur und die msa_run-Hilfe bleiben gemäß ADR-063 Nr. 2 bei M4c.

Die Validierungsvignette benennt die Delta-Methode mit van der Vaart (1998),
Asymptotic Statistics, Kapitel 3, DOI 10.1017/CBO9780511802256, und Koehler,
Brown und Haneuse (2009), The American Statistician 63(2), 155–162,
DOI 10.1198/tast.2009.0030, §4.1. Der Text erklärt die vorhandenen Rechnungen:

- Für n Schätzwerte y, m1 = mean(y), m2 = mean(y^2),
  v = m2 - m1^2 und c = sqrt(n/(n-1)) ist CV = c * sqrt(v)/m1.
  Der Gradient ist
  g = c * (-m2/(m1^2 * sqrt(v)), 1/(2*m1*sqrt(v))).
  Mit der Stichproben-Kovarianzmatrix S von (y, y^2) lautet
  MCSE(CV) = sqrt(g' * (S/n) * g). Nullschätzwerte bleiben enthalten;
  n > 1, positiver Mittelwert/Varianz und endliche benötigte Momente sind
  Voraussetzungen. Undefiniertes wird gekennzeichnet, nicht durch null ersetzt.
- Für die simulierten Lauflängen L mit Mittelwert Lbar und
  Stichprobenstandardabweichung s_L ist der Schätzer 1/Lbar und
  MCSE(1/ARL) = s_L/(sqrt(n) * Lbar^2), wo definiert.

Der Hinweis auf eine offene ACC-9-Entscheidung entfällt aus der Vignette;
eine neue Bestehensschwelle wird nicht eingeführt. Die (!)-
Originalquellenprüfung der Formelsammlung bleibt Betreiberaufgabe
(ADR-061 Nr. 10, ADR-063 Nr. 7). Diese Textänderung regeneriert weder
Planungsstudien noch Klasse-A-Ergebnisse.

## Reihenfolge

1. **Planprüfung:** Reviewer prüft diesen Plan und behandelt ACC-1 samt ADR.
   Maßgeblich für BUILD sind danach Spec, freigegebener Plan und gegebenenfalls
   bindender Arbiter. Ein echter Spec-Widerspruch wird mit Fundstellen
   eskaliert; in Runde 1 liegt kein solcher Widerspruch vor.
2. **Ausgangslage sichern:** Vor der ersten BUILD-Änderung die fünf Dateien
   gegen ANK-36 und die acht bestehenden Volllauf-Dateien anhand ihrer Bytes
   prüfen. Abhängigkeiten liefert das deps-Gate. Temporäre Kopien und
   Ausgaben liegen außerhalb des Repos; Schlüssel und Netzzugriff sind
   dafür nicht erforderlich.
3. **Design und Hash:** Vorprüfung plus zugehörige Tests/roxygen umsetzen;
   anschließend den Hash-Helfer und seinen plattformneutralen Test ändern.
   Gezielt fehlende Werte, literal ersetzte Feldnamen, gültige M4p-Pläne und
   unveränderten Zufallsstrom prüfen.
4. **Planung:** Nur die unerreichbare Bedingung entfernen und die fehlenden
   Verhaltensbelege ergänzen. Randwerte über den echten Schätzweg und
   kontrollierte grr_stats-Attrappen prüfen.
5. **Bericht:** Die drei eng begrenzten Vorlagenänderungen umsetzen und mit
   kleinen HTML-Berichten sowie den vorhandenen Berichtstests prüfen.
6. **Konvergenzdateien:** Writer und Fallback implementieren; aus genau der
   bestehenden ordinalen Replikatdatei schreiben, im temporären Verzeichnis
   erneut erzeugen und Bytes/Provenienz vergleichen. Reader-Priorität und
   definierte Ausfallfälle separat prüfen.
7. **Dokumentation:** Beide Vignetten, READMEs und NEWS aktualisieren, nur die
   zwei vorgesehenen Hilfeseiten regenerieren. Neue Suggests-Aufrufe schützen.
   Dateiliste, API und Datenprovenienz gegen diesen Plan prüfen.
8. **Lokale Verifikation in BUILD:** Nach gezielten Tests einmal die
   angemessene Unit-Regression; temporärer Bau/Installation zur Diagnose.
   Echte Ausgaben und offene Punkte in PROGRESS/Handoff aufnehmen. Weitere
   Wiederholungen nur bei neuen Änderungen oder konkreten Fehlern.
9. **Orchestrator, QA, Reviewer:** Der Orchestrator prüft das Territorium,
   erzeugt den Phasen-Commit und führt die unveränderten Gates aus.
   QA liefert eigene E2E/Fuzz-Belege; danach der vorgesehene Mutationslauf,
   dann Code-Review seit plan/M4q. Der Builder erteilt kein Verdict.
10. **Nach DONE, Betreiber:** Prüfung auf drei Betriebssystemen einschließlich
    Windows-Hash; vor v0.3.0 zusätzlich Live-Lauf nach BL-17 und vollständiger
    Check mit Handbuch nach BL-157. Dies sind fortbestehende Release-Bedingungen.

### Behandlung jedes noch offenen Backlog-Eintrags

Inventar am 09.12.2026: 163 nummerierte Zeilen, davon 55 mit gestrichenem
Befund und 108 ohne gestrichenen Befund. Die folgende Tabelle adressiert
vorsorglich alle 108, auch wenn ihre Maßnahmen bereits einen historischen
Teilabschluss nennen. „Erhalten“ bedeutet keine neue Abnahmebehauptung;
„vertagt“ nennt die Zuständigkeit bzw. den vorgesehenen Anlass und den
Scope-Grund. Die 55 gestrichenen Befunde bleiben geschlossen. BACKLOG.md
selbst wird vom Builder nicht geändert.

| ID | Behandlung in M4q oder begründete Vertagung |
| --- | --- |
| BL-01 | Betreiber-/AP1-Terminplanung bleibt außerhalb M4q; M3 ist inzwischen abgenommen. Die alte Frist ist keine Grundlage, aktuelle M4q-Kriterien zu kürzen. |
| BL-02 | Neuheitsabgrenzung bleibt bei Autoren/Betreiber vor Publikation; M4q ändert keine wissenschaftlichen Neuheitsbehauptungen oder Literaturauswertung. |
| BL-03 | Vorhandenen two_level-Befund und gekennzeichnete Grenzen erhalten; neue Schätzer/Studien gehören zur gesonderten ordinalen Forschung/AP5, nicht zu diesem Dateischnitt. |
| BL-04 | Berichte über Bootstrap-/ndc-Überdeckung erhalten; weitergehende Coverage-Forschung bleibt AP5, weil M4q weder Bootstrap noch Vollläufe ändert. |
| BL-05 | AP1-Auswertung nach prior_differs und Memorisierungsvorbehalt bleiben verbindlich; keine Daten- oder Auswertungsänderung in M4q. |
| BL-06 | Modellzugang, Umleitungsprüfung und Harness-Schutz bleiben Betreiberaufgabe; der Builder verändert weder Rollen noch Sicherheitsmodus. |
| BL-07 | Erledigte Routing-Korrekturen erhalten; offene Anbieter-Stichproben und Entscheidungen zu Wiederholungstagen gehören zur Live-Erhebung AP1 beim Betreiber. |
| BL-08 | Datenschutzvereinbarung bleibt Voraussetzung für AP7-Partnerdaten; M4q verarbeitet keine solchen Daten und braucht keine neue Vereinbarung. |
| BL-09 | Dauerregel einhalten: keine geschützten Rohquellen ins Repo, keine neuen Quellenkopien; Anker-/Zitatprüfung bleibt beim Reviewer. |
| BL-10 | Preprint-/Publikationsentscheidung verbleibt bei Autoren/Betreiber; M4q liefert Paketvorbereitung, keinen Publikationsentscheid. |
| BL-11 | Kosten-/Dashboard-Abgleich bleibt Betreiberaufgabe; historische Token- und Laufwerte werden nicht als Messung dieser Phase übernommen. |
| BL-12 | Vollläufe laut Bestand am 04.11. erledigt; Ergebnisse erhalten. M4q leitet kleine Tabellen daraus ab und startet keinen neuen Volllauf. |
| BL-13 | Laufzeitrisiko durch begrenzte Änderungen und geteilten Paketbau berücksichtigen; aktuelle Gate-Dauern misst der Orchestrator, Grenzen werden nicht gelockert. |
| BL-14 | Unabhängige Belege und Regressionen fortführen; keine bloßen Plausibilitätsersatztests. Kern-/Bootstrapvalidierung bleibt erhalten und wird nicht neu projektiert. |
| BL-15 | Implementiertes Fleiss-Kappa erhalten; der verbleibende Abgleich des externen Projektdokuments gehört dem Betreiber. |
| BL-17 | Release-Bedingung nach M4q/vor v0.3.0: Betreiber führt drei OpenRouter-Aufrufe über ellmer::chat_openrouter mit Modell/Anbieter aus llama.json/ANK-94 ohne Ausweichen aus; Protokoll außerhalb des Repos, kein Fixture. |
| BL-20 | Bestehende clmm-Gegenrechnung mit msa-Formel erhalten; keine wine-/Engine-Schnittstellenänderung im M4q-Scope. |
| BL-21 | Geschachtelten NIST-Ankerkandidaten dem nächsten entsprechenden Quellen-/Kriterienauftrag von Reviewer/Betreiber vorbehalten; kein M4q-Kriterium fordert ihn. |
| BL-22 | AIAG-Reproduktion ohne Interaktion und Bericht der Abweichung erhalten; keine Pooling-/Fitänderung in M4q. |
| BL-23 | Vorhandene NIST-Grenzen und Befunde bleiben; Verbesserungen bei großen Offsets benötigen einen eigenen Fit-Auftrag außerhalb der drei R-Dateien. |
| BL-25 | Ankerintegrität beachten; ACC-1 und das ADR zu ANK-36/ANK-96 liegen beim Reviewer. Der Builder erzeugt keine Ankernachträge. |
| BL-28 | Schlüssel/Guthaben für reale APIs bleiben Betreiberaufgabe vor Erhebung; M4q benötigt weder Schlüsselzugriff noch Live-Aufrufe. |
| BL-29 | Infevers-Anfrage zu Export/Nennungsrecht verbleibt beim Betreiber; bis zur Klärung keine Referenzklasse je INSAID-Variante veröffentlichen. M4q übernimmt keine neuen Variantendaten. |
| BL-30 | Pages/About/Release-/Zenodo-Veröffentlichung bleibt Betreiber/AP2; die verlangten Texte nutzen jetzt den festgelegten Concept-DOI. |
| BL-31 | Git-Identität und Commits bleiben ausschließlich beim Orchestrator/Betreiber; in dieser Rolle keine Git-Kommandos. |
| BL-33 | CLI-/Sandbox-Voraussetzungen prüft der Betreiber; keine Rollenfreigaben oder Umgehungsmodi als M4q-Implementierung. |
| BL-34 | Erreichbarkeit für echte Eskalationen bleibt Betreiberaufgabe; bei Widerspruch gilt nur der vorgesehene ESCALATION-Handoff als Human-Touchpoint. |
| BL-35 | Benachrichtigungs-/Templatepflege gehört dem Betreiber und ist für den Produktdiff vertagt. |
| BL-36 | WSL-/Dateisystem-Laufzeit bleibt Betreiber-Infrastruktur; temporäre Bauten außerhalb des Arbeitsbaums berücksichtigen das Risiko ohne Repo-/Harness-Umbau. |
| BL-37 | Kostenerfassung im Dashboard bleibt Betreiber-/Templatearbeit; kein M4q-Produktkriterium. |
| BL-38 | Laut Bestand in Template v1.1.1 erledigten Teil erhalten; keine erneute Harness-Änderung durch den Builder. |
| BL-39 | Noch offene Quellenbeschaffung den jeweiligen späteren Fachmeilensteinen und dem Betreiber zuordnen; keine Zahlen aus Modellgedächtnis ergänzen. |
| BL-40 | Vorhandene Konkordanzquellen und Belege zu ANK-42 bis ANK-46 erhalten; ergänzende Vergleichswerte bleiben Gegenstand späterer Fach-/Quellenaufträge, keine neue Übereinstimmungsvalidierung in M4q. |
| BL-41 | Beschaffung/Prüfung der Landis-Koch-Quelle bleibt Betreiber/Reviewer; Kategorien und Schwellen bleiben unverändert. |
| BL-42 | Geschützte lokale Datenblätter bleiben Betreiber-/Reviewer-Eingaben; fehlende Pflichtdateien sind benannte Infrastrukturfehler, keine synthetischen Fixtures. |
| BL-43 | Modellverfügbarkeit und Preise müssen vor der nächsten Live-Erhebung vom Betreiber aktuell geprüft werden; M4q hat keine solchen Aufrufe. |
| BL-45 | Synchronisation des externen Projektdokuments bleibt Betreiberaufgabe, weil es außerhalb des Produkt-/Handoff-Territoriums liegt. |
| BL-46 | Offline-Neubau aller vier Vignetten ist Teil der Paketprüfung; keine Fits/Vollläufe beim Rendern und keine Laufzeitverkürzung durch Entfernen von Inhalten. |
| BL-47 | VariantBench-Zitier-/Autorenanforderung bleibt beim Publikationsauftrag; M4q übernimmt keine neuen fremden Daten. |
| BL-48 | Gate-Kriterien-Zuordnung bleibt Reviewer/Betreiber; M4q nutzt die vorhandenen Kriterien und ändert keinen Gate-Code. |
| BL-49 | Bestehende numerische Toleranzen und Gegenrechnungen erhalten; keine Optimierer- oder Fitänderung aus einem Dokumentationsmeilenstein ableiten. |
| BL-51 | acmg-Funktionen bleiben intern; Exportentscheidung erst nach AP1 per ADR. M4q erweitert NAMESPACE nicht. |
| BL-52 | Laut Bestand erledigte AP1-Endauswertung erhalten; bestehende Stores nach ADR-060 Nr. 3 bleiben unangetastet. |
| BL-55 | Betreiber greift nicht zwischen Modellphase und Gates ein; verbleibende Archiv-/Rollback-Templatepflege gehört dem Betreiber, nicht in den Produktdiff. |
| BL-57 | API-Präfixvertrag und ANK-02 unverändert prüfen; keine Snapshot-Anpassung für die neue Eingabeprüfung oder additive interne Quellenmetadaten. |
| BL-64 | Kopplung von Pilotquantilen bei nächstem AP1-/R/acmg-Auftrag bearbeiten; R/acmg.R ist außerhalb des M4q-Schnitts. |
| BL-68 | Unzutreffenden Store-Text beim nächsten AP1-/R/acmg-Eingriff korrigieren; kein Anlass, diese Datei jetzt vollständig zu mutieren. |
| BL-71 | Historische Daten-/Memorisierungsprovenienz bleibt AP1-/Betreiberaufgabe mit ADR bei Golden-Änderung; M4q ändert keine solchen Daten. |
| BL-72 | Bereits normalisierte Pfad-/Toleranzbehandlung erhalten; keine erneute Golden-Erzeugung oder Toleranzanpassung für M4q. |
| BL-73 | Pilotkostenbeschreibung/-abrechnung mit nächstem AP1-/R/acmg-Auftrag behandeln; außerhalb der M4q-Dateien. |
| BL-74 | Reale API-Dauer und Parallelisierungsplanung gehören zur Erhebung beim Betreiber; M4q erzeugt keine API-Last. |
| BL-75 | Interpretation von Latenzen einschließlich Warte-/Netzzeit bleibt Aufgabe der AP1-Berichterstattung; keine Laufzeitmetadatenänderung in M4q. |
| BL-77 | Handoff-Zitate wörtlich und mit Fundstelle verwenden; die verbleibende QA-Promptpflege liegt beim Betreiber. |
| BL-79 | Archivierung von Mutationsberichten bleibt Orchestrator-/Betreiberaufgabe; der Builder überschreibt keine Logs. |
| BL-80 | Verbleibende Korrektur der NIST-Spec ist Betreiber-/Reviewer-Territorium; M4q ändert weder Spec noch passende Testwerte. |
| BL-81 | In PROGRESS M1b dokumentierte benannte Fehler bei fehlenden Gruppen erhalten; kein neuer R/fit-Eingriff, formale Backlog-Schließung beim Reviewer. |
| BL-84 | Offene Mutanten in R/fit.R beim nächsten Fit-Meilenstein behandeln; kein Eingriff außerhalb des M4q-Schnitts und keine Übernahme alter Ausnahmen. |
| BL-85 | Nur bei einem aktuellen äquivalenten Mutanten einzeln begründeten Claim vorlegen; Genehmigung durch Reviewer. Verbleibende Harness-Schlüsselpflege bleibt Betreiberarbeit. |
| BL-86 | Historische Sandbox-/Socket-/mirai-Probleme nur bei tatsächlichem Wiederauftreten als [INFRA] mit Output melden; keine vorsorglichen Produkt-Scheinfixes. |
| BL-87 | Numerische Probleme bei sehr hoher Wiederholbarkeit im nächsten Fit-/Recovery-Auftrag systematisch untersuchen; M4q ändert R/fit.R nicht. |
| BL-89 | In ADR-039 bzw. Bestand erledigte Plattformkorrekturen erhalten; keine erneute Bearbeitung ohne neuen reproduzierbaren Befund. |
| BL-91 | Zusätzliche latente Invarianzbelege/Anker gehören zum nächsten Reviewer-Auftrag für den Statistikkern; kein neuer M4q-Ankerbedarf. |
| BL-93 | Veraltete lme4-Helfer in Abnahmetests durch Reviewer bei deren Wartung ersetzen; Builder verändert keine Abnahmetests. |
| BL-100 | Weitergabe numerischer Identifizierbarkeitsfälle im nächsten R/fit-Auftrag behandeln; keine Änderung des Fit-Vertrags in M4q. |
| BL-101 | Laut Bestand ergänzten Hinweis zu Stufen mit Gewicht null erhalten; eine Änderung der Termauswahl änderte die Engine-Daten (ADR-033 Nr. 7) und benötigt einen eigenen R/fit-Auftrag. |
| BL-102 | In M4p erledigten GRR-Teil erhalten; verbleibende Fit-Teile erst mit R/fit.R bearbeiten. |
| BL-105 | Vorhandensein geschützter Pflichtinputs ist Infrastrukturvorbereitung des Betreibers; bei Fehlen benannter Fehler statt Ausweichen oder Testskip. |
| BL-106 | Territoriums-/Diff-Basis zwischen Phasen-Commits bleibt Orchestratoraufgabe; keine Zustandskorrektur durch Builder. |
| BL-107 | Verbleibende Absicherung leerer Mutationsscopes ist Templatearbeit; die vorhandene M4q-Konfiguration und Schwelle werden nicht geändert. |
| BL-108 | Konvergenzschwellen im Fit gehören in einen R/fit-Auftrag mit Ankerbeleg; M4q führt keine neuen numerischen Grenzwerte ein. |
| BL-109 | Vorhandenen Hinweis zur latenten Skala erhalten; offene AP1-Interaktionssensitivität bleibt Betreiber-Auswertung. |
| BL-110 | CSV-Bootstrap-Härtung ausdrücklich nach M4g vertagt (ADR-061 Nr. 11); keine Erweiterung des M4q-Schnitts. |
| BL-114 | In M4q bearbeiten: kleine Konvergenzdateien, Leser/Vignette, READMEs und K-M4q-7-Größennachweis; vorhandene Ausschlussregel erhalten. |
| BL-115 | Localeabhängiger Implementierungshash ausdrücklich M4g (ADR-061 Nr. 11); historische Session-/Provenienzdateien werden jetzt nicht neu geschrieben. |
| BL-116 | Erledigte Windows-/Umgebungsprüfungen erhalten; neue Tests vermeiden leere Umgebungsvariablennamen und OS-abhängige Hash-Erwartungen. |
| BL-117 | Explizit M4v (ADR-061 Nr. 11), auch wenn findings.R jetzt einen Fallback erhält; weitergehende Replikat-/Schemahärtung und fehlende Kennzahlen sind ein eigener Vertrag. |
| BL-119 | Salienz-/Labelentscheidung vor Publikation bleibt beim Betreiber; keine neue Klassifikation oder Golden-Änderung in M4q. |
| BL-121 | Geforderte pkgdown-URL steht bereits in DESCRIPTION; aktuelle Pakethilfe wird mit ihr abgeglichen. Verbleibende pkgdown-/Veröffentlichungsprüfung und Schließung beim Betreiber/Reviewer, kein DESCRIPTION-Umbau. |
| BL-122 | Historischen externen Mutationsnachweis erhalten; er ersetzt keinen aktuellen Gate-Lauf für die M4q-Dateimenge. |
| BL-124 | Laplace-Verzerrung bei hoher Item-Varianz im nächsten Fit-/Recovery-Auftrag untersuchen; keine neue Schätzmethode in M4q. |
| BL-125 | Option für alle N - 1 PB-Kontraste bis zur nächsten Robustheitsprojektierung vertagen; Vorschlag M7a, endgültige Zuordnung beim Betreiber. AP1 kann den Vergleich als ausgewiesene Sensitivität führen; keine Planänderung in M4q. |
| BL-126 | Kalibrierte Robustheitsgrenzen bis zur nächsten Robustheitsprojektierung vertagen; Vorschlag M7a, Festlegung beim Betreiber. M4q verändert weder Lenth-Verfahren noch Schwellen. |
| BL-127 | Verbindlich M7a nach ADR-063 Nr. 8; Robustheitscode bleibt in M4q unverändert. |
| BL-128 | Verbindlich M7a nach ADR-063 Nr. 8; keine Erweiterung des Robustheitsvertrags in M4q. |
| BL-129 | Verbindlich M7a nach ADR-063 Nr. 8; Achsengrenzen, Beschriftung und Linienlegende des Half-Normal-Plots bleiben diesem Robustheitsauftrag vorbehalten. |
| BL-130 | Verbindlich M7a nach ADR-063 Nr. 8; auch beim jetzigen Vorlageneingriff keine vorgezogene Änderung der Robustheitsskalen-Darstellung. |
| BL-132 | Agreement-Befunde nach ADR-061 Nr. 11 in eigenem Meilenstein vor CRAN, falls abschließbar, sonst M4e/M5a; Betreiber legt den Weg fest. Keine Änderung an R/agreement.R. |
| BL-133 | Gleiche bindende Agreement-Zuordnung nach ADR-061 Nr. 11; sortierte by_condition-Reihenfolge und vollständiger R²-Hinweis bei konstanten Zielen gehören in diesen Auftrag. |
| BL-134 | Gleiche bindende Agreement-Zuordnung nach ADR-061 Nr. 11; Kennzeichnung eigener Fehlertexte und offene Verhaltenstestlücken in den Agreement-/Bias-Tests werden dort behandelt. |
| BL-136 | Bekannten irr-Orakelbefund berücksichtigen; unabhängige Zählrechnung bleibt Reviewer-/QA-Nachweis, kein Wechsel des Agreement-Orakels durch Builder in M4q. |
| BL-138 | Drei-Betriebssystem-Prüfung vor Start und nach DONE bleibt Betreiberbedingung; lokale Linux-Tests ersetzen insbesondere den Windows-Hash-Nachweis nicht. |
| BL-139 | Jetzt Grenze in NEWS/Einstiegsvignette dokumentieren; CSV-Resume-Codekorrektur verbindlich M4c (ADR-063 Nr. 2), keine Änderung an R/run.R. |
| BL-140 | Nr. 2 jetzt in der Berichtsvorlage; Nr. 1 in report-data und Nr. 3 in backends verbindlich M4c (ADR-063 Nr. 8). |
| BL-141 | Jetzt durch K-M4q-4 bearbeiten: kursiver Fließtext ohne Bootstrap, unveränderte Tabelle/Beschriftung mit Bootstrap. |
| BL-142 | In M4p erledigte Parser-/hash_object-Teile erhalten. Verbleibende Nr. 1 in run/report-data/backends beim M4c-Eingriff; doppelte Konstanten aus Nr. 3 ausdrücklich M4g (ADR-061 Nr. 11). |
| BL-143 | Parser-Vektoreingaben ausdrücklich M4b (ADR-061 Nr. 8/11); weder Eingabeverhalten noch Vorgabenwechsel in M4q vorziehen. |
| BL-146 | Erledigte spc/report-Teile erhalten; jetzt plan-Randtests und tote Bedingung (Nr. 1/2), R_4s-Satz (Nr. 3), Laufzuordnung „must ensure“ (Nr. 4). |
| BL-147 | Jetzt Vignettentext mit benannter Delta-Methode, beiden MCSE-Formeln und Quellen ohne offene ACC-9-Entscheidung/Schwelle; (!) am Original bleibt Betreiberaufgabe. |
| BL-149 | Bestehende Plattformkorrekturen erhalten. Ein exakteres Austauschformat der Planungsdaten ist beim nächsten Auftrag für inst/validation/planning zu projektieren; M4q schreibt nur die zwei ausdrücklich auf 15 Stellen festgelegten Konvergenzdateien. |
| BL-150 | Deutsche AP1-/acmg_pb-Zweigarbeit erst im entsprechenden Betreiber-/AP1-Auftrag zusammenführen; kein Branch-/Merge-Eingriff in der Builder-Phase. |
| BL-151 | Runner-/apt-/CI-Wartung verbleibt beim Betreiber; M4q setzt die vorhandene Toolchain voraus und installiert nichts selbst. |
| BL-152 | Unabhängigkeitsvoraussetzung des Biasintervalls in ?msa_bias nach ADR-061 Nr. 11 zusammen mit BL-132 bis BL-134 ergänzen; keine vorgezogene R/agreement-/Hilfetextänderung. |
| BL-153 | Jetzt K-M4q-1: sofortiger benannter Fehler statt NA-Prompt, einschließlich Dokumentation und Änderung der bisherigen Unit-Erwartungen. |
| BL-157 | Betreiber-Release-Bedingung vor v0.3.0: R CMD check --as-cran mit Handbuch, ohne --no-manual; der normale M4q-Bau ersetzt diesen Lauf nicht. |
| BL-158 | Jetzt design-Teil: eigene Meldungstexte als solche markieren und conditionCall() der Warnung prüfen; parse-Teil M4b und report-Teil M4g gemäß ADR-063 Nr. 8. |
| BL-161 | Jetzt man/llmsa-package.Rd aus roxygen regenerieren und gegen DESCRIPTION prüfen; keine unabhängige Handkorrektur generierter Metadaten. |
| BL-162 | Jetzt K-M4q-2: UTF-8 plus ein LF, binäres Schreiben, plattformgleicher Unit-Test, NEWS einschließlich Windows-/Bestandsregel. |
| BL-163 | Beschreibung von prompt_hash in ?msa_run verbindlich M4c, gemeinsam mit dem parse_choice(lv)-Beispiel und BL-139 (ADR-063 Nr. 2/8). |

## Risiken

| ID | Risiko, Bezug und Behandlung |
| --- | --- |
| P-M4q-01 | ACC-1: Originalprüfung der CRAN Policy und Reviewer-ADR stehen aus. Zuständig Reviewer/Betreiber in PLAN-REVIEW; nonblocking für den Builder, aber kein stillschweigender Quellen-/Abnahmeabschluss. Keine Ankeränderung durch Builder. |
| P-M4q-02 | K-M4q-1/ACC-2/3: Engere Diagnosegrammatik, Umwandlung von NaN zu Text oder nachträgliches Rendern würden die fehlenden Werte falsch bestimmen. Vorprüfung typisiert und am Originaltemplate; systematische Literalstellen-, Typ-, Prioritäts- und Invarianztests. |
| P-M4q-03 | K-M4q-1: Ungewollte Änderungen gültiger Pläne oder des RNG. Prüfen gegen ANK-36 sowie bestehende M4p-Einmalsubstitutions-/Seed-Tests; keine Änderung des Renderers oder der Grid-/RNG-Logik. |
| P-M4q-04 | K-M4q-2: Textmodus, CRLF-Konvertierung oder Entfernen vorhandener Zeilenenden ändern Hashes. Binäre Rohbytes, zwei unabhängige Rechenwege und drei Betriebssysteme; R/run.R bleibt außerhalb des Diffs. |
| P-M4q-05 | K-M4q-4/5: asis kann Caption/Tabellenstruktur beeinflussen, eine Bedingung nur auf die Lesart wäre unzureichend. Echte HTML-Ausgabe mit/ohne Boot und R_4s prüfen; vorhandene numerische Tabellenleser erhalten. |
| P-M4q-06 | K-M4q-6/ACC-8: Ein im Repo grüner Leser kann im installierten Paket versehentlich lokale Replikate verwenden. Separater Prozess, temporäre Bibliothek zuerst, REPO_ROOT entfernt und Vignette aus Tarball; Quellenangabe beider Dateinamen. |
| P-M4q-07 | K-M4q-6: CSV-Formatierung, Typinferenz oder Sortierung kann NA, Schlüssel oder Präzision ändern. Zweifache bytegleiche Erzeugung, feste Ordnung, 15 Stellen, Schema-/Typprüfung und unabhängige Referenz innerhalb ANK-TOL.arithmetic. Keine Regeneration alter Studienartefakte. |
| P-M4q-08 | §M4q Nr. 7/ANK-96: Buildgröße und Inhalt sind erst nach echtem Bau bekannt. Tatsächliche Dateigrößen messen; bei Überschreitung Ursache beheben, Grenzen/Inhalte nicht durch Gateänderung passend machen. |
| P-M4q-09 | ADR-047/ADR-063 Nr. 10: Alle drei geänderten R-Dateien werden vollständig mutiert, auch design-Roxygen. Keine Baseline für diese Dateimenge; Mindestscore 80 %, Floor 80, Ratchet 2 gemäß Konfiguration. Unit-Regression des ganzen Dateiverhaltens; einzelne Äquivalenzclaims nur mit Reviewer-Freigabe. |
| P-M4q-10 | AGENTS.md/ACC-1/9: Die offiziellen Abnahmehelfer lesen den historischen Stand und die versionierte Dateiliste mittels Git. Der Builder startet sie nicht indirekt; unveränderte Ausführung durch den Orchestrator nach Phasen-Commit. Lokale Diagnosen sind als solche gekennzeichnet. |
| P-M4q-11 | ADR-063 Nr. 6: Neue ungeschützte Suggests-Nutzung kann den zweiten lint-Lauf brechen. requireNamespace/skip_if_not_installed, vorhandene Pandoc-Prüfung und keine neue Import-Abhängigkeit; Reader-Fallback braucht für bloßes CSV-Lesen kein digest. |
| P-M4q-12 | Dateischnitt/Backlog: Benachbarte offene Punkte könnten unbeabsichtigt den Scope ausweiten. Explizite Teilzuordnung oben, insbesondere BL-117, BL-130, BL-139/140/142/158/163; Dateiliste vor Handoff prüfen. |
| P-M4q-13 | BL-161: Ein vollständiger Roxygen-Lauf kann fremde Metadaten oder andere Hilfeseiten ändern. In temporärer Kopie regenerieren, nur die zwei vorgesehenen Rd-Dateien übernehmen und DESCRIPTION/NAMESPACE unangetastet lassen. |

Reproduzierbare Fehler außerhalb des Builder-Territoriums werden mit Befehl,
Output und Bezug als [INFRA] bzw. [QA-PENDING] an die zuständige Rolle
weitergegeben. Sie werden nicht durch Änderungen an Harness, Abnahmetests,
Fixtures oder Toleranzen kompensiert. Nach erfolgreicher Planprüfung wird
bei unerwartet notwendigem zusätzlichem R-Scope zuerst der belegte Konflikt
nach dem Handoff-Protokoll behandelt.

## Testplan

### Kriteriumsbezogene Nachweise

Die Abnahmetests bleiben vollständig im Reviewer-Eigentum. Die folgenden
Erwartungen beschreiben die Umsetzung und ergänzende Builder-Tests;
Kriteriumserfüllung wird erst mit tatsächlich ausgeführtem Gate-Output
behauptet.

| Kriterium / vorhandene Abnahmedatei | Nachweis und zusätzliche Builder-Prüfung |
| --- | --- |
| K-M4q-1 / test-m4q-1-design-missing.R | Alle Typen einschließlich NaN, fehlende Vorlagen, benannte/automatische IDs, Kombinationen mehrerer Vorlagen und Felder, sämtliche placeholders-Modi, Vorrang vor fremden unbekannten Platzhaltern, keine Warnung/message. Je Prompt 10/mehr als 10 Items und Gesamtzahl; keine unbetroffenen Namen. Gültige/ungenutzte NA-Fälle, leere Werte, literales „NA“, Unicode, nicht syntaktische Namen, JSON/doppelte Klammern, keine erneute Ersetzung. Abnahme: identical() zu ANK-36 einschließlich Warnungen/Attributen, Zufallsgruppen aus ANK-TOL.parser_cases; Unit-Tests decken die Fehlerklassen mit kleinen festen Eingaben ab. |
| K-M4q-2 / test-m4q-2-prompt-hash.R | Bytevergleich für ASCII, UTF-8 mit 2/3/4 Bytes, latin1-Eingang, eingebettete/abschließende LF/CRLF/CR, leere Prompts und Steuerzeichen. Unabhängige MD5-Wege: binäre Datei mit tools::md5sum und Rohvektor mit digest::digest(serialize = FALSE). Lauf-Backend zeichnet gesendete Prompts auf; Zuordnung über Block/Position. Linux zusätzlich ANK-36. Unit-Test verlangt auf jeder Plattform denselben Vertrag und erhält die Vektor-Zusammenfügung. |
| K-M4q-3 / test-m4q-3-plan-edges.R | Realer Null-Itemvarianz-Fall liefert 100; grr_stats-Attrappe prüft 0/100 und unmittelbar innere/äußere Werte ohne Änderung des Rechenwegs. Nicht endliche Werte und Fehler in späterem Szenario/Rep tragen korrekte Indizes. nsim = 2 mit unterschiedlichen Schätzungen unabhängig nachrechnen, nsim = 3/1 erhalten; einzeiligen Druck und komplexes nsim prüfen. ANK-TOL.arithmetic, keine neuen Toleranzen. |
| K-M4q-4 / test-m4q-4-report-boot-section.R | HTML-Abschnitt 3 ohne Boot: genau ein kursiver Absatz, kein pre/code, Markup wie Abschnitt 4. Mit Boot: Caption wie ANK-36, Spalten und gerundete Werte nach ANK-93; vorhandene K-M1c-3-/K-M3d-4-Leser bleiben grün. Kleine Unit-Berichte mit vorhandenen rmarkdown/knitr-/Pandoc-Schutzprüfungen. |
| K-M4q-5 / test-m4q-5-report-r4s-sentence.R | range und westgard jeweils mit/ohne R_4s sowie leere Regeln; nur der passende Satz genau einmal, wenn Rule ihn verlangt, kein Satz der anderen Lesart. Ohne Regelkarte unveränderter fehlender Abschnitt. Kein Paket-/Vignettenbau in diesen Tests. |
| K-M4q-6 / test-m4q-6-convergence-sensitivity-build.R | Beide CSVs gegen unabhängige Mini-Referenz des Reviewers aus der echten Replikatdatei: Schlüssel, Schema, Status, NA, Zähler, Bias/rel_bias/EmpSE/MCSE und Diagnosen innerhalb ANK-TOL.arithmetic. SHA-256 je Zeile, Dateien im Tarball und installiert bytegleich. Separates Rscript --vanilla mit installierter Bibliothek zuerst und ohne REPO_ROOT: Reader available TRUE, Vignette aus Tarball zeigt alle Tabellenzeilen/Diagnosen und nennt beide Dateien. |
| K-M4q-7 / test-m4q-7-package-size-build.R | Derselbe frische Bau/Installation wie K-M4q-6: alle acht Volllauf-Dateien ausgeschlossen, zwei Ergebnisdateien eingeschlossen, wirkliche Tarballgröße und Summe aller installierten Dateien einschließlich versteckter Dateien gegen ANK-96, Grenzen inklusive. |

Zusätzliche Unit-Nachweise für die neue Datenschnittstelle:

- Writer zweimal in getrennte temporäre Verzeichnisse aus demselben Eingang;
  Dateien bytegleich, Schlüssel explizit sortiert und Zahlenformat geprüft.
  Vergleich mit der einmal für das Paket erzeugten Fassung.
- Replikate plus widersprechende Ergebnisdateien: Replikate haben Vorrang.
  Ohne Replikate: Dateipaar wird genutzt; ohne alle Eingaben bzw. bei
  unvollständigem Dateipaar: informativer Rückfall statt erfundener Tabellen.
  Fehlerhafte vorhandene Daten: benannter Fehler, kein stilles Ausweichen.
- Kleine synthetische, ausdrücklich als Testdaten bezeichnete Replikate
  prüfen die Formeln unabhängig, einschließlich 0/1/2 endlicher Werte,
  unbekannter Konvergenzflags und singulärer konvergierter Fits. Die
  eingecheckten Ergebnisdateien entstehen ausschließlich aus den echten
  versionierten Replikaten.
- Vor und nach der Erzeugung alle acht Volllauf-Dateien vergleichen; für
  die Provenienz SHA-256 direkt aus den Eingabebytes berechnen.

### Backlog-, API- und Regressionsprüfungen

- BL-158: Der feste eigene Warnungstext in test-design-placeholders.R wird
  als Ausgabe-/Schnittstellenvertrag gekennzeichnet, nicht als empirische
  Referenz. Eine tatsächlich abgefangene Warnbedingung muss
  `identical(conditionCall(w), NULL)` erfüllen. Keine Umstellung auf einen bloßen
  Textfang, der diese Eigenschaft nicht erkennen kann.
- Die ganzen drei mutierten Dateien durch ihre vorhandenen Unit-Tests
  absichern: design-contracts/design-run/design-placeholders,
  utils-contracts, seed-provenance sowie plan und robustness-plan-spc.
  M4p-Regressionsprüfungen für Einmalsubstitution, unbekannte Platzhalter und
  Seed-Verhalten bleiben erhalten.
- m1d-findings, validation-simulation und validation-planning erhalten ihre
  unabhängigen Rechnungen und Provenienzprüfungen. K-M1d-6/-7 bleiben
  Regression für die unveränderten Volllauf-Dateien und deren Befunde.
- report, report-control-chart, report-provenance und report-output-file
  erhalten Aggregation, SHA-256-Datenhash und Ausgabepfadvertrag. Die
  neue Metadaten-Erklärung wird in einem tatsächlichen Bericht geprüft.
- API-Obermengenprüfung K-M0-7 gegen ANK-02 sowie bestehende
  K-M3c-6-Planungsprüfungen unverändert durch den regulären Gate-Lauf.
  Keine Snapshot-Aktualisierung oder zusätzliche Klasse-B-Simulation.
- Code-Review der englischen NEWS-/Vignetten-/Hilfetexte gegen die
  Dokumentationsliste der Spec; beide Delta-Formeln mit den vorhandenen
  Implementierungen/README gegenlesen. Sortierung und 15-stelliges
  Zahlformat ausdrücklich prüfen, da ACC-8 diese nicht vollständig automatisiert.

### Ausführung und Zuständigkeit

**PLAN Runde 1:** ausschließlich Lesen und statischer Dokumentencheck.
Keine R-Tests, kein Paketbau, keine Simulation, keine Gate-Ausführung.
Der Abschluss dieses Plans behauptet kein grünes M4q-Kriterium.

**BUILD, lokale Diagnose:** gezielte Unit-Tests in einer temporären Paketkopie,
etwa über testthat::test_dir mit load_package = "source" und Filter auf die
oben genannten Dateien, danach angemessene vollständige Unit-Regression.
Abhängigkeiten werden nicht heruntergeladen; fehlen sie, wird der Befund dem
deps-Gate/Betreiber zugewiesen. Testartefakte liegen außerhalb des Arbeitsbaums.
Für Vergleichsdiagnosen können vor der Änderung anhand ANK-36 geprüfte
Dateikopien verwendet werden; die offiziellen Tag-Leser werden nicht ersetzt.

Nach der Datenerzeugung folgen Reproduktions-/Provenienzprüfung und ein
lokaler Diagnosebau mit `R CMD build --no-manual` einschließlich Vignetten,
anschließend `R CMD INSTALL --library=<temporäre Bibliothek> <Tarball>`.
Eine bewusst zusammengestellte Paketkopie ohne Harness/Schlüssel ist nur
eine lokale Diagnose; der amtliche Nachweis verwendet unverändert die
versionierte Dateiliste im Gate. Befehle, Exitstatus und tatsächliche
Ausgaben werden in BUILD protokolliert, auch bei Scheitern.

**GATES, Orchestrator:** unveränderte Tests einschließlich aller sieben
M4q-Dateien, der bestehenden Abnahme, Klasse A und QA-Tests; lint einmal
regulär und einmal mit `_R_CHECK_DEPENDS_ONLY_=true` sowie
`_R_CHECK_FORCE_SUGGESTS_=false`. Neue Suggests-Nutzung wird geschützt,
aber keine Pflichtprüfung wegen fehlender Pflichtinputs übersprungen.
Die beiden M4q-Testdateien mit Suffix -build teilen ihren Bau; allein diese schweren
M4q-Tests sind nach der vorhandenen MUT_TEST_EXCLUDE-Konfiguration vom
Mutationslauf ausgenommen. Die übrigen fünf M4q-Dateien und die M4p-Tests
laufen je Mutant mit. Kein Builder-Aufruf eines Abnahmehelfers, der intern
Git startet.

Die Mutation läuft gemäß Konfiguration einmal pro Runde nach QA, mit
MUT_WORKERS = 14 und Scope der drei vollständig geänderten R-Dateien.
ANK-32/MUT_SCORE_MIN, Floor und Ratchet bleiben unverändert; historische
Scores sind keine Zusage. Ein aktueller Überlebender wird fachlich geprüft:
fehlenden Verhaltenstest ergänzen, Produktfehler beheben oder einzeln
begründeten Äquivalenzclaim zur Reviewer-Prüfung vorlegen. Keine pauschalen
Ausnahmen, Abschwächungen oder Änderungen an Abnahmetests.

**Betreiber nach DONE/vor Release:** CI auf Linux/macOS/Windows nach
BL-138 und ADR-063; vor dem Tag v0.3.0 außerdem der Live-Nachweis aus
BL-17 und `R CMD check --as-cran` mit Handbuch aus BL-157.

### Ausgeführte lesende Nachweise dieser PLAN-Phase

Am 09.12.2026 wurden mit Python-Standardbibliothek ohne Git die fünf
aktuellen Vergleichsdateien direkt gegen SHA-256 und Byteanzahl aus ANK-36
geprüft. Tatsächlicher Output:

~~~text
R/design.R sha256_match=True bytes_match=True
R/utils.R sha256_match=True bytes_match=True
R/plan.R sha256_match=True bytes_match=True
inst/templates/validation_report.Rmd sha256_match=True bytes_match=True
inst/validation/m1d/findings.R sha256_match=True bytes_match=True
~~~

Die direkte SHA-256 der bestehenden ordinalen Replikatdatei ergab:

~~~text
03e64d7f6188fb81f85e94cc3c8548753cd1bd5748e3bbf69dfd97ad7541b5f4
~~~

Das ist ein gelesener Provenienzstand, kein neues Golden und keine
hart zu hinterlegende Referenzzahl. Die Backlog-Inventur ergab tatsächlich
108 nicht gestrichene und 55 gestrichene Befunde. Vor dem Schreiben dieses
Plans wurden außerdem SHA-256-Werte von 117 gelesenen Bestandsdateien im
Sitzungsspeicher gehalten, darunter alle M4q-Abnahmetests, die acht
Volllauf-Dateien und der bestehende Unit-Testbestand.

Abschließender Dokumenten-/Unverändertheitscheck: `python3 -` mit einem
Heredoc über pathlib, hashlib, json und re; geprüft wurden die sechs
Schemaabschnitte, Kriterien-/Testverweise, ACC-Einträge, die Backlog-ID-Mengen
ohne Duplikate, die geplante R-Dateiliste, geschlossene Markdown-Codeblöcke
und die 117 gespeicherten Eingabe-Prüfsummen. Exitstatus 0, tatsächlicher Output:

~~~text
Pflichtabschnitte: 6/6, Reihenfolge korrekt
Kriterien: 7/7; Abnahmetestdateien referenziert: 7/7
ACC-Eintraege: 11/11
Backlog: 108/108 nicht gestrichene Befunde, keine Duplikate
Fehlende Backlog-IDs: []
Zusaetzliche Backlog-IDs: []
Geplante R-Dateien: R/design.R, R/utils.R, R/plan.R
Unveraenderte Bestandsdateien: 117/117
Geaenderte Bestandsdateien: []
Neue Handoff-Datei: PLAN.md
Markdown-Codebloecke: geschlossen
~~~
