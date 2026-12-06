# PLAN-REVIEW — M4p, Runde 1

Rolle: Reviewer · Phase: `30-plan-review` · Runde: 1 (von `MAX_ROUNDS_PLAN=2`) · Stand: 06.12.2026 · Gegenstand: `orchestrator/handoff/M4p/PLAN.md` (Runde 1, 577 Zeilen). Es gibt keine `ARBITER.md` und kein `PLAN-UPDATE.md`. Keine Git-Kommandos.

## Ergebnis

**Verdict REWORK.** Ein blocking-Befund (E1), zwei minor-Befunde (E2, E3).

- **E1 (blocking):** Der Plan bestimmt die Ersetzungsstellen allein über das Platzhaltermuster aus §M4p Nr. 3.1. v0.2.0 ersetzt jede Spalte von `items`, und `?msa_design` sagt das zu.
  - Spalten mit Namen außerhalb des Musters würden still nicht mehr ersetzt (Prüflauf 1). Das widerspricht §M4p Nr. 4.4 und docs/01 §4.
  - Die Abnahme fängt es nicht, weil alle ihre Spaltennamen dem Muster folgen.
  - Festlegung in ADR-062 Nr. 13. Mit ihr ergeben sich auf allen 24.018 Abnahme-Prompts dieselben Werte wie aus der Mini-Referenz (Prüflauf 2).
- **Sonst trägt der Plan.** Mit docs/05 §M4p, ADR-061 und den Abnahmetests stimmen überein:
  - Schnittstellen, Stufen und Übergangswarnungen (K-M4p-1 bis K-M4p-3);
  - der Schutz des Zufallsstroms mit den vorhandenen Helfern (K-M4p-5, BL-155);
  - die Eingabeprüfungen der Regelkarte (K-M4p-6);
  - die Berichtsablage samt Zeitpunkt der Warnung (K-M4p-7).

  Alle 108 offenen Backlog-Einträge sind zugeordnet.
- **Entscheidungen**, bindend in ADR-062:
  - die Auslegungen ACC-2 bis ACC-10 (Nr. 1 bis 9); Buchstaben in Platzhalternamen sind die Unicode-Kategorie L (Nr. 4.2, E2);
  - Anker: die Änderung von ANK-02 und die neuen Anker ANK-35 und ANK-95 (Nr. 10);
  - BL-153: am Produkt geprüft, der Prompt ist `NA`; bis zur Entscheidung des Betreibers gilt der Plan (Nr. 12);
  - Ersetzungsstellen (Nr. 13, E1); ausdrücklich übergebenes `NULL` bei `msa_report()` nach P-M4p-02 (Nr. 14);
  - Mutationshinweis mit Zielen für die Unit-Tests (Nr. 16.1, E3).
- **Neu in dieser Phase:**
  - `docs/decisions/ADR-062-m4p-reviewer-auslegungen.md`;
  - `CRITERIA.json`: Status von ACC-1 bis ACC-13 nachgeführt („festgehalten in ADR-062 Nr. n“); die sieben Kriterien und alle Notizen sind unverändert.

### An den Betreiber

1. **BL-153, Entscheidung nötig (für M4p nonblocking).**
   - Befund (Prüflauf 1): Am Produkt ist ein Prompt `NA`, sobald seine Vorlage ein Feld mit fehlendem Wert nutzt. `msa_run()` schickt ihn ohne Meldung an das Backend.
   - Nach BL-153 entscheidet der Betreiber über einen benannten Fehler (eigenes ADR).
   - Bis dahin behält M4p dieses Verhalten bei (ADR-062 Nr. 12).
2. **Laufzeit mutgate (ACC-13).**
   - Die sechs Dateien haben am Stand v0.2.0 zusammen 905 Mutanten (Prüflauf 3); dazu kommt der neue Code. Zum Vergleich: M3d brauchte für 1443 Mutanten 13,9 Stunden.
   - Die sieben M4p-Abnahmedateien laufen je Mutant mit.
   - Ob sie ausgenommen werden, entscheidet der Betreiber; ohne Entscheidung bleibt die Konfiguration.
3. **ANK-95, Lücke (P-M4p-03, nonblocking).** Das Skript der Betreiberunterlage zu vierzig Fällen ist gelesen, nicht ausgeführt; außerhalb von R sind nur die 13 Tabellenfälle nachgerechnet. Ein Lauf des Skripts schlösse die Lücke.

### Ablauf

- Mit REWORK startet der Orchestrator Runde 2 von `20-plan`. Der Builder beantwortet E1 bis E3 in `PLAN-UPDATE.md` mit „akzeptiert: …“ oder „abgelehnt: <wörtliches Spec-Zitat>“ und passt `PLAN.md` an. Danach folgt PLAN-REVIEW Runde 2.
- ADR-062 gilt bereits; wo `PLAN.md` abweicht, gilt das ADR.
- Ein Builder-ADR erhielte die nächste freie Nummer (ADR-063).

## Gelesen

- **Rollen und Protokoll:** `AGENTS.md`, `CLAUDE.md`, `IMPLEMENTATION-RULES.md`, `contracts/PROTOCOLS.md`, `orchestrator/handoff/SCHEMA.md`, `orchestrator/LESSONS.md`.
- **Orchestrator und Gates:**
  - `orchestrate.sh`: `path_allowed` Z. 551–580, `verdict` Z. 899–921, Planschleife Z. 1119–1151;
  - `gates.d/86-mutgate.sh`, `lib/r-mutation.R`;
  - `config.env` (Mutation, Z. 228–242 und 267);
  - `state/M3c/gate-mutgate.log` und `state/M3d/gate-mutgate.log`.
- **Spezifikation:** `docs/05-ausbau-stufe1-2.md` vollständig; docs/01 §§1 bis 9.
- **ADRs:** ADR-061 vollständig; ADR-053 und ADR-054 als Vorlage des Formats; ADR-000.
- **Handoff:** `CRITERIA.json` und `PLAN.md` vollständig; zum Format M3c `PLAN-REVIEW.md` und `verdict-plan.json`.
- **Abnahmetests:**
  - vollständig: `setup-m4p.R` und `test-m4p-1` bis `test-m4p-7`;
  - Fundstellen: `test-m0-api-snapshot.R`, `test-m1c-8-check-runs.R`, `test-m1c-4-coverage-rerun.R`, `test-m1d-6-full-runs.R`.
- **Produktcode:**
  - `R/parse.R`, `R/utils.R`, `R/design.R`;
  - `R/grr.R` (`msa_boot()`), `R/spc.R` (`msa_control_chart()`, Plot), `R/report.R` (`msa_report()`, `validate_assessment()`), `R/backends.R` Z. 143–153;
  - `vignettes/llmsa.Rmd` (Z. 84, 218–225), `inst/validation/sim/boot_coverage_helpers.R` Z. 242–255.
- **Anker und Backlog:**
  - ANK-02 (Feld `changes`), ANK-35, ANK-95, `ANKER-TODO.md` (Abschnitt M4p);
  - `BACKLOG.md`: BL-142, BL-143, BL-145, BL-146 und BL-153 bis BL-157 im Wortlaut.

## Eigene Prüfläufe

Rahmen aller Läufe:

- R-Skripte lagen unter `orchestrator/handoff/M4p/.probe-*`, Paketkopien unter `/tmp/m4p-pr-mut` und in `tempdir()`; alle sind danach gelöscht. Aufruf mit `Rscript --vanilla`, R 4.6.1, Locale UTF-8.
- Produktcode, Tests und Anker im Arbeitsbaum sind unverändert. Die SHA-256 von `R/parse.R`, `R/utils.R`, `R/design.R`, `R/grr.R` und `R/spc.R` gleichen ANK-35.
- Kein Test mit Git-Aufruf (`acc_git()`, `acc_m4p_v020()`) wurde ausgeführt.

1. **Produktbefunde am Stand v0.2.0.** Das Paket ist mit `pkgload::load_all()` geladen, die Abnahme-Setups mit `sys.source()`.
   - **Spaltennamen außerhalb des Musters.** `data.frame()` behält `Größe`; die Spalten `gene symbol`, `1st`, `a-b`, `_x` und `Gewebe.ä` sind nachträglich gesetzt. Vorlage: „S={Größe} G={gene symbol} F={1st} H={a-b} U={_x} W={Gewebe.ä} T={text}“.
     - v0.2.0 ergibt „S=12 mm G=PAH F=x1 H=ab1 U=u1 W=liver T=t1“.
     - `acc_m4p_render()` ergibt „S={Größe} G={gene symbol} F={1st} H={a-b} U={_x} W={Gewebe.ä} T=t1“.
     - `acc_m4p_unknown()` ergibt `character(0)`.
   - **BL-153.**
     - Items: `text` = (x, NA, z), `gene` = (NA, G, H), `dose` = (1,5, NA, 2), `flag` = (TRUE, FALSE, NA), `grade` = Faktor (low, NA, high).
     - Vorlagen: p „T={text} G={gene}“, q „only {item_id}“, r „D={dose} F={flag} K={grade}“; ein Modell, `reps = 1`, `order = "fixed"`.
     - Prompts: a/p NA, a/q „only a“, a/r „D=1.5 F=TRUE K=low“, b/p NA, b/q „only b“, b/r NA, c/p „T=z G=H“, c/q „only c“, c/r NA. Keine Warnung.
     - `msa_run()` mit einem Echo-Backend auf den p-Zeilen beantwortet die `NA`-Prompts mit „got: NA“, ohne Bedingung.
   - **Ersatztext.** `gsub("{a}", "x\\y $1 \\1 \\\\", "<{a}>", fixed = TRUE)` setzt den Ersatztext wörtlich ein (`identical()` TRUE).
   - **Länge ungleich eins.**
     - `parse_choice()` gibt in beiden Modi für `NULL`, `character()`, `NA`, `NA_character_`, `5` und `TRUE` den Wert `NA`.
     - Bei Länge 2 endet der Teilstring-Modus mit „'length = 2' in coercion to 'logical(1)'“, der Wortmodus gibt `NA`.
     - `parse_number()` gibt `NA` für leere und fehlende Eingaben und endet bei Länge 2 mit derselben Meldung.
   - **`basename(NULL)`** endet mit „a character vector argument expected“. Das ist der Weg von `msa_report(output_file = NULL)` in v0.2.0.
   - **Muster des Plans (ACC-5) auf Grenzformen.** `{{text}}`, `{text}}` und `{{text}` ergeben `{text}`; `{ text}`, `{ä}` und `{1a}` ergeben keinen Treffer; `{a.b_c9}` und `{A}` treffen.
2. **E1 und E2 gegen die Abnahmeeingaben.** Abnahme-Setups geladen; Generator `acc_m4p_design_groups()` mit Seed 20261024.
   - **Zwei Umsetzungen von ADR-062 Nr. 13** im Vergleich mit `acc_m4p_render()`:
     - (a) Kandidaten `\{([^{}]*)\}` mit exaktem Abgleich gegen die Spaltennamen;
     - (b) Alternation der wörtlichen Spaltennamen (`\Q…\E`, längste zuerst).

     | Eingaben | Prompts | abweichend (a) | abweichend (b) |
     | --- | ---: | ---: | ---: |
     | K-M4p-4, 10.000 Vorlagen ohne Klammern in Feldwerten | 20.500 | 0 | 0 |
     | K-M4p-4, 2.000 Vorlagen mit Klammern in Feldwerten | 3.500 | 0 | 0 |
     | K-M4p-3, feste Eingaben (ACC-5) | 9 | 0 | 0 |
     | K-M4p-3, json-, Klammer- und Textvorlage | 6 | 0 | 0 |
     | K-M4p-4, fester Fall in zwei Spaltenfolgen und json-Vorlage aus ANK-69 | 3 | 0 | 0 |

   - **Spaltennamen außerhalb des Musters.** Die Vorlage aus Prüflauf 1, ergänzt um `{{text}}`, `{unknown}` und ein zweites `{Größe}`: (a) und (b) gleichen `render_prompt()` von v0.2.0 für beide Items.
   - **Unicode-Muster (ADR-062 Nr. 4.2).**
     - Auf allen 14.009 Abnahmevorlagen meldet es dieselben unbekannten Namen wie das ASCII-Muster.
     - Auf „{Größe} {Gewebe.ä} {µg} {gene_symbol}“ ohne passende Spalten meldet das ASCII-Muster nur `gene_symbol`, das Unicode-Muster alle vier.
3. **Mutationsschätzung** für `R/design.R` und `R/utils.R`, Inhalt v0.2.0.
   - **Aufbau:**
     - Mutatoren wie `orchestrator/lib/r-mutation.R`, die neun Familien über `muttest::muttest_plan()`.
     - Je Mutant ein eigener R-Prozess mit `pkgload::load_all()` und `testthat::test_file()` je Datei, Abbruch beim ersten Fehlschlag.
     - Nur `tests/testthat` ohne `m1d-`; `REPO_ROOT` zeigt auf das Repository; 14 Worker.
   - **Lauf:** Der unmutierte Lauf war grün (110 s); 171 Mutanten liefen in 25 min.
   - **Ergebnis:** `R/design.R` 95 Mutanten, 46 entdeckt, 49 überlebt (48,4 %). `R/utils.R` 76 Mutanten, 47 entdeckt, 29 überlebt (61,8 %). Zusammen 54,4 %.
   - **Überlebende nach Funktion:**

     | Funktion | überlebt | Art |
     | --- | ---: | --- |
     | `summary.msa_design()` (`design.R:89–97`) | 15 | Ausgabezeilen, Trenner, Attributnamen |
     | `print.msa_design()` (`design.R:102–107`) | 14 | `n = 6`, Kürzung bei 40 Zeichen samt Grenzen, Überschrift, `row.names` |
     | `msa_design()`, Eingabeprüfung (`design.R:48–50`) | 9 | `reps`/`blocks`: `\|\|` → `&&`, `< 1` → `< 0`, Meldung, `call.`; Präfix von `as_named()` |
     | `msa_design()`, Seed (`design.R:59–61`) | 6 | wird nach BL-155 ersetzt |
     | `msa_design()`, Vorgaben (`design.R:43–44`) | 3 | `reps = 3`, `order`; trifft K-M0-7 im Gate (ANK-02) |
     | `msa_design()`, sonst (`design.R:65`, `:74`) | 2 | `order == "random"`; `drop = FALSE` |
     | `as_items()` (`utils.R:52–67`) | 13 | erzeugte Kennungen `I%03d`, `stringsAsFactors`, Meldungen, `call.` |
     | `as_named()` (`utils.R:74–82`) | 6 | Meldungen, `call.`, `\|\|` → `&&`, `substr(prefix, 0, 1)` |
     | `stop_if_missing_cols()` (`utils.R:22–28`) | 3 | Vorgabe `what`, Trenner, Rückgabe |
     | `hash_text()` (`utils.R:8–9`) | 3 | Zeilentrenner, `useBytes`, `add` |
     | `hash_object()` (`utils.R:15–16`) | 3 | entfällt (BL-142 Nr. 2) |
     | Paketdokumentation (`utils.R:2`) | 1 | `"_PACKAGE"` |

   - `render_prompt()` (`utils.R:41–47`) und der Ersetzungs- und Expansionsteil von `msa_design()` hatten keine Überlebenden.
   - **Zum Vergleich: letzte Gate-Läufe der übrigen vier Dateien**, aus `orchestrator/state/M3c|M3d/gate-mutgate.log` (entdeckt/überlebt/Fehler):
     - `R/grr.R` 239/6/15 und `R/parse.R` 119/24/8 (M3d);
     - `R/spc.R` 200/7/12 und `R/report.R` 82/11/11 (M3c).
   - **Hochrechnung:** Zusammen mit dieser Probe sind es 733 von 859 bewerteten Mutanten, 85,3 %, ohne neuen Code.
   - **Mutantenzahl am Stand v0.2.0** (`muttest_plan()`): 905 für die sechs Dateien, je Datei design 95, grr 260, parse 151, report 104, spc 219, utils 76.
4. **`CRITERIA.json`.** Vor der Änderung gab `jsonlite::toJSON(auto_unbox = TRUE, pretty = TRUE, null = "null")` mit abschließendem LF die Datei byte-gleich wieder. Danach ist sie gültiges JSON, und die sieben Kriterien sind unverändert (`identical()`).

## Antworten auf die Einwand-IDs

- **Runde 1:** Es gibt keine früheren Einwände.
- **ACC-1:** Die Anker liegen vor, ANK-35 ist gegen den Arbeitsbaum geprüft (Prüflauf 1). Festgehalten in ADR-062 Nr. 10, wie der Plan vorsieht (Z. 78–83, P-M4p-03).
- **ACC-2 bis ACC-10:** übernommen (Z. 35–40); festgehalten in ADR-062 Nr. 1 bis 9.
  - Abweichend von ACC-5 sind Buchstaben die Kategorie L (E2).
  - Präzisiert sind die Ersetzungsstellen (E1, ADR-062 Nr. 13) und ausdrücklich übergebenes `NULL` (ADR-062 Nr. 14).
- **ACC-11:** beachtet (P-M4p-05, Z. 419–425; Z. 63 und 212–215).
- **ACC-12:** Der Plan sagt, was mit `NA` geschieht (Z. 168–173). Am Produkt geprüft (Prüflauf 1); das Ergebnis geht an den Betreiber (oben), festgehalten in ADR-062 Nr. 12.
- **ACC-13:** an den Betreiber; P-M4p-04 benennt den Punkt richtig.
- **ACC-14:** erledigt; der Plan übernimmt die Zahlen der Attrappe nicht als Nachweis.
- **P-M4p-01:** geprüft (Prüflauf 1).
  - Befund: Der Prompt ist `NA`, es entsteht keine Bedingung, und `msa_run()` reicht ihn weiter.
  - Die Bestandserhaltung bis zur Entscheidung des Betreibers ist angenommen (ADR-062 Nr. 12).
  - Für die Zusammensetzung aus Segmenten gilt: `paste0()` machte aus `NA` den Text „NA“. Die NA-Regel muss also vor dem Zusammensetzen greifen.
- **P-M4p-02:** angenommen (ADR-062 Nr. 14).
- **P-M4p-03:** ADR-062 Nr. 10; die Lücke von ANK-95 geht an den Betreiber.
- **P-M4p-04:** siehe E3 und ADR-062 Nr. 16.1.
- **P-M4p-05, P-M4p-06 und P-M4p-08:** angenommen.
- **P-M4p-07:** bestätigt (ADR-062 Nr. 15.4).
- **BACKLOG:** Die Tabelle (Z. 260–381) führt die 108 offenen Einträge.
  - Die Zuweisungen von docs/05 stehen in Dateien und Testplan: BL-142 Nr. 1 und 2, BL-146 Nr. 1, BL-155.
  - BL-143 bleibt bei M4b (ADR-061 Nr. 8).

## Einwände (Runde 1)

- [E1] (blocking) docs/05 §M4p Nr. 4.4 („Die Änderung betrifft nur Feldwerte, die selbst eine Zeichenfolge `{spalte}` enthalten: v0.2.0 ersetzte sie beim nächsten Feld, jetzt bleiben sie stehen.“); K-M4p-4; docs/01 §4 („geänderte Bedeutung eines Arguments“); ADR-061 Nr. 4; `R/design.R:16–17`; `PLAN.md` Z. 145–150, 160–166 — **Befund:** Der Plan ersetzt nur Platzhalter nach dem Muster aus §M4p Nr. 3.1 (Z. 161–163). v0.2.0 ersetzt jede Spalte von `items`, auch Spalten mit Namen außerhalb des Musters, und `?msa_design` sagt das zu. Nach dem Plan blieben solche Platzhalter ohne Meldung wörtlich stehen: eine zweite Verhaltensänderung neben Nr. 4.4, ohne ADR und Übergangsfrist, die keine Abnahmeprüfung fängt. — **Vorschlag:** ADR-062 Nr. 13: Ersetzungsstellen sind alle Vorkommen von `{` + Spaltenname + `}` für jeden Spaltennamen von `items`; das Muster aus Nr. 3.1 dient nur der Meldung unbekannter Platzhalter. Unit-Test nach ADR-062 Nr. 13.5; `PLAN.md` Z. 145–166 entsprechend anpassen. Einzelheiten:
  - **Plan:** „Jeder bekannte Platzhalter wird mit `as.character()` des Feldwerts eingesetzt; unbekannte bleiben literal“ (Z. 161–163).
  - **v0.2.0:** ersetzt jede Spalte von `items` (`R/utils.R:41–47`); die Hilfe sagt „`{item_id}` and any other column of `items` can be used as well“ (`R/design.R:16–17`).
  - **Prüflauf 1:** Mit den Spalten `Größe`, `gene symbol`, `1st`, `a-b`, `_x` und `Gewebe.ä` ersetzt v0.2.0 alle Felder. Nach dem Plan blieben sechs Zeichenfolgen wörtlich stehen, und die Prüfung auf unbekannte Platzhalter meldet nichts.
  - **Häufigkeit:** Solche Namen entstehen leicht, etwa mit `check.names = FALSE` oder beim Einlesen mit readr; `Größe` übersteht sogar `data.frame()` mit Vorgaben.
  - **Einordnung:** Es ist genau die Fehlerklasse, die M4p beseitigen soll. Die Abnahme fängt sie nicht, weil alle ihre Spaltennamen dem Muster folgen.
  - **Regel (ADR-062 Nr. 13):** Die Stellen werden in einem Durchgang von links nach rechts ohne Überlappung bestimmt und jede einmal ersetzt; eingesetzter Text wird nie erneut durchsucht.
  - **Umsetzung:** etwa über Kandidaten `\{([^{}]*)\}` mit exaktem Abgleich gegen die Spaltennamen oder über eine Alternation der wörtlichen Spaltennamen.
  - **Prüflauf 2:** Beide Wege ergeben auf allen 24.018 Abnahme-Prompts dieselben Werte wie `acc_m4p_render()` und bei Spaltennamen außerhalb des Musters dieselben wie v0.2.0.
  - `?msa_design` beschreibt die Regel.
- [E2] (minor) docs/05 §M4p Nr. 3.1 („Der Name beginnt mit einem Buchstaben und besteht aus Buchstaben, Ziffern, Punkt und Unterstrich.“); ACC-3 (Buchstabe = Kategorie L in Nr. 1.1 und 1.3); ACC-5; `PLAN.md` Z. 147 — **Befund:** Der Plan übernimmt das ASCII-Muster aus der Notiz zu ACC-5. Dieselbe Spec gebraucht „Buchstabe“ auch in Nr. 1.1 und 1.3, und ACC-3 legt es dort als Unicode-Kategorie L aus; mit ASCII bleibt ein Platzhalter wie `{Größe}` oder `{µg}` ohne passende Spalte ohne Meldung stehen (Prüflauf 2). — **Vorschlag:** ADR-062 Nr. 4.2: Muster `\{\p{L}[\p{L}0-9._]*\}` mit `perl = TRUE` auf UTF-8-Text; Unit-Test und Hilfe wie unten. Einzelheiten:
  - Die Notiz zu ACC-5 stammt vom Reviewer und wird hier berichtigt.
  - Auf allen 14.009 Abnahmevorlagen sind die gemeldeten Namen gleich (Prüflauf 2); die Abnahme bleibt unverändert.
  - Unit-Test mit `{Größe}`, `{Gewebe.ä}` und `{µg}`: gemeldet ohne passende Spalte, ersetzt mit passender Spalte.
  - `?msa_design` nennt die Regel.
- [E3] (minor) Gate mutgate (`gates.d/86-mutgate.sh`; `config.env:228–230`, `:241–242`, `:267`); ADR-061 Nr. 12; docs/05 „Dateien“; `PLAN.md` Z. 44–47, 411–418 — **Befund:** P-M4p-04 nennt das Risiko, aber der Testplan zielt nur auf das neue Verhalten. `R/design.R` und `R/utils.R` werden zum ersten Mal ganz mutiert und erreichen ohne Abnahmetests 48,4 % bzw. 61,8 %, mit 78 Überlebenden in unverändertem Code (Prüflauf 3); die meisten davon trifft auch die Abnahme nicht (Druckmethoden, Meldungen, `call.`). Hochgerechnet liegt der Gesamtwert bei rund 85 %, für Lücken im neuen Code bleibt also wenig Spielraum. — **Vorschlag:** Unit-Tests unter `tests/testthat/`, mit Namen außerhalb von `MUT_TEST_EXCLUDE` und Laufzeiten im Bereich von Sekunden, nach Überlebenden geordnet:
  1. **`summary.msa_design()` und `print.msa_design()`** (29):
     - Die ganze Ausgabe von `capture.output()` wird gegen Zeilen geprüft, die aus dem Objekt gebildet sind: Kopfzeile, Zahl der Items, Prompt-Varianten und Modelle samt mit „, “ verbundenen Namen, Replikate, Blöcke, geplante Aufrufe.
     - `print()` mit Überschrift und den ersten `n` Zeilen, für die Vorgabe 6 und ein anderes `n`.
     - Prompts mit 39, 40 und 41 Zeichen: gekürzt wird auf 40 Zeichen plus „...“, erst über 40.
     - Ohne Zeilennamen; die Rückgabe ist unsichtbar.
  2. **Eingabeprüfung von `msa_design()`** (9):
     - `reps` und `blocks` je mit 0, 0,5 und `"2"`; Meldung genau (`expect_error(…, fixed = TRUE)`), `conditionCall()` gleich `NULL`.
     - `reps = 1` und `blocks = 1` sind gültig.
     - Ungültige `models` ergeben genau die Meldung „`model` must be a non-empty character vector.“ (Präfix aus `design.R:48`).
  3. **`as_items()`** (13):
     - Ein unbenannter Zeichenvektor ergibt `I001`, `I002`, …; ein teilweise benannter Vektor füllt leere Namen an ihrer Position; ein `data.frame` ohne `item_id` ebenso.
     - Die Schlüsselspalten sind vom Typ `character` (`identical()` mit erwarteten Vektoren).
     - Die Meldungen bei ungültigem `items`, fehlender Spalte `text` und doppelter Kennung sind genau, `conditionCall()` ist `NULL`.
  4. **`as_named()`** (6) und **`stop_if_missing_cols()`** (3): Meldungen genau samt Argumentnamen; zwei fehlende Spalten mit „, “; die Vorgabe `what`; unsichtbare Rückgabe `TRUE`.
  5. **`hash_text()`** (3): `hash_text(c("a", "b"))` gleicht einem unabhängig gerechneten MD5 der Bytes „a\nb\n“ und unterscheidet sich von `hash_text("ab")`.
  6. **`order = "random"`** (1): Mit festem Seed ergibt sich eine andere Reihenfolge als mit `"fixed"`, gleich einer unabhängigen Ziehung mit `sample.int()` unter demselben Seed.
  7. **Seed-Behandlung** (6): wird nach BL-155 ersetzt. `test-boot-rng.R` (Z. 60) deckt Zustand, Abwesenheit und Fehler nach der Randomisierung ab.
  8. **Neuer Code:** dieselbe Strenge für die neuen Prüfungen. Jede Teilbedingung von `n_baseline` und der Regelprüfung einzeln, jede Meldung genau, die Grenzen 1 und 2, alle drei Stufen jedes Parsers.
  9. **Äquivalenzkandidaten.** Eine Freigabe ist nicht zugesagt; ein Antrag geht nur einzeln mit Beweis in `MUT-EQUIV.json`. Kandidaten:
     - `drop = FALSE` in `design.R:74` (Items haben stets mindestens zwei Spalten);
     - `substr(prefix, 0, 1)` in `utils.R:80`;
     - `add = TRUE` beim einzigen `on.exit()`;
     - `useBytes` nach `enc2utf8()`, nur in einer UTF-8-Locale;
     - `"_PACKAGE"`.
  10. Kein Score über den Code: keine Umbauten oder Ausschlüsse (wie ADR-051 Nr. 10.4).

## Prüfung nach Gesichtspunkten

- **Spec-Treue:**
  - **K-M4p-1** (Z. 96–123):
    - drei Stufen, `"first"` ist der alte Algorithmus;
    - der strenge Weg arbeitet auf maximalen Ausdrücken;
    - Warnung nur bei Ungleichheit, die Fabrik bleibt still;
    - der bisherige Eingangspfad für `NULL`, `NA` und Vektoren erfüllt Nr. 1.10 (Prüflauf 1).
  - **K-M4p-2** (Z. 125–141):
    - `missing()` in der Fabrik, Werte des Teilstring-Modus, Warnung bei Ungleichheit;
    - Übergabe zählt auch über Position und `do.call()`;
    - der Längenpfad bleibt wie in v0.2.0 (Prüflauf 1).
  - **K-M4p-3** (Z. 143–158): Geprüft werden die ursprünglichen Vorlagen nach der Umwandlung. Eine Warnung je Aufruf, der Fehler kommt vor der Planerzeugung, `keep` ist still. Zum Muster siehe E2.
  - **K-M4p-4** (Z. 160–166): Einmal-Ersetzung über Positionen, kein erneutes Durchsuchen, `as.character()`, die Spaltenfolge ohne Einfluss. Zu den Ersetzungsstellen siehe E1.
  - **K-M4p-5** (Z. 175–189):
    - der Zustand wird vor dem ersten RNG-Eingriff gesichert, `on.exit()` sofort registriert;
    - `lme4::bootMer()` wird weiter qualifiziert aufgerufen, was die Fehlerprobe voraussetzt (ACC-7);
    - es wird nicht zusätzlich gezogen;
    - `msa_design()` nutzt dieselben Helfer (BL-155).
  - **K-M4p-6** (Z. 191–208): Regelnamen exakt, keine Normalisierung der Liste, `n_baseline` nur im Schätzpfad, Grenzen 2 und 1, die Prüfung kommt vor `seq_len()`.
  - **K-M4p-7** (Z. 210–225, 67):
    - die Warnung kommt nach der Prüfung von Eingaben, Abhängigkeiten und Vorlage (Nr. 7.4; QA-M3c-FUZZ-1 bleibt grün);
    - das Ziel liegt unter `tempdir()`, zurückgegeben wird der tatsächliche Pfad;
    - die Vignette wird nachgeführt, einschließlich des Chunks mit `eval = FALSE`.
  - **Dokumentation** nach docs/05 (Hilfen, Vignette, NEWS) ist eingeplant (Z. 51–68).
- **Architektur:**
  - Geändert werden nur die sechs Dateien unter `R/` aus docs/05, „Dateien“. Die Regel aus AGENTS.md, neue Logik in neue Dateien zu legen, tritt hinter diese Festlegung der Spec zurück (Z. 44–47).
  - Die Helfer aus `R/backends.R` werden aufgerufen, nicht geändert.
  - Keine neuen Exporte, Importe oder Suggests (Z. 71–77).
- **Verträge:**
  - Neue letzte Argumente mit Vorgabe (`ambiguous`, `placeholders`) sind ohne ADR zulässig. Die Vorgabewechsel in 0.4.0 und die Vorgabe `NULL` stehen in ADR-061.
  - ANK-02 ist für `output_file` geändert (ADR-062 Nr. 10.1); alle übrigen Signaturen bleiben (K-M0-7 prüft die Obermenge).
  - Eine Bedeutungsänderung ohne ADR: E1.
- **Vollständigkeit:** Dateien, Testplan und Backlog decken alle sieben Kriterien und die Dokumentationsaufträge. Es fehlen die Ersetzungsstellen außerhalb des Musters (E1) und Unit-Tests für die unveränderten Teile der ganz mutierten Dateien (E3).
- **Risiken:**
  - P-M4p-01 bis P-M4p-08 treffen die Klassen.
  - Hinzu kommen die stille Änderung bei Spaltennamen (E1), das Plattformverhalten des Unicode-Musters (PCRE auf UTF-8, P-M4p-06) und der Mutationsgrad von `R/design.R` und `R/utils.R` (E3).
  - LESSONS: Der Plan prüft ganze Fehlerklassen, etwa Längen- und RNG-Fehlerpfade (Z. 31–33).
- **Gate-Abdeckung:**

  | Kriterium | Prüfweg | Gates |
  | --- | --- | --- |
  | K-M4p-1 | `tests/acceptance/test-m4p-1-parse-number.R` (ANK-95, ANK-TOL.parser_cases) | tests; mutgate je Mutant |
  | K-M4p-2 | `tests/acceptance/test-m4p-2-parse-choice.R` (ANK-69) | tests; mutgate je Mutant |
  | K-M4p-3 | `tests/acceptance/test-m4p-3-placeholders.R` | tests; mutgate je Mutant |
  | K-M4p-4 | `tests/acceptance/test-m4p-4-single-substitution.R` | tests; mutgate je Mutant |
  | K-M4p-5 | `tests/acceptance/test-m4p-5-boot-stream.R` (ANK-TOL.engine_boot) | tests; mutgate je Mutant |
  | K-M4p-6 | `tests/acceptance/test-m4p-6-control-chart-input.R` | tests; mutgate je Mutant |
  | K-M4p-7 | `tests/acceptance/test-m4p-7-report-output-file.R`; K-M0-7 `test-m0-api-snapshot.R` (ANK-02) | tests; mutgate je Mutant |
  | alle | Kriteriums-IDs in `tests/acceptance` | trace |
  | Bestand | M0- bis M3d-Abnahme, QA- und Unit-Tests | tests; mutgate (ohne `MUT_TEST_EXCLUDE`) |
  | Anker | ANK-02 geändert, ANK-35 und ANK-95 neu, vor `plan/M4p`; ADR-062 | golden-adr (nicht berührt) |
  | Pfade | sechs Dateien unter `R/`, `man/`, `tests/testthat/`, `vignettes/llmsa.Rmd`, `NEWS.md`, `PROGRESS.md`, Handoff | territory |
  | Abhängigkeiten | keine neuen Imports oder Suggests | deps |
  | Stil | neuer Code und Tests | lint |

## Hinweise für BUILD

- **Vertrag:** `PLAN.md` (nach Runde 2) und ADR-062; bei Abweichung gilt das ADR. Das Code-Review prüft gegen Nr. 1 bis 14.
- **Ersetzung (E1, ADR-062 Nr. 12 und 13):**
  - Die NA-Regel greift vor dem Zusammensetzen, sonst macht `paste0()` den Text „NA“.
  - Positionen konsequent in Zeichen oder konsequent in Bytes (`useBytes`).
  - `enc2utf8()` vor dem Abgleich.
- **Muster (E2):** `perl = TRUE` auf UTF-8-Text; ein Unit-Test mit `{Größe}`, `{Gewebe.ä}` und `{µg}`.
- **Unit-Tests** nach E3, vor dem ersten Gate-Lauf; sie laufen je Mutant.
- **Prüfumfang** laut Testplan (Z. 496–536), mit `REPO_ROOT`, `NOT_CRAN=true` und `options(testthat.progress.max_fails = Inf)`. Git verwendende Abnahmewege bleiben beim Orchestrator (P-M4p-08).
