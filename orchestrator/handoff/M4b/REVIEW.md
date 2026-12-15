# REVIEW — M4b, Runde 1

Rolle: Reviewer · Phase: `50-code-review` · Runde: 1 · Stand: 15.12.2026 · Gegenstand: Diff seit `plan/M4b` (Commit `3f8c3c3`) bis HEAD `27c541c` (Gates r1), darin Builder `68a482e`, Gates nach BUILD `b6473e1` und QA `a34b9a0` · Gate-Fakten: `orchestrator/state/M4b/gates.json`, Runde 1, 15.12.2026 18:19, SHA `a34b9a0`. Es gibt keine `ARBITER.md`, keine `PLAN-UPDATE.md`, keine `REVIEW-INPUT.md` und keine `MUT-EQUIV.json`. Keine Git-Kommandos; den Diff und die Gate-Logs nach BUILD habe ich ohne Git aus den Objekten unter `.git` gelesen (Prüfläufe A und C).

## Ergebnis

**Verdict REWORK, ein blocking-Befund (E1).**

- **Gates:** sieben `pass`, tests `fail`, `result = fail`.
  - tests: Der einzige rote Test ist K-M2-1 (`tests/acceptance/test-m2-1-items.R:238` einmal, `:243` zweimal). `data-raw/make_items_ap1.R` endet mit „could not find function "parse_vector"“ (E1).
  - testthat, simulation, e2e und fuzz sind ohne Fehlschlag. K-M4b-1 bis K-M4b-5 und alle nach docs/05 §M4b Nr. 3.4 angepassten Stellen sind grün.
  - mutgate: 89,86 bei verlangten 80. 513 Mutanten, 50 Überlebende, keine `NoCoverage`.
- **E1 (blocking):** Die Ursache liegt im Territorium des Builders. Die Abhilfe ist eine Zeile und nachgewiesen (Prüflauf B): Steht `"parse-lenient.R"` in der Liste von `data-raw/make_items_ap1.R:18`, endet das Skript mit Exit 0. `items.csv` und `pilot.csv` sind dann bytegleich mit `inst/extdata/items_ap1_2026-10-24/`.
- **Produkt ohne weiteren Befund:**
  - Spec- und Vertragstreue zu K-M4b-1 bis K-M4b-5, docs/05 §M4b Nr. 1 bis Nr. 3, ADR-069 Nr. 2, 3, 5, 6, 11 und ADR-075;
  - API-Diff nur die zwei Exporte und die S3-Methode;
  - Dokumentation nach docs/05 §M4b vollständig;
  - Prüfzeit 0,206 s für die aktiven neuen Blöcke (Prüflauf F).
- **Backlog aus der Spec:** BL-143 und BL-158 Teil `R/parse.R` sind umgesetzt und belegt. Sie schließen mit der Abnahme von M4b.
- **Nonblocking:**
  - E2: Testlücken in neuem Code aus dem Mutationsbericht (BL-183 Nr. 1 und 2).
  - E3: vorbestehende Testlücken in `R/parse.R` (BL-183 Nr. 3).
  - E4: K-M2-1 war schon nach BUILD rot und blieb unbemerkt (BL-184).
- **Backlog:**
  - Neu: BL-183, BL-184.
  - Stand nachgetragen: BL-57, BL-143, BL-158.

### An den Betreiber

1. **Runde 2.**
   - Die Abhilfe zu E1 ändert nur `data-raw/make_items_ap1.R`.
   - `MUT_REUSE_PATHS` enthält `data-raw`; mutgate läuft in Runde 2 daher neu.
   - `R/` bleibt unverändert, ein anderes Mutationsergebnis als in Runde 1 ist nicht zu erwarten.
2. **Lehre für `orchestrator/LESSONS.md` (E4, BL-184).**
   - Nach BUILD ist das tests-Gate in M4b planmäßig rot ([QA-PENDING], ADR-075 Nr. 8.8).
   - Der zusätzliche rote Test K-M2-1 fiel weder dem Builder noch QA auf.
   - `data-raw/make_items_ap1.R` ist das einzige Skript, das einzelne Dateien unter `R/` lädt (Suche in `data-raw/`, `inst/`, `tests/`, `vignettes/`).
   - Mein Plan-Review und die Kollateralläufe der ACCEPTANCE haben dieses Skript ebenfalls nicht bedacht.
3. **Wer schließt BL-183?**
   - Kein späterer Meilenstein von Block 1 ändert `R/parse.R`, `R/parse-lenient.R` oder `R/parse-sensitivity.R` (Suche in docs/05 und docs/06). ADR-060 Nr. 7 greift deshalb nicht.
   - Die Abhilfe liegt nur in Tests. Das Rework darf bei grünem mutgate keine Tests ergänzen (`orchestrator/prompts/60-rework.md` Z. 7).
   - Vorschlag: Betreiber-Commit, sonst ein Plan nach Block 1.

### Ablauf

REWORK: Der Orchestrator startet `60-rework`, Runde 2, mit E1.

## Befunde

- [E1] (blocking) Gate tests r1 (`gate-tests.log` Z. 2093–2120, Wiederholung Z. 2937–2963); K-M2-1 (`tests/acceptance/test-m2-1-items.R:238`, `:243`); ADR-075 Nr. 8.8 — **Befund:** K-M2-1 ist rot.
  - Ursache:
    - Alle Parser in `R/parse.R` rufen seit M4b `parse_vector()` auf (Z. 119, 141, 217, 228, 237, 281). Die Funktion steht in der neuen Datei `R/parse-lenient.R:2–5`.
    - `data-raw/make_items_ap1.R:18` lädt mit `sys.source()` aber nur `utils.R`, `backends.R`, `parse.R` und `acmg.R`.
  - Folge:
    - Der Parser aus `acmg_parser()` (`parse_choice(..., whole_word = TRUE)`, `R/acmg.R:149`) endet mit „Error in parse_vector(text, word_parser): could not find function "parse_vector"“.
    - Das Skript endet mit Exit 1; `items.csv` und `pilot.csv` entstehen nicht.
  - Kein [QA-PENDING]: ADR-075 Nr. 8.8 nennt nur `tests/fuzz/test-m3d-qa-fuzz.R` und `tests/fuzz/test-m4p-qa-fuzz.R`, „Jeder andere rote Test ist ein Befund“.
  - Kein [INFRA]: Die Daten unter `../quellen/daten/` sind vorhanden (Prüflauf B), der Fehler entsteht im Skript.
  - Nachgestellt in Prüflauf B:
    - unverändert: Exit 1 mit demselben Fehler;
    - mit `"parse-lenient.R"` in der Liste: Exit 0; beide Dateien bytegleich mit dem Repo (SHA-256 `2b9f5691…` und `6690501d…`).
  - — **Vorschlag:** In `data-raw/make_items_ap1.R:18` `"parse-lenient.R"` in die Liste der geladenen Dateien aufnehmen, etwa `c("utils.R", "backends.R", "parse.R", "parse-lenient.R", "acmg.R")`.
    - Die Reihenfolge der Dateien spielt keine Rolle, weil `parse_vector()` erst beim Aufruf gesucht wird (ADR-075 Nr. 8.2).
    - Das ist Builder-Territorium (`data-raw/**`, AGENTS.md Z. 138): kein Test, kein Gate, keine Schwelle.
    - Es ist auch keine Golden-Datei: `GOLDEN_PATH_REGEX` erfasst `data-raw/` nicht, und `QUELLE.txt` nennt nur den Skriptnamen.
    - `parse_vector()` nach `R/parse.R` zu verschieben, behöbe den Fehler auch. Es widerspräche aber AGENTS.md Z. 150: „neue Logik kommt in neue Dateien, bestehende Dateien ändern sich nur an den Aufrufstellen“.
    - Beleg in `REWORK-NOTES.md`: `tests/acceptance/test-m2-1-items.R` grün.
- [E2] (minor) mutgate M4b r1 (pass, 89,86; `reports/mutation/mutation.json`); docs/05 §M4b Nr. 1.2, Nr. 2.2 (a), Nr. 2.3; ADR-075 Nr. 5; BL-183 Nr. 1 und 2 — **Befund:** 23 nicht als äquivalent eingestufte Überlebende in den neuen Dateien zeigen Testlücken. Das Produkt verhält sich an jeder Stelle richtig (Prüflauf D).
  - Mit Spec-Bezug:
    - `R/parse-lenient.R:62` `<non-empty string> → ""`;
    - `R/parse-lenient.R:31` `|| → &&`;
    - `R/parse-sensitivity.R:107:54`, `:107:26`, `:107:41` je `|| → &&`.
  - Neun `FALSE → TRUE` für `call.`.
  - Neun Meldungsteile ohne Vertragswirkung.
  - Einzeln im Abschnitt „Mutation und MUT-EQUIV“.
  - — **Vorschlag:** Tests mit unterscheidenden Eingaben und `expect_null(conditionCall(e))` für die neuen Fehler (BL-183).
    - Nicht im Rework: Das Rework darf bei grünem mutgate keine Tests ergänzen.
- [E3] (minor) mutgate M4b r1; `R/parse.R:224`, `:257`, `:279`; BL-183 Nr. 3 — **Befund:** Drei nicht äquivalente Überlebende stehen auf Zeilen, deren Text seit `plan/M4b` gleich ist; sie sind vorbestehend.
  - `:224` `TRUE → FALSE` (`fixed` in der Teilstringsuche);
  - `:257` `FALSE → TRUE` (Startzustand `escaped`);
  - `:279:65` `NA_character_ → NA` (Warnungszweig).
  - Die übrigen 13 Überlebenden in `R/parse.R` sind äquivalent oder ohne Wirkung.
  - — **Vorschlag:** Tests wie BL-183 Nr. 3; keine Maßnahme im Rework.
- [E4] (minor) Ablauf; `PROGRESS.md` Z. 139; `QA.md` Z. 15–16; `gate-tests.log` im Commit `b6473e1` Z. 2111–2136; BL-184 — **Befund:** K-M2-1 war schon im tests-Gate nach BUILD rot, mit demselben Fehler (Prüflauf C).
  - Der Builder ließ eine Auswahl der Abnahmetests ohne `m2-1` laufen (`PROGRESS.md` Z. 139).
  - `QA.md` Z. 15 nennt nur die erwarteten [QA-PENDING]-Fehlschläge.
  - `QA.md` Z. 16 führt `man/msa_failures.Rd`, `man/msa_run.Rd` und `vignettes/llm-stability.Rmd` als Produktdiff. Diese Dateien sind seit `plan/M4b` unverändert (Prüflauf A).
  - mutgate sieht K-M2-1 nicht (`MUT_TEST_EXCLUDE` enthält `m2-[0-9]`).
  - — **Vorschlag:** keine Maßnahme für den Builder außer E1. Betreiber: Lehre nach BL-184.

## Gelesen

- **Rollen und Protokoll:** `AGENTS.md`, `CLAUDE.md`, `IMPLEMENTATION-RULES.md`, `contracts/PROTOCOLS.md`, `orchestrator/handoff/SCHEMA.md`, `orchestrator/LESSONS.md`; `orchestrator/prompts/60-rework.md` für den Rahmen des Reworks.
- **Spezifikation und ADRs:**
  - docs/05 §M4b ganz (Z. 452–532);
  - ADR-069, darin Nr. 2, 3, 5, 6, 11 und 20;
  - ADR-074 und ADR-075 ganz;
  - docs/05 und docs/06 nach späteren Änderungen an den Parserdateien durchsucht.
- **Handoff:** `CRITERIA.json` (K-M4b-1 bis K-M4b-5), `PLAN.md`, `PLAN-REVIEW.md`, `verdict-plan.json`, `QA.md`.
- **Builder:** `PROGRESS.md`, Abschnitt M4b.
- **Gates:**
  - `gates.json` und alle `gate-*.log` unter `orchestrator/state/M4b/` (Runde 1);
  - `reports/mutation/mutation.json`;
  - `gates.json` und `gate-tests.log` im Commit `b6473e1` (Prüflauf C);
  - `orchestrator/state/M4b/shots/` ist leer. M4b erzeugt keine Bilder; die Textausgabe von `print()` ist in Prüflauf E geprüft.
- **Diff:**
  - jede seit `plan/M4b` geänderte Datei ganz (Prüflauf A);
  - dazu `R/run.R:98–100`, `R/failures.R:250–344`, `R/acmg.R:145–150`, `data-raw/make_items_ap1.R` und `tests/acceptance/test-m2-1-items.R:217–273`.
- **Backlog:** BL-57, BL-142, BL-143, BL-158, BL-182.

## Gates (Fakten)

| Gate | Status | Detail |
| --- | --- | --- |
| deps | pass | 32 Anforderungen erfüllt (R 4.6.1) |
| lint | pass | beide `R CMD check` „Status: 1 NOTE“ (`gate-lint.log` Z. 89, 182; Versionsnummer); Beispiele, Tests und Vignetten OK |
| tests | **fail** | testthat 13.798, 0 Fehlschläge, 1 übersprungen (Z. 982); acceptance 21.023, **3 Fehlschläge, alle K-M2-1** (Z. 2093–2120, Summe Z. 2965); simulation 257 (Z. 3004); e2e 3.296 (Z. 3197); fuzz 16.453 (Z. 3603) |
| trace | pass | „alle Kriterien sind wörtlich und beidseitig verknüpft“ |
| territory | pass | letzter Diff sauber (QA, `45-qa`, Runde 1, Basis `b6473e1`) |
| mutgate | pass | 89,86 bei verlangten 80, Baseline 89,86, Floor 80; 513 Mutanten in den drei Dateien unter `R/` |
| golden-adr | pass | keine Golden- oder Ankeränderung |
| mutfull | pass | in M4b nicht fällig |

- **Warnungen im tests-Gate:** acceptance 8, alle aus bestehenden Tests und keine aus M4b.
  - `test-m1b-4-two-levels.R:41`, `:42`;
  - `test-m2-3-prompts-parser.R:57` sechsmal: die Übergangswarnung von `parse_choice()` ohne `whole_word`, die der Test so aufruft;
  - fuzz 1 (`test-m3d-qa-fuzz.R:22`), wie nach BUILD.
- **Grün mit Bezug zu M4b:**
  - K-M4b-1 bis K-M4b-5 (Z. 2745–2769: 75, 73, 43, 12 und 14 Erwartungen);
  - `m4p-1-parse-number` (317) und `m4p-2-parse-choice` (147);
  - `m0-api-snapshot` (259, Z. 993);
  - `m3d-qa-fuzz`, `m4p-qa-fuzz`, `m4b-qa-e2e` (51) und `m4b-qa-fuzz` (1.648).

## Spec- und Vertragstreue

- **Dateien (ADR-069 Nr. 2, docs/05 §M4b „Dateien“):**
  - Der Builder ändert genau die genannten Dateien und dazu `PROGRESS.md`.
  - Unter `R/`: neu `parse-lenient.R` und `parse-sensitivity.R`, geändert `parse.R`, keine weitere Datei.
  - `man/msa_parse_sensitivity.Rd` neu, `man/parsers.Rd` geändert.
  - Weiter `NAMESPACE`, `NEWS.md`, `_pkgdown.yml` und fünf Dateien unter `tests/testthat/`.
  - `DESCRIPTION`, Vignetten und alle übrigen Dateien unter `R/` und `man/` sind unverändert.
- **Nr. 1, `msa_parse_sensitivity()`:**
  - Signatur wie Nr. 1.1, kein Backend-Argument, kein Schreiben.
  - Prüffolge:
    - Datenrahmen;
    - Spalten samt `response`;
    - `type` vor jedem Parseraufruf (ADR-075 Nr. 4);
    - Namen von `parsers`;
    - Listen je `prompt_id` mit dem Namen des Eintrags und allen fehlenden Kennungen (ADR-075 Nr. 5).
  - Werte wie `R/run.R:98–100`:
    - Bei belegtem `error` oder fehlender Antwort ist der Wert `NA`, ohne Aufruf.
    - Ein Fehler oder eine Rückgabe anderer Länge als 1 ergibt `NA`.
    - Der Wert wird mit `as.character()` gespeichert.
  - Warnungen werden je Parser gezählt und nicht weitergereicht (Nr. 1.4, ADR-075 Nr. 1.3).
  - Die Teile des Ergebnisses:
    - `$values` nach ADR-075 Nr. 1.4;
    - `$failures` über `msa_failures(..., decompose = FALSE)`;
    - `$counts` mit elf Codes und `n_warnings`;
    - `$resolved` zeilenweise; `msa_failure_calls()` hält die Folge des Laufs und hängt nicht ausgeführte Aufrufe an (`R/failures.R:250–344`);
    - `$grr` je Parser mit dem Fehlertext an der Stelle eines gescheiterten Fits (Nr. 1.7).
  - `print()` zeigt `$counts` und `$resolved` ohne Zeilennamen und gibt `x` unsichtbar zurück.
- **Nr. 2, `parse_lenient()`:**
  - prüft beim Erzeugen (ADR-075 Nr. 1.8);
  - Folge `fences` → `json` → Leerraum → Vergleich mit `case` und `synonyms` wie Nr. 2.2;
  - Leerraum nur ASCII (`[ \t\r\n\f\v]`, ADR-075 Nr. 1.12);
  - Rückgabe in der Schreibweise von `levels`;
  - ohne jsonlite ein Fehler, der das Paket nennt (Nr. 2.3);
  - nie Vorgabe: `msa_run()` behält `parse = parse_identity` (Nr. 2.6, ADR-075 Nr. 1.15).
- **Nr. 3, Vektoren:** `parse_vector()` (`R/parse-lenient.R:2–5`)
  - gibt Länge 0 und 1 und `NULL` unverändert an den bisherigen Skalarweg;
  - verkettet sonst mit `unname(do.call(c, lapply(...)))` (Nr. 3.2, ADR-075 Nr. 1.11);
  - die Schleife liegt außen um den Vergleich der Suchweisen; Warnungen entstehen deshalb je Element in Folge (ADR-075 Nr. 8.3);
  - die Formals der vier bestehenden Parser sind unverändert (Nr. 3.5).
- **Öffentliche Texte (ADR-069 Nr. 5):** In den neuen Zeilen von `R/parse*.R`, `NEWS.md`, `man/*.Rd`, `_pkgdown.yml` und `NAMESPACE` stehen keine Kennungen aus dem Arbeitsablauf und keine Rollenwörter (Prüflauf E).
- **Dokumentation (docs/05 §M4b):**
  - `?msa_parse_sensitivity`:
    - kein Modellaufruf, kein Schreiben;
    - `$resolved` mit der Abgrenzung der Formatfehler von inhaltlichen Ausfällen;
    - der Satz, dass ein toleranter Parser auch falsche Werte lesen kann (`changed_values`, `new_failures`);
    - importierter Status (ADR-075 Nr. 6);
    - `...` ohne `type` ungenutzt (ADR-075 Nr. 8.5).
  - `?parsers`:
    - die vier Regeln in der Folge von Nr. 2.2, je ein Satz und ein Beispiel;
    - keine Vorgabe;
    - Vektoren für alle Parser.
  - `NEWS.md`: drei Einträge, der zu Vektoren mit dem verlangten Hinweis auf das alte Verhalten.
  - `_pkgdown.yml`:
    - `msa_parse_sensitivity` steht im Referenzindex;
    - `parse_lenient` steht dort über das Thema `parsers` wie die übrigen Parser;
    - `pkgdown::check_pkgdown()`: „No problems found“ (Prüflauf E).
- **API-Diff:** `NAMESPACE` neu `export(msa_parse_sensitivity)`, `export(parse_lenient)`, `S3method(print, msa_parse_sensitivity)`. Kein angehängtes Argument an bestehenden Funktionen (BL-57); kein neuer Import.
- **Integrität:**
  - keine gelockerte Konfiguration;
  - keine Golden- oder Ankeränderung;
  - keine erfundenen Daten;
  - keine fest verdrahteten Erwartungswerte im Produkt.

## Tests

- **Neue Unit-Tests:** `test-parse-lenient.R`, `test-parse-sensitivity.R`, `test-parse-sensitivity-grr.R`, `test-parser-vectors.R`.
  - Sie leiten ihre Erwartungen unabhängig her:
    - Verkettung der Einzelaufrufe im Test;
    - Regeln von Hand nach Nr. 2.2;
    - Zählungen aus konstruierten Läufen;
    - Fits gegen den direkten Aufruf von `msa_grr(msa_fit(...))`.
  - Meldungen prüfen sie über die verlangten Namen, nicht über den ganzen eigenen Text; das bestätigen die überlebenden Meldungsteile.
  - Blöcke mit Fit beginnen mit `skip_in_cran_like_check()`.
- **`test-parser-transitions.R`:**
  - Die zwei Blöcke nach ADR-074 und docs/05 §M4b Nr. 3.4 erwarten jetzt das Ergebnis je Element: `unname(vapply(text, parser, numeric(1)))` und `c(parser("Amber"), parser("Blue"))`.
  - Kein anderer Vergleich fällt weg. Das ist keine Abschwächung (ADR-069 Nr. 3).
  - BL-158: Z. 47 und Z. 93 kennzeichnen die Momentaufnahmen der eigenen Meldungstexte als eigene Ausgabe; Z. 62 und Z. 105 prüfen `conditionCall()` der Übergangswarnungen auf `NULL`.
- **Prüfzeit (ADR-069 Nr. 6, ADR-075 Nr. 8.6):**
  - Am installierten Paket in CRAN-ähnlicher Umgebung sind 17 neue Blöcke aktiv, zusammen 0,206 s. Keiner braucht 0,05 s oder mehr; 9 sind übersprungen (Prüflauf F).
  - Mit den Beispielen nennt der Builder 0,391 s (`PROGRESS.md` Z. 221). Beides liegt unter rund 1,5 s.

## Mutation und MUT-EQUIV

- **mutgate** ist grün: (441 + 2) / (441 + 2 + 50 + 0) = 89,86 %. 20 `RuntimeError` verlassen den Nenner. mutfull ist nicht fällig.
- Es gibt keine `MUT-EQUIV.json`, daher schreibe ich keine `MUT-EQUIV-APPROVED.json`.

  | Datei | Killed | Timeout | Survived | RuntimeError |
  | --- | ---: | ---: | ---: | ---: |
  | `R/parse-lenient.R` | 105 | 0 | 10 | 8 |
  | `R/parse-sensitivity.R` | 134 | 0 | 24 | 11 |
  | `R/parse.R` | 202 | 2 | 16 | 1 |

- **Einordnung der 50 Überlebenden** (Prüflauf D), ohne Approval:
  - **5 nicht äquivalent mit Spec-Bezug (E2, BL-183 Nr. 1):**
    - `R/parse-lenient.R:62:45` `<non-empty string> → ""` (`collapse = "\n"`): Ein Codeblock, dessen Zeilen erst ohne Umbruch eine Stufe ergeben (etwa „Ben“ und „ign“), ergäbe eine Stufe statt `NA`. Nr. 2.2 (a) nimmt den Inhalt samt Umbruch.
    - `R/parse-lenient.R:31:54` `|| → &&`: Ein benanntes Zeichen-Array oder eine Umgebung als `aliases` würde angenommen (Nr. 2.3).
    - `R/parse-sensitivity.R:107:54` `|| → &&`: Eine Liste je `prompt_id` mit fehlendem Namen, die alle Kennungen abdeckt, würde angenommen. ADR-075 Nr. 5 verlangt den Test nur für doppelte und leere Namen.
    - `R/parse-sensitivity.R:107:26`, `:107:41` `|| → &&`: Eine Umgebung mit Funktionen je `prompt_id` würde angenommen; bei `:107:41` auch eine Liste ohne Namen an einem Lauf ohne Zeilen (Nr. 1.2).
  - **9 `FALSE → TRUE` (`call.`, E2, BL-183 Nr. 2):**
    - `R/parse-lenient.R:15`, `:20`, `:24`, `:37`, `:42`;
    - `R/parse-sensitivity.R:88`, `:94`, `:99`, `:110:111`.
    - `conditionCall()` der neuen Fehler prüft kein Test; ACC-2 verlangt es nicht (ADR-075 Nr. 1.1).
  - **9 Meldungsteile ohne Vertragswirkung (`<non-empty string> → ""`, BL-183 Nr. 2):**
    - Stellen: `R/parse-sensitivity.R:91:65`, `:101:47`, `:109:12`, `:109:42`, `:110:40`, `:110:90`, `:110:97`, `:113:47`, `:116:78`.
    - Jede Meldung enthält weiter die verlangten Namen.
    - Bei `:110:90` stehen fehlende Kennungen ohne Trennzeichen („p1p3“), sind aber nach ADR-075 Nr. 1.1 enthalten.
  - **11 äquivalent oder ohne Wirkung in neuem Code:**
    - `R/parse-lenient.R:45:60` `FALSE → TRUE`: `as.character()` entfernt die Namen.
    - `R/parse-lenient.R:48:49` `TRUE → FALSE`: `quietly`, sichtbar nur ohne jsonlite.
    - `R/parse-lenient.R:58:42` `TRUE → FALSE`: `"\n"` ist kein Metazeichen.
    - `R/parse-sensitivity.R:119:52` `FALSE → TRUE`: `as.data.frame()` eines Datenrahmens übergeht `stringsAsFactors`.
    - `R/parse-sensitivity.R:152:79` viermal (`NA → NULL`, `NA_real_`, `NA_integer_`, `NA_character_`) und `:157:39` dreimal: Nach der Längenprüfung und `as.character()` ergibt jede Variante `NA_character_`.
  - **16 in `R/parse.R`, alle auf Zeilen, deren Text seit `plan/M4b` gleich ist** (Z. 120 nur neu eingerückt):
    - **13 äquivalent oder ohne Wirkung:**
      - `:114:1`: `NULL` als roxygen-Anker;
      - `:120:23`: `character(0)` ergibt über `[1]` ebenfalls `NA`;
      - `:146:39`, `:147:54`, `:158:49`, `:172:62`: `fixed` bei Mustern ohne Metazeichen;
      - `:171:35`: `perl`; das Muster wirkt in TRE gleich;
      - `:204:32`: Fenstergrenze; `identical()` mit `NA` hinter dem Ende ist ohnehin `FALSE`;
      - `:243:47`: `quietly`;
      - `:250:30`: alle Wege enden in `tryCatch()` mit `NA_character_`;
      - `:253:17`: `regexpr()` gibt nie 0;
      - `:254:58`: Trennung an `""`;
      - `:258:14`: `end` als logisches `NA`.
    - **3 nicht äquivalent, vorbestehend (E3, BL-183 Nr. 3):**
      - `:224:31` `TRUE → FALSE`: `fixed` in der Teilstringsuche; Stufen oder Synonyme mit `+`, `.` oder `(` prüft kein Test.
      - `:257:18` `FALSE → TRUE`: Startzustand `escaped`; wirkt, wenn die erste Zeichenkette des Objekts leer ist, etwa `{"": 1, "class": "VUS"}`.
      - `:279:65` `NA_character_ → NA`: Rückgabe des Warnungszweigs; kein Test löst im Rumpf eine Warnung aus.
- **Timeouts:** `R/parse.R:200:23` `<= → >=` und `:211:30` `+ → -`, beide in der Wortschleife von `parse_choice()`. Sie zählen als entdeckt.
- **BL-158 Teil `R/parse.R` belegt:**
  - `call. = FALSE → TRUE` ist `Killed` an den Übergangswarnungen `:137:85` und `:233:80` (in M4p `:86`, `:181`) und an `:186:57` und `:245:18`.
  - Ebenso die Meldungstexte `:137:15`, `:186:10` und `:233:15`.

## QA

- QA r1 meldet keinen Befund (`QA.md` §4). Es gibt keinen reproduzierenden roten QA-Test.
- **Anpassungen an [QA-PENDING]:**
  - Sie betreffen genau die drei Stellen aus docs/05 §M4b Nr. 3.4:
    - `test-m3d-qa-fuzz.R`: Wortsuche mit Vektor; der JSON-Vektor ist aus der Liste in eine eigene Prüfung verlegt;
    - `test-m4p-qa-fuzz.R:148–153`: Wert und Warnungen gleich der Verkettung.
  - Jede prüft danach das Ergebnis je Element; kein anderer Vergleich fällt weg. Das ist keine Abschwächung (ADR-069 Nr. 3 und Nr. 11).
- **Neue QA-Tests:** `test-m4b-qa-e2e.R` (51) und `test-m4b-qa-fuzz.R` (1.648) sind grün. Sie prüfen gegen ein eigenes Orakel für alle 16 Regelmengen und gegen die Verkettung je Element.
- **Zu E4:**
  - `QA.md` Z. 15 übersieht den roten Test K-M2-1 nach BUILD.
  - Z. 16 nennt drei unveränderte Dateien als Produktdiff.
  - Beides ist eine Korrektur für QA, kein Befund gegen den Builder.

## Eigene Prüfläufe

Alle Proben lagen unter `orchestrator/handoff/M4b/.probe-cr1/` und sind gelöscht, ebenso die Arbeitsverzeichnisse und der Symlink unter `/tmp`.

**A. Diff ohne Git.**
- Eigener Leser für lose und gepackte Objekte unter `.git`: zlib, Pack-Index v2, OFS- und REF-Deltas, SHA-1 je Objekt geprüft.
- Bezug: `refs/tags/plan/M4b` (Tag-Objekt `202f309`) → Commit `3f8c3c3`; HEAD `refs/heads/main` → `27c541c`.
- Geänderte Dateien: die 14 des Builders (Abschnitt „Spec- und Vertragstreue“), die fünf von QA (`QA.md`, zwei neue, zwei geänderte Testdateien) und Dateien des Orchestrators.
- Unverändert seit `plan/M4b`: `man/msa_failures.Rd`, `man/msa_run.Rd`, `vignettes/llm-stability.Rmd` und `DESCRIPTION`.
- Arbeitsbaum gegen HEAD:
  - `tests/e2e/test-m4b-qa-e2e.R`, `tests/fuzz/test-m3d-qa-fuzz.R` und `tests/fuzz/test-m4b-qa-fuzz.R` weichen nur durch CRLF-Zeilenenden ab; ohne CR sind sie bytegleich.
  - Von den übrigen Dateien des Diffs weichen nur `STATUS.md` und `orchestrator/state/summary.json` ab; der Orchestrator hat sie nach dem Commit geschrieben.

**B. K-M2-1 nachgestellt (ohne testthat, ohne Git).**
- Vorgehen:
  - Kopie unter `/tmp` mit `DESCRIPTION`, `NAMESPACE`, `R`, `inst`, `data`, `data-raw` und `reference/anchors`;
  - Symlink auf `../quellen`;
  - `items.csv` und `pilot.csv` gelöscht;
  - `Rscript data-raw/make_items_ap1.R` wie `test-m2-1-items.R:217–250`.
- Unverändert: Exit 1 nach 28,8 s, „could not find function "parse_vector"“, keine Ausgabedateien.
- Mit `"parse-lenient.R"` in Z. 18 (nur in der Kopie):
  - Exit 0 nach 90,4 s;
  - `items.csv` SHA-256 `2b9f56914b402215…`, `pilot.csv` `6690501d9a6725a0…`, beide gleich den Dateien unter `inst/extdata/items_ap1_2026-10-24/`.
- `../quellen` blieb unberührt: 1.596 Dateien vorher und nachher. Link vor dem Löschen der Kopie entfernt.

**C. Gate-Logs nach BUILD (Commit `b6473e1`, aus den Objekten gelesen).**
- `gates.json` (Stand `68a482e`):
  - tests `fail`;
  - mutgate `fail`: Der unmutierte Vorlauf war rot durch die zwei Fuzz-Dateien.
- `gate-tests.log`:
  - K-M2-1 rot mit demselben Fehler (Z. 2111–2136);
  - daneben die nach ADR-075 Nr. 8.8 erwarteten Fehlschläge in `test-m3d-qa-fuzz.R` und `test-m4p-qa-fuzz.R`.

**D. Mutationsbericht.**
- Jeden Mutanten aus `reports/mutation/mutation.json` mit Status, Ort, `mutatorName` und Quellzeile ausgelesen.
- Die Zeilen der Überlebenden in `R/parse.R` mit dem Stand `plan/M4b` verglichen.
- Jeden Überlebenden am Code eingeordnet (oben).

**E. Öffentliche Texte, Beispiel, pkgdown.**
- Neue Zeilen der öffentlichen Dateien auf Kennungen nach ADR-069 Nr. 5 und Rollenwörter durchsucht: keine.
- Beispiel von `?msa_parse_sensitivity` ausgeführt:
  - Zähltabelle, dann „Changes relative to the first parser:“ mit `format_errors` 2, `resolved` 1, `prop_resolved` 0,5;
  - Spalten von `$values` ganzzahlig beziehungsweise Text.
- `pkgdown::check_pkgdown()` (pkgdown 2.2.1) auf einer Kopie unter `/tmp`: „No problems found“. `parse_lenient` ist Alias von `parsers.Rd`.

**F. Prüfzeit am installierten Paket.**
- Vorgehen:
  - `R CMD INSTALL` nach `/tmp`;
  - `_R_CHECK_PACKAGE_NAME_=llmsa`, `NOT_CRAN` nicht gesetzt;
  - die vier neuen Testdateien, fünf Läufe, Median je Block.
- Ergebnis:
  - 17 aktive Blöcke zusammen 0,206 s, keiner ab 0,05 s;
  - 9 übersprungen;
  - 0 Fehlschläge.

## Backlog

- **Neu:**
  - BL-183 (E2, E3): Testlücken nach mutgate M4b r1;
  - BL-184 (E4): roter Test neben erwarteten [QA-PENDING]-Fehlschlägen übersehen.
- **Stand nachgetragen:**
  - BL-57: kein angehängtes Argument in M4b;
  - BL-143: umgesetzt mit K-M4b-4;
  - BL-158: Teil `R/parse.R` umgesetzt, Mutanten `Killed`.
