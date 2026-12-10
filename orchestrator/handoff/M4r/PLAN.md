# M4r — PLAN, Runde 1

Stand: 10.12.2026. Rolle: Builder. Grundlage: `AGENTS.md`,
`IMPLEMENTATION-RULES.md`, `contracts/PROTOCOLS.md`, `PROGRESS.md`,
`BACKLOG.md`, `orchestrator/handoff/SCHEMA.md`, `orchestrator/LESSONS.md`,
`orchestrator/handoff/M4r/CRITERIA.json`, die fünf M4r-Abnahmetestdateien
einschließlich `setup-m4r.R`, `docs/05-ausbau-stufe1-2.md` §M4r sowie
ADR-052, ADR-060, ADR-061, ADR-063, ADR-064 und ADR-065 für die berührten
Verträge und Backlog-Zuordnungen. Der Prüfstandard aus `docs/01` §2 und
der API-Vertrag aus §4 gelten weiter.

## Ziel

M4r erfüllt K-M4r-1 bis K-M4r-5: explizite Skalen ohne fehlende oder
mehrfache Einträge, belastbarer Achsenabschnitt und t-Wert bei Unterlauf
der Steigung, feste Folge der Biasbedingungen, vollständiger R²-Hinweis
bei zwei konstanten Zielwerten und korrekter HTML-Fließtext in Abschnitt 2
des Berichts. Hinzu kommen die ausdrücklich zugeordneten Dokumentations-
und Testaufgaben aus BL-134, BL-152, BL-165 und BL-166.

Vergleichsstand ist `done/M4q`, Commit
`c6cdb54aad866d0e7764dcb76a450b23c4ef96ae`, nach ANK-37. Die beiden dort
verankerten Arbeitsbaumdateien stimmen bei der Planaufnahme nach Größe
und SHA-256 mit dem Anker überein. „Wie nach M4q“ bedeutet `identical()`
für Ergebnisse sowie gleiche Warnungen und Meldungen in gleicher Folge,
mit genau den Ausnahmen aus §M4r Nr. 2.7, Nr. 3.4 und den ausdrücklich
verlangten Änderungen. Scheitert bereits der alte Aufruf, genügt weiterhin
ein Fehler; sein Wortlaut wird dabei nicht zum neuen Vertrag.

Dieser PLAN-Auftrag erzeugt ausschließlich diese Datei. Die folgenden
Produktänderungen und Testläufe sind für die spätere BUILD-Phase geplant.
Der Builder führt keine Git-Kommandos aus und erzeugt kein Verdict.

## Dateien

| Datei | Geplanter Eingriff in BUILD und Bezug |
| --- | --- |
| `R/agreement.R` | Einzige geänderte Datei unter `R/`: lokaler `levels`-Guard, Sortierung der Bedingungsgruppen vor ihrer Auswertung, skalierte Berechnung von `intercept`/`t_intercept`, Unterlaufmeldung, Zusatz im Zweig mit zwei Beobachtungen; roxygen zu beiden öffentlichen Funktionen. K-M4r-1 bis K-M4r-4, BL-132, BL-133, BL-152. |
| `man/msa_agreement.Rd`, `man/msa_bias.Rd` | Aus den geänderten roxygen-Blöcken erzeugen; keine unabhängigen Handkorrekturen. |
| `inst/templates/validation_report.Rmd` | Ausschließlich Chunk `counts`: `results='asis'` und explizites Drucken der Tabelle. K-M4r-5, BL-164. |
| `vignettes/validation.Rmd` | Ausschließlich die beiden Textkorrekturen im Absatz zur Delta-Methode: Verlag und „point to this method“. BL-165 Nr. 3, BL-166 Nr. 3. |
| `NEWS.md` | Je ein englischer Eintrag für die fünf Verhaltensänderungen, einschließlich sofortiger Skalenprüfung und bisheriger Reihenfolge seit v0.2.0. |
| `tests/testthat/test-agreement-m4r.R` (neu) | Skalenprüfung, zulässige Skalen, Fehlerpriorität und nicht gekreuzte Alpha-Einheiten; ergänzende Randfälle aus BL-134. |
| `tests/testthat/test-bias-m4r.R` (neu) | Beide Regressionen im Unterlauf, unabhängige Gegenrechnungen, Bedingungsfolge und Permutationen, Meldungen bei zwei Beobachtungen sowie die vier BL-134-Testpflichten, soweit sie Bias betreffen. |
| `tests/testthat/test-report-m4r.R` (neu) | Semantik des gerenderten Abschnitts 2 mit und ohne `runs`. |
| `tests/testthat/test-agreement-m3a.R`, `tests/testthat/test-bias-linearity.R` | Eigene Fehlertext-Momentaufnahmen als eigenen Ausgabe-/Formatvertrag kennzeichnen. Bestehende fachliche Erwartungen und numerische Randprüfungen erhalten. BL-134 Nr. 1. |
| `tests/testthat/test-report-m4q.R` | Die tatsächliche Metadatenzelle „not reported“ prüfen. BL-165 Nr. 2. |
| `PROGRESS.md` | Erst in BUILD: ausgeführte Befehle, echter Output, Befunde und noch offene Zuständigkeiten dokumentieren. |

Es entstehen keine weiteren R-Dateien, Exporte, Imports, Anker oder
Golden-Daten. `DESCRIPTION`, `NAMESPACE`, Abnahmetests, Simulationstests,
QA-Dateien, Specs und Harness-Konfiguration bleiben außerhalb des
Builder-Eingriffs. Die Entwicklungsversion bleibt 0.2.0.9000; Release,
Versionsanhebung und Veröffentlichung gehören zum Betreiberauftrag.
Weitere Handoffs werden nur im jeweils zugewiesenen Phasenauftrag
geschrieben. Dieser PLAN ändert auch `PROGRESS.md` und `BACKLOG.md` nicht.

## Schnittstellen

### K-M4r-1: Prüfung von `levels`

Die Signatur bleibt
`msa_agreement(runs, levels = NULL, reference = NULL, weights = c("unweighted", "linear", "quadratic"), fleiss = FALSE)`.
Der Guard steht nach den bisherigen Prüfungen von `weights`, `fleiss`
und den Pflichtspalten von `runs`, vor dem Lesen der Referenz. Er prüft
bei einem übergebenen, nicht `NULL` gesetzten `levels` ausschließlich eine
lokale Darstellung mit `as.character()`. Das originale Objekt wird für
die bisherige Rechnung und Rückgabe erhalten; insbesondere werden
Faktoren, Zahlen, Ganzzahlen und die Skalenfolge nicht pauschal ersetzt.
Die abgeleitete Skala bei `NULL` bleibt unverändert.

Fehlende Einträge und mehrfache Textwerte führen zu einem englischen
Fehler, der `levels` nennt, mit `call. = FALSE`. Jeder mehrfach vorkommende
nicht fehlende Text steht genau einmal mit `encodeString(quote = '"')`
in der Meldung. Vor diesem Fehler entstehen weder Warnungen noch
Meldungen. Eine verwendete fehlende Faktorstufe zählt als fehlender
Eintrag; eine unbenutzte fehlende Stufe nicht. Eine einzelne leere
Zeichenkette bleibt gültig, mehrfache leere Zeichenketten nicht. Auch
numerische Werte, deren Textdarstellungen zusammenfallen, sind Duplikate.
Der Guard führt keine zusätzliche Typ- oder Längenbeschränkung ein.

Die leere Skala und nicht fehlende einelementige Skalen behalten ihr
bisheriges Verhalten. Für die ausschließlich fehlende einelementige
Skala liegt ACC-3 vor; der Entscheidungsvorschlag und beide widersprechenden
Spec-Stellen stehen unter P-M4r-01. Die Hilfe beschreibt die sofortige
Eingabeprüfung ohne Übergangswarnung. ANK-02 bleibt unverändert.

### K-M4r-2: skalierter Achsenabschnitt in beiden Regressionen

Die Signatur bleibt `msa_bias(runs, reference, level = 0.95)`. Die
gemeinsame interne Funktion `msa_bias_regression()` berechnet weiterhin
die Handbuchregression aus allen gültigen Einzelabweichungen und die
ungewichtete Regression aus den Item-Mittelwerten. Ergebnisse, Klassen,
Feldnamen, Freiheitsgrade, Band und Verdikt behalten ihre Verträge.

Die Steigung wird wie bisher aus dem zentrierten, skalierten Koeffizienten
`b` zurückgerechnet, einschließlich des vorhandenen zweiten Rechenwegs.
Bei `b != 0` wird der Achsenabschnitt aus diesem Koeffizienten berechnet,
bevor die Rundung einer Steigung in Originaleinheiten Information verliert:
`yc$mean - yc$scale * (b * (xc$mean / xc$scale))`. Der algebraisch
äquivalente skalierte Ausdruck
`yc$scale * (yc$mean / yc$scale - b * (xc$mean / xc$scale))`
bleibt als Rechenweg gegen Zwischenüberlauf verfügbar. Der t-Wert nutzt
den skalierten Achsenabschnitt und den bestehenden skalierten Standardfehler,
nicht eine bereits zu null oder auf wenige Bits gerundete Steigung.
Die vorhandene Prüfung auf endliche Koeffizienten bleibt erhalten.

Bei exakt `b == 0` bleibt der bisherige Koeffizientenpfad erhalten, damit
auch der Fall winziger Referenzen und sehr großer Abweichungen nach
§M4r Nr. 2.8 identische Koeffizienten behält. Die bestehenden Zentrierungs-
und noLD-Schutzfunktionen werden nicht neu formuliert. Die Änderung
erfasst alle Zweige mit ausgegebenen Koeffizienten, einschließlich
fehlender Restfreiheitsgrade und verschwindender Reststreuung. Dort
bleibt `t_intercept` wie bisher `NA`.

Genau wenn die endgültig ausgegebene Steigung null und `b` ungleich null
ist, entsteht eine englische `message()` mit dem Regressionsetikett und
dem Wort `slope`; derselbe Satz wird in `linearity_note` aufgenommen.
Ein nicht nuller subnormaler Wert und eine tatsächlich horizontale
Regression erzeugen diese Meldung nicht. Es wird keine neue numerische
Schwelle eingeführt. Hinweise werden gesammelt: Der Unterlaufhinweis
darf durch den späteren Zweig für zwei Beobachtungen oder verschwindende
Reststreuung nicht überschrieben werden.

Sollwerte werden in Tests auf skalierten Daten unabhängig durch
geschlossene einfache lineare Regression und `stats::lm()` berechnet.
`stats::lm()` wird kein neuer Rechenweg im Produkt. Für den Referenzfall
aus §M4r Nr. 2.2 gelten `intercept / 1e-200 = 0.7` und
`t_intercept = sqrt(14/3)`; diese Werte werden im Test hergeleitet und
nicht im Produkt erkannt oder hart zurückgegeben. Bei Referenz null
werden Achsenabschnitt und Bandwert zusätzlich gegeneinander geprüft.
Die zulässigen Abweichungen stammen ausschließlich aus ANK-TOL.

### K-M4r-3: Folge der beobachteten Bedingungen

Die vorhandene kollisionsfreie Gruppierung bleibt erhalten. Nur die
Liste der Bedingungsgruppen in `msa_bias()` wird vor `lapply()` und
`msa_bias_interval()` geordnet. Aus je einer repräsentativen Zeile
werden die ursprünglichen, typisierten Kennungsspalten benutzt:
aufsteigend `model_id`, darin aufsteigend `prompt_id`, fehlende Kennungen
je Spalte zuletzt. Zeichen folgen der Sitzungs-Locale, Zahlen ihrer
numerischen Ordnung, Faktoren ihrer Stufenfolge.

Es bleiben genau die beobachteten Gruppen, einschließlich fehlender
Kennungen und Gruppen ohne gültiges Paar. Die Eingabezeilen und die
Zeilen innerhalb jeder Gruppe werden nicht umsortiert. Der gemeinsam
genutzte Helfer `msa_agreement_groups()`, die Alpha-Einheiten und die
Item-Gruppen der zweiten Regression werden nicht geändert. So bleiben
die Rechnung je Bedingung, Kennungstypen und Zählungen erhalten, und
die Bedingungsmeldungen entstehen bereits in der verlangten Folge.
Ein bloßes Sortieren der fertigen Tabelle würde die Meldungsfolge nicht
erfüllen und ist daher kein Umsetzungsschritt.

`print.msa_bias()` und Abschnitt 5 des Berichts übernehmen schon die
gespeicherte Folge und brauchen keinen eigenen Eingriff. Nach beliebiger
Permutation sind Kennungen und Zählungen exakt gleich. Die übrigen
Spalten werden nur bei erhaltener Reihenfolge innerhalb jeder Bedingung
mit `identical()` verglichen, sonst an Daten der Größenordnung 1 mit
ANK-TOL.arithmetic. Der Vergleich zu M4q erfolgt nach Schlüsselabgleich
pro Zeile exakt; andere Felder dürfen sich nur gemäß Nr. 2 und Nr. 4 ändern.

### K-M4r-4: zwei Beobachtungen mit konstanten Zielwerten

Die bestehende Konstanzdefinition bleibt unverändert:
Standardfehler null oder strikt kleiner als
`10 * .Machine$double.eps * abs(mean)`. Im Zweig `n == 2L` wird bei
Konstanz unmittelbar an den bisherigen Satz
„has no residual degrees of freedom; inference and the confidence band
are undefined.“ der Satz
„R-squared is undefined for numerically constant targets.“ angefügt.
Beide stehen in derselben Meldung mit dem bisherigen Regressionsetikett
und in derselben Folge in `linearity_note`.

Die Prüfung erfolgt für jede Regression auf ihren jeweiligen Zielwerten.
Mehrere Einzelwerte bei zwei Items können deshalb nur den Zweig der
Item-Mittelwerte betreffen. `r_squared` bleibt `NA`; bei nicht konstanten
Zielwerten bleiben Wortlaut und Folge der bisherigen Meldungen und des
Hinweises erhalten. Der bestehende Zweig für drei und mehr Beobachtungen
erhält keinen zusätzlichen R²-Satz.

### K-M4r-5 und begleitende Dokumentation

Im Chunk `counts` werden Text und Tabelle mit `results='asis'`
ausgegeben; die Tabelle wird mit `print(knitr::kable(...))` gedruckt.
Ohne `runs` erscheint „Not assessed in this validation.“ einmal als
kursiver Absatz wie in Abschnitt 4. Mit `runs` erscheinen die Werte von
`msa_counts()` mit der bisherigen Beschriftung
„Planned and valid responses per prompt variant and model.“.
`counts-note` und seine Sätze bleiben unverändert.

Die Hilfe zu `msa_bias()` benennt zusätzlich die belegte Überdeckung
des Biasintervalls nur bei unabhängigen Abweichungen und zu schmale
Intervalle bei korrelierten Wiederholungen eines Items (BL-152), die
Bedingungsfolge und beide neuen Hinweise. Die Hilfe zu `msa_agreement()`
und der Bericht behalten den Namen `acmg_modal()` nach ADR-052 Nr. 16.4.
Die fünf NEWS-Einträge werden den fünf Kriterien zugeordnet. In der
Vignette stehen künftig „Cambridge University Press“ hinter dem Buchtitel
und „point to this method“ statt „discuss this method“; daraus folgt
keine Behauptung, Kapitel 3 am Buch geprüft zu haben.

## Reihenfolge

1. PLAN-REVIEW auswerten; P-M4r-01/ACC-3 und das noch ausstehende Reviewer-ADR zu ACC-1 behandeln. Der Reviewer legt Anker-ADR und gegebenenfalls die Entscheidung zum Einzelfall vor `plan/M4r` vor. Ein späterer PLAN-UPDATE beantwortet jede Einwand-ID nach dem Schema. Dieser Schritt startet noch keinen BUILD.
2. Zu Beginn des autorisierten BUILD die unveränderten Vergleichsdateien anhand von ANK-37 in einem temporären Verzeichnis sichern. Nur nach bestätigtem Hash für lokale Differenzproben verwenden; andere Dateien unter `R/` bleiben unverändert. Kein Zugriff über Git-Kommandos.
3. Die gezielten Unit-Regressionen und die vier Pflichtfälle aus BL-134 hinzufügen; eigene Fehlertextverträge kennzeichnen. Danach den `levels`-Guard und die lokale Bedingungsordnung umsetzen und jeweils gegen den bisherigen Stand prüfen.
4. Achsenabschnitt und t-Wert im gemeinsamen Regressionshelfer korrigieren, Hinweise verlustfrei sammeln und den Zusatz bei zwei konstanten Zielwerten ergänzen. Das gesamte numerische Fallgitter prüfen, nicht nur den ursprünglichen Unterlauffall (LESSONS).
5. Chunk `counts` korrigieren, HTML mit und ohne `runs` prüfen und den vorhandenen Metadaten-Zellentest schärfen. Dazu wird weder `R/report.R` noch `R/report-data.R` geändert.
6. Roxygen, die zwei Rd-Dateien, NEWS und die zwei Vignettenstellen aktualisieren. Roxygen in einer temporären Paketkopie mit dem Rd-Roclet ausführen und nur die beiden vorgesehenen Rd-Dateien übernehmen; keine beiläufige Änderung von `RoxygenNote`, `NAMESPACE` oder anderer Hilfe.
7. Nach den gezielten Tests den Unit-Satz und die unten genannten Regressionen ausführen, danach die Paketprüfung mit und ohne Suggests. Wiederholungen nur bei Änderungen, Fehlern oder noch offenen Befunden. Echte Ergebnisse samt Exit-Status in BUILD/PROGRESS dokumentieren; lokale Diagnose und deterministisches Gate-Urteil unterscheiden.
8. Der Orchestrator prüft das Territorium und committet die Phase. QA bearbeitet ihre eigenen Tests; der volle Mutationslauf erfolgt einmal pro Runde nach QA. Reviewer-Abnahme, Mitlesen von BL-167, die Drei-OS-Prüfung nach DONE und die Release-Bedingungen bleiben bei den jeweils zuständigen Rollen.

### Behandlung jedes nicht gestrichenen Backlog-Eintrags

Inventar am 10.12.2026: 168 nummerierte Einträge, 106 mit nicht
gestrichenem Befund und 62 mit gestrichenem Befund. Die Tabelle behandelt
vorsorglich alle 106, auch wenn ein Text bereits einen historischen
Teilabschluss nennt. „Erhalten“ ist keine erneute Abnahmebehauptung.
Die 62 gestrichenen Befunde werden nicht wieder geöffnet; verbleibende
Quellenarbeit zu BL-147 ist ausdrücklich unter BL-166 erfasst.
Formale Schließungen und neue Backlog-Einträge schreibt der Reviewer
bzw. die dafür zuständige Rolle.

| ID | Behandlung in M4r oder begründete Vertagung |
| --- | --- |
| BL-01 | Terminplanung bleibt beim Betreiber/AP1; die historische Frist verkürzt keine aktuellen Kriterien. M3 ist inzwischen abgenommen. |
| BL-02 | Neuheitsabgrenzung bei Autoren/Betreiber vor Publikation fortführen; M4r trifft keine neue wissenschaftliche Neuheitsbehauptung. |
| BL-03 | Vorhandenen two_level-Befund und seine Grenzen erhalten; neue Schätzer oder Studien gehören zur ordinalen Forschung/AP5, außerhalb dieses Dateischnitts. |
| BL-04 | Berichte über Bootstrap-/ndc-Überdeckung erhalten; weitere Coverage-Forschung bleibt AP5, da M4r weder Bootstrap noch Vollläufe ändert. |
| BL-05 | AP1-Auswertung nach prior_differs und Memorisierungsvorbehalt bleiben verbindlich; Daten und Auswertung werden hier nicht geändert. |
| BL-06 | Modellzugang, Umleitungsprüfung und Harness-Schutz bleiben Betreiberaufgaben; kein Eingriff in Rollen oder Sicherheitsmodi. |
| BL-07 | Erledigte Routing-Korrekturen erhalten; Anbieter-Stichproben und Wiederholungstage bleiben Aufgaben der Live-Erhebung AP1 beim Betreiber. |
| BL-08 | Datenschutzvereinbarung bleibt Voraussetzung für AP7-Partnerdaten; M4r verarbeitet keine solchen Daten. |
| BL-09 | Dauerregel beachten: keine geschützten Rohquellen ins Repo; Quellen-, Anker- und Kurzzitatprüfung bleiben beim Reviewer/Betreiber. |
| BL-10 | Publikationsentscheidung bleibt bei Autoren/Betreiber; Paketkorrekturen ersetzen keinen Preprint-Go/No-Go. |
| BL-11 | Kosten-/Dashboard-Abgleich bleibt Betreiberaufgabe; historische Token- und Laufwerte sind keine Messwerte dieser Phase. |
| BL-12 | Laut Bestand am 04.11. abgeschlossene Klasse-B-Vollläufe erhalten; M4r erfordert keinen neuen Volllauf. |
| BL-13 | Laufzeit durch engen Dateischnitt und kleine neue Tests begrenzen; reale Dauer misst der Orchestrator. Der volle Mutationslauf folgt einmal nach QA, ohne gelockerte Grenze. |
| BL-14 | Unabhängige Belege und bestehende Regressionen erhalten; die neuen numerischen Fälle bekommen geschlossene Rechnung und stats::lm als zwei Belege. |
| BL-15 | Implementierten Fleiss-Punktschätzer erhalten. Der offene externe Dokumentabgleich bleibt Betreiberaufgabe ohne Meilenstein; kein Standardfehler in 0.3.0 (ADR-065 Nr. 7). |
| BL-17 | Vor v0.3.0 führt der Betreiber drei Live-Aufrufe über ellmer::chat_openrouter mit Modell/Anbieter aus llama.json/ANK-94 ohne Anbieterwechsel aus; externes Protokoll, kein Fixture. M4r führt keine Live-Aufrufe aus. |
| BL-20 | Bestehende clmm-Gegenrechnung mit msa-Formel erhalten; kein Engine-/Fit-Eingriff in M4r. |
| BL-21 | Geschachtelten NIST-Ankerkandidaten dem nächsten entsprechenden Quellen-/Kriterienauftrag von Reviewer/Betreiber vorbehalten; kein M4r-Kriterium fordert ihn. |
| BL-22 | AIAG-Reproduktion ohne Interaktion und dokumentierte Abweichung erhalten; keine Änderung von Fit oder Pooling. |
| BL-23 | NIST-Grenzen bleiben dokumentiert; Verbesserungen bei großen Offsets benötigen einen eigenen Auftrag für R/fit.R. |
| BL-25 | Ankerintegrität einhalten; ANK-37 und ANK-96 sind gemäß ACC-1 erhoben, das zugehörige ADR liegt beim Reviewer vor plan/M4r. Kein Builder-Ankernachtrag. |
| BL-28 | API-Schlüssel und Guthaben bleiben beim Betreiber vor der Erhebung; kein Schlüsselzugriff für diesen Auftrag. |
| BL-29 | Export-/Nennungsrecht bei Infevers bleibt Betreiberklärung; keine Referenzklasse je INSAID-Variante veröffentlichen und keine neuen Variantendaten in M4r. |
| BL-30 | Pages/About/Release-/Zenodo-Veröffentlichung bleibt Betreiber/AP2; keine Veröffentlichung in dieser Phase. |
| BL-31 | Git-Identität und Phasen-Commits bleiben beim Orchestrator/Betreiber; keine Git-Kommandos durch den Builder. |
| BL-33 | CLI-/Sandbox-Voraussetzungen bleiben Betreiberprüfung; keine Freigabe- oder Umgehungsmodi als Produktkorrektur. |
| BL-34 | Betreiber-Erreichbarkeit bleibt Betriebsvoraussetzung; echte Spec-Widersprüche folgen dem Eskalationsprotokoll und dessen Human-Touchpoint. |
| BL-35 | Benachrichtigungs- und Templatepflege bleiben beim Betreiber; außerhalb des Produktauftrags. |
| BL-36 | WSL-/Dateisystem-Laufzeit bleibt Infrastrukturaufgabe; temporäre Paketkopien außerhalb des Arbeitsbaums vermeiden unnötige I/O ohne Harness-Umbau. |
| BL-37 | Kostenerfassung im Dashboard bleibt Betreiber-/Templatearbeit; kein M4r-Produktkriterium. |
| BL-38 | Laut Bestand in Template v1.1.1 erledigten Teil erhalten; keine erneute Harness-Änderung. |
| BL-39 | Noch fehlende Quellen beschafft der Betreiber für die jeweiligen Fachmeilensteine; keine Referenzzahlen aus Modellgedächtnis ergänzen. |
| BL-40 | Vorhandene Konkordanzanker und Belege erhalten; ergänzende Sirohi-/Landis-Quellen bleiben beim nächsten entsprechenden Quellenauftrag. M4r braucht keine neuen empirischen Kennzahlanker. |
| BL-41 | Landis-Koch-Quelle bleibt Beschaffungs-/Prüfaufgabe von Betreiber/Reviewer; Kategorien und Schwellen werden hier nicht geändert. |
| BL-42 | Geschützte Datenblätter liefert der Betreiber, Abgleich am Original durch Reviewer; fehlende Pflichtdaten sind [INFRA], kein Anlass für erfundene Fixtures oder Skips. |
| BL-43 | Preise und Modellverfügbarkeit prüft der Betreiber vor der nächsten Live-Erhebung aktuell; M4r ruft kein Modell-API auf. |
| BL-45 | Synchronisation des externen Projektdokuments bleibt beim Betreiber, außerhalb des Builder-Territoriums. |
| BL-46 | Offline-Neubau der vier Vignetten gehört zur Paketprüfung; keine neuen Vollläufe beim Rendern und keine Laufzeitverkürzung durch Entfernen von Inhalten. |
| BL-47 | VariantBench-Zitier-/Autorenanforderung bleibt beim Publikationsauftrag; M4r übernimmt keine neuen Fremddaten. |
| BL-48 | Gate-Kriterien-Zuordnung bleibt Reviewer/Betreiber; vorhandene Gates und Kriterien werden nicht umgeschrieben. |
| BL-49 | Numerische Toleranzen und Gegenrechnungen erhalten; kein Optimierer-/Fit-Eingriff aus diesem Agreement-Auftrag ableiten. |
| BL-51 | acmg-Funktionen bleiben intern, Exportentscheidung nach AP1 per ADR. acmg_modal bleibt ausdrücklich in Hilfe und Bericht stehen. |
| BL-52 | Laut Bestand erledigte AP1-Endauswertung erhalten; Stores nach ADR-060 Nr. 3 bleiben unangetastet. |
| BL-55 | Kein Betreibereingriff zwischen Modellphase und Gates; verbleibende Archiv-/Rollback-Templatepflege bleibt beim Betreiber. |
| BL-57 | API-Präfixvertrag und ANK-02 erhalten und prüfen; keine Snapshot-Anpassung für die Eingabeprüfung oder neue Hinweise. |
| BL-64 | Kopplung der Pilotquantile beim nächsten AP1-/R/acmg-Auftrag behandeln; R/acmg.R liegt außerhalb von M4r. |
| BL-68 | Unzutreffenden Store-Text beim nächsten AP1-/R/acmg-Eingriff korrigieren; kein Anlass für einen zusätzlichen vollständigen Mutationsscope. |
| BL-71 | Daten-/Memorisierungsprovenienz bleibt AP1-/Betreiberaufgabe mit ADR bei Golden-Änderung; keine solche Datenänderung in M4r. |
| BL-72 | Erledigte Pfad-/Toleranzbehandlung erhalten; vorhandenen Ankerleser verwenden, keine Golden-Neuerzeugung oder neue Toleranz. |
| BL-73 | Pilotkostenbeschreibung/-abrechnung mit dem nächsten AP1-/R/acmg-Auftrag behandeln; außerhalb des M4r-Schnitts. |
| BL-74 | Reale API-Dauer und Parallelisierungsplanung gehören zur Erhebung beim Betreiber; M4r erzeugt keine API-Last. |
| BL-75 | Warte-/Netzzeiten in AP1-Latenzen beim AP1-Bericht behandeln; keine Änderung von Laufzeitmetadaten in M4r. |
| BL-77 | Handoff-Zitate wörtlich mit Fundstelle führen; verbleibende QA-Promptpflege bleibt Betreiberaufgabe. |
| BL-79 | Mutationsberichte archiviert der Orchestrator/Betreiber; der Builder überschreibt keine Gate-Logs. |
| BL-80 | Verbleibende Korrektur der NIST-Spec liegt bei Betreiber/Reviewer; keine Änderung von Spec oder Fit-Testwerten in M4r. |
| BL-81 | In PROGRESS M1b belegte benannte Fehler bei fehlenden Gruppen erhalten; formale Backlog-Schließung beim Reviewer, kein neuer Fit-Eingriff. |
| BL-84 | Offene Fit-Mutanten im nächsten R/fit-Auftrag behandeln; keine alten Ausnahmen auf M4r übertragen. |
| BL-85 | Nur bei aktuellem Bedarf einen äquivalenten Mutanten einzeln begründen und dem Reviewer vorlegen; Harness-Schlüsselpflege bleibt Betreiberarbeit. |
| BL-86 | Socket-/mirai-/Zeitprobleme nur bei tatsächlichem Wiederauftreten mit echtem Output als [INFRA] melden; kein Scheinfix im Produkt. |
| BL-87 | Sehr hohe Wiederholbarkeit im nächsten Fit-/Recovery-Auftrag systematisch untersuchen; M4r ändert R/fit.R nicht. |
| BL-89 | In ADR-039 bzw. Bestand erledigte Plattformkorrekturen erhalten; ohne neuen Befund keine erneute Bearbeitung. |
| BL-91 | Zusätzliche latente Invarianzbelege/Anker gehören zum nächsten Statistikkern-Auftrag des Reviewers; außerhalb M4r. |
| BL-93 | Veraltete lme4-Helfer in Abnahmetests wartet der Reviewer; der Builder ändert diese Tests nicht. |
| BL-100 | Weitergabe numerischer Identifizierbarkeitsfälle im nächsten R/fit-Auftrag behandeln; kein geänderter Fit-Vertrag in M4r. |
| BL-101 | Hinweis zu Stufen mit Gewicht null erhalten; Änderung der Termauswahl braucht wegen der Engine-Daten einen eigenen R/fit-Vertrag (ADR-033 Nr. 7). |
| BL-102 | In M4p erledigten GRR-Teil erhalten; verbleibende Fit-Teile beim nächsten Eingriff in R/fit.R. |
| BL-105 | Geschützte Pflichtinputs sind Infrastrukturvorbereitung des Betreibers; fehlende Daten benannt melden, keine Testabschwächung oder Schein-Rework-Runde. |
| BL-106 | Territoriums-/Diff-Basis zwischen Phasen-Commits bleibt Orchestratoraufgabe; keine Zustandskorrektur durch Builder. |
| BL-107 | Verbleibende Absicherung leerer Mutationsscopes bleibt Templatearbeit; bestehende Konfiguration, Wiederverwendung und Schwellen erhalten. |
| BL-108 | Fit-Konvergenzschwellen gehören zu einem R/fit-Auftrag mit Ankerbeleg; M4r führt keine neuen numerischen Grenzwerte ein. |
| BL-109 | Hinweis zur latenten Skala erhalten; offene AP1-Interaktionssensitivität bleibt Betreiber-Auswertung. |
| BL-110 | CSV-Bootstrap-Härtung ausdrücklich M4g nach ADR-061 Nr. 11; kein Bootstrap-Dateieingriff in M4r. |
| BL-115 | Localeabhängigen Bootstrap-Implementierungshash in M4g behandeln (ADR-061 Nr. 11); historische Provenienzdateien jetzt nicht neu schreiben. |
| BL-116 | Erledigte Windows-/Umgebungsprüfungen erhalten; neue Tests vermeiden OS-abhängige Pfad- und Locale-Erwartungen. |
| BL-117 | Replikat-/Schemahärtung ausdrücklich M4v nach ADR-061 Nr. 11; kein Eingriff in findings.R oder neuer Kennzahlenvertrag in M4r. |
| BL-119 | Salienz-/Labelentscheidung vor Publikation bleibt beim Betreiber; keine neue Klassifikation oder Golden-Änderung. |
| BL-121 | Geforderte pkgdown-URL steht in DESCRIPTION; verbleibende Veröffentlichungsprüfung und Schließung beim Betreiber/Reviewer. Keine Metadatenänderung in M4r. |
| BL-122 | Historischen externen Mutationsnachweis erhalten; er ersetzt keinen Gate-Lauf für die aktuelle Dateimenge. |
| BL-124 | Laplace-Verzerrung bei hoher Item-Varianz im nächsten Fit-/Recovery-Auftrag untersuchen; keine neue Schätzmethode in M4r. |
| BL-125 | Alle N - 1 PB-Kontraste bis zur Robustheitsprojektierung vertagen; Vorschlag M7a, endgültige Zuordnung beim Betreiber. AP1-Sensitivität bleibt gesondert ausgewiesen. |
| BL-126 | Kalibrierte Lenth-Grenzen bis zur Robustheitsprojektierung vertagen; Vorschlag M7a, Festlegung beim Betreiber. Keine Schwellenänderung in M4r. |
| BL-127 | Verbindlich M7a nach ADR-063 Nr. 8; Robustheitscode bleibt außerhalb M4r. |
| BL-128 | Verbleibende Robustheits-/Plot-Testlücken und einzelne Äquivalenzfragen verbindlich M7a nach ADR-063 Nr. 8. |
| BL-129 | Achsengrenzen, Beschriftung und Linienlegende des Half-Normal-Plots verbindlich M7a nach ADR-063 Nr. 8. |
| BL-130 | Robustheitsskalen-Darstellung verbindlich M7a; auch der jetzige Eingriff in die Vorlage zieht diesen Befund nicht vor. |
| BL-132 | In M4r beheben: Nr. 2 über K-M4r-1, Nr. 1 über K-M4r-2 einschließlich subnormaler Steigungen. Der Rückfall auf M4e/M5a greift nur bei entsprechender Betreiberentscheidung über einen nicht abgeschlossenen M4r. |
| BL-133 | In M4r beheben: Bedingungsfolge mit K-M4r-3 und vollständigen Hinweis bei zwei konstanten Zielen mit K-M4r-4; Permutationsvergleich genau nach Nr. 3.2. |
| BL-134 | In M4r Nr. 1 kennzeichnen, Nr. 2 durch die vier unten konkretisierten Pflichtfälle belegen und weitere Stellen soweit durch Tests ohne Produktänderung schließen. Nr. 3 hat keinen Auftrag; einzelne Äquivalenzanträge nur bei aktuellem Gate-Bedarf. Sonstige Überlebende bleiben gemäß ADR-035 Nr. 1 nonblocking. |
| BL-136 | Bekannten irr-0.85-Orakelfehler berücksichtigen: bei vollständigen Daten mit mehr als zwei Bewertern unabhängige Paarzählung oder leere zusätzliche Bewerterzeile. Kein Produktabgleich gegen das bekannte falsche Orakelergebnis. |
| BL-138 | Drei-OS-Prüfung vor dem Start und nach DONE bleibt Betreiberbedingung; lokale Linux-Proben ersetzen sie nicht. Nr. 3.2 schützt ausdrücklich vor unbegründetem identical() bei geänderter Summationsfolge ohne long double. |
| BL-139 | In M4q dokumentierte CSV-Resume-Grenze erhalten; Codekorrektur verbindlich M4c nach ADR-063 Nr. 2. |
| BL-140 | In M4q erledigte Nr. 2 erhalten; Nr. 1 in report-data und Nr. 3 in backends bleiben M4c nach ADR-063 Nr. 8. Der Metadaten-Zellentest ändert keinen dieser Produktverträge. |
| BL-142 | In M4p erledigte Parser-/hash_object-Teile erhalten; verbleibende run/report-data/backends-Stellen mit deren M4c-Eingriff, doppelte Konstanten aus Nr. 3 ausdrücklich M4g. |
| BL-143 | Parser-Vektoreingaben ausdrücklich M4b; Wechsel der Vorgaben erst 0.4.0. Keine Parseränderung in M4r. |
| BL-149 | Bestehende Plattformkorrekturen erhalten; genaueres Austauschformat für Planungsdaten beim nächsten entsprechenden Auftrag mit eigenem ADR. Keine Ergebnisdatei neu erzeugen. |
| BL-150 | Deutsche AP1-/acmg_pb-Zweigarbeit bleibt eigenständiger Betreiber-/AP1-Auftrag; kein Branch-/Merge-Eingriff durch Builder. |
| BL-151 | Runner-/apt-/CI-Wartung bleibt beim Betreiber; Abhängigkeiten kommen aus dem deps-Gate, keine Installation oder Toolchainänderung durch Builder. |
| BL-152 | In M4r unter Details von msa_bias die Unabhängigkeitsvoraussetzung und zu schmale Intervalle bei korrelierten Wiederholungen ergänzen; roxygen und Rd gemeinsam. |
| BL-157 | Betreiber führt vor v0.3.0 R CMD check --as-cran mit Handbuch aus; ein lokaler Lauf ohne Handbuch ersetzt die Release-Bedingung nicht. |
| BL-158 | In M4q erledigten design-Teil erhalten; parse-Teil M4b, report-Teil M4g nach ADR-063 Nr. 8. |
| BL-163 | prompt_hash-Dokumentation von msa_run in M4c gemeinsam mit BL-139 und dem parse_choice(lv)-Beispiel; außerhalb R/agreement.R. |
| BL-164 | In M4r mit K-M4r-5 beheben: kursiver Absatz ohne runs, unveränderte Tabelle/Beschriftung mit runs und Nachweis am gerenderten HTML. |
| BL-165 | Nr. 2 Metadatenzelle und Nr. 3 Verlag in M4r. Nr. 1 design-Meldungen beim nächsten R/design-Eingriff; Nr. 4 CRLF bei Konvergenzdateien beim nächsten Eingriff in inst/validation/m1d/findings.R (ADR-065 Nr. 7). |
| BL-166 | Nr. 1 durch ADR-065 erledigt, erhalten. Nr. 2 Ankernachtrag laut ACC-1 vorhanden, zugehöriges ADR beim Reviewer. Nr. 3 in M4r Vignettenwortlaut korrigieren; Prüfung des Buchkapitels am Original bleibt Betreiberaufgabe und die (!) der Formelsammlung bleibt bestehen. |
| BL-167 | Betreiberkorrektur ffb138d erhalten. Der Reviewer liest ihren Diff in tests/testthat/test-m1d-findings.R im Code-Review mit (ADR-065 Nr. 11); Builder ändert diese Datei nicht. Die dort dokumentierte CI ist kein eigener Prüflauf. |
| BL-168 | Alle sieben Teilbefunde ausdrücklich außerhalb M4r (ADR-065 Nr. 13): Nr. 1 msa_counts-Beispiel M4c; Nr. 2 Robustheits-DOIs M7a; Nr. 3 Suggests-Schutz/VignetteBuilder im gesonderten Betreiber-Releasecommit bzw. nächsten dafür freigegebenen Vignettenauftrag, trotz der jetzigen zwei Textkorrekturen; Nr. 4 httr2/curl-Interna bei späterer Testwartung nach 0.3.0; Nr. 5 acmg-Ausgaben beim nächsten R/acmg-Eingriff, anderer Store-Vorgabepfad nur mit ADR; Nr. 6 Namespace-Mocks und Nr. 7 S7-/Mindest-R-Vertrag sind Betreiberentscheidungen vor Einreichung, R/backends frühestens M4c. |

## Risiken

### P-M4r-01 — ACC-3: widersprüchlicher Vertrag für `levels = NA`

`docs/05-ausbau-stufe1-2.md`, K-M4r-1, verlangt wörtlich:

> `msa_agreement()` endet mit einem benannten Fehler, der `levels` nennt, und gibt kein Ergebnis zurück, wenn ein übergebenes `levels` einen fehlenden Eintrag enthält oder einen Eintrag mehrfach; verglichen werden die Einträge als Text (§M4r Nr. 1).

Dort §M4r Nr. 1.4 lautet:

> Eine leere und eine einelementige Skala sind keine Fälle dieses Fehlers; ihr Verhalten bleibt wie nach M4q.

Für die einelementige Skala `NA` gelten beide Sätze zugleich. ACC-3
benennt das als Lücke ohne Abnahmetest und mit `blocking_builder: false`.
Vorschlag für PLAN-REVIEW: Nr. 1.4 auf Skalen ohne fehlenden Eintrag
präzisieren, `levels = NA` mit dem benannten Fehler behandeln, Entscheidung
im Reviewer-/Betreiber-ADR festhalten und den Abnahmetest durch den
Reviewer ergänzen. Das entspricht dem vorgeschlagenen Guard ohne
Sonderausnahme für die Länge. Der Plan erklärt diesen Vorschlag nicht
selbst zur Spec. Bleibt der echte Widerspruch bestehen, gilt die
Eskalationsregel aus `contracts/PROTOCOLS.md`; keine stille Test- oder
Spec-Anpassung und keine selbst erteilte Abnahme.

### Weitere Risiken und Zuständigkeiten

| ID | Risiko, Bezug und Behandlung |
| --- | --- |
| P-M4r-02 | ACC-1: Die Anker sind vorhanden, ihr Reviewer-ADR steht laut CRITERIA noch aus und muss vor plan/M4r vorliegen. Kein Builder-Eingriff in Anker oder Spec. ANK-96-Wert, Einheit und Toleranz bleiben unverändert. |
| P-M4r-03 | Numerischer Zwischenüberlauf, subnormale Werte und vorzeitige Rückgaben können einen nur auf slope == 0 begrenzten Fix unvollständig machen (Nr. 2.5–2.8). Beide Regressionen, subnormale Werte ungleich null, b == 0, zwei Beobachtungen und verschwindende Reststreuung werden gemeinsam geprüft; bestehende noLD-Fälle bleiben Pflicht. |
| P-M4r-04 | Änderung des gemeinsam verwendeten Gruppenhelfers würde Alpha und Item-Mittelwerte beeinflussen (Nr. 3.4). Nur die lokale Liste der Biasbedingungen sortieren; getrennte Prüfung von Reihenfolge, Inhalt, Typen, Zählungen und Meldungen. |
| P-M4r-05 | Ein Hinweis kann durch spätere Zweige überschrieben werden oder der R²-Satz kann in einer getrennten Meldung landen. Meldungen samt Reihenfolge und linearity_note pro Regression erfassen; n == 2 und Unterlauf zusammen prüfen. |
| P-M4r-06 | Globale HTML-Textsuche kann durch Erläuterungstext grün werden (BL-165 Nr. 2). Abschnittsgrenzen, Absatz/Emphase, Ausschluss von pre/code und die konkrete Tabellenzelle prüfen. |
| P-M4r-07 | Gesamte R/agreement.R wird mutiert, auch wegen roxygen; für die Dateimenge fehlt eine Baseline (ADR-065 Nr. 12). Es gilt MUT_SCORE_MIN = 80, Floor 80, Ratchet 2, 14 Worker; rund 14 Stunden sind eine Schätzung aus ADR-065, keine eigene Messung. Kein weiterer R-Dateieingriff, keine Änderung von MUT_TEST_EXCLUDE und kein Auslassen der M4r-Tests. |
| P-M4r-08 | Die M4r-Abnahme liest den Vergleichsstand intern über Git. Diese Skripte führt der Builder nicht selbst aus. Lokale Differenzproben mit vorab hashgeprüften Arbeitsbaumkopien sind Diagnose; die unveränderten Abnahmetests bleiben Auftrag des Orchestrators. Kein Austausch ihres Baseline-Helfers und kein Git-Shim. |
| P-M4r-09 | Roxygen oder ein breit angelegter CRAN-Aufräumschritt könnte den freigegebenen Dateischnitt erweitern. Nur die zwei Rd-Dateien übernehmen; BL-168 bleibt trotz Vignetteneingriff ausdrücklich vertagt. |
| P-M4r-10 | Fehlende Pflichtdaten, optionale Pakete oder Sandbox-Grenzen sind getrennt von Produktfehlern zu belegen. [INFRA] und [QA-PENDING] bleiben nach Protokoll nonblocking für den Builder; keine erfundenen Inputs, zusätzlichen Skips für Pflichtdaten oder gelockerten Regeln. |
| P-M4r-11 | Vor-/Nachbedingungen und Release-Nachweise liegen beim Betreiber (BL-17, BL-138, BL-157). Die Konfiguration dokumentiert am 10.12. eine manuelle Builder-Freigabe nach geprüfter Acceptance; sie wird nicht durch den Builder umgestellt. Ein lokaler Linux-Lauf belegt weder aktuelle Drei-OS-CI noch Live-Backend oder Handbuchprüfung. |

## Testplan

### Kriterien und unabhängige Belege

Die fünf vorhandenen M4r-Abnahmetestdateien enthalten zusammen 20
`test_that`-Blöcke. `setup-m4r.R` liefert die unabhängigen Referenzen,
den ANK-37-Vergleich und die HTML-Prüfung. Diese Dateien werden weder
geändert noch abgeschwächt. ACC-2 sowie ACC-4 bis ACC-8 konkretisieren
die Prüfung und werden wie folgt berücksichtigt. Die Probe- und
Mutantenergebnisse in ACC-9 stammen vom Reviewer und werden nicht als
eigene Ausführung ausgegeben.

| Kriterium / Abnahmedatei | Geplante Unit- und Differenzprüfungen |
| --- | --- |
| K-M4r-1 — `tests/acceptance/test-m4r-1-agreement-levels.R` | Fehlende und doppelte Zeichen-, Faktor-, Zahlen- und Ganzzahleinträge, mehrere/dreifache Duplikate, leere Zeichenkette, Anführungszeichen, verwendete/unbenutzte fehlende Faktorstufe und als Text gleiche Zahlen. Fehlerklasse, levels, jedes Duplikat genau einmal zitiert, conditionCall NULL, kein vorheriges Signal und kein Ergebnis. Priorität gegenüber ungültigem weights/fleiss/fehlender runs-Spalte sowie vor ungültiger Referenz prüfen. Alle drei Gewichte, beide fleiss-Werte und Referenz als NULL, Spaltenname, benannter Vektor und data.frame abdecken. Gültige Skalen einschließlich leer, einelementig, umgekehrt, unbenutzter Kategorie sowie NULL/fehlendem Argument mit M4q vergleichen; Originaltyp und Folge erhalten. ACC-2 umfasst 13 fehlerhafte Skalen in je 24 Kombinationen, 14 zulässige Skalen in je vier Kombinationen und 48 Aufrufe ohne levels; der lokale Diagnosevergleich folgt diesem Gitter. Einzelfall NA nach P-M4r-01. |
| K-M4r-2 — `tests/acceptance/test-m4r-2-bias-slope-underflow.R` | Referenzfall aus Nr. 2.2; unterschiedliche Wiederholungen am Item mit Referenz null; nicht nuller subnormaler Fall mit u = 2^500 und v = 2^-564; zwei Referenzen mit je zwei gleichen Werten (Handbuch-Reststreuung null, Item-Mittelwerte df = 0); symmetrische Referenzen mit b exakt null in beiden bzw. nur einer Regression; winzige Referenzen und große Zielwerte; gewöhnliche Daten und große Daten mit normaler Steigung. Je Unterlauffall geschlossene SLR und stats::lm auf unabhängig skalierten Eingaben; zuerst die Darstellbarkeit der Abweichungen und die Übereinstimmung beider Orakel prüfen. intercept/v, bestimmtes t_intercept und Bandwert bei Referenz null mit ANK-TOL.package_compare; Steigung und Meldungsprädikat exakt. Sonstige Daten: nur intercept und t_intercept innerhalb ANK-TOL.arithmetic, übrige Felder und Signale wie M4q; b exakt null mit identischen Koeffizienten. |
| K-M4r-3 — `tests/acceptance/test-m4r-3-bias-condition-order.R` | Unvollständig gekreuzte Bedingungen einschließlich fehlender Kennungen, einer Gruppe ohne gültiges Paar und Einzelgruppen. Zeichen mit localeunabhängigen Kennungen, Faktoren mit nicht alphabetischen/unbenutzten Stufen, numerische Modellkennungen 100, 9, 10. Erwartete Folge unabhängig aus den Schlüsseln, zusätzlich split/aggregate für passende vollständige Fälle. Beliebige Permutationen und solche mit erhaltener Reihenfolge innerhalb jeder Gruppe; feste Seeds dokumentieren (Abnahme: 20261213). Schlüssel/Zählungen identical, übrige Werte nach Nr. 3.2; n + n_excluded je Gruppe und gesamt. Inhalt nach Schlüssel gegen M4q, Bedingungsmeldungen in Tabellenfolge, übrige Meldungen in alter Folge; gespeicherte Folge in print prüfen. |
| K-M4r-4 — `tests/acceptance/test-m4r-4-bias-two-constant.R` | Zwei exakt gleiche Abweichungen; nahezu gleiche Werte mit Abstand 4 eps; klar verschiedene Ziele; mehrere Wiederholungen bei zwei Items mit gleichen Mittelwerten. Konstanz unabhängig anhand der bestehenden Definition feststellen. R² NA, alter Satz unmittelbar gefolgt vom neuen Satz in derselben Meldung und in linearity_note. Nicht konstante Fälle mit identischen Hinweisen/Signalen gegenüber M4q; drei und mehr konstante Ziele behalten ihren bisherigen Hinweis. |
| K-M4r-5 — `tests/acceptance/test-m4r-5-report-counts-section.R` | Echte HTML-Berichte mit/ohne runs, temporäre Ausgabepfade. Abschnitt 2 anhand seiner Grenzen auswerten: ohne runs genau ein Absatz mit em/i, exakter Satz, kein pre/code und keine sichtbaren Markdown-Sterne; Emphase wie Abschnitt 4. Mit runs Tabellenstruktur, Header, Beschriftung und alle geplanten/gültigen Zählungen gegen msa_counts; kein Fehlhinweis. counts-note wortgleich. Keine neue Paketbau-/Vignettenrender-Schleife im Abnahmetest; die Datei bleibt in jedem Mutationslauf enthalten. |

Die Unit-Tests lesen Toleranzen über den vorhandenen Helfer
`numeric_tolerance()` aus ANK-TOL: `package_compare.abs_tol` derzeit
`1e-8`, `arithmetic.abs_tol` derzeit `1e-10`. Die Literale sind hier
Inventarangaben, keine neue Toleranzdefinition. Testparameter und
algebraisch hergeleitete Sollwerte werden als solche gekennzeichnet.
Die unabhängige Nachrechnung ruft keine Produkt-Regressionshelfer auf.
Optional benötigte Suggests-Pakete werden mit den vorgesehenen
`skip_if_not_installed()`-/`requireNamespace()`-Schutzen versehen;
geschützte Pflichtdaten werden dadurch nicht optional.

### BL-134 und BL-165: zusätzliche verbindliche Tests

1. **Nicht gekreuzter Plan:** Beobachtete Alpha-Einheiten und Biasbedingungen einzeln prüfen; unbeobachtete Prompt-Modell-Kombinationen dürfen nicht als leere Gruppen hinzukommen. Erwartete Einheiten und Paarzählungen unabhängig aufstellen. Der Test muss den Wegfall von `drop = TRUE` im Gruppenhelfer erkennen.
2. **Scheitel außerhalb des Bereichs:** Für `msa_bias_in_band()` ein konkaves q mit positivem Wert am außerhalb liegenden Scheitel und nicht positiven Endpunkten verwenden, einmal links und einmal rechts. Konkrete algebraische Konstruktion: Mittelwert 1, Steigung 1, Breite 2, Sxx 1, n 4, Bereich [1, 2]; q(z) = 2z - 3z², Scheitel 1/3 mit q = 1/3, Endpunkte -1 und -8. Die Spiegelung hat Mittelwert -1 und Bereich [-2, -1]. In beiden Fällen liegt null im Band über den gesamten geprüften Bereich. Das fängt die Erweiterung `&&` zu `||` ab; die erwarteten Werte kommen aus der geschlossenen Quadratik.
3. **Restgrenze bei 9 eps, 10 eps, 11 eps:** Kleine deterministische Regressionen um die inklusive Grenze `residual_norm <= 10 * eps * yy` prüfen. Geplante Konstruktion: x = (-1, 0, 1, 0), y = (-1, delta, 1, -delta), delta = k * eps. Die Vorbedingungen, einschließlich der Gleichheit am Grenzfall, werden bei der Testkonstruktion geprüft. Bei 9/10 verschwinden Reststreuung und Inferenz gemäß Vertrag, bei 11 bleibt die Inferenz definiert. Das unterscheidet insbesondere `<` und `<=`; die Konstanzgrenze für Mittelwerte wird damit nicht verwechselt. Keine größere Toleranz zum Erzwingen des Grenzfalls.
4. **Eine Zeile unter einem zweiten Modell:** Einen zweiten Modellschlüssel mit genau einer beobachteten Zeile vorsehen, getrennt von einer regulären Bedingung. Schlüssel, Typen, n = 1, n_excluded = 0, Bias und fehlende Inferenz sowie die Zuordnung der Ausgabe prüfen. Eine bloße Prüfung der Zeilenanzahl genügt nicht.

Zu diesen vier Fällen werden kurze lokale Mutantenproben in temporären
Kopien geplant, damit im Code-Review nicht nur die Existenz der Tests,
sondern das Treffen der genannten Verhaltensänderungen belegt ist.
Das ersetzt den Mutationsgate-Lauf nicht. Weitere Stellen aus BL-134
Nr. 2 — genau zwei paarbare Werte, Spaltentypen, Breite der Konfliktwerte
und Klasse von `level` — werden durch zusätzliche Unit-Erwartungen
abgedeckt, soweit das ohne neue Produktänderung möglich ist. Verbleibende
Überlebende werden mit Beleg benannt, nicht pauschal als äquivalent erklärt.

Die markierten Fehlertexte in `test-agreement-m3a.R` und
`test-bias-linearity.R` erhalten englische Kommentare wie
`Own-output contract`. Vertraglich belegte Teile — Anführungszeichen,
17 Stellen, „outside `levels`“ und `conditionCall() == NULL` — bleiben
von eigenen vollständigen Textmomentaufnahmen unterscheidbar; die
Erwartungen werden nicht gelockert.

Der vorhandene Test in `test-report-m4q.R` wird so geändert, dass er die
Metadatentabelle und die Zelle der Zeile des Modells mit fehlenden
Metadaten identifiziert. Er erwartet dort „not reported“. Ein Vorkommen
im erläuternden Fließtext erfüllt diese Erwartung nicht. Dazu wird die
vorhandene Abschnittsextraktion mit base R um die gezielte Auswahl der
Tabelle, Zeile und Spalte ergänzt. Die Unit-Tests brauchen damit keine
neue Paketabhängigkeit; der vorhandene XML-Prüfweg der Abnahme bleibt
Reviewer-Territorium.

### Regressionsumfang und Ausführung

Gezielt laufen zuerst die neuen Agreement-/Bias-/Report-Unit-Tests sowie
`test-agreement-m3a.R`, `test-bias-linearity.R`, die vorhandenen
Bias-Validierungs- und Reporttests. Danach folgt der vollständige
Unit-Satz. Die numerischen Randfälle in
`test-bias-linearity.R:224–265` bleiben unverändert verpflichtend.
Der bestehende nicht konstante Zwei-Beobachtungsfall in
`tests/fuzz/test-m3a-qa-fuzz.R:296–301` und die acmg_modal-Verweise aus
`tests/e2e/test-m3a-qa-e2e.R` gehören zum Regressionsumfang, ebenso
M3a-Agreement/Bias/Linearity, M3d-Berichtszahlen und -konventionen sowie
die M4q-Berichtsabschnitte. Die vorhandene Klasse-A-Bias-Coverage-Studie
bleibt im Gate; für diese deterministischen Korrekturen entsteht keine
neue Monte-Carlo-Studie und kein Klasse-B-Volllauf.

Builder-Läufe erfolgen in einer temporären Paketkopie mit ausdrücklich
gewählten Paketpfaden, ohne `.git`, Schlüsseldateien oder Harness-Zustand.
Die originale Quelle wird nicht für Build-Artefakte verwendet. Vor einem
Testaufruf wird geprüft, ob sein Setup Git ausführt; solche Aufrufe
bleiben dem Orchestrator vorbehalten. Für die übrigen Unit-Läufe ist
`testthat::test_dir("tests/testthat", load_package = "source")`
vorgesehen, zuerst mit passendem `filter`, dann vollständig, mit
`REPO_ROOT` für die erforderlichen lokalen Quellen, `NOT_CRAN=true`
und `TZ=Europe/Berlin`. Die positiven Paketpfade und die tatsächlichen
Befehle werden im BUILD-Protokoll festgehalten.

Für lokale M4q-Differenzproben wird die vor der Änderung gesicherte,
mit ANK-37 übereinstimmende `agreement.R` in einer eigenen Umgebung über
dem unveränderten Paketnamensraum geladen; die alte Vorlage wird als
Text verglichen. Ergebnisse, Warnungen und Meldungen werden getrennt
erfasst. Das ist eine eigene Git-freie Diagnose, keine umgeschriebene
Ausführung von `setup-m4r.R` und kein Ersatz für die Abnahme.

Der Orchestrator führt den vorhandenen Testsatz unverändert aus:

```sh
Rscript orchestrator/lib/r-tests.R tests/testthat tests/acceptance tests/simulation tests/e2e tests/fuzz
```

Auch die beiden bestehenden Lint-Prüfungen bleiben unverändert:

```sh
bash orchestrator/lib/r-check.sh
_R_CHECK_DEPENDS_ONLY_=true _R_CHECK_FORCE_SUGGESTS_=false bash orchestrator/lib/r-check.sh
```

Die Builder-Paketprüfung nutzt davor den vorgesehenen temporären
Quellbau mit den vier Vignetten und R CMD check, jeweils mit und ohne
Suggests nach dem bestehenden Offline-Prüfweg. Ausführung, Exit-Status,
Warnungen, Hinweise und tatsächliche Skips werden dokumentiert. Ein
lokaler `--no-manual`-Lauf ist als solcher bezeichnet; BL-157 bleibt
eine gesonderte Betreiberprüfung. Fehler werden behoben oder mit echtem
Output und Zuständigkeit gemeldet, nicht durch das Ändern von Regeln
oder Erwartungen beseitigt.

Nach QA mutiert das Gate die ganze geänderte `R/agreement.R`. Alle fünf
M4r-Abnahmetests bleiben enthalten; keiner baut das Paket oder rendert
eine Vignette. `tests/simulation/` bleibt außerhalb von MUT_TEST_DIRS.
Aktueller Score und einzelne Überlebende kommen aus diesem Gate;
historische M3a-Zahlen ersetzen ihn nicht. Mutanten werden nur nach
einzeln begründetem Antrag und Reviewer-Freigabe aus dem Nenner entfernt.
Die Drei-OS-CI nach DONE und die Betreiber-Release-Nachweise werden
gesondert geführt.

### Nachweise dieser PLAN-Phase

In dieser Phase werden nur die Dokumentgrundlage, die Zuordnung der
Kriterien und Backlog-Einträge sowie die unveränderten Vergleichsdateien
geprüft. Es wurde kein R-Test, Paketbau, Gate oder Mutationslauf als
Erfüllungsnachweis für M4r ausgeführt. Die oben genannten Testläufe sind
geplant; die Entscheidung über ihre Ergebnisse bleibt bei den Gates.

Ausgeführt wurde eine schreibfreie `python3`-Prüfung der sechs Abschnitte,
der Backlog-ID-Mengen, der Kriterienreferenzen, der Testblockanzahl und
der Dateien aus ANK-37. Echter Output (Exit 0):

```text
PLAN sections: 6/6, required order
BACKLOG: 168 entries, 106 not struck, 62 struck
PLAN backlog rows: 106; missing=0, extra=0, duplicate=0
Criteria referenced: 5/5
M4r acceptance: 5 files, 20 test_that blocks
ANK-37 R/agreement.R: bytes=30924, sha256=8087442ef28f1aa60b5da37dad79e00da5a2dc816c010e871d3b57b264b7e490, match=True
ANK-37 inst/templates/validation_report.Rmd: bytes=14422, sha256=0a88853a3d9a808ea4f17150fa4d5c3855cf952b6487fd41872dcad6774878ea, match=True
M4r handoff files: CRITERIA.json, PLAN.md
```

Zusätzlich wurden die SHA-256 von 524 Dateien aus Produkt-, Test-,
Dokumentations- und Ankerpfaden sowie den gelesenen zentralen Vorgaben
vor und nach der Planerstellung im Werkzeugspeicher verglichen; PLAN.md
ist nicht Teil dieses Inventars. Ergebnis des Vergleichs:

```json
{"initial_files":524,"current_files":524,"changed":[],"added":[]}
```

Die Strukturprüfung ist ein Nachweis über das Handoff. Sie ist kein
PASS für eines der Produktkriterien und kein Ersatz für die spätere
Territoriumsprüfung des Orchestrators.
