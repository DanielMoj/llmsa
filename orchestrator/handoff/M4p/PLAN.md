# PLAN — M4p, fortgeschrieben in Runde 2

Builder, PLAN-Phase, Runde 2, 06.12.2026. Planungsstand, keine Implementierung
und keine Abnahmebehauptung. Diese Fortschreibung und `PLAN-UPDATE.md`
liegen ausschließlich unter `orchestrator/handoff/M4p/`; die folgenden
Produktänderungen sind für BUILD vorgesehen. `PLAN-UPDATE.md` beantwortet
E1 bis E3 aus PLAN-REVIEW Runde 1. Eine `ARBITER.md` liegt nicht vor.

## Ziel

K-M4p-1 bis K-M4p-7 aus `docs/05-ausbau-stufe1-2.md` umsetzen:
mehrdeutige Zahlantworten und implizite Teilstring-Treffer melden,
unbekannte Vorlagenplatzhalter melden oder abweisen, Feldwerte einmalig
einsetzen, den Aufrufer-Zufallsstrom bei explizitem Seed erhalten,
unbekannte Westgard-Regeln und ungültige Baseline-Längen abweisen und
Berichte ohne Zielangabe im Sitzungs-Tempverzeichnis erzeugen.

Die Vergleichsbasis ist `v0.2.0`, mit `identical()`, soweit das Kriterium
keinen anderen Maßstab nennt. M4p bereitet zusammen mit M4q Version 0.3.0
vor. Die neuen Vorgaben `ambiguous = "na"`, `whole_word = TRUE` und
`placeholders = "error"` gelten erst ab 0.4.0. Die sofortige Einmal-Ersetzung,
RNG-Wiederherstellung, Eingabeprüfung und temporäre Berichtsablage folgen
ADR-061 Nr. 4–7; statistische Formeln und bestehende Studienergebnisse
werden dadurch nicht geändert.

Grundlage sind AGENTS, IMPLEMENTATION-RULES, PROTOCOLS, Handoff-Schema,
PROGRESS einschließlich der bisherigen Parser-, Bootstrap-, Berichts- und
Infrastrukturbelege, BACKLOG, LESSONS, M4p-CRITERIA und alle sieben
M4p-Abnahmedateien samt `setup-m4p.R`. Hinzu kommen
`docs/01-fachspezifikation.md` §§1–9, `docs/05` vollständig, ADR-053
insbesondere Nr. 2–4, 14–16, ADR-054 Nr. 18, ADR-060 und ADR-061 sowie die
betroffenen Produkt- und Unit-Dateien. LESSONS wird durch Prüfungen ganzer
Fehlerklassen berücksichtigt, insbesondere bei Parsergrenzen, RNG-Fehlerpfaden
und Eingabetypen.

Die Auslegungen ACC-2 bis ACC-10 sind inzwischen in ADR-062 Nr. 1–9
festgehalten und werden übernommen: Zeichenklassen, Warnungsinhalt,
Fehlervergleich, Vorlagen- und Item-Typen, RNG-Zustände, Baseline-Grenzen
und Berichtsprüfwege. Maßgeblich ist ADR-062, insbesondere die gegenüber
der alten ACC-5-Notiz berichtigte Unicode-Grammatik (Nr. 4.2, E2), die
Ersetzungsstellen unabhängig von dieser Grammatik (Nr. 13, E1) und die
Behandlung von explizitem NULL (Nr. 14). ACC-1 ist durch Nr. 10 dokumentiert;
ACC-11 bis ACC-14 werden unten berücksichtigt. Die vom Reviewer
vorgeschlagenen Bestandstests aus E3 werden vor dem ersten Gate-Lauf
ergänzt. Präzedenz bleibt Spec > Reviewer > Builder; die Auslegungen bei
schweigender Spec sind mit ADR-062 dokumentiert, kein weiterer ADR ist
für ihre Übernahme nötig.

## Dateien

Der BUILD-Dateischnitt unter `R/` folgt ausdrücklich `docs/05`,
Abschnitt „Dateien“. Die sechs Dateien werden jeweils vollständig mutiert;
auch ergänzende roxygen-Zeilen begründen keinen kleineren Mutationsumfang.
Interne Ergänzungen bleiben in diesen Dateien.

| Datei im späteren BUILD | Geplante Änderung und Bezug |
| --- | --- |
| `R/parse.R` | Letztes Argument und drei Zahlenparser-Stufen; Erfassung des fehlenden `whole_word` in der Fabrik und bedingte Warnung des Parsers; Hilfetext und jsonlite-geschütztes Beispiel. K-M4p-1/-2. |
| `R/utils.R` | Unicode-Erkennung unbekannter Vorlagenplatzhalter; davon getrennte, positionsbezogene Einmal-Ersetzung aller wörtlichen `{Spaltenname}`-Stellen in `render_prompt()` nach ADR-062 Nr. 13. Unbenutztes `hash_object()` entfernen, `hash_text()` erhalten. K-M4p-3/-4, E1/E2, BL-142 Nr. 2. |
| `R/design.R` | Letztes Argument `placeholders`, einmalige Prüfung der normalisierten Vorlagen gegen die normalisierten Item-Spalten, gesammelte Diagnose, RNG-Helfer statt bedingter Rücksetzung; Dokumentation. K-M4p-3/-4/-5, BL-155. |
| `R/grr.R` | In `msa_boot()` den RNG-Zustand bei nicht-NULL-Seed mit den vorhandenen Helfern sichern und per `on.exit()` wiederherstellen; RNG-Vertrag dokumentieren. In `?msa_grr` die fehlende Dreifach-Wechselwirkung und deren Anteil in Repeatability erklären. K-M4p-5 und Dokumentationsauftrag. |
| `R/spc.R` | Regelnamen und nur bei geschätzten Parametern `n_baseline` vorprüfen; Hilfe zu Namen, Typen und Grenzen ergänzen. K-M4p-6, BL-145. |
| `R/report.R` | `output_file = NULL`, temporäres automatisches Ziel und eine Übergangswarnung nach der Eingabeprüfung; Hilfe nachführen. K-M4p-7. |
| `man/parsers.Rd`, `man/msa_design.Rd`, `man/msa_boot.Rd`, `man/msa_grr.Rd`, `man/msa_control_chart.Rd`, `man/msa_report.Rd` | Aus den betroffenen roxygen-Blöcken erzeugen; keine manuelle Abweichung von den Quellen. |
| `tests/testthat/test-parser-transitions.R` (neu) | Zahlenstufen, Warnungen, Fabrik-/Aufruftrennung, Choice-Modi und metamorphe Parserfälle. |
| `tests/testthat/test-design-placeholders.R` (neu) | Platzhalterdiagnosen einschließlich Unicode-Namen; literale Ersetzung auch bei Leerzeichen, Bindestrich, führender Ziffer/Unterstrich; unabhängige Byte-Erwartungen in allen Stufen, Spaltenreihenfolge, Datentypen und bestehende NA-Behandlung. E1/E2, ADR-062 Nr. 4.2/12/13. |
| `tests/testthat/test-design-contracts.R` (neu) | Ganze Summary-/Print-Ausgaben, Kürzungsgrenzen, unsichtbare Rückgabe, bestehende Eingabefehler und unabhängige Nachrechnung der zufälligen Blockreihenfolge. E3 Nr. 1/2/6. |
| `tests/testthat/test-utils-contracts.R` (neu) | `as_items()`, `as_named()`, `stop_if_missing_cols()` und `hash_text()`: Kennungen, Typen, genaue Diagnosen samt `conditionCall()`, Rückgabe und unabhängige MD5-Rechnung. E3 Nr. 3–5. |
| `tests/testthat/test-boot-rng.R` (neu) | RNG-Zustand und Abwesenheit bei Erfolg/Fehler für Bootstrap und Design, `seed = NULL`, direkte Bootstrap-Gegenrechnung. |
| `tests/testthat/test-control-chart-input.R` (neu) | Vollständiges Raster der neuen Eingabeprüfungen und unveränderte gültige Grenzfälle. |
| `tests/testthat/test-report-output-file.R` (neu) | Tatsächliche temporäre Ausgabe, explizite absolute/relative Ziele, Warnungszahl/-inhalt und fehlerhafte Eingaben. |
| `tests/testthat/test-parsers.R`, `tests/testthat/test-seed-provenance.R` | Die zwei ausdrücklich benannten Altverträge auf die angeforderten Warnungs- bzw. RNG-Regeln umstellen; Wert-, Replikat- und Serialisierungsprüfungen erhalten. |
| `tests/testthat/test-parser-properties.R` | Exakte JSON-Feldsuche gegenüber `classification` belegen, BL-142 Nr. 1. |
| `tests/testthat/test-control-chart.R`, `tests/testthat/test-report-control-chart.R` | BL-146 Nr. 1: echter Plot mit fehlendem Kontrollwert, Zeitformat des Renderparameters, Ablehnung eines benannten Atomvektors als Assessment. |
| `tests/testthat/test-grr-rework.R` (bei verbleibender Lücke) | Den GRR-Anteil von BL-102 gegen die vorhandenen Drucktests prüfen und eine noch beobachtbare Lücke gezielt ergänzen. Kein Umbau der GRR-Berechnung. |
| `vignettes/llmsa.Rmd` | `parse_choice(..., whole_word = TRUE)`; jeder Berichtsaufruf mit `output_file = tempfile(fileext = ".html")`. |
| `NEWS.md` | Englische Einträge für jede Verhaltensänderung; eigener Absatz zu den drei Vorgabenwechseln in 0.4.0 und zur Berichts-Übergangsfrist. |
| `PROGRESS.md`, zugewiesener BUILD-Handoff unter `orchestrator/handoff/M4p/` | Später ausgeführte Befehle, echte Outputs, Einschränkungen und Antworten auf PLAN-REVIEW dokumentieren. |

Die bestehenden Funktionen `msa_grr()`, `grr_stats()`, Druckmethoden,
Bootstrap-Quantile und Zählregeln behalten ihre Rechenwege. Die vorhandenen
RNG-Helfer werden aus `R/backends.R` aufgerufen, ohne diese Datei zu ändern.
Es sind keine neuen Imports, Suggests, Exporte oder Änderungen von
DESCRIPTION/NAMESPACE vorgesehen. Roxygen läuft in einer temporären Kopie;
übernommen werden nur die sechs genannten Hilfen.

Anker, Abnahme-/QA-/Simulationstests, Betreiber-Fixtures, Specs,
Berichtsvorlage, Klasse-B-Dateien und Orchestrator-Zustand sind keine
Builder-Änderungen dieses Plans. ANK-02 ist bereits durch ACCEPTANCE auf
`msa_report(output_file = NULL)` vorbereitet; ADR-062 Nr. 10 dokumentiert
die Änderung sowie ANK-35 und ANK-95. Ein zusätzlicher Builder-ADR ist für
den durch ADR-061/062 entschiedenen Umfang nicht vorgesehen.

## Schnittstellen

| Aufruf | Vertrag in M4p / 0.3.x |
| --- | --- |
| `parse_number(decimal = ".", ambiguous = c("warn", "na", "first"))` | `decimal` bleibt an erster Position mit derselben Vorgabe; neues letztes Argument mit Vorgabe `"warn"`. Rückgabe bleibt `function(text)`. |
| `parse_choice(levels, aliases = NULL, whole_word = FALSE)` | Signatur unverändert. Nur das Fehlen des Arguments aktiviert die Übergangswarnung des erzeugten Parsers. |
| `msa_design(items, prompts, models, reps = 3, blocks = 1, order = c("random", "fixed"), seed = NULL, placeholders = c("warn", "error", "keep"))` | Neues letztes Argument mit Vorgabe `"warn"`; Schlüsselspalten, Reihenfolge, Klasse und vorhandene Designattribute bleiben erhalten. |
| `msa_boot(fit, nsim = 200, level = 0.95, seed = NULL, ...)` | Signatur und Ausgabe unverändert; ein nicht-NULL-Seed erhält zusätzlich den vorherigen Zustand oder die Abwesenheit von `.Random.seed`. |
| `msa_control_chart(...)` | Alle sechs vorhandenen Argumente und Vorgaben unverändert; neue Eingabefehler ausschließlich nach K-M4p-6. |
| `msa_report()`, Argument `output_file = NULL` | Ausschließlich dieser bestehende Vorgabewert ändert sich; Position und übrige Argumente bleiben. Rückgabe weiterhin unsichtbar der tatsächlich erzeugte Pfad. |

### K-M4p-1: Zahlenparser

- Die Fabrik wählt die Stufe mit `match.arg()` und meldet beim Erzeugen
  eines gültigen Parsers nichts. Der bisherige `"first"`-Algorithmus
  einschließlich Vorprüfung, Unicode-Minus-Normalisierung, Dezimalbehandlung,
  bevorzugter freistehender Suche und Rückfall bleibt erhalten.
- Der neue strikte Rechenweg ermittelt zunächst maximale Zahlausdrücke
  auf dem ursprünglichen Text. Er darf aus einem ungültigen Ausdruck
  wie einer gemischten Punkt-/Kommafolge keine gültige Teilzahl gewinnen.
  Vorzeichen zählen nur an der in Nr. 1.1 erlaubten Grenze; ein Exponent
  gehört zum unmittelbar vorhergehenden Ausdruck.
- Freistehende Ausdrücke werden nach Nr. 1.3 gezählt. Buchstaben werden
  nach ACC-3 als Unicode-Kategorie L, Ziffern als 0–9 behandelt. Nur wenn
  genau ein solcher Ausdruck vorliegt, wird seine gesamte Grammatik mit
  dem gewählten Dezimalzeichen geprüft. Vorangehende Vergleichszeichen
  einschließlich optionalem Gleichheitszeichen und U+0020-Leerzeichen
  führen zu `NA_real_`. Das Ergebnis entsteht allgemein durch
  `as.numeric()` nach der vorgesehenen Normalisierung.
- `"na"` liefert diesen strikten Wert; `"warn"` liefert immer den alten
  Wert und genau dann eine Warnung, wenn beide Werte unter `identical()`
  verschieden sind. Die Warnung nennt `ambiguous`, den kommenden
  `default "na"` und Version 0.4.0. Kein `message()`, keine Warnung
  nur beim ersten Treffer oder einmal pro Sitzung.
- NULL, Länge null, NA und Vektoren laufen in allen Stufen durch den
  bisherigen Eingangspfad. Insbesondere werden die Längenfehler aus
  BL-143 nicht durch eine neue pauschale NA-Rückgabe verdeckt.
  Einschränkungen in Worten, Zahlwörter und Einheitenumrechnung werden
  nicht interpretiert und in `?parsers` als Grenzen benannt.

### K-M4p-2: Kategorienparser

`missing(whole_word)` wird in der Fabrik ausgewertet und als logischer
Wert festgehalten, bevor ein Parser zurückgegeben wird. Die bestehenden
Suchverfahren für Teilstrings und vollständige Wortfolgen bleiben
erhalten, einschließlich Aliaspriorität, verbrauchter Wörter und NA bei
verschiedenen Klassen im Wortmodus.

Bei ausdrücklich übergebenem TRUE oder FALSE arbeitet nur der gewählte
Modus ohne Übergangswarnung. Bei fehlendem Argument wird für dieselbe
Eingabe und denselben Lookup der Teilstring-Wert zurückgegeben und mit
dem Wort-Wert verglichen; genau bei Ungleichheit entsteht eine Warnung
mit `whole_word`, `default TRUE` und Version 0.4.0. Das gilt auch für
mehrere Aufrufe desselben Parsers. Positionsargumente und `do.call()`
zählen als Übergabe. Die bisherigen NULL-/NA-/Vektorpfade bleiben.
Die Hilfe erklärt ausdrücklich, dass beide Modi eine Verneinung wie
„not pathogenic“ nicht semantisch auswerten.

### K-M4p-3 und K-M4p-4: Vorlagen

Nach `as_items()` und `as_named()` werden ausschließlich die ursprünglichen
Vorlagen gegen die tatsächlichen Item-Spalten geprüft. Ersetzungsstellen
und meldepflichtige unbekannte Platzhalter werden getrennt bestimmt:

- **Ersetzung (E1, ADR-062 Nr. 13):** Jede wörtliche Zeichenfolge aus `{`,
  einem tatsächlichen Spaltennamen und `}` wird berücksichtigt, auch bei
  Namen wie `gene symbol`, `1st`, `a-b`, `_x`, `Größe` und `Gewebe.ä`.
  Vorgesehen ist eine Suche nach Klammerkandidaten mit `\{([^{}]*)\}`
  und exaktem, groß-/kleinschreibungssensitivem Namensabgleich. Die Stellen
  werden auf der ursprünglichen Vorlage von links nach rechts ohne
  Überlappung ermittelt. Das Diagnosemuster beschränkt diese Suche nicht.
- **Diagnose (E2, ADR-062 Nr. 4.2):** Das Muster
  `\{\p{L}[\p{L}0-9._]*\}` mit `perl = TRUE` auf UTF-8-Text bestimmt,
  welche Namen ohne passende Spalte gemeldet werden. Buchstaben sind
  Unicode-Kategorie L, Ziffern 0–9. `{Größe}`, `{Gewebe.ä}` und `{µg}`
  werden daher bei fehlender Spalte gemeldet. JSON-Objekte, `{}`, `{1abc}`,
  `{_x}`, `{a-b}`, `{ text}`, `{text }` und `{.x}` werden ohne passende
  Spalte nicht gemeldet, bei passender Spalte aber nach der Ersetzungsregel
  verarbeitet. In `{{text}}` wird das innere `{text}` verarbeitet.

`enc2utf8()` steht vor der Suche; Positionsangaben und Teilstrings werden
durchgehend in Zeichen behandelt. `?msa_design` beschreibt beide Regeln.
ADR-062 Nr. 13.4 legt für Spaltennamen mit geschweiften Klammern keinen
neuen Vertrag fest; daraus wird keine zusätzliche Eingabeabweisung abgeleitet.

Unbekannte Namen werden je Prompt-Kennung gesammelt, doppelte Vorkommen
desselben Namens innerhalb einer Vorlage zusammengefasst. `"warn"` gibt
genau eine Warnung pro `msa_design()`-Aufruf aus; `"error"` beendet den
Aufruf vor Planerzeugung/Randomisierung mit einem Fehler und ohne vorherige
Warnung; `"keep"` meldet nichts. Warnung und Fehler nennen jede betroffene
Prompt-Kennung, die zugehörigen unbekannten Namen und
`placeholders = "keep"`. Die Warnung kündigt `default "error"` in 0.4.0 an.

`render_prompt()` setzt den Text aus unveränderten Vorlagensegmenten und
Feldwerten an den zuvor ermittelten Ersetzungsstellen zusammen. Jede Stelle
wird genau einmal durch `as.character()` des Feldwerts ersetzt; Kandidaten
ohne passende Spalte bleiben literal. Eingesetzte Werte werden nie erneut
gescannt, auch nicht nach anderen Spaltennamen. Backslash, Dollarzeichen,
Unicode, Zeilenumbrüche, Faktorlabels und wiederholte Stellen bleiben
wörtlich erhalten. Eine Umordnung zusätzlicher Item-Spalten ändert das
Rendering nicht. Ohne Klammern in Feldwerten und Spaltennamen bleiben die
Prompts bytegleich mit v0.2.0, auch außerhalb der Diagnosegrammatik.

Bis zur Betreiberentscheidung zu BL-153 bleibt ein im verwendeten Feld
fehlender Wert ein fehlender Gesamtprompt (`NA_character_`), ohne neue
Diagnose; er wird nicht zum Text `"NA"` konvertiert. Fehlende Werte in
ungenutzten Feldern beeinflussen den Prompt nicht. Dies ist die
Bestandserhaltung gemäß ADR-062 Nr. 12, kein neuer Abnahmevertrag. Die
NA-Prüfung erfolgt vor dem Zusammensetzen der Segmente; sie gilt auch für
Zahl-, Logik- und Faktorspalten. Der Reviewer hat den Produktbefund geprüft;
die Betreiberentscheidung über eine Abweisung bleibt offen (P-M4p-01).

### K-M4p-5: Zufallsstrom

Bei `!is.null(seed)` wird der Zustand mit `.Random.seed_get()` vor dem
ersten möglichen RNG-Eingriff gesichert und sofort
`on.exit(.Random.seed_set(old), add = TRUE)` registriert. Dies gilt in
`msa_boot()` ebenso wie in `msa_design()`; auch ein Fehler beim Setzen,
Ziehen, Refitting oder nachfolgenden Auswerten führt durch die Rücksetzung.
Der weiterhin qualifizierte Aufruf `lme4::bootMer()` bekommt denselben
Seed, Fit, FUN, `type`, `nsim` und dieselben durchgereichten Argumente.
Es wird weder zusätzlich gezogen noch ein RNG-Typ erzwungen.

Bei `seed = NULL` bleibt der laufende Strom unverändert im bisherigen
Sinn: Ziehungen rücken ihn weiter, und in einer Sitzung ohne Strom darf
einer entstehen. Seed-Provenienz, Replikate, Punktschätzer, Intervalle,
Singularitäts-/Fehlerzähler und Druckausgabe bleiben erhalten.

### K-M4p-6: Regelkarte

Unbekannte Einträge werden gegen genau
`1_2s, 1_3s, 2_2s, R_4s, 4_1s, 10_x` geprüft und im Fehler genannt,
einschließlich Schreibweisen mit falscher Groß-/Kleinschreibung.
Die Prüfung normalisiert oder bereinigt die übergebene Regelliste nicht:
NULL, leere Regelvektoren, Duplikate und Reihenfolge behalten ihre
bisherige Wirkung und ihre Attribute.

`n_baseline` wird nur im bestehenden Schätzpfad geprüft, also wenn
`is.null(center) || is.null(sd)`. Verlangt wird ein numerischer,
nicht-komplexer, endlicher einzelner ganzzahliger Wert: mindestens zwei
bei geschätztem SD, sonst mindestens eins. Die Prüfung erfolgt vor
`seq_len()` und nennt `n_baseline`. Große gültige Werte werden weiterhin
auf die vorhandene Serienlänge begrenzt, nicht vorab in Integer umgewandelt.
Sind center und SD gesetzt, bleibt auch ein sonst unbrauchbares
`n_baseline` unbeachtet. Regeln, R_4s-Lesarten, NA-Auswertung, SD-Divisor,
Ablehnungsindikator und Ergebnisattribute werden nicht neu definiert.

### K-M4p-7: Bericht

Die Funktion erfasst, ob `output_file` fehlt. Zunächst laufen die bisherigen
Eingabeprüfungen für GRR, Assessment, Regelkarte/Lesart und Risiko.
Auch die vorhandenen Abhängigkeits- und Templatefehler bleiben ohne neue
Übergangswarnung erreichbar.

Ein automatisches Ziel wird eindeutig unter `tempdir()` erzeugt; Quellkopie
und Render-Zwischenprodukte bleiben dort. Der Renderer erhält einen
temporären Zielnamen und ein temporäres Ausgabeverzeichnis und liefert den
tatsächlich entstandenen Dateipfad zurück. Die einmalige Warnung für die
alte Aufrufform wird erst nach den Prüfungen ausgegeben und nennt
`output_file` und den temporären Ablageort. Bei explizitem Dateipfad
bleibt der bestehende absolute/relative Zielpfad maßgeblich, ohne Warnung.
Explizites `output_file = NULL` wählt ebenfalls ein temporäres Ziel, jedoch
ohne Übergangswarnung: Diese hängt an `missing(output_file)`. Die Endung
des automatischen Ziels folgt `output_format`; Hilfe und Unit-Test sichern
das gemäß ADR-062 Nr. 14 (P-M4p-02).

## Reihenfolge

1. Im BUILD die dann vorliegenden PLAN-REVIEW-/ADR-Entscheidungen lesen
   und alle Einwand-IDs im Handoff beantworten. Vor Änderungen eine
   Dateiinventur und eine Positivlisten-Kopie der Ausgangsquellen unter
   `/tmp` anlegen. Die fünf in ANK-35 verzeichneten Vergleichsdateien
   anhand ihrer Hashes prüfen; sie stimmen in dieser PLAN-Phase überein.
2. Die neuen Parser-Tests formulieren und die drei Zahlenstufen sowie die
   Choice-Übergangslogik umsetzen. Den vorhandenen Warnungsfall in
   `test-parsers.R` ausdrücklich prüfen und den JSON-Namensfall ergänzen.
3. Die E3-Bestandstests für `R/design.R` und `R/utils.R` zuerst am
   unveränderten Ausgangsstand prüfen. Dann die E1/E2-Fälle ergänzen,
   Unicode-Diagnose und grammatikunabhängige Einmal-Ersetzung umsetzen
   und in `msa_design()` anschließen. Diagnosen vor der Expansion bündeln;
   BL-155 im selben Eingriff beheben und die RNG-Fehlerpfade prüfen.
   `hash_object()` nach Aufrufsuche gemäß BL-142 Nr. 2 entfernen.
4. Den RNG-Schutz in `msa_boot()` ergänzen und den bisherigen
   Seed-Provenienztest gezielt aufteilen: Seed-Attribut/Serialisierung und
   gleiche Replikate bleiben geprüft; der explizite Aufruf muss den Zustand
   vor dem Aufruf erhalten, der implizite Aufruf den Strom fortsetzen.
5. Regelkarten-Eingabeprüfungen ergänzen; BL-146-Plotfall sichern.
   Anschließend Berichtsablage/Warnung umsetzen und die beiden
   BL-146-Berichtstests ergänzen. Bestehende Diagnoseprüfungen erhalten.
6. Hilfen, Einstiegsvignette und NEWS nachführen. Das jsonlite-Beispiel
   erhält `requireNamespace()`; die noch ausstehende generelle
   Suggests-Bereinigung gehört zu M4q.
7. Gezielte Tests einschließlich aller E3-Gruppen und ihrer Laufzeiten,
   vollständige Unit-Suite, zugängliche Regressionen und Paketbau/-check
   ausführen. Jede Abweichung mit tatsächlichem Output zuordnen. Die
   ergänzten Tests sind vor dem ersten Gate-Lauf vorhanden und werden
   nicht von `MUT_TEST_EXCLUDE` erfasst. Erst nach Korrekturen die
   betroffenen Prüfungen wiederholen.
8. BUILD-Belege und offene Fremdterritoriumspunkte in PROGRESS/Handoff
   festhalten. Der Orchestrator übernimmt QA, kumulative Gates,
   den einen regulären Mutationslauf nach QA, Territoriumsprüfung und
   Phasen-Commit. Nach DONE prüft der Betreiber die drei Betriebssysteme
   vor M4q (BL-138).

### Behandlung des Backlogs

Die Tabelle erfasst vorsorglich alle **108 nicht gestrichenen
Befundzeilen** aus BACKLOG, auch bereits im Maßnahmentext erledigte
Historie und Dauerhinweise. Die 49 gestrichenen Befundzeilen werden nicht
neu geöffnet. Hier wird kein Status in BACKLOG geändert.
Vertagungen beruhen auf dem M4p-Dateischnitt und den aktuellen
Zuordnungen aus ADR-060/061, nicht auf der abgelaufenen Frist aus ADR-035.
Wo noch kein Meilenstein festgelegt ist, bleibt die konkrete Projektierung
Aufgabe des Betreibers; M4q übernimmt die in ADR-061 Nr. 11 geforderte
weitere Zuordnung vor 0.3.0.

| ID | Behandlung in M4p oder begründete Vertagung / Zuständigkeit |
| --- | --- |
| BL-01 | Termin-/AP1-Priorität bleibt Betreiberentscheidung; die M3-Meilensteine sind laut ADR-060 abgenommen. M4p folgt dem freigegebenen Ausbauauftrag. |
| BL-02 | Literaturabgrenzung für Publikationen an Betreiber/Autoren vertagt; keine Neuheitsbehauptung oder Literaturstudie im Parser-/RNG-Meilenstein. |
| BL-03 | Vorhandene Zwei-Stufen-Befunde und Warnungen erhalten; weitere Ersatzverfahren/AP5 separat projektieren, da M4p keinen ordinalen Fit ändert. |
| BL-04 | Bestehende Coverage-/ndc-Befunde erhalten. M4p prüft unveränderte Bootstrap-Ergebnisse; die Forschungsfrage AP5 ist keine Folge der RNG-Rücksetzung. |
| BL-05 | Memorisierungsvorbehalt und Auswertung nach `prior_differs` bleiben AP1-Aufgabe; Referenzdaten und Auswertungsregeln sind außerhalb M4p. |
| BL-06 | Modellzugang, Rollenrouting und Logprüfung bleiben beim Betreiber; keine Änderung der Modellkonfiguration durch den Builder. |
| BL-07 | Routing-/Provider-Stichproben und Wiederholungstage bei AP1 bleiben Betreiberaufgabe; Adapter und Pilotlogik werden nicht geändert. |
| BL-08 | Datenschutzvereinbarung vor AP7 bleibt Betreiberaufgabe; M4p erhebt keine Daten. |
| BL-09 | Dauerregel beachten: keine geschützten Volltexte oder INSAID-Klassen übernehmen; Ankerzitate bleiben Reviewer-Verantwortung. |
| BL-10 | Publikations- und Terminentscheidung bleibt beim Betreiber; M4p erteilt keine Freigabe für AP1-Berichte oder Preprint. |
| BL-11 | Dashboard-Abgleich und Kostenbudget bleiben Betrieb; die M3-Auswahl ist historisch entschieden, der Plan ändert keine Runden-/Modellbudgets. |
| BL-12 | Im Maßnahmentext erledigt: vier Vollläufe liegen vor. Keine Wiederholung wegen RNG-Schutz; Provenienz nach ADR-061 erhalten. |
| BL-13 | In M4p Laufzeiten von Tests und Mutation protokollieren; Betreiber beobachtet Zusatzkosten der M4p-Abnahme (ACC-13). Keine Testausnahmen oder kleineren Fallzahlen. |
| BL-14 | Kumulative Numerik-/Latent-/Bootstrap-Regression und Mutation der ganzen `R/grr.R` erhalten; keine Rückkehr zu bloßen Plausibilitätstests. |
| BL-15 | Paketimplementierung laut BACKLOG erledigt; verbliebene Korrektur des Projektdokuments beim Betreiber, außerhalb dieses Dateischnitts. |
| BL-17 | Aufzeichnungen bleiben Regression. Live-Probe nach M4q vor 0.3.0 gemäß Stand 03.12. beim Betreiber, außerhalb des Repos und ohne neues Fixture. |
| BL-20 | Bestehende clmm-Gegenrechnung beibehalten; keine Änderung von Fitformel oder wine-Auswertung in M4p. |
| BL-21 | NIST-Schachtelungsfall an Reviewer/Betreiber für eigene Projektierung vertagt; kein M4p-Kriterium und kein Fit-Eingriff. |
| BL-22 | AIAG-Vergleich ohne Interaktionen und dokumentierte Abweichung bleiben Regression; M4p ändert weder Pooling noch Varianzkomponenten. |
| BL-23 | Bestehende NIST-Prüfungen/Befunde erhalten; Änderungen an Zentrierung/REML sind außerhalb der sechs Dateien und separat zu projektieren. |
| BL-25 | In M4p beachten: ANK-02/35/95 sind durch ADR-062 Nr. 10 und die Auslegungen durch Nr. 1–9 dokumentiert. Die Herkunftslücke von ANK-95 bleibt beim Betreiber (P-M4p-03); Builder ändert keine Anker. |
| BL-28 | API-Schlüssel, Guthaben und Limits bleiben Betreiberaufgabe; kein Schlüsselzugriff im Builder. |
| BL-29 | Infevers-Anfrage und Veröffentlichungsrecht beim Betreiber; bis zur Entscheidung keine INSAID-Referenzklassen übernehmen. |
| BL-30 | Pages, About, Topics, Zenodo und Releases bleiben AP2/Betrieb; kein Zusammenhang mit den M4p-Schnittstellen. |
| BL-31 | Git-Identität bleibt Betreiberkonfiguration; keine Git-Kommandos dieser Rolle. |
| BL-33 | CLI-/Sandbox-Vorprüfung bleibt Betreiberaufgabe; kein Ändern von Berechtigungsmodi. |
| BL-34 | Erreichbarkeit im RUNBOOK bleibt Betreiberpflege; Eskalationen laufen über den vorgesehenen Harness-Touchpoint. |
| BL-35 | Benachrichtigungsfehler bleibt Template-Aufgabe; M4p ändert keine notify-Konfiguration. |
| BL-36 | Ablage-/WSL-Optimierung bleibt Betrieb; Diagnosekopien unter `/tmp`, keine Verschiebung des Repos. |
| BL-37 | Kostenspur/Dashboard-Abgleich zusammen mit BL-11 an Betreiber vertagt. |
| BL-38 | Laut Eintrag erledigt in Template v1.1.1; als historischen Hinweis erhalten, keine neue Arbeit. |
| BL-39 | Quellenbeschaffung bleibt Betreiberaufgabe für spätere Fachbausteine; keine dieser fehlenden Quellen wird für M4p-Zahlen ersetzt. |
| BL-40 | Restliche Konkordanzquellen an Betreiber/Reviewer vertagt; M4p verändert keine Agreement-Referenzen. |
| BL-41 | Beschaffung bzw. Benennung der Kappa-Bänder bleibt AP1-/Quellenentscheidung; keine Änderung der verankerten Bänder. |
| BL-42 | Geschützte Datenblätter nur lesen; Bereitstellung/Originalabgleich bleiben Betreiber/Reviewer. Fehlende Dateien im Gate sind Infrastruktur, kein Anlass für Ersatzdaten. |
| BL-43 | Live-Abgleich von Modellkennungen, Slugs und Preisen vor neuen API-Erhebungen bleibt Betrieb; M4p nutzt keine Live-API. |
| BL-45 | Synchronisierung externer Projektdokumente bleibt Betreiberpflege; keine zusätzliche Dokumentkopie im Builder-Territorium. |
| BL-46 | Offline-Bau aller Vignetten im Paketcheck prüfen und Dauer berichten; kein Simulationslauf beim Knitten hinzufügen. |
| BL-47 | Dauerhinweis für Publikationen an Betreiber/Autoren; M4p fügt keine VariantBench-Zitate hinzu. |
| BL-48 | K-M4p-1 bis -7 sind laut Eintrag der Gate-Tabelle zugeordnet. Automatische Gate-Kriterien-Abdeckung bleibt Betreiber-/Reviewer-Aufgabe. |
| BL-49 | Bestehende verankerte REML-/Invarianztoleranzen verwenden; keine Optimierer- oder Toleranzänderung für M4p. |
| BL-51 | `acmg_*` bleibt intern; Exportentscheidung in eigener AP1-Nachfolgeprojektierung, keine neuen Exporte hier. |
| BL-52 | Maßnahmentext meldet Endauswertung erledigt am 11.11.; historische Stores/Ergebnisse bleiben unangetastet (ADR-060 Nr. 3). |
| BL-55 | Dauerregel beachten: nur zugewiesene Dateien schreiben; neue Betreiberdateien nicht während der Modellphase erwarten. Harness-Änderung „Melden statt Löschen“ bleibt Betrieb. |
| BL-57 | In M4p konkret abdecken: beide neuen Argumente mit Vorgabe am Ende, Choice-Signatur unverändert, Berichtsänderung nur mit ADR/ANK-02. Reviewer prüft den Vertrag zusätzlich zum Snapshot. |
| BL-64 | Pilot-Quantil in `R/acmg.R` an nächsten AP1-Codeauftrag vertagt; diese Datei und die Pilotregeln gehören nicht zu M4p. |
| BL-68 | Kontextabhängige Store-Meldung an denselben AP1-Codeauftrag vertagt; M4p ändert weder Store noch CLI. |
| BL-71 | Memorisierungskennzeichen brauchen eigene Daten-/ADR-Entscheidung des Betreibers; keine Änderung von Golden-Dateien durch Parserwarnungen. |
| BL-72 | Plattformhinweise bei M4p-Tests beachten: Pfade normalisieren, Toleranzen geprüft aus Ankern lesen. Bereits korrigierte AP1-Tests nicht umstellen. |
| BL-73 | Pilotkosten-Erklärung/-Nachrechnung an AP1-Berichtspflege vertagt; `R/acmg.R` und dessen Assessment bleiben unverändert. |
| BL-74 | API-Laufplanung und etwaige Parallelisierung bleiben Betreiber-/ADR-Aufgabe; kein API-Lauf in M4p. |
| BL-75 | Netzpausenbereinigte Latenz gehört zum AP1-Bericht, nicht zum generischen Ausgabeziel von `msa_report()`; separat bearbeiten. |
| BL-77 | Dauerregel: Handoff-Verweise wörtlich und mit Fundstelle; QA-Prompt-/Templatepflege bleibt Betreiber/Reviewer. |
| BL-79 | Archivierung vollständiger Mutationsberichte bleibt Betreiberaufgabe; Builder nennt vorhandene Berichtspfade, schreibt keinen Gate-Bericht. |
| BL-80 | NIST-Textkorrektur an Betreiber vertagt, da Specs nicht Builder-Territorium sind und M4p den Fit nicht ändert. |
| BL-81 | PROGRESS M1b BUILD, E3, dokumentiert die Behandlung fehlender Gruppierungen. Bestehende Latenttests bleiben Regression; redaktioneller Backlog-Abschluss durch Reviewer, kein Fit-Umbau. |
| BL-84 | Restliche Test-/Äquivalenzpunkte betreffen `R/fit.R`; an dessen nächste Projektierung vertagt. Keine alten Approvals für M4p übernehmen. |
| BL-85 | Bei einem nötigen M4p-Claim nur aktuelle Datei/Zeile/Mutator und belegte Wirkung nennen; Freigabe beim Reviewer. Hash-/Spaltenschlüssel im Gate bleiben Betreiberaufgabe. |
| BL-86 | Bekannte Socket-/Uhrzeitgrenzen aus PROGRESS getrennt ausweisen, falls sie erneut auftreten; volle Mutation und betroffene Replays im Gate, keine Rechteumgehung. |
| BL-87 | Abbruchkriterium und hohe Wiederholpräzision an eigenen Fit-/Recovery-Auftrag vertagt; `R/fit.R` ist ausdrücklich außerhalb M4p. Bestehende Grenzen bleiben dokumentiert. |
| BL-89 | Im Maßnahmentext erledigt durch ADR-039; portable Fehlerzweige und synthetische Modellbauprüfungen erhalten. |
| BL-91 | Reviewer entscheidet einen etwaigen Permutationsanker bei weiterer Latent-Projektierung; vorhandene Optimierertoleranz bleibt unverändert. |
| BL-93 | Veraltete lme4-Helfer liegen in Abnahmetests: Reviewer-Aufgabe bei nächster Abnahmepflege, keine Builder-Abhängigkeitsänderung. |
| BL-100 | Identifizierbarkeit des numerischen Durchreichwegs an eigenen Fit-Auftrag des Betreibers vertagt; keine Änderung von `msa_fit()` im RNG-Meilenstein. |
| BL-101 | Termauswahl bei Nullgewichten ebenfalls eigener Fit-Vertrag; die dokumentierte Grenze bleibt, keine neue Engine-Datenauswahl in M4p. |
| BL-102 | Anteil in `R/grr.R` in M4p gegen vorhandene `test-grr-rework.R`-Prüfungen prüfen, verbleibende beobachtbare Drucklücke ergänzen. Rest in `R/fit.R` vertagt; Äquivalenz nur einzeln am aktuellen Bericht. |
| BL-105 | Vorprüfung geschützter Eingaben und Infrastruktur-Rundenverbrauch bleiben Harness-Aufgaben; fehlende Quellen werden nicht durch Produktänderungen kompensiert. |
| BL-106 | Audit-Basis/Betreibereingriffe bleiben Betreiber-Territorium; keine Änderungen zwischen Modellphase und Gates veranlassen. |
| BL-107 | Aktuelle Konfiguration enthält wieder R-Scope, Ratchet 2 und fünf Rework-Runden; Wiederverwendung nach ADR-059. Offene Prüfung eines leeren Scope-Treffers bleibt Betreiberaufgabe. |
| BL-108 | Score-Rauschgrenze und x86-/arm64-Optimierung an nächsten Fit-Meilenstein vertagt; kein stiller Austausch des Optimierers in M4p. |
| BL-109 | Latenthinweis ist laut Eintrag umgesetzt. Verbliebener AP1-Sensitivitätslauf mit Interaktionen bleibt Betreiber-/Auswertungsauftrag, kein weiterer GRR-Dokumentationsumbau. |
| BL-110 | CSV-Schema-/Wertehärtung gemäß ADR-061 Nr. 11 nach M4g vertagt; Studienleser werden hier nicht geändert. |
| BL-114 | Ausschluss der acht Volllauf-Dateien in `.Rbuildignore` ist vorhanden. Vorstart-Prüfbeleg lint/tests bleibt Betreiberbeleg; Texte, Größenabnahme und Tarball-Rückfall folgen M4q gemäß Stand 04.12. |
| BL-115 | Locale-unabhängiger Implementierungshash folgt M4g; aktuelle Läufe unter UTF-8, historische Session-Hashes erhalten. |
| BL-116 | Laut Maßnahmentext mit Windows-CI erledigt. Leere Umgebungsvariablen nicht als portable Negativfälle neu einführen. |
| BL-117 | Härtung von `inst/validation/m1d/findings.R` gemäß ADR-061 nach M4v vertagt; reguläre vorhandene Tabellen bleiben Regression. |
| BL-119 | Salienzregel und gegebenenfalls neue Golden-Daten erst nach Betreiberentscheidung vor Paper-Nutzung; keine Umklassifizierung der llm-stability-Daten in M4p. |
| BL-121 | Aktuelle DESCRIPTION enthält bereits die pkgdown-URL. Kein weiterer Datei-Eingriff; ausstehende Bestätigung mit `check_pkgdown()`/Backlog-Pflege an Release-Betrieb/Reviewer. |
| BL-122 | Maßnahmentext meldet Kontrolllauf erledigt (92,80). Historischer Beleg bleibt; M4p erhält seinen eigenen Mutationslauf für seine Dateimenge. |
| BL-124 | Laplace-Bias, Quadratur und hohe Item-Varianz brauchen eigenen ordinalen Fit-/Recovery-Meilenstein; M4p ändert kein Fitverfahren. |
| BL-125 | Nutzung aller PB-Kontraste/Sensitivität an Robustheitsausbau nach eigener Projektierung vertagt; keine neue Option in diesem Meilenstein. |
| BL-126 | Kalibrierte Schranken ebenfalls separater Robustheitsvertrag; Lenth-Vorgaben werden nicht geändert. |
| BL-127 | `R/robustness.R` liegt außerhalb M4p; Eingabeprüfungen und Faktorzahlmeldung mit Projektierung von M4q vor 0.3.0 zuordnen (ADR-061 Nr. 11). |
| BL-128 | Offener Plot-Snapshot-Kommentar und mögliche Äquivalenzen mit nächstem Robustheits-Dateieingriff; Zuordnung in M4q-Projektierung. Erledigte Teilpunkte bleiben erhalten. |
| BL-129 | Half-Normal-Plot-Korrekturen mit Robustheits-Dateieingriff, Zuordnung in M4q-Projektierung; keine zusätzliche R-Datei nur für Grafikpflege öffnen. |
| BL-130 | Berichtsvorlagenanteil nach M4q; Robustheitsattribut/Druckskala in dessen Projektierung vor 0.3.0 zuordnen. M4p ändert nur das Berichts-Ausgabeziel. |
| BL-132 | Beide Agreement-/Bias-Punkte gemäß ADR-061 Nr. 11: eigener Meilenstein vor CRAN, falls rechtzeitig, sonst M4e oder M5a. Betreiber hält Auswahl fest; Ausnahme für Nr. 2 nicht eigenmächtig aufheben. |
| BL-133 | Reihenfolge von `by_condition` und R²-Hinweis zusammen mit demselben Agreement-Meilenstein; `R/agreement.R` bleibt geschlossen. |
| BL-134 | Kennzeichnung/Testlücken von Agreement mit demselben Dateieingriff; keine alten Mutationsfreigaben übertragen. |
| BL-136 | Dauerhinweis an Reviewer/QA erhalten: bei vollständigen Mehrbeurteilerdaten unabhängige Paarzählung bzw. dokumentierten Orakelweg nutzen; in M4p kein Alpha-Orakel nötig. |
| BL-138 | Betreiber prüft nach DONE M4p Ubuntu, Windows und macOS vor Start M4q; ein lokaler Linux-Check ersetzt das nicht. |
| BL-139 | CSV-Text `"NA"` und `R/run.R` einschließlich Choice-Beispiel nach M4q, ausdrücklich `docs/05` / ADR-061 Nr. 11. |
| BL-140 | Vorlagenwortlaut nach M4q; `R/report-data.R`-Darstellung und Adapter-NULL-Verhalten in dessen Projektierung zuordnen. Nutzung vorhandener RNG-Helfer öffnet `R/backends.R` nicht. |
| BL-141 | Bootstrap-Chunk/`results="asis"` nach M4q; bestehende Berichtsleser bleiben hier Regression. |
| BL-142 | M4p: Nr. 1 exaktes JSON-Feld in `R/parse.R`, Nr. 2 unbenutztes `hash_object()` entfernen. Nr. 1 für `R/run.R` mit M4q, übrige Metadaten-/Mocktests mit deren Dateimeilenstein; Nr. 3 Konstantenzusammenführung ausdrücklich M4g. |
| BL-143 | Ausdrücklich M4b (ADR-061 Nr. 8): Vektoreingaben bleiben trotz Änderung von `R/parse.R` wie v0.2.0; Entscheidung NA/elementweise nicht vorziehen. |
| BL-145 | In M4p vollständig über K-M4p-6: unbekannte Regeln und bedingte Baseline-Prüfung mit benannten Fehlern und Negativ-/Grenztests. |
| BL-146 | M4p: Nr. 1 für `R/spc.R` (Plot mit NA), `R/report.R` (Zeitformat, benannter Atomvektor). Nr. 1 für `R/plan.R`, Nr. 2–4 einschließlich Vorlage/Vignette nach M4q. |
| BL-147 | Delta-Methode durch ADR-061 Nr. 10 entschieden; Quellenprüfung der (!) bleibt Betreiberaufgabe, Vignettentext M4q. Keine neuen MCSE-Schwellen. |
| BL-149 | Vorhandene Windows-Pfadkorrekturen erhalten und in neuen Tests anwenden; Reviewer liest Betreiberänderungen mit. Hexadezimale Planungs-CSV braucht eigenen Planungs-/ADR-Auftrag, in M4q zuzuordnen. |
| BL-150 | Übernahme des deutschen Folgeversuchs mit eigener Plandatei/ADR bei `acmg_pb()`-Umstellung; Betreiberauftrag außerhalb M4p, keine Branch-Arbeit durch diese Rolle. |
| BL-151 | Runner-/apt-Problem und spätere Ubuntu-Matrixpflege bleiben Betrieb; M4p ändert weder Workflows noch Zeitlimits. |
| BL-152 | Hinweis zur Unabhängigkeit des Biasintervalls im Agreement-Meilenstein nach ADR-061 Nr. 11, zusammen mit BL-132–134. |
| BL-153 | Produktprüfung im PLAN-REVIEW erledigt (ADR-062 Nr. 12): verwendetes NA-Feld macht den Gesamtprompt NA, ungenutztes wirkt nicht. Über eine benannte Abweisung entscheidet weiterhin der Betreiber mit eigenem ADR; bis dahin Bestandserhaltung und Unit-Test, keine neue Fehlerregel (P-M4p-01). |
| BL-154 | Keine Baseline schreiben/zurücksetzen. Für M4p gilt MIN 80; das Gate erzeugt die Dateimengen-Baseline mit dem ersten bestandenen Lauf (ADR-061 Nr. 12). |
| BL-155 | In M4p beheben: beide vorhandenen RNG-Helfer in `msa_design()`, Tests mit und ohne vorherige `.Random.seed` sowie unverändertem randomisiertem Plan. |
| BL-156 | Allgemeine Suggests-Absicherung nach M4q; neue M4p-Tests sichern ihre eigenen optionalen Pakete. Das ausdrücklich verlangte Parser-Beispiel wird schon hier geschützt. Depends-only-Releasecheck beim Betreiber. |
| BL-157 | PDF-Handbuchprüfung vor CRAN bleibt Betreiberaufgabe; lokaler/Gate-Check mit `--no-manual` wird nicht als Handbuchbeleg bezeichnet. |

## Risiken

- **P-M4p-01 — NA-Feldwerte, offene Betreiberentscheidung.**
  Ref: BL-153, ACC-12, ADR-062 Nr. 12. Die Produktprüfung aus PLAN-REVIEW
  Runde 1 bestätigt fehlende Gesamtprompts bei verwendeten NA-Feldern und
  die Weitergabe durch `msa_run()`. Die neue Segment-Zusammensetzung prüft
  deshalb vor `paste0()` auf fehlende verwendete Werte. Eine benannte
  Abweisung braucht weiter die Betreiberentscheidung und ein eigenes ADR;
  bis dahin gilt die bestätigte Bestandserhaltung mit Unit-Test. Die
  M4p-Abnahme enthält keine NA-Feldwerte und entscheidet diesen Punkt nicht.
- **P-M4p-02 — explizites NULL und Ausgabeformat, entschieden.**
  Ref: K-M4p-7, Nr. 7.1/7.4, ADR-062 Nr. 14. Explizites
  `output_file = NULL` wählt ein temporäres automatisches Ziel ohne
  Übergangswarnung; diese hängt an `missing(output_file)`. Die Endung
  folgt `output_format`, die Rückgabe der tatsächlich erzeugten Datei.
  Der ergänzende Unit-Test und `?msa_report` sichern diese Auslegung.
- **P-M4p-03 — Anker-ADR vorhanden, Herkunftslücke beim Betreiber.**
  Ref: ACC-1, `docs/05` Nr. 7.2, ADR-062 Nr. 10. ANK-02, ANK-35 und
  ANK-95 sind dokumentiert. Offen bleibt die Nachrechnung außerhalb von R
  für die übrigen Fälle des Betreiber-Skripts; sie liegt laut ADR-062
  nur für die 13 Tabellenfälle vor. Das bleibt ein nonblocking Hinweis
  an den Betreiber, keine fehlende Builder-Implementierung und kein
  Anlass für erfundene Referenzwerte oder Ankeränderungen.
- **P-M4p-04 — Mutation der vollständigen Dateien und Laufzeit.**
  Ref: `docs/05` „Dateien“, ADR-061 Nr. 12, ACC-13, BL-13/85/154.
  Die sechs Dateien umfassen auch unveränderte Helfer und Druckmethoden.
  Die Reviewer-Probe zu `R/design.R` und `R/utils.R` (ADR-062 Nr. 16.1)
  zeigt konkrete Lücken. Der Testplan schließt sie nach E3 mit kurzen
  Verhaltenstests für Druck, Eingaben, Umwandlung, Hash und Reihenfolge.
  Die Probe ist kein eigener Builder-Score und keine Prognose für das
  Bestehen des Gates. MIN/Floor 80, Ratchet 2, 14 Worker und
  `MUT_BASELINE_SCOPE=files` bleiben. M4p-Tests sind derzeit nicht
  ausgeschlossen; Ausschluss oder Laufbudgetänderung wäre Betreiberarbeit.
  Keine pauschalen Äquivalenzannahmen und kein Score aus einem Teillauf.
- **P-M4p-05 — Warnungen in Bestandstests.**
  Ref: ACC-11 und `docs/05` „Dateien“. Der Choice-Fall `benignity` in
  `test-parsers.R` erhält eine ausdrückliche Warnungserwartung neben
  derselben Wertprüfung. Der Bootstrap-Seedtest wird nur in seinem
  geänderten Zustandsvertrag angepasst. K-M2-3 und QA-M3d-FUZZ-1 dürfen
  die spezifizierten neuen Warnungen zeigen; ihre Werte bleiben gleich.
  Keine fremden Tests ändern oder Warnungen global unterdrücken.
- **P-M4p-06 — Plattformen, Literale und Locale.**
  Ref: K-M4p-3/-4/-7, E1/E2, BL-72/115/138/149. Unicode-Diagnose mit
  PCRE auf UTF-8, Zeichenpositionen und Teilstrings konsistent behandeln;
  Ersetzung auch außerhalb der Diagnosegrammatik. UTF-8-Bytes, Backslashes
  und Faktorlabels prüfen. Die unabhängige Hash-Erwartung berücksichtigt
  die bestehenden nativen Text-Zeilenenden (LF auf Unix, CRLF auf Windows;
  lokale R-Hilfe `?writeLines`); `hash_text()` wird dafür nicht geändert.
  Pfade mit `normalizePath(winslash = "/")` vergleichen, keine
  feste Tempverzeichnis-Schreibweise voraussetzen. Keine Fork-Parallelität
  unter `R/`; Windows-/macOS-Belege kommen aus Betreiber-CI.
- **P-M4p-07 — Bootstrap-Provenienz.**
  Ref: ADR-061 „Konsequenzen“, ADR-053 Nr. 16, bestätigt durch ADR-062
  Nr. 15.4. Der Funktionskörper ändert
  den zukünftigen Implementierungshash. Bestehende Sessiondateien behalten
  ihre Hashes; keine neue Volllaufrechnung, keine Mischung von Chunks mit
  verschiedenen Implementierungshashes. K-M1c-4 und K-M1d-6 sichern die
  vorgeschriebenen numerischen Präfixe weiterhin.
- **P-M4p-08 — Git-Verbot und lokale Infrastruktur.**
  Ref: AGENTS „Arbeitsweise“, `setup-m4p.R:35–40`,
  `setup-m1c.R:719–723`, BL-86. Die Abnahme-Gegenrechnung lädt
  `v0.2.0` über einen Git verwendenden Helfer. Sie wird deshalb
  unverändert durch den Orchestrator ausgeführt. Lokale Builder-Diagnosen
  dürfen eine vor BUILD gesicherte, gegen ANK-35 gehashte Quellenkopie
  verwenden, aber weder den Abnahmehelfer ersetzen noch Git emulieren.
  Socket-/Zeit-/Quellenprobleme werden mit echtem Fehleroutput als
  `[INFRA]` übergeben; sie begründen keinen Produkt-Scheinfix.

## Testplan

### Kriteriumsbezogene Nachweise

| Kriterium / Abnahmedatei | Prüfweg und ergänzende Builder-Tests |
| --- | --- |
| K-M4p-1 — `test-m4p-1-parse-number.R` | Alle 59 Fälle aus ANK-95; generierte Eingaben und K-M3d-2-Grammatik jeweils mit Zahl/Seed aus ANK-TOL.parser_cases (derzeit 10.000 / 20261024). `"first"` gegen v0.2.0, `"na"` gegen unabhängige Reviewer-Mini-Referenz, `"warn"` auf exakten Wert und Anzahl/Inhalt der Warnungen. Beide Dezimalzeichen, Vergleichszeichen, Tausenderfolgen, Bereiche, ±, mehrere Zahlen, Textpotenzen und klebende Ziffern; NULL/NA/Länge 0/2. Eigene kleine synthetische Tests für Grenzzeichen, Unicode-Minus auch im Exponenten, leere/nichtnumerische Texte, wiederholte Parseraufrufe und unveränderte Fabrikdiagnosen. |
| K-M4p-2 — `test-m4p-2-parse-choice.R` | Prüfform ADR-053 Nr. 3 mit beiden Aliassätzen/Modi; Werte gegen v0.2.0 und feste Fälle gegen K-M2-3-Mini-Referenzen. Fabrik still, Default-Parser warnt exakt bei unterschiedlichen Ergebnissen; explizites FALSE/TRUE über Position, Namen und `do.call()` still. Gleiche Aliaspriorität, Mehrdeutigkeit, Wortgrenzen, Negationen und Längenverhalten. Eigene metamorphe Tests für Groß-/Kleinschreibung und Trenner. |
| K-M4p-3 — `test-m4p-3-placeholders.R` | Alle Stufen plus implizite Vorgabe; mehrere Vorlagen/Items/Modelle/Replikate/Blöcke, alle Namen samt Prompt-Zuordnung in genau einer Warnung oder einem Fehler. Zeichenvektor-Items, automatisch erzeugte IDs, Groß-/Kleinschreibung, ungültige Platzhalterformen, JSON und Platzhalter ausschließlich in Item-Texten. Keine Warnung beim Fehlerpfad und kein zurückgegebener Plan. E2 ergänzt Unit-Tests für `{Größe}`, `{Gewebe.ä}`, `{µg}` ohne/mit passender Spalte: gesammelt melden bzw. bedingungsfrei ersetzen, in allen drei Stufen und bei impliziter Vorgabe. |
| K-M4p-4 — `test-m4p-4-single-substitution.R` | 10.000 Vorlagen nach ANK-TOL.parser_cases gegen `msa_design()` und `render_prompt()` aus v0.2.0; UTF-8-Bytegleichheit und gleiche Schlüsselspalten. 2.000 zusätzliche Vorlagen mit Klammern in Feldwerten gegen die unabhängige Einmal-Referenz (Testparameter ACC-6), beide Spaltenfolgen des festen Falls und JSON-Vorlage aus ANK-69. E1 ergänzt Unit-Fälle mit `check.names = FALSE` und `gene symbol`, `1st`, `a-b`, `_x`, `Größe`, `Gewebe.ä`, `µg`: aus synthetischen Werten unabhängig zusammengesetzte UTF-8-Bytes, bedingungsfrei in allen Stufen, wiederholte Stellen, zwei Spaltenfolgen und `{{text}}`. Zusätzliche Einmal-Fälle verwenden Feldwerte mit `{a-b}`/`{gene symbol}`, die erhalten bleiben. Backslashes/Dollarzeichen, unterschiedliche Feldtypen und den NA-Vertrag aus ADR-062 Nr. 12 prüfen. |
| K-M4p-5 — `test-m4p-5-boot-stream.R` | Numerischer und binärer Fit aus K-M1c-1, vorhandener/fehlender RNG-Zustand, zusätzlich L’Ecuyer-CMRG. `identical()` für Replikate/Schätzer/Grenzen gegen v0.2.0; unabhängige FUN mit direktem `lme4::bootMer()` nach K-M1c-1/ACC-9, relative ANK-TOL.engine_boot (derzeit 1e-10), ndc exakt. Enginefehler nach Ziehung injizieren, Zustand/Abwesenheit prüfen. NULL-Seed setzt bisherigen Strom fort. Designplan und RNG mit/ohne Ausgangsstrom, zusätzlich Fehler nach erfolgter Randomisierung im Unit-Test. |
| K-M4p-6 — `test-m4p-6-control-chart-input.R` | Alle sechs Regeln, falsche Namen/Schreibweisen, Leerzeichen, NA und Kollisionen mit Ergebnisspalten. Baseline-Typen/Längen/Endlichkeit/Ganzzahligkeit sowie Grenzen 1/2 abhängig von geschätztem Parameter. Bei beiden gesetzten Parametern keine Baseline-Prüfung. Leere/NULL/doppelte Regeln, fehlende Kontrollwerte und 1.000 andere Eingaben (ACC-8-Testparameter) gegen v0.2.0: identischer Wert oder ebenfalls Fehler. |
| K-M4p-7 — `test-m4p-7-report-output-file.R` | Echter HTML-Bericht ohne Ziel in einem neuen leeren Arbeitsverzeichnis: existierender zurückgegebener Pfad unter tempdir außerhalb des Arbeitsverzeichnisses, Arbeitsverzeichnis bleibt leer, genau eine Warnung mit Argument und Ablageort. Explizite absolute/relative Markdown-Ziele ohne Warnung. Ungültiger GRR, Assessment, Chart/Lesart und risk ohne Warnung oder Arbeitsdateien. Signatur gegen ANK-02 und Vignetten-Aufrufe als Ausdrücke prüfen. Zusätzlich explizites NULL/Format nach P-M4p-02, unsichtbare Rückgabe und unveränderte OutDec-Rücksetzung im Unit-Test. |

Die Beispieldaten neuer Unit-Tests sind kleine, ausdrücklich synthetische
Eingaben; erwartete Text-/Zahlenwerte werden aus der jeweiligen Grammatik
oder einer unabhängigen Rechnung bestimmt. Keine Liste bekannter
Testantworten im Produkt. Die Abnahme liest die Originalanker.
Öffentlich ausgelieferte Unit-Tests benötigen keine neue Kopie von
ANK-35/95 oder von geschützten Quellen; bestehende installierbare
Anker-/Toleranzhelfer werden wiederverwendet. Neue Tests für optionale
Pakete verwenden `skip_if_not_installed()`; das deps-Gate stellt sie für
die vollständige Harness-Abnahme bereit.

### Zusätzliche Backlog- und Regressionsprüfungen

- **BL-142 Nr. 1:** `parse_json_field("class")` muss bei einem Objekt nur
  mit `classification` NA liefern. Ein Objekt mit beiden Namen und
  verschiedenen Werten muss exakt `class` liefern. Der erste Fall
  unterscheidet insbesondere `exact = TRUE` von partiellem Matching.
  Nr. 2: keine Aufrufer von `hash_object()`; Prompt-Hash und Daten-SHA-256
  behalten ihre getrennten bestehenden Verträge.
- **BL-146 Nr. 1:** Plot tatsächlich auf ein temporäres/NULL-Gerät zeichnen
  und endliche korrekte Achsengrenzen trotz NA prüfen; Zeitformat mit
  kontrollierter Zeit und Zeitzone im Renderparameter prüfen; einen
  benannten Atomvektor mit `criteria/verdict/sections` als Assessment
  abweisen, ohne dass die zweite Teilbedingung den Nicht-Listen-Fall
  verdeckt. Darstellungsassertionen ausdrücklich als solche kennzeichnen.
- Bestehende Unit-Suiten für Design/Run, Parser, Fit/GRR, Bootstrap,
  Bericht/Provenienz und Regelkarten vollständig mitlaufen lassen.
  Regression der Kriterien K-M0-7, K-M2-3/-5/-6, K-M3d-1 bis -6,
  K-M1c-1/-2/-4/-7 und K-M1d-6 sowie der M3c-Regelkartenprüfungen.
  K-M3d-2 bleibt für die alte Zahlengrammatik in allen Stufen warnungsfrei.
- QA-Regressionsfälle bleiben unverändert, insbesondere
  QA-M3c-FUZZ-1 (ungültige Regelkarte beim Bericht ohne Warnung) und
  QA-M3d-FUZZ-1 (bisheriger Zahlenwert trotz neuer Warnung). Neue
  E2E-/Fuzz-Fälle und deren Bewertung gehören zu QA/Reviewer.

### E3: Bestandstests für die vollständig mutierten Dateien

Die folgenden kurzen Tests ergänzen den Nachweis des neuen Verhaltens.
Sie prüfen beobachtbare Verträge auf kleinen synthetischen Eingaben;
exakte Darstellungs- und Diagnoseerwartungen werden im Test als solche
gekennzeichnet. Die erwartete Ausgabe wird aus den bekannten Objektdaten
aufgebaut, nicht aus der Ausgabe der geprüften Methode übernommen.

1. **`test-design-contracts.R`: Summary und Print (E3 Nr. 1).**
   Ganze `capture.output()`-Ergebnisse: Kopfzeile, Itemzahl, Prompt- und
   Modellzahl mit den durch `", "` verbundenen Namen, Replikate, Blöcke,
   Aufrufzahl, Leerzeile und Überschrift der ersten Zeilen. Die Datenzeilen
   mit Vorgabe `n = 6` und ausdrücklich anderem `n` prüfen, ohne Zeilennamen.
   Für Prompts mit 39, 40 und 41 Zeichen stehen die erwarteten Texte separat
   fest: erst bei 41 Zeichen die ersten 40 plus `"..."`. Ein nachfolgender
   Ausgabemarker prüft den Zeilenabschluss. `withVisible()` prüft die
   unsichtbare Rückgabe des ursprünglichen Objekts für beide Methoden.
2. **`test-design-contracts.R`: Eingabeprüfung (E3 Nr. 2).**
   `reps` und `blocks` jeweils separat mit 0, 0.5 und `"2"` ablehnen;
   1 zulassen. Die bestehenden Meldungen
   `` `reps` must be >= 1. `` und `` `blocks` must be >= 1. `` genau prüfen.
   Ungültige `models` ergeben
   `` `model` must be a non-empty character vector. ``. Neben dem Fehler
   werden `conditionMessage()` vollständig und `conditionCall()` als NULL
   geprüft; keine Produktänderung an diesen bestehenden Prüfungen.
3. **`test-utils-contracts.R`: `as_items()` (E3 Nr. 3).**
   Unbenannter Zeichenvektor, teilweise benannter Vektor und Datenrahmen
   ohne `item_id`: `I001`, `I002`, … bzw. Auffüllen an der richtigen
   Position. `identical()` prüft Kennungen und Zeichentypen; Typen weiterer
   Datenrahmenspalten bleiben erhalten. Ungültiges `items`, fehlendes
   `text` und doppelte Kennungen prüfen jeweils die vollständige bestehende
   Meldung und `conditionCall() = NULL`.
4. **`test-utils-contracts.R`: `as_named()` und
   `stop_if_missing_cols()` (E3 Nr. 4).** Nicht-Zeichenvektor und leerer
   Vektor getrennt, doppelte Namen, automatisch aufgefüllte Index- und
   Wertnamen sowie richtige Argumentnamen in allen Diagnosen. Zwei
   fehlende Spalten in der erwarteten Folge mit `", "`, Vorgabe
   `what = "data"` und explizites `what`; bei vollständigen Spalten
   unsichtbares TRUE. Fehlertexte vollständig und `conditionCall() = NULL`
   prüfen.
5. **`test-utils-contracts.R`: `hash_text()` (E3 Nr. 5).**
   `hash_text(c("a", "b"))` gegen einen unabhängig mit
   `digest::digest(..., algo = "md5", serialize = FALSE)` berechneten
   Hash der ausdrücklich gebildeten Rohbytes prüfen: `a\nb\n` im
   Linux-Gate, gemäß `?writeLines` `a\r\nb\r\n` unter Windows.
   Zusätzlich Ungleichheit zu `hash_text("ab")`; keine vom Produkt
   errechnete Erwartung, keine feste empirische Hashkonstante und keine
   Änderung der bisherigen Hash-Semantik. Den vorhandenen Suggests-Schutz
   für `digest` beachten.
6. **`test-design-contracts.R`: Reihenfolge (E3 Nr. 6).**
   Mit protokolliertem Seed 77 und festem RNGkind unabhängige
   `sample.int()`-Permutationen pro Block bilden. Die Schlüsselzeilen des
   randomisierten Plans gleichen diesen Permutationen des festen Plans;
   ihre Folge unterscheidet sich vom festen Plan. Fortlaufende Positionen
   pro Block prüfen, den Test-RNG-Zustand anschließend wiederherstellen.
7. **`test-boot-rng.R` und neue Prüfpfade (E3 Nr. 7/8).**
   Zustand und Abwesenheit der `.Random.seed` bei Erfolg und nach einer
   bereits erfolgten Design-Randomisierung mit anschließendem Fehler
   prüfen (BL-155). Jede Teilbedingung der Regel-/Baseline-Prüfung wird
   einzeln angesprochen: numerischer Typ, komplex, Skalarlänge,
   Endlichkeit, Ganzzahligkeit und Grenzen 1/2; bei vollständig gesetzten
   Parametern keine Baseline-Prüfung. Alle Zahlenparser-Stufen, beide
   Choice-Modi samt impliziter Übergangsform und alle Platzhalter-Stufen
   erhalten positive und negative Fälle mit genauen Diagnosen.
8. **Laufzeit, Einordnung und Äquivalenz (E3 Nr. 9/10).**
   Die Dateinamen liegen außerhalb des derzeitigen `MUT_TEST_EXCLUDE`;
   Ziel sind Sekunden je ergänzter Gruppe, gemessen im BUILD, ohne neue
   Bestehensschwelle. Die bestehenden Tests laufen weiter. Die im Review
   genannten Äquivalenzkandidaten (`drop`, `substr`, `on.exit`, `useBytes`,
   `_PACKAGE`) sind nicht freigegeben. Erst ein konkreter aktueller
   Überlebender mit allgemeinem Beweis rechtfertigt einen einzelnen
   `MUT-EQUIV.json`-Antrag; die Entscheidung liegt beim Reviewer. Keine
   Codeumbauten, Mutator- oder Testausschlüsse zum Erhöhen des Scores.

### Ausführung im BUILD und in GATES

Alle folgenden Läufe sind geplant, nicht bereits in PLAN ausgeführt.
Lokale Prüfungen laufen in Positivlisten-Paketkopien unter `/tmp`,
ohne Git-Verzeichnis und Schlüsseldateien. `REPO_ROOT` zeigt für die
vorhandenen Ressourcenhelfer auf das Originalrepo; der Produktcode wird
aus der Kopie geladen. Rohlogs, erzeugte Berichte und Pakettarballs bleiben
in temporären Verzeichnissen, relevante Befehle/Outputs werden später
im zugewiesenen Handoff und PROGRESS festgehalten.

1. Syntax-/Formals-Prüfung, dann gezielte und vollständige Unit-Läufe:
   `testthat::test_dir("tests/testthat", load_package = "source", reporter = "summary")`
   mit `NOT_CRAN=true`, `REPO_ROOT`, dokumentierter Locale/Zeitzone und
   `options(testthat.progress.max_fails = Inf)` für vollständige
   Fehlererfassung. Die beiden angeforderten Altvertrag-Änderungen werden
   einzeln auf Nachweisstärke geprüft, nicht einfach entfernt.
2. Zugängliche Abnahme-/Regressionsdateien unverändert und mit ihren
   Helfern ausführen; Git verwendende Prüfwege bleiben P-M4p-08 zufolge
   beim Orchestrator. Ein lokaler Vorher-/Nachher-Vergleich der gehashten
   Ausgangskopie ist Zusatzdiagnose und wird nicht als bestandener
   offizieller Tagvergleich bezeichnet.
3. Roxygen-Hilfen in einer eigenen Kopie mit
   `roxygen2::roxygenise(".", roclets = "rd")` erzeugen, nur die geplanten
   Hilfen übernehmen. API-Präfix gegen ANK-02, neue Endargumente und
   unveränderte Exporte prüfen. Alle Beispiele und Vignetten offline bauen.
4. `R CMD build <Paketkopie>` und
   `R CMD check --as-cran --no-manual llmsa_0.2.0.9000.tar.gz` außerhalb
   des Arbeitsbaums. Öffentlicher installierter Kontext ohne Repo-Anker
   und der vollständige Ressourcen-Kontext bleiben unterscheidbar.
   ERROR/WARNING und Infrastruktur-NOTEs mit echtem Output berichten;
   keine Paketinstallation oder Abschwächung der Prüfregeln.
5. Der Orchestrator führt den vollständigen konfigurierten Testbefehl aus:
   `Rscript orchestrator/lib/r-tests.R tests/testthat tests/acceptance tests/simulation tests/e2e tests/fuzz`.
   Dazu deps, lint, trace, territory, mutgate und golden-adr; `88-mutfull`
   ist nur für M1c vorgesehen. Klasse-A-Budgets bleiben ANK-TOL.sim_runtime,
   Klasse-B-Präfixe ANK-TOL.n_check; keine neuen Vollläufe.
6. Mutation nach QA über alle sechs geänderten R-Dateien mit der
   unveränderten Gate-Konfiguration. Bei roten Tests Produkt bzw.
   berechtigten Testumgebungsfehler nach ADR-027 beheben; bei Äquivalenz
   nur einen konkreten belegten Claim vorlegen. Abschließende
   Dateiinventur, echter Gate-Output und Reviewer-Verdict entscheiden,
   nicht dieser Plan.

### Historische lesende Nachweise aus PLAN Runde 1

Die folgenden Outputs stammen aus Runde 1 und sind als historische Belege
erhalten. Die erneute Struktur-/Backlogprüfung und die Inventur dieser
Fortschreibung stehen in `PLAN-UPDATE.md`, Abschnitt „Testplan“.

Die mit Python `hashlib.sha256()` ausgeführte Prüfung der aktuellen
Dateien gegen `reference/anchors/ANK-35.json` ergab:

```text
ANK-35 comparison reference: v0.2.0
R/parse.R MATCH
R/utils.R MATCH
R/design.R MATCH
R/grr.R MATCH
R/spc.R MATCH
```

Die gekürzte Darstellung lässt ausschließlich die mit ausgegebenen
SHA-256-Zeichenketten weg. Es wurden keine Produkt-/Abnahmetests oder
Gates ausgeführt. Eine lesende Inventur vor dem Schreiben des Plans
erfasste 490 Produkt-, Test-, Dokumentations-, Anker- und Vorgabendateien.
Der Vergleich nach dem Schreiben fand in diesen Pfaden keine Änderung,
Ergänzung oder Entfernung. Die Python-Strukturprüfung zählt als erledigt
gestrichene Befundtexte in BACKLOG getrennt und vergleicht die übrigen IDs
mit den einzelnen Tabellenzeilen des Plans. Ihr Output und der
SHA-256-Inventurvergleich lauten:

```text
PLAN sections: 6/6
Criteria: 7/7
Backlog: 108/108 non-struck entries
Closed backlog rows excluded: 49
Duplicate backlog rows: 0
Missing sections: []
Missing criteria: []
Missing backlog entries: []
Extra backlog entries: []
Inventory: 490/490 unchanged; 0 added; 0 removed; 0 changed
```

Alle sieben im Testplan genannten M4p-Abnahmedateien sind vorhanden;
die Textprüfung fand keine Konfliktmarker. Dies belegt Planvollständigkeit
und unveränderte inventarisierte Dateien, keine erfüllten Produktkriterien.
