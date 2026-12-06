# ADR-062 — Auslegungen des Reviewers zu M4p: Prüfformen K-M4p-1 bis K-M4p-7 (ACC-2 bis ACC-10), Änderung von ANK-02, Anker ANK-35 und ANK-95, Festlegungen zum Plan

## Status

Angenommen (Reviewer, `30-plan-review` M4p, Runde 1, 06.12.2026); berichtigt und ergänzt in Runde 2 (06.12.2026): Nr. 13.4 berichtigt, Nr. 12.3 neu. Bindet nach dem Ende der Planrunden (AGENTS.md, Handoff-Disziplin; docs/01 §1).

- Nr. 1 bis 9 halten die Auslegungen fest, die `orchestrator/handoff/M4p/CRITERIA.json` unter `open` als ACC-2 bis ACC-10 führt. ADR-062 Nr. 4.2 weicht in einem Punkt von der Notiz zu ACC-5 ab (Buchstaben in Platzhalternamen, E2). ACC-1 kündigt dieses ADR an, weil `10-acceptance` `docs/decisions/` nicht schreiben darf (`orchestrate.sh`, `path_allowed`).
- Nr. 10 hält die Anker fest (ACC-1). Es ist das ADR zur Änderung von ANK-02, das docs/05 §M4p Nr. 7.2 und ADR-061 Nr. 7 verlangen.
- Nr. 11 hält die Hinweise ACC-11 und ACC-13 fest, Nr. 12 den Prüfauftrag aus BL-153, ACC-12 und P-M4p-01.
- Nr. 13 und 14 präzisieren den Plan. Die Befunde in `orchestrator/handoff/M4p/PLAN-REVIEW.md` (Runde 1) verweisen hierher: E1 auf Nr. 13, E2 auf ADR-062 Nr. 4.2, E3 auf Nr. 16.1. Nr. 14 nimmt den Vorschlag P-M4p-02 an. Wo `PLAN.md` und dieses ADR abweichen, gilt das ADR.
- Runde 2: Die Befunde in `PLAN-REVIEW.md` (Runde 2) verweisen hierher: E4 auf Nr. 13.4 (berichtigt), E5 auf Nr. 12.3 (neu). Die übrigen Nummern sind unverändert.
- Nr. 15 nimmt P-M4p-03 bis P-M4p-08 zur Kenntnis. Nr. 16 enthält Hinweise, keine neuen Regeln.
- Kein Abnahmetest ändert sich durch dieses ADR. Einzelheiten der Prüfreihen stehen im Feld `note` des jeweiligen ACC-Eintrags; weicht ein Eintrag von diesem ADR ab, gilt dieses ADR.
- Schreibweise: „Nr. x.y“ hinter einem Kriterium oder mit „§M4p“ meint die Liste in docs/05 §M4p; Verweise auf Punkte dieses ADR heißen „ADR-062 Nr.“, ausgenommen die Nummern 10 bis 16, die in docs/05 §M4p nicht vorkommen.

## Kontext

- **Die Spec schweigt** (docs/05 §M4p) zu folgenden Punkten:
  - zur Form des benannten Fehlers, zu „gleichen Inhalts“ und zum Vergleich, wo v0.2.0 mit einem Fehler endet (K-M4p-3, K-M4p-6, Nr. 1.10 und 2.5);
  - K-M4p-1: zu Zeichenklassen, zur Erzeugung der Klassen nach Nr. 1.8 und zur Prüfung des Wortlauts;
  - K-M4p-2: zur Zuordnung von Aliassatz und Modus und zu den Texten der festen Fälle;
  - K-M4p-3: zum Zeichenvorrat der Namen, zu den Spalten bei Items als Zeichenvektor und zur Form der Paarung von Name und Kennung;
  - K-M4p-4: zu Gruppen, Spaltentypen, Zeichenvorrat und Zahl der Vorlagen mit Klammern in Feldwerten, und dazu, ob Spalten mit Namen außerhalb der Grammatik aus Nr. 3.1 weiter ersetzt werden;
  - K-M4p-3 und K-M4p-4: zu einer fehlenden Vorlage (`NA_character_` in `prompts`); und §M4p Nr. 4.4 nennt als Änderung nur Feldwerte, die selbst `{spalte}` enthalten, nicht Vorlagen, in denen eine Ersetzungsstelle in weiteren Klammern steht (Runde 2);
  - K-M4p-5: zu Zustand und Art des Zufallsstroms, zur Zahl der Wiederholungen, zur Form des Fehlers in Nr. 5.1 und zum Maßstab von „identisch“ gegenüber dem direkten Aufruf;
  - K-M4p-6: zu „jede andere Eingabe“, zu `rules = NULL`, zu nicht numerischem `n_baseline` und zur Prüfbarkeit der Namen;
  - K-M4p-7: zur Form der Nennung des Ablageorts, zu Format und Arbeitsverzeichnis, zur Prüfung von Nr. 7.3 und zu ausdrücklich übergebenem `NULL`.
- **Gemessen in dieser Phase.** Rahmen: PLAN-REVIEW M4p r1, R 4.6.1, Locale UTF-8. Der Produktcode im Arbeitsbaum ist v0.2.0; die SHA-256 der fünf Dateien aus ANK-35 sind geprüft. Skripte lagen unter `orchestrator/handoff/M4p/.probe-*`, Paketkopien unter `/tmp`; beide sind danach gelöscht. Am Produkt hat sich nichts geändert.
  - **Spaltennamen außerhalb der Grammatik.** `data.frame()` behält den Namen `Größe`; dazu kamen die Spalten `gene symbol`, `1st`, `a-b`, `_x` und `Gewebe.ä`. Vorlage: „S={Größe} G={gene symbol} F={1st} H={a-b} U={_x} W={Gewebe.ä} T={text}“.
    - v0.2.0 ersetzt alle sieben Felder: „S=12 mm G=PAH F=x1 H=ab1 U=u1 W=liver T=t1“.
    - Eine Ersetzung nur nach dem Muster `\{[A-Za-z][A-Za-z0-9._]*\}` (Mini-Referenz `acc_m4p_render()`) ergibt „S={Größe} G={gene symbol} F={1st} H={a-b} U={_x} W={Gewebe.ä} T=t1“.
    - Die Prüfung auf unbekannte Platzhalter nach demselben Muster meldet nichts.
  - **Fehlende Feldwerte (BL-153).** Items mit `NA` in Zeichen-, Zahl-, Logik- und Faktorspalten, drei Vorlagen:
    - Jeder Prompt, dessen Vorlage ein Feld mit `NA` nutzt, ist `NA_character_`.
    - `NA` in ungenutzten Feldern wirkt nicht. Es entsteht keine Bedingung.
    - `msa_run()` reicht einen solchen Prompt ohne Meldung an das Backend weiter. Mit einer Echo-Attrappe lautet die Antwort „got: NA“.
  - `gsub(fixed = TRUE)` setzt Backslash, `$1`, `\1` und doppelte Backslashes wörtlich ein.
  - **Eingaben der Länge ungleich eins.**
    - `parse_choice()` gibt in beiden Modi für `NULL`, `character()`, `NA`, `NA_character_`, `5` und `TRUE` den Wert `NA`.
    - Bei Länge 2 endet der Teilstring-Modus mit „'length = 2' in coercion to 'logical(1)'“, der Wortmodus gibt `NA`.
    - `parse_number()` gibt `NA` für leere und fehlende Eingaben und endet bei Länge 2 mit derselben Meldung.
  - `msa_report(output_file = NULL)` endete in v0.2.0 mit einem Fehler (`basename(NULL)`: „a character vector argument expected“).
  - **Mutationsschätzung** für `R/design.R` und `R/utils.R`; beide Dateien hat noch kein Mutationslauf erfasst. Rahmen: Inhalt v0.2.0, die neun Mutatorfamilien von `orchestrator/lib/r-mutation.R`, nur `tests/testthat` ohne `m1d-` (also ohne Abnahme-, E2E- und Fuzz-Tests), 14 Worker, 25 min.

    | Datei | Mutanten | entdeckt | überlebt | Score |
    | --- | ---: | ---: | ---: | ---: |
    | `R/design.R` | 95 | 46 | 49 | 48,4 % |
    | `R/utils.R` | 76 | 47 | 29 | 61,8 % |

    Letzte Gate-Läufe der übrigen vier Dateien (entdeckt/überlebt): `R/grr.R` 239/6 und `R/parse.R` 119/24 (M3d), `R/spc.R` 200/7 und `R/report.R` 82/11 (M3c).
- **Gemessen in Runde 2** (PLAN-REVIEW M4p r2, gleicher Rahmen; Produkt weiter gleich ANK-35, Skript unter `orchestrator/handoff/M4p/.probe-*`, danach gelöscht).
  - **Verschachtelte Klammern.** Items mit `gene` = „x“ und einer späteren Spalte `x` = „boom“, Vorlage „{{gene}}“: v0.2.0 ergibt „boom“, die Einmal-Ersetzung nach Nr. 13.1 „{x}“ (ebenso `acc_m4p_render()`). Steht `x` vor `gene`, ergibt auch v0.2.0 „{x}“. Vorlage „Classify {{text}}.“ mit `text` = „reference“ und einer Spalte `reference` = „Pathogenic“: v0.2.0 ergibt „Classify Pathogenic.“, Nr. 13.1 „Classify {reference}.“.
  - **Zufallsfälle** (20.000, Seed 20261206; Spaltennamen auch außerhalb der Grammatik, mit Metazeichen regulärer Ausdrücke und Nicht-ASCII-Buchstaben; Vorlagen mit einzelnen, leeren, verschachtelten und JSON-Klammern; 5 % fehlende Feldwerte). Ein Nachbau des Wegs aus `PLAN.md` (Kandidaten `\{([^{}]*)\}`, exakter Namensabgleich) gleicht einer zeichenweisen Umsetzung von Nr. 13.1 in allen Fällen, auch in den 1.174 Fällen mit Prompt `NA`. Ohne Klammern in Feldwerten und Spaltennamen: 6.868 Fälle ohne Ersetzungsstelle in weiteren Klammern, alle gleich v0.2.0; 7.083 Fälle mit einer solchen Stelle, davon 100 verschieden von v0.2.0.
  - **Fehlende Vorlage.** `msa_design()` aus v0.2.0 mit `prompts = c(p = NA_character_, q = "{text}")` gibt für p den Prompt `NA`, ohne Bedingung. `gregexpr()` liefert für `NA` den Wert `NA`; ein Vergleich `m[1] == -1L` in `if ()` endet mit „missing value where TRUE/FALSE needed“.

## Entscheidung

1. **(ACC-2) Benannter Fehler und Vergleich mit v0.2.0.**
   1. Ein benannter Fehler ist eine Bedingung der Klasse `error` (`stop()`, `rlang::abort()` oder eine Unterklasse), deren Meldung jeden verlangten Namen als Zeichenkette enthält (`grepl(fixed = TRUE)`). Klasse und übriger Wortlaut sind frei; die Sprache ist Englisch.
   2. „Gleichen Inhalts“ (K-M4p-3) heißt: Die Fehlermeldung besteht dieselben Inhaltsprüfungen wie die Warnung der Stufe `"warn"` (ADR-062 Nr. 4.4). Die Ankündigung des Vorgabewechsels verlangt der Test nur in der Warnung.
   3. Endet v0.2.0 mit einem Fehler, ist „wie v0.2.0“ erfüllt, wenn der Aufruf ebenfalls mit einem Fehler endet; die Meldung wird nicht verglichen. Das betrifft Länge 2 bei `parse_number()` und `parse_choice()` und unbrauchbare Eingaben bei `msa_control_chart()`. Sonst gilt `identical()`.
   4. Nr. 1.10 und 2.5: Für `NULL`, `character()`, Länge 2 (auch mit `NA`), `NA_character_` und `NA` gilt in jeder Stufe und Variante der Wert oder Fehler von v0.2.0, ohne Warnung. So verhält sich v0.2.0 (Kontext).
2. **(ACC-3) Prüfform K-M4p-1.**
   1. **Zeichenklassen.** Buchstabe ist jedes Zeichen der Unicode-Kategorie L (`\p{L}`), Ziffer ist 0 bis 9, Leerzeichen in Nr. 1.4 ist nur U+0020. Ein Exponent trägt die Vorzeichen `-`, `+` und U+2212 wie der Zahlausdruck. Das Produkt folgt diesen Klassen auch für Formen, die keine Testeingabe enthält: U+2212 im Exponenten, Tabulator oder Zeilenumbruch zwischen Vergleichszeichen und Zahl, Nicht-ASCII-Buchstaben vor Ziffern oder Vorzeichen.
   2. **Eingaben.** 10.000 Eingaben, Seed 20261024 (ANK-TOL.parser_cases). Je zur Hälfte stammen sie aus der Prüfform ADR-053 Nr. 2 und aus einer der sieben Klassen aus Nr. 1.5, in den Formen der Notiz zu ACC-3. Jede Klasse und jede Form kommt mit beiden Dezimalzeichen vor.
   3. **Erwartung.**
      - `"first"`: `parse_number()` aus v0.2.0 (ANK-35).
      - `"na"`: die Mini-Referenz `acc_m4p_na()`.
      - `"warn"` und die Vorgabe: der Wert von `"first"`. Genau eine Warnung je Parseraufruf, in dem `"first"` und `"na"` nicht identisch sind; sonst keine Bedingung.
      - Nie eine `message()`. Die Fabrik meldet in keiner Stufe etwas.
   4. **Wortlaut der drei Übergangswarnungen** (Nr. 1.6, 2.3, 3.3): der Argumentname, der kommende Wert in Anführungszeichen (bei `whole_word` das Wort TRUE), das Wort „default“ und ein Hinweis auf eine spätere Version.
   5. **Nr. 1.7:** Auf den Eingaben von K-M3d-2 liefern alle drei Stufen den erwarteten Wert, ohne Warnung.
3. **(ACC-4) Prüfform K-M4p-2.**
   1. **Erzeugte Eingaben:** die 10.000 Eingaben von K-M3d-2 (`acc_m3d_choice_case()`, Seed 20261024), jede mit dem Aliassatz ihres Modus.
   2. **Erwartung aus beiden Modi von v0.2.0:**
      - ohne `whole_word`: der Wert des Teilstring-Modus und genau eine Warnung, wo der Wortmodus abweicht (`identical()`);
      - mit `whole_word = FALSE` oder `TRUE`: der Wert dieses Modus, ohne Bedingung.
   3. **Feste Fälle** (Nr. 2.2 und 2.4) wie in ACC-4; die Erwartung kommt aus `acc_m2_parse_v010()` und `acc_m2_parse_ww()`. „not pathogenic“ ergibt in beiden Modi Pathogenic.
   4. Als übergeben gilt `whole_word` über die Position, den Namen und `do.call()`. Die Signatur bleibt wie in v0.2.0.
4. **(ACC-5, E2) Prüfform K-M4p-3.**
   1. Spalten von `items` sind die Spalten nach der Umwandlung durch `msa_design()`; ein Zeichenvektor ergibt `item_id` und `text`. Groß- und Kleinschreibung zählt.
   2. **Buchstaben im Namen** (§M4p Nr. 3.1) sind wie in ADR-062 Nr. 2.1 alle Zeichen der Unicode-Kategorie L, Ziffern sind 0 bis 9. Das Muster ist `\{\p{L}[\p{L}0-9._]*\}`, angewandt mit PCRE auf UTF-8.
      - Das weicht von der Notiz zu ACC-5 ab (dort nur A bis Z und a bis z).
      - Grund: §M4p verwendet „Buchstabe“ in Nr. 1.1, 1.3 und 3.1, und ACC-3 legt das Wort als Kategorie L aus. Mit ASCII bliebe ein Platzhalter wie `{Größe}` ohne passende Spalte ohne Meldung stehen, gegen das Ziel von M4p (docs/05, „Ergebnis in einem Satz“).
      - Die Abnahmetests prüfen nur ASCII-Namen; sie gelten unverändert.
   3. **Kein Platzhalter** sind `{}`, `{1abc}`, `{_x}`, `{a-b}`, `{ text}`, `{text }`, `{.x}` und JSON-Objekte. In `{{text}}` ist `{text}` ein Platzhalter.
   4. **Meldung:** jeder unbekannte Name, jede betroffene Prompt-Kennung und die Wörter `placeholders` und `keep`; die Form der Paarung ist frei.
   5. **Stufen:**
      - `"warn"`: genau eine Warnung je Aufruf von `msa_design()`, keine `message()`.
      - `"error"`: ein Fehler, ohne vorherige Warnung oder Meldung und ohne Plan.
      - `"keep"`: keine Bedingung, Plan gleich dem von `"warn"`.
      - Ohne unbekannten Platzhalter entsteht in keiner Stufe eine Bedingung.
      - Feste Eingaben wie in ACC-5.
5. **(ACC-6) Prüfform K-M4p-4.**
   1. **10.000 Vorlagen** (ANK-TOL.parser_cases, Seed 20261024) in Gruppen zu 100, je Gruppe eine Item-Tabelle; Spaltentypen, Zeichenvorrat und Aufruf wie in ACC-6. Text und Feldwerte enthalten keine geschweiften Klammern.
   2. **Erwartung:** keine Bedingung, Schlüsselspalten wie v0.2.0, jeder Prompt bytegleich (UTF-8) mit `msa_design()` und `render_prompt()` aus v0.2.0. Der Ersatztext ist `as.character()` des Feldwerts.
   3. **Feldwerte mit `{spalte}`** (Nr. 4.4): 2.000 Vorlagen gegen die Mini-Referenz `acc_m4p_render()`, mit mindestens einer Abweichung von v0.2.0; dazu der feste Fall in zwei Spaltenfolgen.
   4. **Feste Vorlage** (Nr. 4.2): die json-Vorlage aus ANK-69, bytegleich mit v0.2.0, ohne Bedingung.
   5. Alle erzeugten Spaltennamen folgen der Grammatik; für andere Spaltennamen gilt Nr. 13. Fehlende Feldwerte kommen nicht vor (Nr. 12).
6. **(ACC-7) Prüfform K-M4p-5, Zufallsstrom.**
   1. **Strom des Aufrufers:**
      - Mersenne-Twister mit `sample.kind = "Rejection"` und `normal.kind = "Inversion"`, `set.seed(4501)` bzw. `set.seed(4502)`, danach drei Ziehungen;
      - ohne Strom: `.Random.seed` entfernt;
      - zusätzlich L'Ecuyer-CMRG mit `set.seed(4503)`.
   2. Fits und Seeds aus K-M1c-1, `nsim = 3`.
   3. **Fehlerfall (Nr. 5.1):** `lme4::bootMer` wird im Namensraum von lme4 ersetzt; die Ersetzung zieht nach `set.seed(seed)` einmal und endet mit einem Fehler. `msa_boot()` endet dann mit einem Fehler und hat den Zustand oder seine Abwesenheit wiederhergestellt. Das setzt voraus, dass `msa_boot()` weiter qualifiziert `lme4::bootMer()` aufruft (`R/grr.R:205`).
   4. **`seed = NULL`:** Der Strom steht danach wie nach v0.2.0.
   5. **`msa_design()` (Nr. 5.3):** mit `order = "random"` und `seed = 77` sind Zustand und Abwesenheit wiederhergestellt, der Plan ist wie in v0.2.0, und es entsteht keine Warnung.
7. **(ACC-8) Prüfform K-M4p-6.**
   1. **Unbekannte Regeln.** Unbekannte Einträge, deren Name sich in einer Meldung erkennen lässt, nennt die Meldung. Bei anderen Einträgen (Leerzeichen am Ende, `""`, `NA`) genügt ein Fehler.
   2. `rules = NULL` verhält sich wie in v0.2.0.
   3. **Ungültiges `n_baseline`** gibt einen Fehler, der `n_baseline` nennt. Ungültig ist ein Wert, der nicht numerisch, komplex, von Länge ungleich eins, nicht endlich oder nicht ganzzahlig ist oder unter der Grenze liegt. Geprüft wird nur, wenn `center` oder `sd` geschätzt wird.
   4. **„Jede andere Eingabe“:** feste Fälle und 1.000 zufällige Eingaben (Seed 20261024) wie in ACC-8. Endet v0.2.0 mit einem Fehler, wird ein Fehler erwartet (ADR-062 Nr. 1.3), sonst `identical()`.
8. **(ACC-9) Maßstab gegenüber dem direkten Aufruf.**
   1. Mit v0.2.0 wird bitgleich verglichen (`identical()`).
   2. „Identisch mit einem direkten Aufruf von `lme4::bootMer()`“ wird wie in K-M1c-1 geprüft: Mini-Referenz-FUN `acc_m1c_reference_fun()`, derselbe Fit, dieselben `nsim` und Seed, `type = "parametric"`. Die Wiederholungen liegen innerhalb der relativen Toleranz ANK-TOL.engine_boot, ndc ist gleich, die Intervallgrenzen wie in K-M1c-1.
   3. Grund: Es sind zwei Rechenwege derselben Statistiken, und K-M1c-1 verlangt zwischen ihnen keine Bitgleichheit.
9. **(ACC-10) Prüfform K-M4p-7.**
   1. **Ablageort.** Die Warnung nennt ihn, wenn sie eines davon enthält: den zurückgegebenen Pfad oder sein Verzeichnis (wie zurückgegeben oder normalisiert, `/` als Trenner), `tempdir()` oder die Wörter „tempdir“ bzw. „temporary directory“.
   2. **Ohne `output_file`:** mit dem Vorgabeformat in einem neuen leeren Arbeitsverzeichnis unter `tempdir()`.
   3. **Mit `output_file`:** absolut und relativ, im Format `md_document`.
   4. **Nr. 7.4:** Die fünf Fehlaufrufe aus ACC-10 enden je mit einem Fehler, ohne Warnung und ohne Datei.
   5. **Nr. 7.3 wird statisch geprüft:** Jeder Aufruf von `msa_report()` in den R-Chunks von `vignettes/llmsa.Rmd` trägt `output_file = tempfile(fileext = ".html")`, auch in Chunks mit `eval = FALSE`.
   6. Die Vorgabe `NULL` wird gegen ANK-02 geprüft.
10. **(ACC-1) Anker.**
    1. **ANK-02 geändert** (ACCEPTANCE M4p, 05.12.2026).
       - Eintrag `functions.msa_report`, Argument `output_file`: Vorgabe `"validation_report.html"` → `NULL`.
       - Die Datei trägt die Änderung im Feld `changes`: Datum, Meilenstein, vorher, nachher und Grundlage (ADR-061 Nr. 7; docs/05 K-M4p-7 und §M4p Nr. 7.2; docs/01 §4).
       - Dieses ADR ist das dort verlangte ADR im selben Meilenstein.
       - Die geänderte Vorgabe hat nach docs/01 §4 eine Übergangsfrist: die Warnung in 0.3.x, wenn das Argument fehlt (ADR-061 Nr. 7).
       - Bis der Builder die Vorgabe ändert, ist K-M0-7 rot (`tests/acceptance/test-m0-api-snapshot.R`).
    2. **ANK-35 neu:** Vergleichsstand v0.2.0, Tag-Objekt `5dfd487d6c91535c68d799e1eb3c1043a0013323`, Commit `75ee3f4cd1d8eece2b6f10c01c53d872ecc2c169`.

       | Datei | SHA-256 | Byte | Git-Blob |
       | --- | --- | ---: | --- |
       | `R/parse.R` | `e9f2c0b6cea8ede3c6bb1216e1a7a85a5191e0d64e0ef0c0fc3956bd724f1c34` | 6411 | `dae311c4b9ebf07aee284b50c3e1c27209c75689` |
       | `R/utils.R` | `3352d76837ddcfd3a11fe5123ae95c68421639f8e770efd35eb2c46097cacfe2` | 2809 | `d7a6994d5b72072b2d0d76b21cacf58dc53e5979` |
       | `R/design.R` | `f7685ba99e5816ae31f2229886556da2fb50caba1eb890e65f8129a0055435ed` | 5275 | `c6a4d0c98b2dad7436c37b34e3b7e1b5f1577048` |
       | `R/grr.R` | `03c065deee938726f83b3c1d23bed3a082b7c0dc6857cabdc5d0e10f1c414409` | 12821 | `22676212726a69d3c55e00b8f55149fb637527a2` |
       | `R/spc.R` | `c783a8f8377bf091adb8e684902875d2c0a10119ff32662637e3bc989dd25268` | 6333 | `15ddb3fa6cb4ebe9300eea798c508b8afe060b6b` |

       `R/report.R` fehlt, weil K-M4p-7 nicht mit v0.2.0 vergleicht. In dieser Phase stimmen die fünf Dateien im Arbeitsbaum mit diesen SHA-256 überein (Kontext).
    3. **ANK-95 neu:** 59 Fälle für K-M4p-1.
       - **Felder:** Text, Dezimalzeichen (48 Punkt, 11 Komma), Klasse, Wert von v0.2.0 und Wert der Stufe `"na"`.
       - **Klassen:** Tausendertrennzeichen 6, Vergleichszeichen 8, Bereiche 5, ± 3, mehrere Zahlen 5, Zehnerpotenzen in Textform 4, nur klebende Ziffern 4, gültig 19, ungültiger Zahlausdruck 3, ohne Ziffer 2.
       - **Herkunft der Fälle:** 1 bis 13 sind die Tabelle der Betreiberunterlage vom 03.12.2026, 14 bis 40 die übrigen Texte ihres Skripts zu vierzig Fällen, 41 bis 59 ergänzt der Reviewer.
       - **Herkunft der Werte:** v0.2.0 aus einem Lauf des Parsers aus dem Tag; `"na"` von Hand nach Nr. 1.1 bis 1.5 hergeleitet und mit `acc_m4p_na()` nachgerechnet.
       - **Lücke:** Das Skript der Unterlage ist gelesen, nicht ausgeführt. Eine Nachrechnung außerhalb von R gibt es nur für die 13 Tabellenfälle (P-M4p-03).
    4. **Unverändert genutzt:** ANK-TOL.parser_cases (10.000 Eingaben, Seed 20261024), ANK-TOL.engine_boot, ANK-69.
    5. Die Anker liegen vor `plan/M4p`; das Gate golden-adr ist nicht berührt. BUILD ändert keinen Anker.
11. **(ACC-11, ACC-13) Hinweise an Builder, QA und Betreiber.**
    1. **Bestandstests.**
       - Die Altverträge in `tests/testthat/test-parsers.R` und `tests/testthat/test-seed-provenance.R` stellt der Builder um (docs/05, „Dateien“).
       - K-M2-3 und QA-M3d-FUZZ-1 zeigen die neuen Warnungen bei gleichen Werten und bleiben unverändert.
       - `tests/testthat/test-report-control-chart.R` bleibt unverändert, solange die Übergangswarnung erst nach der Prüfung von Abhängigkeiten und Vorlage entsteht (`PLAN.md` Runde 1 Z. 212–215, Runde 2 Z. 243–246).
    2. **Laufzeit.** Die sieben M4p-Abnahmedateien laufen im tests-Gate und je Mutant; `MUT_TEST_EXCLUDE` nimmt `m4p-` nicht aus. Ob sie je Mutant laufen, entscheidet der Betreiber; bis dahin bleibt die Konfiguration.
12. **(ACC-12, P-M4p-01, BL-153) Fehlende Feldwerte.**
    1. **Prüfauftrag aus BL-153 erledigt:** Am Produkt ist der Prompt `NA` (Kontext). Damit entscheidet der Betreiber über einen benannten Fehler, mit eigenem ADR (BL-153). Das ist nicht Teil von K-M4p-3 und K-M4p-4.
    2. **Bis zu dieser Entscheidung gilt `PLAN.md` Runde 1 Z. 168–173 (Runde 2 Z. 197–204):**
       - Steht in der Vorlage eine Ersetzungsstelle (Nr. 13) eines Felds mit fehlendem Wert, ist der Gesamtprompt `NA_character_`. Es entsteht keine neue Bedingung, und nie der Text „NA“.
       - Fehlende Werte in ungenutzten Feldern wirken nicht.
       - Das gilt für Zeichen-, Zahl-, Logik- und Faktorspalten.
       - Ein Unit-Test des Builders sichert das; es ist kein Abnahmevertrag.
    3. **Fehlende Vorlage (Runde 2, E5).** Ist eine Vorlage in `prompts` `NA_character_`, ist wie in v0.2.0 jeder Prompt dieser Vorlage `NA_character_` (Kontext, Runde 2). Diagnose und Ersetzung behandeln die Vorlage ohne Abbruch: kein Fehler mit einer rohen R-Meldung, keine neue Bedingung, keine Meldung als unbekannter Platzhalter; die übrigen Vorlagen werden wie sonst geprüft und ersetzt. Über einen benannten Fehler entscheidet der Betreiber zusammen mit BL-153 (Nr. 12.1). Ein Unit-Test des Builders sichert das; es ist kein Abnahmevertrag.
13. **(E1) Ersetzungsstellen.**
    1. **Regel.** Ersetzt wird jede Zeichenfolge aus `{`, einem Spaltennamen von `items` (nach der Umwandlung) und `}` in der ursprünglichen Vorlage, unabhängig von der Grammatik aus §M4p Nr. 3.1. Die Stellen werden in einem Durchgang von links nach rechts und ohne Überlappung bestimmt. Jede wird genau einmal durch `as.character()` des Feldwerts ersetzt, und eingesetzter Text wird nicht erneut durchsucht (K-M4p-4, ADR-061 Nr. 4).
    2. **Grund.**
       - docs/05 §M4p Nr. 4.4: „Die Änderung betrifft nur Feldwerte, die selbst eine Zeichenfolge `{spalte}` enthalten“.
       - v0.2.0 ersetzt jede Spalte (`R/utils.R:41–47`), und `?msa_design` sagt zu: „`{item_id}` and any other column of `items` can be used as well“ (`R/design.R:16–17`).
       - Ersetzte das Paket nur Namen nach §M4p Nr. 3.1, änderten sich Prompts zu Spalten wie `gene symbol`, `1st`, `a-b` oder `_x` ohne Meldung (Kontext). Das wäre eine geänderte Bedeutung des Arguments `prompts` ohne ADR und Übergangsfrist (docs/01 §4).
    3. Die Grammatik aus §M4p Nr. 3.1 (ADR-062 Nr. 4.2) bestimmt nur, welche nicht ersetzten Zeichenfolgen als unbekannter Platzhalter gemeldet werden (K-M4p-3).
    4. **Folge** (berichtigt in Runde 2, E4). Sind Feldwerte und Spaltennamen frei von geschweiften Klammern und steht keine Ersetzungsstelle in weiteren Klammern der Vorlage, ist jeder Prompt bytegleich mit v0.2.0, gleich welche Spaltennamen vorkommen. „In weiteren Klammern“ heißt: Vor der Stelle steht ein `{` und nach ihr ein `}`, die beide zu keiner Ersetzungsstelle gehören, und zwischen ihnen steht keine geschweifte Klammer außer denen von Ersetzungsstellen, etwa in `{{gene}}` oder `{a{gene}b}`. Vorlagen nach §M4p Nr. 4.1 haben außerhalb der Platzhalter keine Klammern und damit keine solche Stelle.
       - In solchen Vorlagen konnte v0.2.0 aus den äußeren Klammern und eingesetztem Text einen neuen Platzhalter bilden und beim Feld einer späteren Spalte erneut ersetzen (Kontext, Runde 2: „Classify {{text}}.“ brachte den Wert der Spalte `reference` in den Prompt). Nach Nr. 13.1 bleibt die Zeichenfolge stehen; sie enthält eingesetzten Text, und eingesetzter Text wird nicht erneut durchsucht (K-M4p-4). Die Diagnose meldet sie nicht, weil sie nicht in der Vorlage steht (§M4p Nr. 3.2).
       - Diese Änderung deckt ADR-061 Nr. 4: „Platzhalter werden genau einmal ersetzt; eingesetzter Text wird nicht erneut durchsucht. Die Einmal-Ersetzung gilt sofort und ohne Übergangsfrist […]“. §M4p Nr. 4.4 nennt sie nicht; die Bytegleichheit, die K-M4p-4 verlangt, gilt für Vorlagen nach Nr. 4.1 und 4.2, die keine solche Stelle enthalten. Der Wortlaut von Nr. 4.4 geht als Hinweis an den Betreiber (Nr. 16.3).
       - Unit-Tests, `?msa_design` und `NEWS.md` behaupten die Bytegleichheit mit v0.2.0 nur unter dieser Bedingung.
       - Für Spaltennamen mit geschweiften Klammern legt dieses ADR nichts fest.
    5. **Test und Hilfe.** Ein Unit-Test arbeitet mit Spaltennamen außerhalb der Grammatik: Leerzeichen, Bindestrich, führende Ziffer, führender Unterstrich und Nicht-ASCII-Buchstaben (`check.names = FALSE`). Er prüft Bytegleichheit mit einer unabhängigen Rechnung und Bedingungsfreiheit in allen drei Stufen. `?msa_design` beschreibt die Ersetzungsstellen so.
14. **(P-M4p-02) Ausdrücklich übergebenes `NULL` und Endung.**
    1. **Kein Warnen bei `NULL`.** Wird `output_file = NULL` ausdrücklich übergeben, wählt die Funktion wie beim fehlenden Argument ein automatisches Ziel unter `tempdir()`, aber ohne Übergangswarnung; die Warnung hängt an `missing(output_file)`.
       - Grund: ADR-061 Nr. 7 lässt „die alte Aufrufform“ mit Warnung weiterlaufen, und AGENTS.md sagt „warnt in 0.3.x, wenn das Argument fehlt“.
       - v0.2.0 endete mit `NULL` in einem Fehler (Kontext); es ändert sich also keine bestehende Bedeutung.
    2. **Endung.** Die Endung des automatischen Ziels folgt `output_format`. Zurückgegeben wird der Pfad der tatsächlich erzeugten Datei. `?msa_report` nennt beides; ein Unit-Test sichert es (`PLAN.md` Runde 1 Z. 460, Runde 2 Z. 501).
15. **(P-M4p-03 bis P-M4p-08) Zur Kenntnis.**
    1. P-M4p-03: dieses ADR (Nr. 10); die Lücke von ANK-95 bleibt sichtbar (Nr. 10.3).
    2. P-M4p-04: siehe Nr. 16.1.
    3. P-M4p-05, P-M4p-06 und P-M4p-08: wie geplant.
    4. **P-M4p-07: bestätigt.**
       - `boot_implementation()` (`inst/validation/sim/boot_coverage_helpers.R:242`) deparst `msa_boot()`; der Implementierungshash ändert sich also.
       - Kein Test vergleicht diesen Hash für boot_coverage. `test-m1c-8-check-runs.R` prüft ihn nur für ordinal_recovery, binary_recovery und two_level; K-M1c-4 und K-M1d-6 vergleichen Replikate, Seeds und Sitzungsfelder.
       - Bestehende Sitzungsdateien bleiben; es gibt keine neue Volllaufrechnung (ADR-053 Nr. 16.2).
16. **Hinweise (keine neue Regel).**
    1. **Mutationsumfang (E3).** Das Gate mutiert die sechs Dateien ganz, `R/design.R` und `R/utils.R` zum ersten Mal.
       - **Probe (Kontext), ohne Abnahmetests:** 48,4 % bzw. 61,8 %.
       - **Überlebende nach Art:**
         - Druckmethoden `summary.msa_design()` und `print.msa_design()`: 29;
         - Eingabeprüfung und Umwandlung in `msa_design()`, `as_items()`, `as_named()` und `stop_if_missing_cols()`: 31;
         - Seed-Behandlung von `msa_design()`: 6 (wird nach BL-155 ersetzt);
         - `hash_text()`: 3;
         - `hash_object()`: 3 (entfällt nach BL-142 Nr. 2);
         - Vorgabewerte von `msa_design()`: 3 (trifft K-M0-7);
         - übrige: 3.
       - **Hochrechnung.** Mit den letzten Gate-Werten der anderen vier Dateien ergäben sich 733 von 859 bewerteten Mutanten, rund 85 %. Neuer Code mit Testlücken kann den Wert senken.
       - Über das Bestehen entscheidet allein das Gate. E3 nennt die Unit-Tests.
    2. **Backlog.** `BACKLOG.md` ist in dieser Phase nicht Reviewer-Pfad. BL-153 bleibt beim Betreiber (Nr. 12). Die Einträge pflegt das Code-Review.
    3. **Betreiber:** BL-153 (Nr. 12.1) zusammen mit der fehlenden Vorlage (Nr. 12.3), Laufzeit der M4p-Tests je Mutant (Nr. 11.2), Lücke von ANK-95 (Nr. 10.3); seit Runde 2 der Wortlaut von §M4p Nr. 4.4, der Vorlagen mit einer Ersetzungsstelle in weiteren Klammern nicht nennt (Nr. 13.4).

## Konsequenzen

- **Plan.** `PLAN.md` Runde 1 ist nicht freigegeben: PLAN-REVIEW M4p, Runde 1, endet mit REWORK wegen E1. Die Runde 2 des Builders beantwortet E1 bis E3 und folgt diesem ADR. PLAN-REVIEW M4p, Runde 2, endet mit PASS; die Befunde E4 und E5 sind minor und hier entschieden (Nr. 13.4, Nr. 12.3).
- **BUILD und Code-Review.** BUILD folgt `PLAN.md` und diesem ADR; wo beide abweichen, gilt das ADR. Das Code-Review M4p prüft gegen Nr. 1 bis 14.
- **Abnahmetests.** Sie bleiben unverändert. Ihr ASCII-Muster für Platzhalternamen (`tests/acceptance/setup-m4p.R`) ist mit ADR-062 Nr. 4.2 verträglich, weil alle dort geprüften Namen ASCII sind.
- **Messwerte.** Die Werte im Kontext sind Proben des Reviewers am Stand v0.2.0, weder Ergebnisse des Builders noch Referenzwerte für Tests.
