# PLAN-REVIEW — M4b, Runde 1

Rolle: Reviewer · Phase: `30-plan-review` · Runde: 1 (von `MAX_ROUNDS_PLAN=2`) · Stand: 15.12.2026 · Gegenstand: `orchestrator/handoff/M4b/PLAN.md` (Runde 1, 619 Zeilen). Es gibt keine `ARBITER.md` und keine `PLAN-UPDATE.md`. Keine Git-Kommandos.

## Ergebnis

**Verdict PASS.** Es gibt keinen blocking-Befund und fünf minor-Befunde (E1 bis E5); alle fünf entscheidet ADR-075. Der Plan muss dafür nicht geändert werden: Wo `PLAN.md` und ADR-075 abweichen, gilt das ADR.

- **Der Plan trägt:**
  - **Schnitt:** Unter `R/` entstehen genau `R/parse-sensitivity.R` und `R/parse-lenient.R`, und es ändert sich `R/parse.R` (ADR-069 Nr. 2; docs/05 §M4b „Dateien“). Dazu kommen zwei Rd-Dateien, `NAMESPACE`, `NEWS.md`, `_pkgdown.yml`, Unit-Tests und `PROGRESS.md`; `DESCRIPTION` bleibt (PLAN.md Z. 39–62).
  - **Neuparsung:**
    - Signatur nach Nr. 1.1 und Prüfungen nach Nr. 1.2 mit ACC-2.
    - Der Wert je Zeile entsteht wie in `msa_run()` (Nr. 1.3, ACC-3, ACC-4); Warnungen werden gezählt, nicht weitergereicht (Nr. 1.4).
    - Die Einstufung kommt aus `msa_failures()`, ohne zweite Einstufung (Nr. 1.5, ACC-7); `$resolved` entsteht aus den Codes (Nr. 1.6, ACC-8); ein Fit läuft nur mit `type` (Nr. 1.7). Fundstelle: PLAN.md Z. 108–187.
  - **Toleranter Parser:** feste Folge (a) bis (e) unabhängig von der Folge in `rules`, `json` über das vorhandene `parse_json_field()`, Leerraum nach ACC-13, Eingabeprüfung beim Erzeugen (Z. 189–238). Ein Kandidat nach diesen Zeilen gibt alle 720 Werte von ANK-99 in beiden Folgen der Regeln (Prüflauf D).
  - **Vektoren:** ein gemeinsamer Helfer, Warnungen je Element, und für `NULL`, Länge 0 und 1 bleibt der Skalarpfad unverändert (Z. 240–266). Die Anpassung von `test-parser-transitions.R` ab Z. 67 und Z. 115 nach Nr. 3.4 und ADR-074 ist eingeplant (Z. 48).
  - **Backlog:** Alle 112 nicht gestrichenen Einträge sind behandelt; BL-143, BL-158 und BL-57 sind konkret eingeplant (Prüflauf A).
- **Anker:** ANK-38 und ANK-99 habe ich mit eigenen Skripten ohne Paketcode und ohne Mini-Referenz nachgeprüft; es gibt keine Abweichung (Prüfläufe B und C, ADR-075 Nr. 2). Kein bestehender Anker und keine Kopie unter `inst/validation/` ist berührt.
- **Minor, in ADR-075 festgelegt:**
  - **E1:** `rules = NULL` und mehrfach genannte Regeln sind benannte Fehler; insoweit ist P-M4b-01 abgelehnt (ADR-075 Nr. 3.1).
  - **E2:** `type` ist `NULL` oder genau einer der drei Namen, sonst ein benannter Fehler vor dem ersten Parseraufruf (Nr. 4).
  - **E3:** Listen je `prompt_id` brauchen belegte, eindeutige Namen wie `parse_by_prompt` (Nr. 5).
  - **E4:** Die Hilfe sagt, was eine importierte Spalte `status` beim Neulesen bewirkt (Nr. 6).
  - **E5:** Beispiele und Blöcke bestehen den zweiten LINT-Lauf ohne Suggests, auch wenn ein Lauf von `backend_mock()` die Spalte `meta` trägt (Nr. 7).
- **Neu in dieser Phase:**
  - `docs/decisions/ADR-075-m4b-reviewer-auslegungen.md`, das ADR, das ACC-1 ankündigt. Es enthält:
    - die Auslegungen (Nr. 1);
    - die Anker (Nr. 2);
    - P-M4b-01 bis P-M4b-03 (Nr. 3);
    - die Festlegungen zu E2 bis E5 (Nr. 4 bis 7);
    - Hinweise (Nr. 8).
  - `CRITERIA.json`: Status von ACC-1 bis ACC-20 nachgeführt und ACC-22 neu (Festlegungen ohne Abnahmetest). Die fünf Kriterien und alle übrigen Felder sind unverändert (Prüflauf F).

### An den Betreiber

1. **Keine Entscheidung nötig, kein ESCALATE.**
   - Kein Satz der Spec widerspricht wörtlich einem anderen; ACC-18 hat ADR-074 geschlossen.
   - Die fünf Befunde betreffen Stellen, zu denen die Spec schweigt. Die Reviewer-Entscheidung bindet nach den Planrunden.
2. **BUILD folgt ohne Halt.** `AUTONOMY_LEVEL=1` (`orchestrator/config.env:213`, von Hand gesetzt am 15.12.2026) lässt BUILD ohne Halt auf dieses PASS folgen. Die Release-Bedingung „In `orchestrator/config.env` steht `AUTONOMY_LEVEL=0`“ (docs/05 §M4b Z. 531) gilt „vor dem Start“; der Kommentar in Z. 213 nennt den Grund der Änderung.
3. **Offen, nonblocking:**
   - Die Funktionen des Betreiberentwurfs zur Fallliste auf c20 bis c45 anzuwenden, braucht `python3`; der Aufruf war auch in dieser Sitzung nicht freigegeben (Prüflauf E). Die eigene Nachrechnung deckt alle 45 Fälle (ADR-075 Nr. 2.2).
   - Wer den Lauf nachholt: nur die Funktionsdefinitionen laden. Als Skript ausgeführt, schreibt der Entwurf am Ende `fallliste.json` neben sich.
4. **Prüfgrenze dieser Runde.**
   - Keine Tests des Pakets, kein `R CMD check`, keine Attrappe des ganzen Produkts. Geprüft habe ich die Anker, die Kopien, die Backlog-Disposition und den Weg des Plans für `parse_lenient()` (Prüflauf D, ohne Paketänderung).
   - Dass die 27 Abnahmeblöcke erfüllbar und trennscharf sind, belegt ACC-21 (Attrappe aus ACCEPTANCE, 53 verfälschte Varianten je rot).

## Ablauf

1. Kontextmanifest gelesen, dazu die Stellen im Produkt und in den Tests, die der Plan berührt (Abschnitt „Gelesen“).
2. Plan gegen Spec, ADR-069, ADR-073, ADR-074, `CRITERIA.json` und die Mini-Referenz in `tests/acceptance/setup-m4b.R` abgeglichen.
3. Eigene Prüfläufe A bis F mit Rscript ausgeführt. Die Skripte lagen unter `orchestrator/handoff/M4b/.probe-plan-review/` und sind gelöscht.
4. ADR-075, dieses Handoff und `verdict-plan.json` geschrieben, `CRITERIA.json` nachgeführt.

## Gelesen

- **Regeln und Schema:** `AGENTS.md`, `IMPLEMENTATION-RULES.md`, `contracts/PROTOCOLS.md`, `orchestrator/handoff/SCHEMA.md`, `orchestrator/LESSONS.md`.
- **Spec und Entscheidungen:**
  - `docs/05-ausbau-stufe1-2.md` §M4b Z. 452–532 (K-M4b-1 bis K-M4b-5 in Z. 458–462, Nr. 1 bis 3, Dokumentation, Tests und Prüfzeit, Dateien, Backlog, Release-Bedingungen) und §M4a Z. 309–364 (Codes, „belegt“, Import, Vorgabeliste);
  - ADR-062 Nr. 1.1, ADR-069 (Nr. 2 bis 11 und 19 bis 21), ADR-073, ADR-074;
  - ADR-071 und `orchestrator/handoff/M4a/PLAN-REVIEW.md` als Formvorlage.
- **Handoff:** `orchestrator/handoff/M4b/CRITERIA.json` (5 Kriterien, ACC-1 bis ACC-21) und `PLAN.md`.
- **Abnahme:** `tests/acceptance/test-m4b-1` bis `-5` und `setup-m4b.R`; die Anker ANK-38 und ANK-99.
- **Produkt:**
  - `R/parse.R`; `R/run.R` (`msa_run()`, `parse_by_prompt`, `meta_to_json()`); `R/failures.R` (Prüfung von `by`, Import, Pflichtspalten);
  - `R/fit.R` (`msa_fit()`), `R/grr.R` (Fehlerausgänge von `msa_grr()`), `R/backends.R` (`backend_mock`), `R/acmg.R` (Aufrufe der Parser);
  - `NAMESPACE`, `DESCRIPTION`, `_pkgdown.yml`, `.Rbuildignore`.
- **Unit-Tests:** `tests/testthat/test-parser-transitions.R`, `test-parser-properties.R`, `tests/testthat.R`.
- **Backlog, Gates:**
  - `BACKLOG.md` (Zählung; BL-143, BL-158, BL-57);
  - `orchestrator/config.env` (Gates, Mutation, LINT, Builder-Pfade, `AUTONOMY_LEVEL`), `orchestrator/gates.d/`, `orchestrator/lib/r-check.sh`;
  - der Entwurf des Betreibers zur Fallliste (gelesen, nicht ausgeführt).

## Eigene Prüfläufe

- **A — Backlog.**
  - `BACKLOG.md` hat 182 Einträge, davon 70 gestrichen und 112 offen, ohne doppelte Kennung.
  - Die Tabelle in PLAN.md Z. 361–474 hat 112 Zeilen, ohne Dublette, ohne fehlenden und ohne fremden Eintrag.
  - 22 offene Einträge erwähnen „erledigt“. Sechs davon führt der Plan als ganz erledigt (BL-12, BL-38, BL-52, BL-89, BL-116, BL-122), die übrigen mit ihrem Teilstand; das deckt sich mit PLAN.md Z. 353–358.
- **B — ANK-99, eigene Nachrechnung.** Ein R-Skript ohne Paketcode und ohne Mini-Referenz; Einzelheiten in ADR-075 Nr. 2.2.
  - Die Vorgabeliste aus dem Codeblock von §M4a Nr. 2.1 hat fünf Muster (`en-01`, `en-02`, `de-01`, `de-02`, `de-03`).
  - 720 Werte (45 Fälle mal 16 Regelmengen) ohne Abweichung; die Fälle je Regel, die Fälle für zwei oder mehr Regeln und die 24 ungelesenen Fälle wie im Anker.
  - Lauf: 40 Aufrufe, Werte und Codes beider Parser ohne Abweichung, Zählungen je Code gleich.
  - `$resolved`: 7, 3, 3/7, 14 und 3, gleich dem Anker (Anteil auf 4,4e-16).
- **C — ANK-38, Kopien und Änderungen seit `cd6928b`.** Ein R-Leser der Git-Objekte: lose Objekte und drei Packdateien mit 864 Objekten, jedes gegen seine SHA-1 geprüft. Kein Git-Kommando.
  - Commit `8f02cd1…` (Meldung „Add cran-comments.md for 0.3.0; BACKLOG: BL-175 (ADR-067)“) liegt auf der Kette der ersten Eltern von HEAD.
  - Der Blob von `R/parse.R` gleicht dem Anker in Blob-ID, 10 115 Byte und SHA-256. Die Datei im Arbeitsbaum ist bytegleich.
  - Kette: `8c04ac7` (Plan) ← `1cfc2ca` (ADR-074) ← `df6dadf` (Abnahme) ← `cd6928b`. Seither nichts unter `R/` und `inst/validation/`; unter `reference/anchors/` nur `ANK-38.json` und `ANK-99.json` neu.
  - ANK-TOL, seine drei Kopien und beide Hashfelder der vier Manifeste: SHA-256 `5b8e2bd0…f7b2`. Kein Manifest nennt ANK-38 oder ANK-99. Alle 22 Ankerkopien unter `inst/validation/` gleichen ihrem Original.
  - Nebenbei: Fünf QA-Testdateien unter `tests/e2e/` und `tests/fuzz/` unterscheiden sich vom Blob in HEAD nur in CRLF-Zeilenenden. Der Git-Status zu Beginn der Sitzung führt sie nicht als geändert; kein Befund.
- **D — Weg des Plans für `parse_lenient()`.**
  - Ein Kandidat nach PLAN.md Z. 208–233, ausgewertet im Namensraum des Pakets (geladen mit `pkgload::load_all()`, ohne Änderung):
    - `json` über das ausgelieferte `parse_json_field(field)`;
    - Zäune an LF ohne vorheriges Trimmen;
    - Leerraum nach ACC-13;
    - erst der zeichengleiche Vergleich, dann der mit `case`, Stufen vor Synonymen.
  - 45 Fälle mal 16 Regelmengen mal 2 (gegebene und umgekehrte Folge der Regeln; `aliases` als Vektor und als Liste) ergeben 1440 Vergleiche, ohne Abweichung.
  - Als ein Vektor auf den 40 Texten von `main` (Helfer nach PLAN.md Z. 251–256) gibt er die Werte des Ankers. Für `NULL`, `character()`, `logical()`, `NA` und `NA_character_` gibt er je `NA_character_`.
  - `parse_json_field("classification")` gibt für ein Array, `true` und `null` `NA` und für `" Likely benign "` den Text samt Leerraum, den Schritt c entfernt.
- **E — `python3`.** Ein Wrapper, der nur die Funktionsdefinitionen des Entwurfs lädt, sollte mit `python3 -I` laufen. Der Aufruf war nicht freigegeben und ist nicht gelaufen.
- **F — `CRITERIA.json`.**
  - Vor dem Schreiben gibt `jsonlite::toJSON(pretty = TRUE, auto_unbox = TRUE, null = "null")` plus LF die Datei bytegleich wieder.
  - Danach: `criteria` ist `identical()` zum Stand vorher. Geändert sind nur die Felder `status` von ACC-1 bis ACC-20; ACC-22 ist neu.
- **Grenzen.** Keine Attrappe des ganzen Produkts, kein Test des Pakets, kein `R CMD check` und keine Schätzung der Mutationslaufzeit.

## Antworten auf die Einwand-IDs

- **Einwände früherer Runden:** keine; es ist die erste Runde.
- **ACC-1:** Die Anker sind begründet und nachgerechnet (ADR-075 Nr. 2). Der Lauf des Betreiberentwurfs auf c20 bis c45 bleibt offen (nonblocking).
- **ACC-2 bis ACC-16:** übernommen (ADR-075 Nr. 1). Der Plan folgt ihnen: PLAN.md Z. 120–187, 198–238, 251–266 und 330–334.
- **ACC-17:** Die zwei M4p-Blöcke sind in ACCEPTANCE angepasst; der Plan ändert sie nicht (Z. 63–64).
- **ACC-18:** Der Betreiber hat mit ADR-074 entschieden; der Plan passt beide Blöcke an (Z. 48 und 270–276).
- **ACC-19:** Unit-Tests für den Fehler ohne jsonlite und für `print()` sind eingeplant (Z. 504–510 und 530–532); zum Weg ohne jsonlite ADR-075 Nr. 8.1.
- **ACC-20:** Die fünf Dateien laufen je Mutant mit; der Plan nimmt die Laufzeit der Attrappe nicht als Messwert (Z. 488–491).
- **ACC-21:** zur Kenntnis genommen; die Trennschärfe der Abnahme ist belegt.
- **P-M4b-01:** teilweise abgelehnt (E1, ADR-075 Nr. 3.1).
- **P-M4b-02 und P-M4b-03:** angenommen (ADR-075 Nr. 3.2 und 3.3).
- **Risiken (PLAN.md Z. 300–334):** zutreffend; E2 bis E5 ergänzen sie.

## Einwände (Runde 1)

- [E1] (minor) docs/05 §M4b Nr. 2.1 Z. 480; ACC-9; PLAN.md Z. 342 (P-M4b-01) — Der Plan schlägt vor, `rules = NULL` wie die leere Menge zu behandeln und mehrfach genannte Regeln einmal anzuwenden. Mit einem mehrfachen Namen ist `rules` aber keine Teilmenge der vier Namen, und `NULL` ist kein Zeichenvektor; `msa_failures()` lehnt beides für `by` ab (`R/failures.R:132–135`, ADR-071 Nr. 8.10). `NULL` ließe sich zudem als Vorgabe lesen und ergäbe doch den strengen Bezug. — ADR-075 Nr. 3.1: beides ist ein benannter Fehler, der `rules` nennt; `character()` bleibt die leere Menge; Unit-Test.
- [E2] (minor) docs/05 §M4b Nr. 1.7 Z. 474; PLAN.md Z. 150–156; `R/fit.R:193–195` — Der Plan lässt die drei Typen zu, sagt aber nicht, was mit anderen Werten geschieht. An `msa_fit()` weitergereicht, nähme `match.arg()` `"num"` und den ganzen Vektor der drei Namen als `numeric` an. Ein unbekannter Typ endete in jedem Fit und stünde nach Nr. 1.7 als Fehlertext bei jedem Parser, ohne dass der Aufruf scheitert. — ADR-075 Nr. 4: `type` ist `NULL` oder genau einer der drei Namen, sonst ein benannter Fehler mit `type` vor dem ersten Parseraufruf; der Fehlertext nach Nr. 1.7 kommt aus dem ganzen `msa_grr(msa_fit(...))`; Unit-Tests.
- [E3] (minor) docs/05 §M4b Nr. 1.2 Z. 469; ACC-2; PLAN.md Z. 122–126; `R/run.R:54–61` — Der Plan prüft die Namen der Liste `parsers`, nicht die Namen einer Liste je `prompt_id`. Mit einem doppelten Namen nähme `[[` ohne Meldung die erste Funktion. — ADR-075 Nr. 5: Namen belegt und eindeutig, Elemente Funktionen, wie `parse_by_prompt` in `msa_run()`; sonst ein benannter Fehler mit dem Namen des Eintrags; Unit-Test.
- [E4] (minor) docs/05 §M4b Nr. 1.5 Z. 472 und Dokumentation Z. 499; §M4a Nr. 1.8 Z. 349; PLAN.md Z. 69–72 und 143–149 — Der Plan behält eine importierte Spalte `status`, richtig nach Nr. 1.5 und ACC-7. Die geplante Hilfe sagt aber nicht, was daraus folgt: Solche Zeilen werden unter keinem Parser neu eingestuft. Ein Parser ohne Wert auf einer Zeile mit importiertem `ok` lässt den ganzen Aufruf mit dem Fehler von `msa_failures()` enden (`R/failures.R:293–294`). Das trifft etwa, wer `$calls` eines Ergebnisses von `msa_failures()` übergibt. — ADR-075 Nr. 6: die Hilfe sagt es bei dem, was nicht neu gelesen wird; das Verhalten bleibt; Unit-Test.
- [E5] (minor) Gate `20-lint` (`orchestrator/config.env:206`); ADR-069 Nr. 6; ADR-071 Nr. 8.1; PLAN.md Z. 49 und 582–590 — Der Plan schützt JSON-Beispiele, nicht den mittelbaren Bedarf: Läufe aus `msa_run()` mit `backend_mock()` tragen eine belegte Spalte `meta`, mit jsonlite als JSON, ohne als `mock=TRUE` (`R/run.R:138–145`). `msa_failures()` verlangt dann jsonlite. Ein so gebautes Beispiel von `msa_parse_sensitivity()` endet im zweiten LINT-Lauf ohne Suggests mit einem Fehler. — ADR-075 Nr. 7: Beispiel ohne `meta` oder hinter `requireNamespace("jsonlite", quietly = TRUE)`; Blöcke, die jsonlite brauchen, hinter `skip_if_not_installed("jsonlite")`.

## Prüfung nach Gesichtspunkten

### Spec-Treue

- **Neuparsung (Nr. 1):**
  - Signatur wörtlich nach Nr. 1.1 (PLAN.md Z. 110–115); kein Backend, kein Store, `runs` unverändert (Z. 117–118).
  - Prüfungen nach Nr. 1.2 und ACC-2 (Z. 120–126), ergänzt durch E3.
  - Der Wert je Zeile wie in `R/run.R:98–100` (Z. 127–137; Nr. 1.3, ACC-3, ACC-4):
    - belegter Fehler oder fehlende Antwort: kein Aufruf;
    - Parserfehler und Länge ungleich 1: `NA`;
    - danach `as.character()`.
  - Warnungen gezählt, nicht weitergereicht (Z. 138–142; Nr. 1.4).
  - `$values`, `$failures`, `$counts`, `$resolved` und `$grr` nach Nr. 1.5 bis 1.7 und ACC-5 bis ACC-8 (Z. 158–183).
  - `not_run`-Zeilen eines Plans stehen nur in `$failures` und `$counts`, nicht in `$values` (Z. 164). Das folgt aus Nr. 1.5: „je Zeile von `runs`“.
- **Toleranter Parser (Nr. 2):**
  - Signatur (Z. 191–196); Eingabeprüfung nach Nr. 2.1 und 2.3 (Z. 198–206).
  - Folge (a) bis (e) nach Nr. 2.2, unabhängig von der Folge in `rules` (Z. 208–233).
  - Strenger Bezug nach Nr. 2.4; `NA_character_` nach Nr. 2.5 und ACC-11; nie Vorgabe nach Nr. 2.6 (Z. 235–238).
- **Vektoren (Nr. 3):**
  - Ergebnis je Element ab Länge 2, ohne Namen, Warnungen je Element in Folge (Z. 251–266; Nr. 3.1, 3.2).
  - `NULL`, Länge 0 und 1 über den unveränderten Skalarpfad (Nr. 3.3).
  - Signaturen und ANK-02 unverändert (Z. 242–249; Nr. 3.5).
  - Unit-Test ab Z. 67 nach Nr. 3.4 und ab Z. 115 nach ADR-074.
- **Abgrenzung:** „Nicht in M4b“ ist eingehalten:
  - die Vorgaben von `ambiguous` und `whole_word` bleiben (Z. 265–266);
  - kein Berichtsabschnitt (Z. 58);
  - keine Änderung an `R/failures.R` (Z. 55–57);
  - kein toleranter Parser als Vorgabe.

### Architektur

- **Eine Einstufung:** `msa_parse_sensitivity()` ruft je Parser `msa_failures()` auf dem Lauf mit den neuen Werten. Die Vorrangtabelle wird nicht wiederholt (Z. 143–149; ADR-069 Nr. 2: spätere Meilensteine rufen die Helfer früherer auf).
- **Ein Vektorhelfer:** in `R/parse-lenient.R`, genutzt von den Parsern in `R/parse.R` (Z. 42–43 und 251–256). Er ist intern und kein Vorgabewert (ACC-16). Die Exporte bleiben gewöhnliche Funktionen (ADR-075 Nr. 8.2).
- **JSON-Schritt:** über `parse_json_field(field)`. So gilt die Suche des ersten Objekts, die Nr. 2.2 (b) verlangt, ohne zweite Umsetzung (Prüflauf D).
- **Laufzeit:** Das Produkt liest keinen Anker (Z. 81–83).

### Verträge

- **Fehler:** benannt nach ADR-062 Nr. 1.1 (ACC-2, ACC-9), ergänzt um `rules` (E1), `type` (E2) und Listen je `prompt_id` (E3).
- **Rückgabe:** S3-Klasse `msa_parse_sensitivity`; `print()` zeigt `$counts` und `$resolved` und gibt das Objekt unsichtbar zurück (Z. 185–187; docs/05 §M4b Z. 509).
- **Typen:** Wertespalten Text, Zählungen ganzzahlig, Anteil `double`; leere Läufe festgelegt (Z. 169–174).
- **Unverändert:** Signaturen und Vorgaben der vier Parser, `msa_run()` und `msa_failures()` (BL-57).

### Vollständigkeit

- **Dateien:** Die Dateiliste deckt docs/05 §M4b „Dateien“ ab.
- **Dokumentation:** Die Punkte für `?msa_parse_sensitivity`, `?parsers`, `NEWS.md` und `_pkgdown.yml` stehen in Z. 49–52 und 69–75; E4 ergänzt einen Satz.
- **Tests:** Je Kriterium sind Abnahmedatei und Ergänzung benannt (Z. 480–486). Builder-Tests decken Warnungen, Vektoren, Fabrik, Neuparsung, Plan mit `not_run`, `$resolved`, Fit und Druck ab (Z. 493–532).
- **Backlog:** BL-143, BL-158 und BL-57 sind eingeplant; alle 112 offenen Einträge haben eine Disposition (Prüflauf A).

### Risiken

- **P-M4b-01 bis P-M4b-03:** in ADR-075 Nr. 3 entschieden.
- **Risiken des Plans** (Z. 302–328: Skalarkompatibilität, Warnungen, Zeilenbezug, Folge der Regeln, Fits, Prüfumgebung): zutreffend.
- **Ergänzt:**
  - ungültiger `type` (E2);
  - Namen der Listen je `prompt_id` (E3);
  - importierter Status (E4);
  - jsonlite im zweiten LINT-Lauf (E5);
  - die Meldung ohne jsonlite in `parse_lenient()` (ADR-075 Nr. 8.1).

### Gate-Abdeckung

| Gate | Bezug in M4b | Bewertung |
| --- | --- | --- |
| `10-deps` | Keine neue Abhängigkeit; jsonlite bleibt in Suggests (PLAN.md Z. 60–61) | trägt |
| `20-lint` | `R CMD check` zweimal, der zweite Lauf ohne Suggests (`config.env:206`); Beispiele ohne Fit (Z. 49 und 586); `meta` aus `backend_mock()` (E5) | trägt mit E5 |
| `30-tests` | Alle Testverzeichnisse (`config.env:205`): fünf M4b-Abnahmedateien, die angepassten M4p-Blöcke, neue Unit-Tests; `test-parser-transitions.R` ab Z. 67 und Z. 115 durch den Builder (ADR-074). Bis QA sind genau `tests/fuzz/test-m3d-qa-fuzz.R` und `tests/fuzz/test-m4p-qa-fuzz.R` rot ([QA-PENDING], Nr. 3.4) | trägt |
| `70-trace` | K-M4b-1 bis K-M4b-5 und `ankerRef` stehen in den Abnahmedateien; der Plan ändert sie nicht | trägt |
| `82-territory` | Builder-Dateien laut Plan; `_pkgdown.yml` über `BUILDER_EXTRA_PATHS_REGEX` (`config.env:200`); nichts unter `tests/acceptance/`, `tests/fuzz/`, `reference/` oder in `BACKLOG.md` | trägt |
| `86-mutgate` | `R/parse-sensitivity.R`, `R/parse-lenient.R` und `R/parse.R` werden ganz mutiert; Schwelle 80, ohne Baseline (`config.env:230`; ADR-069 Nr. 7). `MUT_TEST_EXCLUDE` (`config.env:270`) trifft keine M4b-Datei, alle fünf laufen je Mutant (ACC-20) | trägt |
| `87-golden-adr` | Keine Datei unter `inst/extdata/` oder `inst/schema/` (`GOLDEN_PATH_REGEX`, `config.env:277`) | trägt, nichts fällig |
| `88-mutfull` | Fällig nur in `MUTFULL_MILESTONES='M1c'` (`config.env:273`) | pass |

## Hinweise für BUILD

1. ADR-075 vor dem ersten Schreiben lesen. Nr. 3 bis 7 binden, Nr. 8 sind Hinweise; ADR-074 gilt. Ein Builder-ADR ist nicht vorgesehen; wird eines nötig, erhält es die Nummer ADR-076.
2. Für ADR-075 Nr. 3 bis 7 gibt es keinen Abnahmetest. Die Unit-Tests dazu sind in `CRITERIA.json` als ACC-22 vermerkt.
3. Prüfzeit nach ADR-069 Nr. 6 am installierten Paket messen: Beispiele und nicht übersprungene Blöcke zusammen. Die tatsächlichen Zeiten gehören in `PROGRESS.md`.
4. Nach BUILD sind bis zur QA-Phase genau die zwei Fuzz-Dateien von Nr. 3.4 rot; jeder andere rote Test ist ein Befund.
