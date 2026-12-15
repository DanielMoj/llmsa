# ADR-075 — Auslegungen des Reviewers zu M4b: Prüfformen K-M4b-1 bis K-M4b-5 (ACC-2 bis ACC-16), Anker ANK-38 und ANK-99, Festlegungen zum Plan

## Status

Angenommen (Reviewer, `30-plan-review` M4b, Runde 1, 15.12.2026). Bindet nach dem Ende der Planrunden (AGENTS.md, Handoff-Disziplin; `contracts/PROTOCOLS.md` §3).

- Nr. 1 hält die Auslegungen fest, die `orchestrator/handoff/M4b/CRITERIA.json` unter `open` als ACC-2 bis ACC-16 führt. Der Status von ACC-1 kündigt dieses ADR an, weil `10-acceptance` `docs/decisions/` nicht schreiben darf; Vorbild sind ADR-066 und ADR-071.
- Nr. 2 begründet die Anker ANK-38 und ANK-99 (ACC-1) nach ADR-069 Nr. 19 und hält die eigene Nachrechnung fest.
- Nr. 3 entscheidet die Vorschläge P-M4b-01 bis P-M4b-03 aus `orchestrator/handoff/M4b/PLAN.md` (Runde 1).
- Nr. 4 bis 7 präzisieren den Plan, wo die Spec schweigt. Die Befunde in `orchestrator/handoff/M4b/PLAN-REVIEW.md` (Runde 1) verweisen hierher: E1 auf Nr. 3.1, E2 auf Nr. 4, E3 auf Nr. 5, E4 auf Nr. 6, E5 auf Nr. 7. Wo `PLAN.md` und dieses ADR abweichen, gilt das ADR.
- Nr. 8 enthält Hinweise, keine neuen Regeln.
- ACC-18 hat der Betreiber mit ADR-074 entschieden; dieses ADR ändert daran nichts. ACC-17 ist die Anpassung der zwei M4p-Blöcke nach §M4b Nr. 3.4 in ACCEPTANCE.
- Kein Abnahmetest ändert sich durch dieses ADR. Einzelheiten der Prüfreihen stehen im Feld `note` des jeweiligen ACC-Eintrags; weicht ein Eintrag von diesem ADR ab, gilt dieses ADR.
- Schreibweise: Unter „Status“ und in den Überschriften der Entscheidung meint „Nr.“ Punkte dieses ADR. Sonst meint „Nr. x.y“ die Liste in docs/05 §M4b, und Verweise auf Punkte dieses ADR heißen „ADR-075 Nr.“.

## Kontext

- **Die Spec schweigt** (docs/05 §M4b) zur Prüfform der fünf Kriterien und zu einzelnen Randfällen:
  - K-M4b-1: zur Form der benannten Fehler und zu Kennungen außerhalb des Laufs (ACC-2), zu „belegt“ (ACC-3), zur Zahl der Aufrufe je Zeile und zur Zählung der Warnungen (ACC-4), zur Form von `$values` (ACC-5), `$counts` (ACC-6), `$failures` und `$grr` (ACC-7).
  - K-M4b-2 und K-M4b-5: zur Form von `$resolved` (ACC-8) und dazu, was gleiche Parser sind (ACC-14).
  - K-M4b-3: zum Zeitpunkt der Eingabeprüfung (ACC-9), zu Zeilenenden, Zäunen und JSON-Werten im Einzelnen (ACC-10), zum Leerraum (ACC-13) und zur Prüfung von „nie Vorgabe“ (ACC-16).
  - K-M4b-4: zum Typ von `NA` (ACC-11), zu „dieselben Warnungen“ (ACC-12) und zu den geprüften Eingaben (ACC-15).
  - Außerdem: zu `rules = NULL` und mehrfach genannten Regeln, zu Stufen, die sich nur in Groß- und Kleinschreibung unterscheiden, und zu Parsernamen gleich einer Schlüsselspalte (P-M4b-01 bis P-M4b-03); zu einem ungültigen `type`; zu den Namen einer Liste je `prompt_id`; zur Wirkung einer importierten Spalte `status` beim Neulesen; zu jsonlite in Beispielen über die Spalte `meta`.
- **Anker:** ADR-069 Nr. 19 verlangt, dass der Reviewer jeden Anker in seinem ADR zum Plan-Review begründet und jede Zahl selbst nachrechnet; die Vorarbeit des Betreibers ist der zweite Beleg, nicht die Quelle.
- **Plan:** `PLAN.md` (Runde 1) übernimmt ACC-2 bis ACC-16 als Planungsgrundlage (PLAN.md Z. 330–334), behandelt ADR-074 als bindend (Z. 48 und 270–272) und legt drei Vorschläge zur Entscheidung vor (P-M4b-01 bis P-M4b-03, Z. 340–344).
- Wörtlich widersprechen sich keine Stellen der Spec. Die eine bekannte Lücke (ACC-18, der zweite Block in `tests/testthat/test-parser-transitions.R`) hat ADR-074 geschlossen.

## Entscheidung

### Nr. 1 — Auslegungen ACC-2 bis ACC-16

Die Auslegungen gelten, wie sie im Feld `note` des jeweiligen Eintrags stehen. Kurzfassung:

1. **ACC-2:** Ein benannter Fehler ist wie ADR-062 Nr. 1.1 eine Bedingung der Klasse `error`, deren Meldung jeden verlangten Namen als Zeichenkette enthält.
   - Ohne Spalte `response` nennt er `response`.
   - Eine ungültige Liste `parsers` (ein Eintrag, keine Liste, ohne Namen, mit doppeltem, leerem oder fehlendem Namen) nennt `parsers`.
   - Ein Eintrag, der weder Funktion noch Liste ist, und eine Liste je `prompt_id` mit einem Element, das keine Funktion ist, nennen den Namen des Eintrags. Deckt eine Liste je `prompt_id` den Lauf nicht ab, nennt der Fehler den Eintrag und jede fehlende Kennung.
   - Einträge für Kennungen außerhalb des Laufs sind gültig. `runs` bleibt unverändert (`identical()`).
   - Ergänzt durch ADR-075 Nr. 5.
2. **ACC-3:** „Belegt“ gilt wie in §M4a Nr. 1.2: `error` ist weder `NA` noch `""`. Fehlt die Spalte `error`, hat keine Zeile einen Fehler. „Fehlt `response`“ heißt `is.na(response)`. Eine Antwort `""` oder nur aus Leerraum geht ohne belegten Fehler an den Parser.
3. **ACC-4:** Je Parser genau ein Aufruf je lesbarer Zeile mit dem einen gespeicherten Text; kein Aufruf für Zeilen mit belegtem `error` oder fehlender Antwort. `n_warnings` ist die Zahl aller Warnungen aller Aufrufe dieses Parsers; ein Aufruf mit zwei Warnungen zählt zwei. Keine Warnung eines Parsers erreicht den Aufrufer.
4. **ACC-5:** `$values` ist ein `data.frame` mit den Spalten `block`, `item_id`, `prompt_id`, `model_id` und `rep` wie in `runs` und danach je Parser einer Zeichenspalte mit seinem Namen, in der Folge von `parsers`. Es hat eine Zeile je Zeile von `runs`, in deren Folge. Ergänzt durch ADR-075 Nr. 3.3.
5. **ACC-6:** `$counts` ist ein `data.frame` mit der Spalte `parser`, je einer Spalte `n_<code>` für die elf Codes von §M4a und `n_warnings`, eine Zeile je Parser. `n_<code>` ist die Zahl der Zeilen von `$failures[[p]]$calls` mit diesem Status.
6. **ACC-7:** `$failures` und `$grr` sind Listen mit den Namen der Parser in ihrer Folge.
   - „Der Lauf mit den neuen Werten“ ist `runs` mit ersetzter Spalte `value`.
   - `$failures[[p]]` gleicht `msa_failures(<dieser Lauf>, by = by, levels = levels, refusal_patterns = refusal_patterns)` mit `decompose = FALSE`.
   - Mit `type` ist `$grr[[p]]` gleich `msa_grr(msa_fit(<dieser Lauf>, type = type, levels = levels, ...))`. Endet das mit einem Fehler, steht dort `conditionMessage()` als eine Zeichenkette, und die übrigen Parser sind gerechnet.
   - Ohne `type` läuft kein Fit, und `$grr` ist `NULL`.
   - Ergänzt durch ADR-075 Nr. 4 und Nr. 6.
7. **ACC-8:** `$resolved` ist ein `data.frame` mit `parser`, `format_errors`, `resolved`, `prop_resolved`, `new_failures` und `changed_values`, eine Zeile je Parser außer dem Bezug. Die Aufrufe werden zeilenweise zwischen Bezug und Parser verglichen; „verschiedener Wert“ heißt verschiedener gespeicherter Text. Die Zählungen sind exakt, `prop_resolved` liegt innerhalb von `ANK-TOL.arithmetic` und ist `NA` bei null Formatfehlern.
8. **ACC-9:** `parse_lenient()` prüft beim Erzeugen des Parsers und endet selbst mit dem benannten Fehler, auch für Argumente, die die gewählten Regeln nicht nutzen. Ohne `case` liest das Synonym `"benign"` nur `"benign"`. Ergänzt durch ADR-075 Nr. 3.1.
9. **ACC-10:**
   - **Zäune:** Zeilen trennt LF; ein CR bleibt in der Zeile und entfällt in Schritt c. Eine Zeile beginnt mit drei Gravis-Zeichen, wenn ihre ersten drei Zeichen Gravis-Zeichen sind. Eingerückte Zäune zählen nicht; eine schließende Zeile mit weiteren Zeichen zählt; der Rest der öffnenden Zeile entfällt. Der Inhalt sind die Zeilen dazwischen, mit LF verbunden.
   - **JSON:** Es zählt nur das Feld der obersten Ebene mit genau dem Namen `field` im ersten Objekt. Ein Wert zählt als einzelne Zeichenkette oder einzelne Zahl (als Text wie in `parse_json_field()`), nicht als Array, Wahrheitswert oder `null`. Ungültiges JSON lässt den Text.
   - **Vergleich:** Gleichheit ist Textgleichheit, kein Muster und keine Teilsuche.
10. **ACC-11:** Der Parser von `parse_lenient()` gibt für `NULL`, `character()`, `logical()`, `NA` und `NA_character_` je `NA_character_` zurück.
11. **ACC-12:** „Dieselben Warnungen“ heißt je Warnung gleiche Klasse, Meldung und `conditionCall()`, gleich viele in derselben Folge. Die Verkettung ist `unname(do.call(c, <Rückgaben je Element>))`, verglichen mit `identical()`. „Wie in 0.3.0“ wird gegen die Parser aus `R/parse.R` von ANK-38 geprüft; endet 0.3.0 mit einem Fehler, genügt ein Fehler.
12. **ACC-13:** Leerraum für `parse_lenient()` sind die ASCII-Zeichen Leerzeichen, Tabulator, CR, LF, Seitenvorschub und vertikaler Tabulator; Unicode-Leerzeichen zählen nicht. Die bestehenden Parser behalten ihre Regel.
13. **ACC-14:** Gleiche Parser sind dieselbe Funktion zweimal, zwei gleich gebaute Parser oder zwei gleiche Listen je `prompt_id`.
    - Mit `identical()` verglichen werden die Wertespalten, die ganzen Ergebnisse in `$failures`, die Zeilen von `$counts` und mit `type` die Einträge in `$grr`.
    - In `$resolved` gleicht `format_errors` der Zahl der Formatfehler des Bezugs; die übrigen Zählungen sind null, und `prop_resolved` ist 0, ohne Formatfehler `NA`.
14. **ACC-15:** Geprüft werden die Varianten und die 13 Vektoren der Länge 2 bis 54 aus dem Feld `note`, darunter Elemente mit den Übergangswarnungen beider Funktionen. Für `NULL`, Länge 0 und Länge 1 werden die dort genannten Eingaben gegen 0.3.0 geprüft. Vektoren aus Zahlen oder Faktoren ab Länge 2 prüft kein Abnahmetest; der Plan deckt sie mit Unit-Tests ab (PLAN.md Z. 499–503).
15. **ACC-16:** „Nie Vorgabe“ heißt: `msa_run()` hat weiter `parse = parse_identity`, und keine Funktion des Namensraums außer `parse_lenient()` nennt das Symbol `parse_lenient` in Rumpf oder Vorgabewerten. Zeichenketten, die `parse_lenient()` nennen, sind erlaubt. Der gemeinsame interne Vektorhelfer ist davon nicht berührt.

ACC-19 und ACC-20 sind Hinweise, die der Plan aufnimmt (PLAN.md Z. 488–491, 504–510, 530–532 und 582–590). ACC-21 ist erledigt.

### Nr. 2 — Anker (ACC-1; ADR-069 Nr. 19)

1. **ANK-38.**
   - **Begründung:** K-M4b-4 verlangt für `NULL`, Länge 0 und Länge 1 die Rückgabe der bestehenden Parser „wie in 0.3.0“, und §M4b Z. 456 nennt den Commit `8f02cd1` als Vergleichsstand. Ein Tag `v0.3.0` besteht nicht.
   - **Inhalt:** Commit, Pfad, Größe, SHA-256 und Blob von `R/parse.R`. Die Tests lesen die Datei mit `git cat-file` (`acc_m1c_baseline_text()`) und prüfen die SHA-256 vor dem Laden.
   - **Nummer:** ANK-38 ist eine freie Nummer für Nachträge des Reviewers (ANKER-TODO.md); der Anker ändert kein Kriterium.
   - **Eigene Nachprüfung (Prüflauf C):** ein R-Leser der Git-Objekte ohne Git-Kommando. Er liest lose Objekte und die drei Packdateien (Index v2, Deltas OFS und REF) und prüft jedes Objekt gegen seine SHA-1.
     - Commit `8f02cd1571b53b4108e3492afc6f4ee6be95ebff` mit der Meldung „Add cran-comments.md for 0.3.0; BACKLOG: BL-175 (ADR-067)“ liegt auf der Kette der ersten Eltern von HEAD, 21 Schritte zurück.
     - Der Blob von `R/parse.R` in diesem Commit ist `32364dc0e268086320b42f4406bf6f6603bcb133`, 10 115 Byte, SHA-256 `3bca57cfee3ab3e9cf5c94adcfcd7852dfff8f90d009bab9bd8fbf44eafdf622`. Alle drei Werte gleichen dem Anker.
     - `R/parse.R` im Arbeitsbaum ist bytegleich zu diesem Blob. Das bestätigt die Leseprüfung des Plans (PLAN.md Z. 558–560 und 609–612).
2. **ANK-99.**
   - **Begründung:** K-M4b-3, K-M4b-5 und Nr. 2.7 verlangen eine konstruierte Fallliste mit dem Wert je Fall und Regelmenge, dazu den Lauf mit zwei Parsern, seine Codes und die Zahlen für `$resolved`. Warum der Lauf konstruiert ist, sagt Nr. 2.8.
   - **Herkunft:** erhoben in ACCEPTANCE mit Handableitung je Fall und der Mini-Referenz `acc_m4b_lenient()`. Zweiter Beleg für c01 bis c19 ist der Entwurf des Betreibers vom 12.12.2026 (Feld `verification` des Ankers).
   - **Eigene Nachrechnung in dieser Phase (Prüflauf B):** ein eigenes R-Skript ohne Code des Pakets und ohne die Mini-Referenz, geschrieben nach Nr. 2.2 bis 2.4.
     - Es trennt Zeilen zeichenweise an LF, sucht das erste Objekt selbst (Zeichenketten und Fluchtzeichen beachtet), liest es mit `jsonlite::parse_json()` und vergleicht über `casefold()`.
     - Den Bezug `parse_choice(levels, whole_word = FALSE)` bildet es nach der Hilfe von 0.3.0 nach. Die Codes bestimmt es nach der Tabelle in §M4a Nr. 1.1 mit der Vorgabeliste aus dem Codeblock von §M4a Nr. 2.1 (fünf Muster: `en-01`, `en-02`, `de-01`, `de-02`, `de-03`).
     - **Werte:** 45 Fälle mal 16 Regelmengen ergeben 720 Werte, ohne Abweichung vom Anker.
     - **Eigenschaften nach K-M4b-3 und Nr. 2.7**, aus den eigenen Werten: Allein und mit allen vier Regeln gelesen, mit den drei anderen nicht, werden für `fences` c02, c21, c32, c37 und c38, für `json` c03, c15, c16, c28, c31 und c41, für `case` c04 und c43, für `synonyms` c05. Zwei oder mehr Regeln brauchen c06, c07, c17 und c33. Keine Regelmenge liest 24 Fälle: c08, c09, c11 bis c14, c18, c19, c22 bis c27, c29, c30, c34 bis c36, c39, c40, c42, c44 und c45.
     - **Lauf:** 40 Aufrufe; Werte und Codes beider Parser ohne Abweichung. Zählung `substring`: `ok` 30, `parse_error` 7, `refusal`, `empty` und `backend_error` je 1. Zählung `lenient`: `ok` 19, `parse_error` 17, `ambiguous`, `refusal`, `empty` und `backend_error` je 1. Beide gleich dem Anker.
     - **`$resolved`:** 7 Formatfehler des Bezugs (c05, c07, c09, c12, c33, c34, c35), davon 3 behoben (c05, c07, c33), also `prop_resolved` 3/7. 14 neue Ausfälle (c08, c11, c14, c22 bis c27, c29, c30, c36, c44, c45), 3 geänderte Werte (c15, c17, c20). Alle Zahlen gleich dem Anker; der Anteil weicht um 4,4e-16 ab, innerhalb von `ANK-TOL.arithmetic` (1e-10).
   - **Weg des Plans (Prüflauf D):** Ein Kandidat für `parse_lenient()` nach PLAN.md Z. 208–233, mit `json` über das ausgelieferte `parse_json_field()`, gibt in allen 1440 Vergleichen den Wert des Ankers. Geprüft sind 45 Fälle mal 16 Regelmengen in gegebener und umgekehrter Folge der Regeln, `aliases` als Vektor und als Liste. Als ein Vektor auf den 40 Texten von `main` gibt er die Werte des Ankers.
   - **Offen, nonblocking:** Die Funktionen des Betreiberentwurfs auf c20 bis c45 anzuwenden, braucht `python3`; der Aufruf war auch in dieser Sitzung nicht freigegeben. Für ADR-069 Nr. 19 ist das nicht nötig, weil die eigene Nachrechnung alle 45 Fälle deckt. Der Betreiber kann den Lauf nachholen.
3. **Unveränderte Anker und Kopien (Prüflauf C).**
   - Zwischen `cd6928b` und HEAD sind unter `reference/anchors/` nur `ANK-38.json` und `ANK-99.json` hinzugekommen; kein bestehender Anker ist geändert.
   - Keine `inst/validation/*/SOURCES.json` nennt ANK-38 oder ANK-99. ANK-TOL und seine drei Kopien haben die SHA-256 `5b8e2bd0a54a4481c45caabb578aa3bfc1e590e157479607a1c07e4d32a0f7b2`, die beide Hashfelder aller vier Manifeste nennen. Alle 22 Ankerkopien unter `inst/validation/` gleichen ihrem Original.
   - Ein Erzeugerlauf nach ADR-073 ist deshalb nicht nötig (PLAN.md Z. 85–92).
   - Unverändert genutzt werden ANK-69, ANK-35 und `ANK-TOL.arithmetic`.

### Nr. 3 — Vorschläge des Plans

1. **P-M4b-01 teilweise abgelehnt (E1).**
   - `rules` ist ein Zeichenvektor ohne `NA`, nur aus den vier Namen und ohne mehrfachen Namen. `character()` ist die leere Menge und ergibt den strengen Bezug (Nr. 2.4). Die Folge der Namen zählt nicht.
   - **Abgelehnt:** `rules = NULL` und mehrfach genannte Regeln sind ungültig. Beides endet mit einem benannten Fehler, der `rules` nennt (Nr. 2.1: „Jede ungültige Eingabe endet mit einem benannten Fehler, der das Argument nennt.“).
     - Mit einem mehrfachen Namen ist `rules` keine Teilmenge der vier Namen (Nr. 2.1). So hält es ADR-071 Nr. 8.10 für `by` fest, und `msa_failures()` lehnt einen doppelten Eintrag in `by` ab (`R/failures.R:132–135`).
     - `NULL` ist kein Zeichenvektor; `msa_failures()` lehnt `by = NULL` ebenso ab. Bei `field` und `aliases` heißt `NULL` „nicht angegeben“. Bei `rules` ließe es sich als die Vorgabe lesen und ergäbe doch den strengen Bezug, also das Gegenteil. Die Meldung darf auf `character()` hinweisen.
   - **Angenommen:** Andere Typen, `NA` und unbekannte Namen enden mit dem benannten Fehler (wie ACC-9).
   - Kein Abnahmetest berührt die zwei abgelehnten Fälle (ACC-9: „Nicht geprüft: rules = NULL, mehrfach genannte Regeln“). Ein Unit-Test des Builders deckt beide ab.
2. **P-M4b-02 angenommen.**
   - Unterscheiden sich Stufen nur in Groß- und Kleinschreibung, gibt ein zeichengleicher Treffer seine Stufe. Sonst gibt unter `case` der erste Treffer ohne Rücksicht auf Groß- und Kleinschreibung in der Folge von `levels` die Stufe.
   - Solche Stufen sind gültig: Nr. 2.1 schließt nur fehlende, leere und mehrfache Einträge aus.
   - Synonyme betrifft der Fall nicht: Nr. 2.3 schließt unter `case` Synonyme aus, die einander oder einer Stufe bis auf Groß- und Kleinschreibung gleichen.
   - Ein Unit-Test des Builders deckt den Fall ab.
3. **P-M4b-03 angenommen.**
   - Ein Parser darf wie eine Schlüsselspalte heißen (`block`, `item_id`, `prompt_id`, `model_id`, `rep`); Nr. 1.2 verlangt nur eindeutige, belegte Namen.
   - `$values` wird nach Position gebaut: zuerst die fünf Schlüssel, dann je Parser eine Spalte mit seinem Namen. Namen werden weder mit `make.names()` geändert noch umbenannt, etwa mit `data.frame(..., check.names = FALSE)` oder durch Zuweisen der Namen nach dem Bau. Kein Schlüssel wird überschrieben.
   - `?msa_parse_sensitivity` sagt, dass die Wertespalte des k-ten Parsers die Spalte 5 + k ist.
   - Unit-Test mit einem Parser namens `rep`.

### Nr. 4 — `type` (E2)

- `type` ist `NULL` oder eine Zeichenkette gleich `"numeric"`, `"ordinal"` oder `"binary"`, ohne Teilübereinstimmung und ohne `NA`. Sonst endet `msa_parse_sensitivity()` mit einem benannten Fehler, der `type` nennt, bevor ein Parser aufgerufen wird.
- **Grund:** Nr. 1.7 lässt nur diese drei Werte zu, sagt aber nicht, was mit anderen geschieht.
  - `msa_fit()` wählt den Typ mit `match.arg()` (`R/fit.R:193–195`): `"num"` ergäbe dort `numeric`, der ganze Vektor `c("numeric", "ordinal", "binary")` ebenso.
  - Ein unbekannter Typ endete in jedem Fit. Nach Nr. 1.7 stünde dann bei jedem Parser ein Fehlertext, und der Aufruf schiene gelungen.
- **Fehlertext nach Nr. 1.7:** Er stammt aus dem ganzen Ausdruck `msa_grr(msa_fit(...))` des Parsers. Endet einer der beiden Aufrufe mit einem Fehler, steht `conditionMessage()` an seiner Stelle. Warnungen und Meldungen der Fits gehen weiter an den Aufrufer (PLAN.md Z. 141–142).
- **Unit-Tests:** `type = "num"`, `type = c("numeric", "ordinal", "binary")`, `NA` und ein unbekannter Name enden mit dem Fehler, ohne Parseraufruf.

### Nr. 5 — Listen je `prompt_id` (E3)

- Eine Liste je `prompt_id` hat Namen, die weder fehlen noch leer sind und sich nicht wiederholen; jedes Element ist eine Funktion. Das ist die Regel für `parse_by_prompt` in `msa_run()` (`R/run.R:54–61`).
- Sonst endet der Aufruf mit einem benannten Fehler, der den Namen des Eintrags nennt (Nr. 1.2). Fehlen Kennungen des Laufs, nennt er auch sie alle (ACC-2).
- **Grund:** Mit einem doppelten Namen wäre der Parser einer `prompt_id` nicht eindeutig; `[[` nähme ohne Meldung den ersten. Jede Liste, die `msa_run()` angenommen hat, bleibt gültig (K-M4b-1).
- **Unit-Test** mit doppeltem und mit leerem Namen.

### Nr. 6 — importierter Status (E4)

- Das Verhalten bleibt wie im Plan (PLAN.md Z. 143–149): Der Lauf mit den neuen Werten behält alle Spalten von `runs`, auch `status` und `status_detail` (Nr. 1.5, ACC-7). Ein belegter importierter Status ersetzt die Einstufung seiner Zeile (§M4a Nr. 1.8, ADR-071 Nr. 1.7).
- `?msa_parse_sensitivity` sagt das bei dem, was nicht neu gelesen wird (docs/05 §M4b, Dokumentation, Z. 499):
  - Zeilen mit belegtem importiertem `status` behalten diesen Code unter jedem Parser; nur ihr Wert ändert sich.
  - Ergibt ein Parser auf einer Zeile mit importiertem `ok` keinen belegten Wert, endet der Aufruf mit dem benannten Fehler von `msa_failures()` (`R/failures.R:293–294`).
  - Wer neu einstufen will, entfernt die beiden Spalten vorher. Das betrifft etwa die Tabelle `$calls` eines Ergebnisses von `msa_failures()`.
- **Unit-Test:** Ein importierter Status bleibt unter zwei verschieden lesenden Parsern gleich.

### Nr. 7 — Beispiele und Prüfung ohne Suggests (E5)

- Der zweite LINT-Lauf prüft ohne Suggests (`orchestrator/config.env:206`). Läufe aus `msa_run()` mit `backend_mock()` tragen eine belegte Spalte `meta`: mit jsonlite als JSON, ohne als `mock=TRUE`. `msa_failures()` und damit `msa_parse_sensitivity()` verlangen dann jsonlite (ADR-071 Nr. 8.1).
- Das Beispiel von `?msa_parse_sensitivity` rechnet deshalb auf einem kleinen Datenrahmen ohne `meta`, entfernt `meta` vor dem Aufruf oder läuft nur mit `requireNamespace("jsonlite", quietly = TRUE)`. Ohne `meta` läuft es in beiden LINT-Läufen. Dieselbe Bedingung gilt für Beispiele von `parse_lenient()` mit `json` und `field`.
- Nicht übersprungene Unit-Blöcke, die jsonlite brauchen, beginnen wie die bestehenden mit `skip_if_not_installed("jsonlite")`.

### Nr. 8 — Hinweise (keine neuen Regeln)

1. **jsonlite in `parse_lenient()`:** Nr. 2.3 verlangt ohne jsonlite einen Fehler, der das Paket nennt.
   - Überlässt `parse_lenient()` die Prüfung `parse_json_field()`, nennt die Meldung `parse_json_field()` (`R/parse.R`).
   - Ein Unit-Test, der wie `tests/testthat/test-parser-properties.R:59–70` `requireNamespace()` in der Umgebung einer Kopie der Fabrik ersetzt, erreicht die Prüfung in `parse_json_field()` nicht.
   - Empfohlen: `parse_lenient()` prüft jsonlite selbst, bevor es den Schritt `json` baut, mit einer Meldung, die jsonlite und `parse_lenient()` nennt.
2. **Exporte bleiben gewöhnliche Funktionen:** `parse_identity()` und die drei Fabriken bleiben im Quelltext gewöhnliche Funktionsdefinitionen mit unveränderten Formals. Der Vektorhelfer wird im Rumpf zur Laufzeit aufgerufen, nicht beim Laden um die Exporte gelegt. So bleiben Formals (ANK-02, Signaturprüfung von K-M4b-4) und roxygen-Usage unberührt, und die Ladefolge der Dateien spielt keine Rolle.
3. **Warnung von `parse_choice()` ohne `whole_word`:** Sie entsteht je Element nur, wenn die Schleife über die Elemente außen um den Vergleich der Suchweisen liegt (Nr. 3.2; PLAN.md Z. 258–262).
4. **Öffentliche Texte:** Hilfe, `NEWS.md`, Meldungen und Kommentare in `R/` nennen keine Kennungen aus dem Arbeitsablauf (ADR-069 Nr. 5), auch keine Anker-Kennung: Kein Kriterium von M4b verlangt eine in der Hilfe.
5. **`...` ohne `type`:** Nr. 1.7 schickt `...` nur an `msa_fit()`. Die Hilfe zu `...` sagt, dass die Argumente ohne `type` ungenutzt bleiben. Ein Fehler ist nicht verlangt.
6. **Prüfzeit:** Beispiele und nicht übersprungene Blöcke zusammen am installierten Paket messen, höchstens rund 1,5 s (ADR-069 Nr. 6). Die tatsächlichen Zeiten gehören in `PROGRESS.md`.
7. **Mutation:** `R/parse.R` wird ganz mutiert, auch die unveränderten Teile, die zwei neuen Dateien ebenso. Es gibt deshalb keine Vorratszweige und keine Sonderwege ohne unterscheidenden Test, auch nicht im Vektorhelfer (wie ADR-071 Nr. 8.9).
8. **Fuzz-Tests:** Nach BUILD sind bis zur QA-Phase genau `tests/fuzz/test-m3d-qa-fuzz.R` und `tests/fuzz/test-m4p-qa-fuzz.R` im Test-Gate rot ([QA-PENDING], Nr. 3.4). Jeder andere rote Test ist ein Befund.
9. **Builder-ADR:** Der Plan sieht keines vor. Wird eines nötig, erhält es die nächste freie Nummer, ADR-076.

## Konsequenzen

- **Builder:** BUILD setzt `PLAN.md` mit ADR-075 Nr. 3 bis 7 um und belegt diese Punkte mit Unit-Tests (`CRITERIA.json` ACC-22). ADR-074 gilt unverändert.
- **Reviewer:** Das Code-Review prüft ADR-075 Nr. 3 bis 8, die Dokumentationsliste von docs/05 §M4b und ADR-069 Nr. 5 an den neuen Texten.
- **Abnahmetests:** Sie bleiben unverändert. In `CRITERIA.json` sind die Status von ACC-1 bis ACC-20 nachgeführt; ACC-22 ist neu.
