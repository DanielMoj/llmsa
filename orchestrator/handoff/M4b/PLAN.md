# PLAN — M4b, Runde 1

Stand: 15.12.2026. Rolle: Builder. Phase: PLAN.

## Ziel

M4b ergänzt die Auswertung gespeicherter Antworten mit mehreren Parsern,
den ausdrücklich gewählten toleranten Parser und die elementweise
Verarbeitung von Vektoren. Maßgeblich sind
`docs/05-ausbau-stufe1-2.md` §M4b, K-M4b-1 bis K-M4b-5, sowie
ADR-069 Nr. 2–3, 5–9, 11, 19–21 und ADR-074.

| Kriterium | Geplantes Ergebnis |
| --- | --- |
| K-M4b-1 | `msa_parse_sensitivity()` reproduziert mit dem ursprünglichen Parser die gespeicherte Wertespalte, auch mit Parsern je Prompt, Backendfehlern und leeren Antworten. |
| K-M4b-2 | Gleiche Parser ergeben identische Werte, Einstufungen, Zählungen und optionale GRR-Ergebnisse; der Vergleich mit dem ersten Parser weist keine Änderungen aus. |
| K-M4b-3 | `parse_lenient()` setzt die vier Regeln in der vorgeschriebenen Reihenfolge um und erfüllt sämtliche Regelmengen von ANK-99. |
| K-M4b-4 | Alle fünf Parser liefern ab Länge zwei die namenlose Verkettung ihrer Skalaraufrufe einschließlich der Warnungsfolge. Die vier bestehenden Parser behalten für NULL, Länge null und Länge eins das Verhalten von 0.3.0. |
| K-M4b-5 | Werte, Statuscodes und Vergleichszahlen des konstruierten Laufs entsprechen ANK-99; nur der Anteil nutzt ANK-TOL.arithmetic. |

Grundlagen dieses Plans sind AGENTS.md, IMPLEMENTATION-RULES.md,
contracts/PROTOCOLS.md, PROGRESS.md mit dem aktuellen M4a-Stand und dem
Parserverlauf aus M3d/M4p, BACKLOG.md, orchestrator/LESSONS.md,
orchestrator/handoff/SCHEMA.md und M4b/CRITERIA.json einschließlich
ACC-1 bis ACC-21. Gelesen sind die fünf M4b-Abnahmedateien samt
setup-m4b.R, die angepassten Vektorblöcke von K-M4p-1/-2, die
betroffenen Unit-Tests, R/parse.R und die Anschlussstellen in
R/run.R und R/failures.R. Ergänzend gelten docs/01 §§1–2, 4–9
und die Ankerpflege nach ADR-073.

Dieser Plan schreibt ausschließlich `orchestrator/handoff/M4b/PLAN.md`.
Die folgenden Änderungen sind Arbeit für BUILD nach der Planprüfung.
Es wird kein Produktkriterium als erfüllt und kein Gate als grün erklärt.

## Dateien

### Geplanter BUILD-Umfang

| Datei | Änderung und Zweck |
| --- | --- |
| `R/parse-sensitivity.R`, neu | Export `msa_parse_sensitivity()`, interne Eingabe-/Auswertungshilfen und `print.msa_parse_sensitivity()`. |
| `R/parse-lenient.R`, neu | Export `parse_lenient()`, Regelprüfung und Skalarverarbeitung; gemeinsamer interner Vektorisierungshelfer für die Parser. |
| `R/parse.R` | Bestehende Skalarparser an den Vektorisierungshelfer anschließen und gemeinsame Roxygen-Hilfe ergänzen. Die skalaren Extraktionsalgorithmen und Übergangsbedingungen bleiben erhalten. |
| `tests/testthat/test-parse-sensitivity.R`, neu | Neuparsung, Fehler, Warnungen, Tabellen, Klassifikationsdelegation, Randfälle und Druck. |
| `tests/testthat/test-parse-sensitivity-grr.R`, neu | Optionaler Fit, Durchreichargumente, gleiche Parser und Fortsetzung nach einem fehlgeschlagenen Fit. |
| `tests/testthat/test-parse-lenient.R`, neu | Regelwirkung und Zusammenspiel, Eingabeprüfung, Abwesenheit von jsonlite und strikter Bezug. |
| `tests/testthat/test-parser-vectors.R`, neu | Skalar-/Vektorrelation, Typen, Namen und Warnungsobjekte für sämtliche Parservarianten. |
| `tests/testthat/test-parser-transitions.R` | Vektorerwartungen in den Blöcken ab bisher Z. 67 und Z. 115 gemäß §M4b Nr. 3.4 und ADR-074 ersetzen; BL-158 durch Kennzeichnung eigener Meldungstexte und Prüfung von `conditionCall()` schließen. |
| `man/msa_parse_sensitivity.Rd`, neu; `man/parsers.Rd` | Aus Roxygen erzeugte Hilfe, kurze Beispiele ohne Fit; JSON-Beispiele mit Abhängigkeitsschutz. |
| `NAMESPACE` | Die beiden neuen Exporte und die S3-Druckmethode aus Roxygen registrieren. |
| `NEWS.md` | Je ein englischer Eintrag für Neuparsung, toleranten Parser und die sofortige Vektorkorrektur samt bisherigem Verhalten. |
| `_pkgdown.yml` | Beide neuen Exporte im Referenzindex abdecken, einschließlich der Zuordnung von `parse_lenient` zur gemeinsamen Parserhilfe; Ziel und sonstige Konfiguration beibehalten. |
| `PROGRESS.md` | Umsetzung, tatsächliche Befehle/Outputs, Laufzeiten, Einschränkungen und Backlog-Behandlung dokumentieren. |

Unter `R/` sind damit genau die drei Dateien aus §M4b „Dateien“
und ADR-069 Nr. 2 vorgesehen. Klassifikation, Laufaufzeichnung,
Backends, Fit und GRR werden aufgerufen, ohne ihre Dateien zu ändern.
Ein Berichtsteil zur Parser-Sensitivität gehört nicht zu M4b.

DESCRIPTION bleibt bei 0.3.0.9000 und den vorhandenen Abhängigkeiten;
jsonlite ist bereits Suggests. Es entstehen weder neue Daten noch
Golden-Dateien. ANK-02 und sämtliche Reviewer-/QA-Dateien bleiben im
Besitz ihrer Rollen. Die zwei M4p-Abnahmeanpassungen sind bereits
vorhanden (ACC-17). QA übernimmt ausschließlich ihre in §M4b Nr. 3.4
benannten Fuzz-Stellen: `tests/fuzz/test-m3d-qa-fuzz.R:49`, den
JSON-Vektor in derselben Datei ab Z. 80 sowie
`tests/fuzz/test-m4p-qa-fuzz.R:152–157`.

Die Hilfe zu `msa_parse_sensitivity()` beschreibt die Neuparsung ohne
Modellaufruf oder Store-Schreibzugriff, die Abgrenzung der Formatfehler
in `resolved` und das Risiko falscher Werte durch tolerant gelesene
Antworten anhand von `changed_values` und `new_failures`.
Die gemeinsame Parserhilfe erklärt jede Regel in ihrer festen Folge
mit je einem kurzen Beispiel, die ausdrückliche Auswahl von
`parse_lenient()` und das Vektorverhalten sämtlicher Parser.

### Anker und installierte Kopien

ANK-38 belegt den Parserstand 0.3.0, ANK-99 die konstruierte Fallliste.
ANK-69 liefert die bestehende Skala, ANK-TOL.arithmetic die Toleranz
des Anteils. Erwartungswerte bleiben in Tests/Ankern; der Produktcode
enthält allgemeine Parserregeln und Zählungen und liest keine
Repository-Anker zur Laufzeit.

Die gelesenen `inst/validation/*/SOURCES.json` verweisen weder auf
ANK-38 noch auf ANK-99. ANK-TOL liegt unter
`inst/validation/{numeric,latent,m1d}/anchors/ANK-TOL.json`;
`inst/validation/planning/SOURCES.json` verwendet die numerische Kopie.
Original, drei Kopien und beide Hashfelder aller vier Manifeste stimmen
in der ausgeführten Leseprüfung überein. ACC-1 dokumentiert, dass
ACCEPTANCE M4b keinen bestehenden Anker geändert hat. Daher ist derzeit
kein Erzeugerlauf vorgesehen.

Ändert die Planprüfung doch einen kopierten Anker, wird der Umfang
ausdrücklich nach ADR-073 ergänzt: betroffene Kopien/Manifeste und
die vorhandenen Erzeuger nennen; bei ANK-TOL
`make_validation_numeric.R`, `make_validation_latent.R` und
`make_validation_m1d.R`, anschließend
`make_validation_planning.R --out <temporäres Verzeichnis>` gemäß
ADR-073 Nr. 3. Keine Handkopie und keine Abschaltung der Driftprüfung.
Das angekündigte Reviewer-ADR zu ANK-38, ANK-99 und den
ACCEPTANCE-Auslegungen bleibt Aufgabe von PLAN-REVIEW (ACC-1).

## Schnittstellen

### Neuparsung

Die neue öffentliche Signatur lautet unverändert nach §M4b Nr. 1.1:

```r
msa_parse_sensitivity(
  runs, parsers, levels = NULL, type = NULL,
  by = c("model", "prompt"), refusal_patterns = NULL, ...
)
```

Die Funktion führt keine Modellaufrufe aus, schreibt keinen Store und
verändert weder `runs` noch dessen Attribute.

1. `runs` ist ein Datenrahmen gemäß dem Vertrag von `msa_failures()`
   mit zusätzlicher Spalte `response`. Fehlende Pflichtspalten werden
   benannt. `parsers` hat mindestens zwei eindeutige, nichtfehlende,
   nichtleere Namen. Jeder Eintrag ist eine Funktion oder eine benannte
   Liste von Funktionen je Prompt. Fehlende Promptzuordnungen nennt der
   Fehler vollständig zusammen mit dem Eintragsnamen; zusätzliche
   Zuordnungen außerhalb des Laufs sind zulässig (ACC-2).
2. Der erste Eintrag ist der Bezug. Für jeden Parser werden die
   ursprünglichen Laufzeilen in ihrer Folge bearbeitet. Ein belegtes
   `error` ist weder NA noch `""`; eine fehlende Fehler-Spalte gilt
   wie bei M4a als unbelegt. Bei belegtem Fehler oder NA in `response`
   entsteht `NA_character_` ohne Parseraufruf. Leerraum oder `""` ohne
   belegten Fehler wird dagegen dem Parser übergeben.
3. Jeder lesbare Text wird genau einmal und einzeln übergeben. Nur
   Parserfehler werden wie in `msa_run()` zu NA; NULL und Ergebnisse
   anderer Länge als eins ebenfalls. Danach folgt `as.character()`,
   ohne Rundung durch `format()`, ohne Auswahl des ersten Elements
   eines mehrwertigen Ergebnisses und ohne erneuten Parseraufruf.
4. Ein aufrufender Warning-Handler zählt jede Warnung und muffelt sie,
   auch mehrere Warnungen desselben Aufrufs oder Warnungen vor einem
   Parserfehler. Die Zählung gilt je Parser, nicht je warnender Zeile.
   Die Behandlung ist auf Parseraufrufe begrenzt; Fitwarnungen werden
   nicht als Parserwarnungen gezählt oder pauschal unterdrückt.
5. Für jeden Parser entsteht eine lokale Kopie von `runs` mit ersetzter
   Spalte `value`. Weitere Spalten, Klasse und Designattribut bleiben
   für `msa_failures()`/`msa_fit()` erhalten. Insbesondere werden
   importierte Statusangaben nicht eigenmächtig entfernt. Aufruf:
   `msa_failures(neuer_lauf, by = by, levels = levels,
   refusal_patterns = refusal_patterns, decompose = FALSE)`.
   Die Einstufungslogik und ihre Vorrangfolge werden nicht dupliziert.
6. `type = NULL` erzeugt keinen Fit. Ansonsten werden die drei
   vereinbarten Typen `numeric`, `ordinal` und `binary` zugelassen,
   und je Parser wird `msa_grr(msa_fit(neuer_lauf, type = type,
   levels = levels, ...))` berechnet. Die Argumente aus `...` gehen
   ausschließlich an `msa_fit()`. Ein Fitfehler wird als
   `conditionMessage()` in dessen Listeneintrag gespeichert;
   die Auswertung der anderen Parser wird fortgesetzt.

Rückgabe: eine Liste der neuen S3-Klasse `msa_parse_sensitivity`.
Die Tabellenschemata folgen ACC-5 bis ACC-8:

| Feld | Vertrag |
| --- | --- |
| `values` | Datenrahmen: `block, item_id, prompt_id, model_id, rep`, danach eine Zeichenvektorspalte je Parser in Parserfolge; genau die ursprünglichen Laufzeilen in deren Folge. Vorhandene Schlüsselspalten behalten ihre Typen und Werte. Fehlt `block`, gilt der M4a-Standard Block eins. |
| `failures` | Nach Parsern benannte Liste der vollständigen Ergebnisse von `msa_failures()`. Angefügte `not_run`-Zeilen eines Designs gehören hierher, nicht als zusätzliche Zeilen nach `values`. |
| `counts` | Eine Zeile je Parser: `parser`, `n_not_run, n_timeout, n_backend_error, n_ok, n_truncated, n_content_filter, n_empty, n_refusal, n_out_of_scale, n_ambiguous, n_parse_error` und `n_warnings`. Die Statuszählungen stammen aus allen Zeilen von `failures[[p]]$calls`. Die vorhandene interne Codeliste wird wiederverwendet. |
| `resolved` | Eine Zeile je Parser außer dem Bezug: `parser, format_errors, resolved, prop_resolved, new_failures, changed_values` in dieser Reihenfolge. |
| `grr` | NULL ohne `type`; sonst eine in Parserfolge benannte Liste aus `msa_grr`-Objekten beziehungsweise einzelnen Fehlertexten. |

Zählspalten werden als ganze Zahlen, Anteile als Doubles angelegt;
namenlose Zeichenvektoren bilden die Wertespalten. Das umfasst leere
Läufe: null Zeilen in `values` und eine Vergleichszeile je Nichtbezug
mit `prop_resolved = NA_real_`. Ohne geplante Aufrufe enthält `counts`
eine Nullzählungszeile je Parser; bei einem Design mit geplanten
Aufrufen enthält `n_not_run` deren von M4a bestimmte Zahl.

Die Mengen für `resolved` werden aus den Statuscodes gebildet:
Formatfehler des Bezugs sind ausschließlich `out_of_scale`,
`ambiguous` und `parse_error`. `resolved` zählt deren Übergang
zu `ok`, `new_failures` den Übergang `ok` zu jedem anderen Code,
`changed_values` unterschiedliche gespeicherte Texte bei zweimal
`ok`. Bei null Formatfehlern ist der Anteil NA. Die ursprünglichen
Zeilen werden positionsgleich verglichen; gemeinsame zusätzliche
`not_run`-Zeilen tragen zu keiner dieser drei Änderungszahlen bei.

`print.msa_parse_sensitivity(x, ...)` zeigt `counts` und `resolved`
und gibt `x` unsichtbar zurück. Der Druck führt keine neue Analyse
und keinen Fit aus.

### Toleranter Parser

```r
parse_lenient(
  levels, field = NULL, aliases = NULL,
  rules = c("fences", "json", "case", "synonyms")
)
```

Die Fabrik prüft die Argumente vor der Rückgabe des Parsers:
`levels` ist ein nichtleerer Zeichenvektor ohne NA, leere oder
doppelte Einträge; `field` ist NULL oder eine belegte einzelne
Zeichenkette. Aliasse sind benannte Zeichenvektoren oder Listen mit
je einer Zielstufe aus `levels`. Fehlende/leere Synonymnamen,
unzulässige Ziele, Mehrfachnamen und Kollisionen mit Stufen werden
mit `aliases` benannt, unter `case` auch ohne Beachtung der
Groß-/Kleinschreibung. Ungültige Regeln nennen `rules`.
Auch ungenutzte Konfigurationsargumente werden geprüft (ACC-9).

Der Skalarpfad verarbeitet den Text in fester Folge, unabhängig von
der Reihenfolge der gewählten Regeln:

1. `fences`: An LF trennen; die erste Zeile, deren erste drei Zeichen
   Gravis-Zeichen sind, öffnet den Block, die nächste solche Zeile
   schließt ihn. Nur die dazwischenliegenden Zeilen ersetzen den Text.
   Ohne Schlusszeile bleibt er erhalten. Keine Einrückungsbereinigung
   oder Leerraumbehandlung vor dieser Suche.
2. `json`: Nur bei gewählter Regel und vorhandenem `field` den
   bestehenden Parser `parse_json_field(field)` verwenden. Er liefert
   das exakte Feld des ersten vollständig geschlossenen Objekts unter
   Beachtung von Strings/Fluchtzeichen. Nur eine skalare Zeichenkette
   oder Zahl ersetzt den Text; bei nicht lesbarem Feld bleibt er
   erhalten. Kein Rückgriff auf spätere Objekte oder untergeordnete
   Felder, kein Dateizugriff durch JSON-Parsing. Die Fabrik benötigt
   jsonlite nur in dieser Konfiguration und nennt es bei Abwesenheit.
3. Rand-Leerraum entfernen; für den neuen Parser wird die Lesart aus
   ACC-13 verwendet: ASCII-Leerzeichen, Tab, CR, LF, FF und VT.
   Die bestehenden Parser behalten ihre bisherige Leerraumregel.
4. Vollständigen Text mit Stufen vergleichen, mit `case` ohne
   Beachtung der Groß-/Kleinschreibung; anschließend gegebenenfalls
   mit den Synonymnamen. Ergebnis ist immer die Originalschreibweise
   der zugeordneten Stufe. Keine Muster- oder Teilstringsuche.
5. Ohne Treffer `NA_character_`. Ohne Regeln wirkt nur der genaue
   Vergleich nach Randbereinigung. NULL, Länge null und fehlende
   Elemente liefern `NA_character_`.

Die neue Fabrik bleibt eine ausdrückliche Auswahl des Anwenders.
Keine andere Paketfunktion ruft `parse_lenient()` auf oder verwendet
sie als Vorgabe; der gemeinsame interne Vektorhelfer ist davon
unabhängig (ACC-16).

### Bestehende Parser und Vektorisierung

Unverändert bleiben Signaturen und Vorgaben:

```r
parse_identity(text)
parse_number(decimal = ".", ambiguous = c("warn", "na", "first"))
parse_choice(levels, aliases = NULL, whole_word = FALSE)
parse_json_field(field)
```

Der gemeinsame Helfer wendet ab Länge zwei den jeweiligen Skalarpfad
sequentiell auf `text[i]` an. Er verkettet die Rückgaben und entfernt
die Ergebnisnamen; er sortiert, dedupliziert oder parallelisiert
nicht. Die Auswahl des einzelnen Elements bewahrt den Eingabetyp,
beispielsweise bei Faktoren. Eingaben der Länge null/eins und NULL
gehen direkt durch den unveränderten Skalarpfad.

Bei `parse_choice()` bleibt `missing(whole_word)` in der Fabrik
entscheidend. Sowohl der ausdrückliche Wortparser als auch der
ausdrückliche Teilstringparser und der implizite Warnpfad werden
vektorisiert. Die Warnung entsteht einmal je betroffenem Element
an dessen Position. Bei `parse_number()` gilt dasselbe für beide
Dezimalzeichen und alle drei Modi. Klasse, Text und `conditionCall()`
der Warnungen bleiben erhalten; beide Übergangswarnungen haben
weiterhin `conditionCall() == NULL`. Die Vorgaben wechseln erst
in 0.4.0.

## Reihenfolge

1. Planprüfung einschließlich der unten bezeichneten Randfragen und
   des Reviewer-ADR aus ACC-1 abwarten. ADR-074 wird bereits als
   bindend behandelt. Vor BUILD die aktuellen R-/Test-/Ankerdateien
   lesend inventarisieren; `R/parse.R` anhand ANK-38 sichern.
2. Kurze unabhängige Verhaltenstests und Randfälle anlegen. Die beiden
   freigegebenen Alt-Vektorerwartungen ersetzen, alle übrigen
   Erwartungen der Blöcke erhalten. BL-158 einschließlich
   Warnungsobjekten erledigen.
3. Internen Vektorhelfer und die Anschlüsse in `R/parse.R` umsetzen.
   Zuerst Skalarvergleich, dann sämtliche Vektorvarianten prüfen,
   damit die gemeinsame Grundlage keine alten Aufrufer verändert.
4. `parse_lenient()` mit Fabrikprüfung und fester Regelreihenfolge
   ergänzen; JSON über den vorhandenen Parser. Regeln einzeln,
   kombiniert und in anderer Nennreihenfolge prüfen.
5. `msa_parse_sensitivity()` ohne Fit implementieren: Eingaben,
   Parserdispatch, Warnungszählung, lokale Wertespalten, Delegation,
   Zählungen und Vergleich. Danach optionalen Fit und Druck ergänzen.
6. Englische Hilfen/Beispiele und NEWS schreiben, Roxygen in einer
   temporären Kopie ausführen, nur die vorgesehenen Rd-/NAMESPACE-
   Änderungen übernehmen und den Referenzindex ergänzen.
7. Gezielte lokale Tests, installierte Pakettests und Prüfzeitmessung
   ausführen; danach die vollständigen zulässigen Regressionen.
   Befehle, echte Outputs und getrennte Infrastruktur-/QA-Befunde
   in PROGRESS dokumentieren.
8. QA ändert ihre drei Vektorstellen. Anschließend laufen die
   kumulativen Gates einschließlich genau eines regulären
   Mutationslaufs je Runde nach QA. Review und Phasen-Commit bleiben
   beim Harness. Nach DONE prüft der Betreiber drei Betriebssysteme
   und pkgdown vor M4c.

## Risiken

### Verhalten und Auslegungen

- **Skalarkompatibilität:** Ein vorgeschaltetes `as.character(text)`
  über den ganzen Vektor oder ein Umbau der Übergangserkennung kann
  Länge-eins-Typen, Namen oder Warnungen verändern. Deshalb bleibt
  der Skalarpfad erhalten und wird gegen den ankerbelegten Stand geprüft.
- **Warnungen und Fehler:** `suppressWarnings()` würde die Zählung
  verlieren; ein abfangender Warning-Handler könnte den Parser vor
  dessen Rückgabe abbrechen. Verwendet werden aufrufende Handler
  mit Muffle-Restart und ein enger Error-Handler für den Parser.
- **Ausfallarten und Zeilenbezug:** Eine erfolgreiche Extraktion kann
  einen falschen Wert erzeugen. `resolved` ersetzt deshalb weder
  `new_failures` noch `changed_values`. Schlüssel, Design und
  ursprüngliche Zeilenfolge werden erhalten. Importierte Statuscodes
  behalten den Vorrang aus M4a; es wird kein zweiter Klassifikator gebaut.
- **Reihenfolge der Regeln:** Vorzeitiges Trimmen akzeptierte
  eingerückte Zäune; JSON vor `fences` könnte die Sprachangabe
  `{r}` statt des Blockinhalts lesen. ANK-99 enthält Gegenfälle.
- **Fits:** Alle Vergleiche entstehen in derselben Sitzung; keine
  eingefrorenen Fitwerte, keine Toleranzlockerung, kein Ausbau des
  numerischen/latenten Kerns. Ein Fehler des ersten oder mittleren
  Parsers darf nachfolgende Fits nicht verhindern.
- **Prüfumgebung:** Neue Tests funktionieren gegen Quellstand und
  installiertes Paket. Optionale Pakete werden geschützt; fremde
  Namensräume müssen nicht verändert werden. Lokale Socket-Sperren
  und historische Git-Leser werden getrennt vom Produktergebnis
  dokumentiert.

Die Auslegungen aus ACC-2 bis ACC-15 werden als Planungsgrundlage
übernommen; ACC-16/-17 bestimmen Vorgabefreiheit und vorhandene
Abnahmeanpassungen, ACC-18 ist durch ADR-074 ergänzt, ACC-19/-20
werden im Testplan berücksichtigt. ACC-21 beschreibt Reviewer-Proben,
keine in dieser PLAN-Phase ausgeführte Produktprüfung.

Für folgende zusätzliche Ränder enthält die Spec keine vollständige
Festlegung. Sie sind Vorschläge zur Entscheidung in PLAN-REVIEW,
keine erfundenen Abnahmeanforderungen:

| Planpunkt | Fundstelle und Vorschlag |
| --- | --- |
| P-M4b-01 | §M4b Nr. 2.1, ACC-9: `rules = NULL` wie die leere Regelmenge behandeln, wiederholte gültige Regeln einmal anwenden; Auswahl als Menge, Reihenfolge weiterhin fest. Andere Typen, NA und unbekannte Namen benannt abweisen. |
| P-M4b-02 | §M4b Nr. 2.1–2.3: Bei Stufen, die sich nur in Groß-/Kleinschreibung unterscheiden, zunächst den exakten Treffer nehmen, sonst unter `case` den ersten Treffer in Stufenfolge, entsprechend der vorhandenen Mini-Referenz. Keine zusätzliche, bisher ungenannte Verbotsregel für solche Stufen einführen. |
| P-M4b-03 | §M4b Nr. 1.2/1.5, ACC-5: Parsernamen können mit Schlüsselspaltennamen kollidieren. Spalten deshalb positionsweise aufbauen, Schlüssel zuerst, Parser danach, mit unveränderten Namen ohne `make.names()`; keine Schlüssel überschreiben. Bei Kollision Zugriff auf die Parser-Wertespalte über ihre Position dokumentieren. |

Etwaige verbindliche Auslegungen am Ende der Planrunden gehören ins
Reviewer-ADR. Widersprüche zwischen Specs werden nach PROTOCOLS
eskaliert, nicht durch Änderungen von Tests oder Vertragstexten
aufgelöst.

### Backlog-Disposition

Die folgende Zuordnung erfasst sämtliche 112 nicht gestrichenen
Zeilen des gelesenen BACKLOG.md einschließlich sechs dort ausdrücklich
als erledigt beschriebener Altzeilen. So werden auch historische
Dauerhinweise nicht stillschweigend als abgeschlossen behandelt.
Bereits vollständig gestrichene Einträge werden nicht wieder geöffnet.
Bei Teileinträgen gilt der zuletzt dokumentierte Stand.
BACKLOG.md selbst wird nicht geändert.

| ID | Behandlung in M4b beziehungsweise begründete Vertagung |
| --- | --- |
| BL-01 | Betreiber/Terminplanung: historische AP1-Frist; der freigegebene M4b-Umfang folgt inzwischen ADR-069. Keine Erhebung oder Änderung des Terminplans. |
| BL-02 | Betreiber/Forschung: Neuheitsabgrenzung bei der Publikation fortführen; Parserimplementierung liefert keinen neuen Literaturvergleich. |
| BL-03 | Statistikkern/Forschung: berichteter Zwei-Stufen-Befund bleibt bestehen; neue Methoden erst mit eigenem Auftrag nach Block 1, weil R/fit.R gesperrt ist. |
| BL-04 | Forschung/AP5: verbleibende Bootstrapfrage vertagt; die vorhandenen berichteten Studien werden durch M4b nicht geändert. |
| BL-05 | Betreiber/AP1: Memorisierungsvorbehalt weiterführen; gespeicherte Antworten werden ohne neue Referenzklassen ausgewertet. |
| BL-06 | Betreiber: Rollenrouting und Modellzugang prüfen; außerhalb des Parserprodukts und des Builder-Zugriffs. |
| BL-07 | Betreiber/AP1: Anbieterstichprobe und Wiederholungstage bleiben Betriebsaufgabe; M4b führt keine API-Aufrufe aus. |
| BL-08 | Betreiber/AP7: Datenschutzvereinbarung vor Partnerdatenübermittlung; kein Bezug zu konstruierten Parserfällen. |
| BL-09 | Beachtet: keine geschützten Texte/Daten ins Paket übernehmen; Quellen- und Rechteprüfung bleibt bei Betreiber/Reviewer. |
| BL-10 | Betreiber/Publikation: historische Go/No-Go-Termine und Veröffentlichung entscheiden; M4b trifft keine Publikationsfreigabe. |
| BL-11 | Betreiber: Dashboard-/Kostenabgleich weiter offen; keine Schlüssel- oder Abrechnungszugriffe durch den Builder. |
| BL-12 | Laut Backlog seit 04.11. erledigt; kein erneuter Klasse-B-Volllauf in M4b. |
| BL-13 | Beachtet: kurze neue Tests, Messung der Laufzeit, Mutation nach QA. Timeout-/Harnessänderungen bleiben beim Betreiber; M4b ergänzt keine Simulation. |
| BL-14 | Historischer Kernprüfhinweis: keine Wiedereröffnung der abgenommenen Statistikkern-Meilensteine. Neue M4b-Belege folgen docs/01 §2. |
| BL-15 | Betreiber/Projektdokument: dortigen Fleiss-Text berichtigen; Implementierung abgeschlossen, kein Eingriff in R/agreement.R. |
| BL-17 | Betreiber/AP2: offener Live-Beleg gemäß Release-Bedingung, keine neuen Aufzeichnungen oder Backendänderungen in M4b. |
| BL-20 | Bestehenden ordinalen Orakelvertrag beibehalten; M4b ergänzt keinen Vergleich mit festen Kovariaten oder clmm2. |
| BL-21 | Reviewer/Betreiber: geschachtelte NIST-Fallstudie erst bei eigener Kriteriums-/Ankerplanung zuordnen; nicht Teil der Parserfälle. |
| BL-22 | Bestehende ANOVA-Reproduktion mit interactions = FALSE bleibt; M4b prüft nur die unveränderte Weitergabe dieses Arguments. |
| BL-23 | Statistikkern: dokumentierte Genauigkeitsgrenzen bestehen fort; kein Optimierer- oder Präzisionsumbau in diesem Dateiumfang. |
| BL-25 | Beachtet: Reviewer-ADR aus ACC-1 und ADR-073-Kopienprüfung; nachträgliche Ankeränderungen ausschließlich im Rollenvertrag. |
| BL-28 | Betreiber/AP1: Zugang, Guthaben, Limits und Geheimnisse verwalten; M4b braucht keine Modellzugänge. |
| BL-29 | Betreiber/Infevers: Nennungsrechte klären; bis dahin keine INSAID-Referenzklassen, in M4b keine neuen Quelldaten. |
| BL-30 | Betreiber/AP2: Pages, About, Zenodo und Releases; M4b ergänzt nur den erlaubten Referenzindex. |
| BL-31 | Betreiber/Git-Konfiguration: Commit-Identität außerhalb der Modellphase; keine Git-Kommandos des Builders. |
| BL-33 | Betreiber/Preflight: CLI-Vertrauen und Sandbox-Routen; weder Konfigurationsänderung noch Berechtigungsumgehung in M4b. |
| BL-34 | Betreiber/Runbook: Erreichbarkeit festlegen; der bestehende Eskalationsweg bleibt maßgeblich. |
| BL-35 | Betreiber/Template: Benachrichtigungsdefault korrigieren; kein Zusammenhang mit Parsercode. |
| BL-36 | Betreiber/Arbeitsumgebung: Dateisystemwechsel bei Bedarf separat; M4b legt keine Rohdaten oder neuen Textspiegel an. |
| BL-37 | Betreiber/Template: Kostenspur zusammen mit BL-11; keine Instrumentierung des Harness durch den Builder. |
| BL-38 | Laut Backlog bereits in Template 1.1.1 erledigt; nur historischer Loghinweis. |
| BL-39 | Betreiber/Beschaffung: Normen und Literatur für ihre vorgesehenen Anwendungen beschaffen; kein M4b-Kriterium hängt daran. |
| BL-40 | Betreiber/Reviewer: verbleibende Literaturbeschaffung und Vergleichswerte; ANK-99 ist ausdrücklich konstruiert. |
| BL-41 | Betreiber/Reviewer: Quelle vor künftiger Bandbezeichnung beschaffen; M4b führt keine Kappa-Bänder ein. |
| BL-42 | Betreiber/Reviewer: geschützte Datenblätter zwischen Phasen bereitstellen/abgleichen; die M4b-Abnahme benötigt keine. |
| BL-43 | Betreiber/AP1: Modell-/Provider-/Preisschnappschüsse vor Erhebung prüfen; Neuparsung liest keinen Live-Katalog. |
| BL-45 | Betreiber/Projektpflege: externe Projekt-/Harness-Dokumente aktualisieren; außerhalb des Schreibterritoriums. |
| BL-46 | Beachtet: keine neue Vignette und kein Fit im Beispiel; Laufzeiten messen. Vignetten-/Timeout-Betrieb bleibt beim Betreiber. |
| BL-47 | Betreiber/Publikation: Autoren richtig nennen; keine VariantBench-Nennung oder Datenaufnahme in M4b. |
| BL-48 | Reviewer/Betreiber: Gate-Kriterienzuordnung und Trace-Ausbau; fünf M4b-IDs werden im Plan/Testbezug ausdrücklich geführt. |
| BL-49 | Beachtet: Fitvergleich innerhalb derselben Sitzung und bestehende Ankertoleranzen; keine neue Optimierersteuerung als Vorgabe. |
| BL-51 | Betreiber/Architektur nach AP1: acmg-Exportentscheidung per ADR; die zwei M4b-Exporte sind separat freigegeben. |
| BL-52 | Laut Backlog mit AP1-Endauswertung am 11.11. erledigt; keine neue Erhebung oder Wiederholung in M4b. |
| BL-55 | Betreiber/Template: Umgang mit ignorierten Betreiberpfaden; der Builder schreibt nur seine Phasenartefakte, kein Rollback-/Statusumbau. |
| BL-57 | In M4b beachtet: keine neuen Argumente an bestehenden Funktionen; alte Formals und ANK-02 erhalten. Reviewer-Dauerprüfung bleibt. |
| BL-64 | Nächster freigegebener ACMG-Eingriff nach Block 1: Pilotquantil entkoppeln; R/acmg.R ist hier ausdrücklich ausgeschlossen. |
| BL-68 | Nächster ACMG-Eingriff: Herkunftsmeldung situationsgerecht formulieren; M4b liest keine Pilotstores und ändert R/acmg.R nicht. |
| BL-71 | Betreiber/AP1: Memorisierungskennzeichen/Archivstrategie nur mit ADR und gegebenenfalls Golden-Änderung; kein M4b-Datenauftrag. |
| BL-72 | Beachtet: plattformfähige Pfade und strikte Prüfung vorhandener Toleranzschlüssel. Alte Kern-/Pipelineprüfungen bleiben unverändert. |
| BL-73 | Nächster AP1-/ACMG-Auftrag: Pilotkostenspalten erklären und nachrechnen; außerhalb von R/parse*.R. |
| BL-74 | Betreiber/Erhebung: Laufzeiten und etwaige API-Parallelisierung; die neue Auswertung arbeitet lokal und sequentiell. |
| BL-75 | Nächster AP1-Auswertungsauftrag: Netzwartezeiten aus Latenzkennzahlen abgrenzen; M4b berechnet keine Latenzen. |
| BL-77 | Beachtet: referenzierte Aussagen mit Fundstelle, keine erfundenen QA-Zitate. Prompt-/Templatepflege bleibt beim Betreiber. |
| BL-79 | Betreiber/Template: Mutationsberichte archivieren; kein Schreiben von Gate-Berichten durch den Builder. |
| BL-80 | Betreiber/Spec-Pflege: Offsettext in docs/02 berichtigen; kein M4b-Kriterium oder Parserfall betroffen. |
| BL-81 | Nächster freigegebener Fit-Auftrag: offenen QA-Hinweis zur Behandlung fehlender Gruppen reproduzieren; R/fit.R bleibt in Block 1 gesperrt. |
| BL-84 | Nächster Fit-/Numerikauftrag: verbleibende Darstellbarkeits-/Einweg-Testlücken unterscheidend prüfen; kein zusätzlicher Mutationsscope in M4b. |
| BL-85 | Betreiber/Reviewer: Äquivalenzzuordnung an aktuellen Quelltext binden; M4b übernimmt keine alten Freigaben. |
| BL-86 | [INFRA], Betreiber: lokale Socket-/Uhrzeitgrenzen separat protokollieren; reguläre Gates liefern den Beleg, keine Scheinänderung im Produkt. |
| BL-87 | Nächster freigegebener Numerikauftrag: Abbruchregel und Robustheit bei hoher Präzision; nicht durch die neue Fit-Durchreichebene beheben. |
| BL-89 | Laut Backlog durch Betreiber/ADR-039 erledigt; die plattformunabhängige Testregel bleibt ein Hinweis. |
| BL-91 | Reviewer/Statistikkern: eigener Permutationsanker gegebenenfalls bei späterer Fit-Abnahme; M4b verlangt keine neue latente Invarianz. |
| BL-93 | Reviewer: veraltete lme4-Helfer bei nächster Abnahmepflege ersetzen; keine Änderung fremder Abnahmetests oder neuer Abhängigkeiten. |
| BL-100 | Betreiber/nächster Fit-Auftrag: Identifizierbarkeit im Durchreichweg entscheiden; M4b gibt Argumente weiter und ändert den Kern nicht. |
| BL-101 | Nächster Fit-Auftrag: Termauswahl bei Gewicht null; bekannte Grenze bleibt, kein stiller Wechsel der Engine-Daten in M4b. |
| BL-102 | Verbliebener Anteil R/fit.R bis zum passenden Numerikauftrag vertagt; GRR-Anteil bereits abgeschlossen, keine Wiedereröffnung. |
| BL-105 | [INFRA], Betreiber/Template: fehlende geschützte Eingaben vorab als Infrastruktur behandeln; M4b besitzt keine solchen neuen Eingaben. |
| BL-106 | [INFRA], Betreiber/Template: Auditbasis bei Zwischencommits; keine Eingriffe in Zustand, Commits oder Territory-Gate. |
| BL-107 | Betreiber/Template: verbleibende Prüfung eines leeren Mutationsscopes; bestehende Wiederverwendung nicht durch eigene Konfiguration ersetzen. |
| BL-108 | Nächster Numerikauftrag: REML-Abbruch am Rauschpegel prüfen, auch arm64; R/fit.R ist in M4b nicht freigegeben. |
| BL-109 | Betreiber/AP1: verbleibender Sensitivitätslauf mit Wechselwirkung; die bereits erledigte latente Kennzeichnung bleibt erhalten. |
| BL-110 | M4g nach ADR-061: Bootstrap-CSV-Validierung; M4b verändert weder Studienschreiber noch Ergebnisleser. |
| BL-115 | M4g nach ADR-061: localeunabhängiger Studienhash; M4b hat keinen neuen Studienhash oder Simulationslauf. |
| BL-116 | Laut Backlog seit 04.11. erledigt; neue Tests verwenden leere Umgebungsvariablen nicht als plattformübergreifendes Unterscheidungsmerkmal. |
| BL-117 | M4v nach ADR-061: Härtung der Findings-/Replikatleser; diese Ressourcen werden hier nicht geändert. |
| BL-119 | Betreiber vor Paper-Verwendung: Salienz-/Etikettenregel nur mit eigener Golden- und Abnahmeentscheidung; parse_lenient ersetzt diesen Parser nicht. |
| BL-122 | Laut Backlog durch Mutationskontrolle am 05.11. erledigt; kein M1d-Nachlauf in M4b. |
| BL-124 | Nächster freigegebener ordinaler Fit-/Recovery-Auftrag: Laplace-Grenze und Quadratur untersuchen; M4b rechnet unverändert durch msa_fit. |
| BL-125 | Späterer Robustheitsauftrag: alle Kontraste als Option prüfen; R/robustness.R gehört nicht zu Block 1. |
| BL-126 | Späterer Robustheitsauftrag: kalibrierte Lenth-Schranken samt eigenem Vertrag; keine neue statistische Methode in M4b. |
| BL-127 | M7a nach ADR-063: PB-/Robustheitseingaben prüfen; die betreffenden Dateien bleiben hier unverändert. |
| BL-128 | M7a nach ADR-063: verbleibende Plotkennzeichnung/Mutationspunkte; bereits erledigte Druckprüfungen nicht neu bearbeiten. |
| BL-129 | M7a nach ADR-063: Half-Normal-Grafik; kein Grafikauftrag in M4b. |
| BL-130 | M7a nach ADR-063: Logit-Skala in Druck/Bericht benennen; M4b fügt keinen Berichtsteil hinzu. |
| BL-134 | Außerhalb Block 1 nach ADR-069: verbleibende Agreement-Testlücken beim nächsten Eingriff in R/agreement.R. |
| BL-136 | Dauerhinweis für Reviewer/QA: problematischen Krippendorff-Orakelzweig vermeiden; M4b verwendet dieses Orakel nicht. |
| BL-138 | Beachtet, Betreiber nach DONE: Drei-System-CI und pkgdown vor M4c; lokale Linux-Belege ersetzen sie nicht. |
| BL-139 | M4c nach ADR-069: zitatbewusster CSV-Leser. M4b analysiert das übergebene Objekt und rekonstruiert keine beim Import verlorenen Texte. |
| BL-140 | Nr. 1 und 3 in M4c, Nr. 2 erledigt; keine Änderung an Berichtsdaten oder Backend-NULL-Behandlung in M4b. |
| BL-142 | Parserteil von Nr. 1 und Nr. 2 erledigt, Regression erhalten. Übrige Nr. 1 in M4c; Nr. 3 nach Block 1, da Konstantenträger hier nicht geändert werden. |
| BL-143 | In M4b umsetzen: alle Parser ab Länge zwei elementweise nach K-M4b-4, ohne Übergangsfrist; skalare und leere Pfade erhalten. Reviewer-/QA-Anteile gemäß §M4b Nr. 3.4. |
| BL-149 | Betreiber/spätere Planungsdatenpflege: Hex-Doubles nur mit ADR und Neuerzeugung. Neue M4b-Fitvergleiche speichern keine numerischen CSV-Referenzen. |
| BL-150 | Betreiber/AP1-Folgeauftrag: Sprachvergleich und Fold-over mit eigener Plandatei/ADR; kein ACMG- oder Erhebungsumbau in M4b. |
| BL-151 | Betreiber/CI: Ubuntu-Imagewechsel nach belegter Verfügbarkeit; keine Workflowänderung durch den Builder. |
| BL-157 | Betreiber/Release: PDF-Handbuch prüfen; M4b ändert den vorhandenen lint-Aufruf nicht. |
| BL-158 | In M4b den verbleibenden Parserteil schließen: beide eigenen Warnungstexte kennzeichnen, conditionCall NULL testen. Design-/Reportanteile sind bereits erledigt. |
| BL-163 | M4c nach ADR-069: prompt_hash in der Run-Hilfe dokumentieren; R/run.R bleibt hier unverändert. |
| BL-165 | Nr. 1 nach Block 1 beim nächsten Design-Eingriff, Nr. 4 beim nächsten Findings-Eingriff; Nr. 2/3 erledigt. Keine sachfremden R-Dateien mutieren. |
| BL-166 | Betreiber/Quellenprüfung: verbleibendes Kapitel 3 am Original gegenlesen; keine MCSE-Formel oder Quellenbehauptung in M4b. |
| BL-168 | Nr. 1/7 in M4c, Nr. 2 in M7a; Nr. 3 bei Vignettenpflege, Nr. 4 bei den betreffenden API-Tests, Nr. 5 beim ACMG-Eingriff. Nr. 6 bleibt Betreiberentscheidung/ADR-067. Neue M4b-Tests schützen Suggests und benötigen keine Attrappen in fremden Namensräumen. |
| BL-169 | Verbleibende Nr. 1–3 nach Block 1 bei Agreement-/Bias-Pflege, Nr. 4 erledigt; kein Eingriff in R/agreement.R. |
| BL-170 | Neue RNG-Prüfungen berücksichtigen ADR-069 Nr. 8. Bestehende Abnahme-/RNG-Helfer vor Laufzeitwechsel beim Reviewer/Betreiber; kein R-Upgrade. |
| BL-171 | In M4b Auswahlregel und Zeitbudget anwenden, beide Exporte im schnellen Prüfweg ausführen. Bestehende CRAN-Testpflege und win-builder-Messung bleiben beim Betreiber. |
| BL-174 | Betreiber/Windows-devel: Warnungsfundstellen ermitteln; ohne reproduzierten M4b-Bezug kein Parserfix. |
| BL-175 | Betreiber/Harness-Fenster: Laufzeiten einfrieren, Releasebau und Migration entscheiden. In M4b nur Vergleich am selben Stand, keine neuen eingefrorenen Fitwerte. |
| BL-176 | Betreiber/Template 1.3.0: ersten fehlgeschlagenen Test je Mutant protokollieren; M4b verändert den Adapter nicht. |
| BL-177 | Neue Texte folgen ADR-069 Nr. 5/22. Alte README-/Vignetten-/NEWS-Bereinigung bleibt der zugewiesene Betreiberauftrag nach CRAN-Annahme; keine ungeprüften Normenaussagen ergänzen. |
| BL-178 | Betreiber/Spec-Pflege: M4r-Wortlaut gemäß ADR-066 berichtigen; Produkt und M4b-Vertrag sind davon unberührt. |
| BL-179 | Nach Block 1 beim nächsten Backend-Eingriff: Versuchszahl in meta prüfen; weder M4b noch M4c erweitert dafür den Store. |
| BL-180 | Betreiber nach Pilot: paarweise Vergleichsfunktion und Mehrfachtestregel entscheiden; kein Parser-Sensitivitätsvertrag. |
| BL-181 | Betreiberpflege/Reviewer-Abgleich des Bestands. Nr. 5 ist erledigt; Nr. 2 bleibt im gelesenen helper-failures.R auf den Quellstand beschränkt. Nr. 1 verwendet inzwischen eine lokale Funktionsumgebung statt des beanstandeten system.file-Mocks; auch Testblöcke aus Nr. 3/4 entsprechen nicht mehr durchweg der Backlog-Beschreibung. Kein Abschluss ohne Ausführungsbeleg/Diff-Prüfung, keine zusätzliche Änderung dieser M4a-Dateien in M4b. Neue M4b-Tests werden im installierten Paket geprüft. |
| BL-182 | Nr. 1–9 bleiben der vorgeschlagenen Betreiber-Testpflege vor Push beziehungsweise einem eigenen ausdrücklich geplanten Testauftrag mit ADR zugeordnet. R/failures.R und R/report-sections.R sind in M4b ausgeschlossen; ihr korrekter Code wird nicht geändert, um Testlücken zu verdecken. Zusätzliche Abnahme für Nr. 1/2 gehört dem Reviewer; die vorhandene M4b-Abnahme ersetzt diese Entscheidung nicht. |

## Testplan

### Kriterien und unabhängige Belege

| Prüfbereich | Durchführung und entscheidender Vergleich |
| --- | --- |
| K-M4b-1 | `test-m4b-1-values.R`: ursprünglicher Parser an erster/zweiter Stelle, Listen je Prompt, umgekehrte Zeilenfolge, numerische Werte als Text, importierte Fehlerzeilen. Unabhängige Nachbildung von §M4b Nr. 1.3 im Reviewer-Test plus Vergleich mit tatsächlich von `msa_run()` gespeicherten Werten. |
| K-M4b-2 | `test-m4b-2-equal-parsers.R`: gleiche Funktionen, gleich gebaute Parser und gleiche Promptlisten; vollständige `msa_failures()`-Ergebnisse und Zählungen `identical()`. Echte kleine numerische Fits gegen direkten Aufruf in derselben Sitzung; Aufzeichner prüfen ordinal/binär, Stufen und Durchreichargumente. |
| K-M4b-3 | `test-m4b-3-lenient.R`: alle 45 Fälle und 16 Regelmengen aus ANK-99, zweite Regelreihenfolge und Aliasdarstellung. Handableitung im Anker plus unabhängige Reviewer-Umsetzung; zusätzlich Signatur, Eingabefehler und „nie Vorgabe“. |
| K-M4b-4 | `test-m4b-4-vectors.R` und die beiden angepassten M4p-Dateien: namenlose Skalarverkettung, Länge/Typ, Warnungsklasse/-text/-call und Folge; NULL/Länge null/eins sowie Formals gegen ANK-38. Historischer Vergleich bleibt unverändert im regulären Test-Gate. |
| K-M4b-5 | `test-m4b-5-anchor-run.R`: jeder Wert und Code, alle Statuszählungen und `resolved` gegen ANK-99; zusätzliche Nachzählung aus den Ankerwerten/-codes. Ganze Zahlen exakt, Anteil allein mit ANK-TOL.arithmetic. |

Die fünf M4b-Abnahmedateien enthalten laut ACC-20 27 Tests und
laufen sämtlich je Mutant mit. Keiner baut ein Paket, liest
geschützte Daten oder führt eine Simulation aus. Die Laufzeit
der Reviewer-Attrappe ist kein gemessener Produktwert.

### Ergänzende Builder-Tests

- Parserwarnungen als Bedingungen auffangen: mehrere Warnungen pro
  Aufruf, Warnung vor Parserfehler, keine Warnung nach außen aus der
  Sensitivitätsanalyse, `conditionCall()` beider Übergänge NULL.
  Exakte eigene Meldungstexte als `Own-output contract` kennzeichnen.
- Vektor-/Skalareigenschaften auch mit Zahlen, Faktoren, benannten
  Eingaben, wiederholten Texten, gemischten NA und ausschließlich NA.
  Bei Zahlen beide Dezimalzeichen und alle Modi, bei Kategorien beide
  ausdrücklichen Modi und ausgelassene Vorgabe. Die
  NULL-/Länge-null-/Länge-eins-Prüfungen bleiben getrennt erhalten.
- Fabrikprüfung von `parse_lenient()`, auch fehlerhafte Aliaswerte,
  Mehrwert-Aliasse und Kollisionen; Fälle für LF/CRLF, leeren oder
  ungeschlossenen Block, eingerückte Zäune, mehrere Objekte,
  verschachtelte Klammern/Fluchtzeichen, nichtskalare JSON-Werte und
  Stufen mit Regex-Zeichen. Fehlendes jsonlite durch eine enge lokale
  Abhängigkeitsumgebung prüfen; ohne `json` oder ohne `field` muss
  die Fabrik ohne jsonlite funktionieren.
- Sensitivität mit mehr als zwei Parsern, zusätzlichen
  Promptzuordnungen, allen fehlenden Promptkennungen in der Diagnose,
  fehlender Fehler-Spalte, Fehlertext `""`, NULL/mehrwertigen
  Parserergebnissen, logischen/numerischen/Faktorrückgaben und
  vollständig leeren Läufen. Die bestehenden Eingabeverträge von
  `msa_failures()` werden nicht durch Ersatzwerte umgangen.
- Design mit noch nicht ausgeführten Aufrufen: `values` bleibt bei
  den gespeicherten Zeilen, `counts` zählt auch `not_run`;
  direkte M4a-Ergebnisse bleiben identisch. Fehlender Block verwendet
  die M4a-Vorgabe. Runs und Attribute vor/nach dem Aufruf vergleichen.
- Unabhängige kleine Status-/Wertetabellen unterscheiden null
  Formatfehler, alle drei Formatfehlercodes, jeden neuen Ausfall und
  geänderte gültige Werte. Eine Permutation der Eingabe permutiert nur
  die Wertezeilen; die Summen bleiben gleich.
- Ohne `type` keinen Fit; mit `type` genau einen je Parser.
  Ein fehlgeschlagener erster oder mittlerer Fit in einer Liste aus
  mindestens drei Parsern lässt die übrigen zu Ende laufen.
  Fehlertext gegen direkten Fit, erfolgreiche Ergebnisse gegen
  direkte `msa_grr(msa_fit(...))`-Aufrufe vergleichen.
- Druck mit und ohne Änderungen sowie leeren Daten:
  ausgegebene Tabellen stammen aus dem Objekt, Rückgabe ist
  unsichtbar und identisch, kein versteckter Parser-/Fitaufruf.

Neue synthetische Eingaben sind als Testparameter gekennzeichnet.
Zählungen werden daraus unabhängig hergeleitet; empirische Werte und
Toleranzen werden nicht erfunden. Falls Zufall für einen Mocklauf
benötigt wird, steht dessen fester Seed im Test und im Ausführungsbeleg.

### Lokale Prüfwege, Gate-Prüfwege und Budget

BUILD verwendet temporäre Paketkopien ohne Git- und Schlüsseldateien,
mit REPO_ROOT auf das Repository für erlaubte Referenzleser,
NOT_CRAN=true für vollständige Unit-Läufe und Protokollen außerhalb
des Arbeitsbaums. Gezielte Aufrufe aus einer solchen Kopie:

```sh
Rscript --vanilla -e 'testthat::test_dir("tests/testthat", filter = "^(parse-sensitivity(-grr)?|parse-lenient|parser-vectors|parser-transitions|parser-properties|parsers)$", load_package = "source")'
Rscript --vanilla -e 'testthat::test_dir("tests/acceptance", filter = "^m4b-(1|2|3|5)-", load_package = "source")'
```

Vor dem Start wird geprüft, dass die geladenen Setup-Dateien für
diese Auswahl keinen historischen Git-Leser ausführen. K-M4b-4
verwendet `acc_m4b_v030()` mit internem Git-Aufruf; auch die
historischen M4p-Prüfungen und Teile der API-Abnahme verwenden Git.
Diese unveränderten Prüfwege führt der Orchestrator aus.
Der Builder ersetzt oder mockt dafür keinen Abnahmehelfer.

Zusätzlicher lokaler Vergleich ohne Git: Vor BUILD stimmt die
Arbeitsbaumdatei `R/parse.R` mit Größe und SHA-256 von ANK-38
überein. Eine vorher gesicherte, erneut hashgeprüfte Kopie kann
mit `sys.source()` in eine getrennte Umgebung geladen werden.
Gegen diese werden NULL/Länge null/eins, Formals, Bedingungen und
eigene Skalarfälle geprüft. Das ergänzt den formalen Abnahmelauf
und wird nicht als dessen Durchführung ausgegeben.

Regressionen umfassen die bestehenden Parser-/Run-/M4a-Unit-Tests,
die Abnahmen K-M2-3, K-M3d-2, K-M4p-1/-2 und K-M0-7 sowie die
bestehenden QA-Parserpfade. Lokal werden nur gitfreie Prüfwege
ausgeführt; der kumulative Test-Gate-Lauf bleibt vollständig.
Vor QA sind ausschließlich die in §M4b Nr. 3.4 bezeichneten
Fuzz-Stellen als erwartetes [QA-PENDING] einzuordnen, keine anderen
roten Tests.

Für Quellstand und installiertes Paket werden die neuen Unit-Tests
ausgeführt. Die Hilfen müssen aus Roxygen reproduzierbar sein;
Exporte, S3-Registrierung und alte Formals werden zusätzlich
gegen den gelesenen API-Anker geprüft. Paketbau und beide
Paketchecks folgen dem bestehenden lint-Prüfweg außerhalb des
Repos, regulär und mit `_R_CHECK_DEPENDS_ONLY_=true`. Das sind
BUILD-/Gate-Prüfungen, keine neu anzulegenden Paketbau-Abnahmetests.

ADR-069 Nr. 6 und §M4b „Tests und Prüfzeit“ gelten ausdrücklich:
Jeder neue Fitblock beginnt mit `skip_in_cran_like_check()`.
Neue Blöcke ab lokal 0,05 s erhalten diesen Schutz, außer mindestens
einem schnellen Block je neuem Export. Beide Exporte laufen
außerdem in einem kurzen Hilfebeispiel ohne Fit. Neue Beispiele
und im CRAN-Modus aktive Blöcke brauchen zusammen lokal höchstens
rund 1,5 s; die Zeit wird am installierten Paket gemessen.
Gates, Mutation und CI mit NOT_CRAN=true laufen vollständig.
Vorhandene Schutzregeln werden nicht pauschal erweitert.

Mutation betrifft die drei vollständig geänderten/neuen R-Dateien.
Es gilt die neue Dateimenge nach ADR-069 Nr. 7 mit der bestehenden
Mindestschwelle; keine Ausschlüsse, keine eigene Baseline, keine
pauschalen Äquivalenzbehauptungen. Bei einer echten Testlücke wird
ein unterscheidender Verhaltenstest ergänzt. Der reguläre Lauf
folgt einmal je Runde nach QA; Gate-Fakten schreibt nur der
Orchestrator. Drei-System-CI und Dokumentationsbau nach DONE bleiben
Betreiberbelege (BL-138).

### In dieser PLAN-Phase ausgeführte Prüfungen

Ausgeführt wurden ausschließlich Lese-, Such- und Hashprüfungen,
keine R-Produkttests, Paketchecks oder Gates. Die Python-Leseprüfung
hat ANK-38 gegen die aktuelle Datei sowie Original/Kopien und die
Hashfelder aller vier ANK-TOL-Manifeste verglichen. Echter
Output-Auszug:

```text
ANK-38 / ANK-99 SOURCES references: 0
R/parse.R matches ANK-38: True
```

Der gelesene gemeinsame SHA-256 von ANK-TOL, seinen drei Kopien
und den vier Manifesten ist
`5b8e2bd0a54a4481c45caabb578aa3bfc1e590e157479607a1c07e4d32a0f7b2`.
Diese Belege begründen den aktuellen Planumfang, keine Erfüllung
von K-M4b-1 bis K-M4b-5. Vorbedingungen zu M4a-Push, CI und
Konfiguration werden daraus nicht abgeleitet. Keine Git-Kommandos.
