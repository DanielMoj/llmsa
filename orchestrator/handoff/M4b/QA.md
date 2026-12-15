# QA — M4b (Red Team)

Rolle: QA / Red Team (keine Verdict-Macht; Schweregrade sind Vorschläge für den Reviewer) · Meilenstein: `M4b` · Stand: 15.12.2026 · Fester, geloggter Seed aller neuen QA-Tests: `20261215` (`set.seed(20261215L)`).

---

## 1. Untersuchte Gegenstände & Kontextmanifest

Gelesen und gegen die Implementierung geprüft wurden:

1. **Verträge & Regeln:** `AGENTS.md`, `IMPLEMENTATION-RULES.md`, `contracts/PROTOCOLS.md`, `orchestrator/handoff/M4b/CRITERIA.json`, `orchestrator/handoff/M4b/PLAN.md`, `orchestrator/handoff/M4b/PLAN-REVIEW.md`, `orchestrator/handoff/M4b/verdict-plan.json`, `PROGRESS.md`.
2. **Spezifikation & ADRs:** `docs/05-ausbau-stufe1-2.md` (§M4b: `K-M4b-1` bis `K-M4b-5`, Nr. 1 bis Nr. 3, Dokumentation & Hilfeseiten), `docs/decisions/ADR-069-betreiberentscheidungen-vor-block-1.md`, `docs/decisions/ADR-074-m4b-acc-18-vektorpruefung-parser-transitions.md`, `docs/decisions/ADR-075-m4b-reviewer-auslegungen.md`, sowie die Anker `reference/anchors/ANK-38.json` und `reference/anchors/ANK-99.json`.
3. **Gates & Logs:** `orchestrator/state/M4b/gates.json`, `gate-tests.log`, `gate-lint.log`, `gate-trace.log`, `gate-territory.log`, `gate-mutgate.log`.
   - In `gates.json` nach BUILD (Basis `3f8c3c392b49e6ea92a9547ff9958bee50f1eef5`, Stand `68a482ed846eecce5d3704d3025517a78e5917fc`) waren `spec`, `trace`, `territory`, `preflight`, `lint` (`R CMD check` mit `Status: 1 NOTE` + zweiter Lauf ohne `Suggests`) und `golden-adr` grün (`pass`).
   - `tests` und `mutgate` zeigten exakt die nach `docs/05-ausbau-stufe1-2.md` §M4b Nr. 3.4, `ADR-069` Nr. 11 und `ADR-075` Nr. 5 bis zur QA-Phase erwarteten `[QA-PENDING]`-Fehlschläge in `tests/fuzz/test-m3d-qa-fuzz.R` (Zeile 45 und Zeile 79) sowie `tests/fuzz/test-m4p-qa-fuzz.R` (Zeilen 148–153), weil diese beiden Fuzz-Tests aus M3d/M4p vor M4b für Vektoren der Länge $\ge 2$ noch `NA_character_` bzw. einen Fehler erwarteten.
4. **Produktdiff seit `plan/M4b`:** `R/parse.R`, `R/parse-lenient.R`, `R/parse-sensitivity.R`, `NAMESPACE`, `man/msa_parse_sensitivity.Rd`, `man/parsers.Rd`, `man/msa_failures.Rd`, `man/msa_run.Rd`, `vignettes/llm-stability.Rmd`.
5. **Visuelle Artefakte:** In M4b entstehen keine neuen Bild-/HTML-Artefakte; die Textausgabe von `print.msa_parse_sensitivity()` (`Parser counts:` und `Changes relative to the first parser:` ohne Zeilennummern, unsichtbare Rückgabe von `x`) wurde geprüft.

---

## 2. Anpassung der `[QA-PENDING]`-Fuzz-Tests (docs/05 §M4b Nr. 3.4, ADR-069 Nr. 11, ADR-075 Nr. 5, ACC-18)

Gemäß Spezifikation (`docs/05-ausbau-stufe1-2.md` §M4b Nr. 3.4) und `ADR-075` Nr. 5 wurden ausschließlich die drei dort benannten Stellen in den bestehenden Fuzz-Tests auf das neue elementweise Verhalten ab Länge 2 (`K-M4b-4`) umgestellt:

- `tests/fuzz/test-m3d-qa-fuzz.R`:
  - Zeile 45: `expect_identical(pc_ww(c("Benign", "Pathogenic")), c("Benign", "Pathogenic"))` (statt `NA_character_`).
  - Zeile 79: `c('{"class":"VUS"}', '{"class":"Benign"}')` aus `adversarial_invalid` herausgenommen und als eigene Vektorprüfung `expect_identical(expect_no_warning(pj(c('{"class":"VUS"}', '{"class":"Benign"}'))), c("VUS", "Benign"))` direkt davor verankert.
- `tests/fuzz/test-m4p-qa-fuzz.R`:
  - Zeilen 148–153: Für alle drei Stufen von `parse_number()` (`warn`, `na`, `first`) wird für `p(c("1.5", "2.5"))` geprüft, dass `value` gleich `c(p("1.5"), p("2.5"))` ist und `warnings` der Verkettung der Einzelwarnungen entspricht.

---

## 3. Red-Team-Prüffelder & neue QA-Testsuiten (`Seed = 20261215`)

Es wurden zwei neue QA-Testdateien im QA-Territorium angelegt:

### 3.1 `tests/e2e/test-m4b-qa-e2e.R`
- **`QA-M4b-E2E-1` (`msa_design` $	o$ `msa_run` $	o$ `msa_parse_sensitivity` End-to-End):**
  - Prüft das Zusammenspiel von `msa_run(..., parse = p_sub, parse_by_prompt = list(P_json = p_len))` mit anschließender Auswertung durch `msa_parse_sensitivity()`.
  - Rückwärts permutierte Zeilenreihenfolge von `runs` (`rev(seq_len(nrow(runs)))`) + ein nicht ausgeführter geplanter Aufruf in `attr(runs, "design")`: prüft, dass `$values` exakt die Zeilenreihenfolge von `runs` bewahrt und mit dem in `msa_run()` verwendeten Prompt-Parser-Paar `identical(out$values[[6L]], runs_perm$value)` liefert (`K-M4b-1`), während `$counts` und `$failures` den nicht ausgeführten Plan-Aufruf als `n_not_run = 1L` zählen.
  - Prüft Kollisionssicherheit, wenn Parsernamen in `parsers` mit Schlüsselspalten kollidieren (`names(parsers) = c("block", "value", "lenient", "warn_choice")`) und eine Prompt-Liste zusätzliche, in `runs$prompt_id` nicht vorkommende Einträge (`P_unused`) besitzt.
  - Prüft Warnungszählung (`n_warnings > 0` bei implizitem `parse_choice(levels)` ohne Weiterreichung der Warnung nach außen), Unverändertheit von `runs` (`serialize`) und `.Random.seed` sowie den `print.msa_parse_sensitivity()`-Vertrag.
- **`QA-M4b-E2E-2` (`parse_lenient` Grenz- und Kodierungsfälle):**
  - Prüft Latin-1-kodierte Eingaben, Labels und Synonyme (`iconv(..., to = "latin1")`) mit Umlauten/Sonderzeichen (`Mäßig`, `Groß`, `über`/`ÜBER`) gegen UTF-8-Normalisierung und exakte Rückgabe des Eintrags aus `levels`.
  - Prüft die feste Reihenfolge `(a) fences` vor `(b) json` an R-Markdown-Codeblöcken mit geschweiften Klammern in der Sprachangabe (` ```{r}
{"val": "GA"}
```
{"val": "42"} `): mit `fences` + `json` wird `{r}` entfernt und `"GA"` gelesen; ohne `fences` ist das erste `{` das ungültige `{r}`, sodass der Text unverändert bleibt und `NA_character_` ergibt.
  - Prüft mehrfache Codeblöcke (nur zwischen erster und zweiter ` ``` `-Zeile), eingerückte ` ``` `-Zeilen (kein Zeilenanfang), leere Codeblöcke, JSON-Strings mit geschweiften Klammern und maskierten Anführungszeichen vor dem Zielfeld, doppelte JSON-Schlüssel (erster Treffer gewinnt), numerische JSON-Feldwerte (`-0.5`), reguläre Ausdrücke/Sonderzeichen im Label (`A+B.C?` wird wörtlich verglichen) sowie ASCII-Leerzeichen (`space`, `	`, ``, `
`, `\f`, `\v`) gegen Unicode-Leerzeichen (`U+00A0` NBSP wird nicht getrimmt).
- **`QA-M4b-E2E-3` (`msa_parse_sensitivity` mit `type = "numeric"`, partiellen Fit-Fehlern und `...`-Weiterreichung):**
  - Prüft auf einem Lauf mit mehrdeutigen Zahlenantworten (`"either 1.5 or 2.5"`), dass `parse_number(ambiguous = "na")` und `parse_number(ambiguous = "first")` unterschiedliche `msa_grr`-Objekte liefern, zwei gleiche Parser identische `msa_grr`-Objekte liefern (`K-M4b-2`), ein komplett fehlschlagender Parser die Fehlermeldung als Text (`character(1)`) in `$grr$broken` ablegt ohne nachfolgende Fits zu blockieren, und `interactions = FALSE` über `...` exakt wie im direkten `msa_grr(msa_fit(...))`-Aufruf wirkt.

### 3.2 `tests/fuzz/test-m4b-qa-fuzz.R`
- **`QA-M4b-FUZZ-1` (`parse_lenient` gegen unabhängiges Schritt-für-Schritt-Orakel über alle 16 Regel-Teilmengen):**
  - Vergleicht `parse_lenient()` für alle $2^4 = 16$ Teilmengen von `c("fences", "json", "case", "synonyms")` (inklusive zufälliger Permutationen der Reihenfolge in `rules`, mit/ohne `field`, mit/ohne `aliases` als benannter Vektor oder Liste) auf 120 zufällig kombinierten, verschachtelten Fences-/JSON-/Whitespace-/NA-Eingaben gegen ein unabhängiges Referenzorakel (`qa_m4b_oracle_lenient_scalar`).
- **`QA-M4b-FUZZ-2` (Elementweise Vektor-Invariante `K-M4b-4` über alle 5 Parserfamilien):**
  - Prüft für `parse_identity`, `parse_number` (`.` und `,`, Stufen `warn`, `na`, `first`), `parse_choice` (implizit mit Warnung, `whole_word = FALSE`, `whole_word = TRUE`), `parse_json_field` und `parse_lenient` (vollständig und `rules = character()`) über zufällige Vektoren der Länge 2 bis 12 (inklusive benannter Vektoren, `factor`-Eingaben und `NA`), dass `p(x)` exakt `c(p(x[1]), ..., p(x[n]))` ohne Namen liefert und die ausgelösten Warnungen/Meldungen in Reihenfolge, Klasse, Text und `conditionCall(w) == NULL` exakt der Verkettung der Einzelaufrufe entsprechen.
- **`QA-M4b-FUZZ-3` (`msa_parse_sensitivity` Übergangs- und Zählinvarianten):**
  - Prüft über 20 zufällige Läufe mit 4 Parsern (inklusive Parsern, die mehrere Warnungen pro Zeile auslösen, Fehler werfen, Vektoren der Länge 2 zurückgeben oder Werte außerhalb von `levels` liefern) sowie optionalen nicht ausgeführten Plan-Aufrufen:
    1. Nicht-Formatfehler (`not_run`, `timeout`, `backend_error`, `truncated`, `content_filter`, `empty`, `refusal`), bei denen weder Referenz- noch Vergleichsparser `ok` liefern, behalten ihren Status unverändert (`docs/05` §M4b Nr. 1.2).
    2. Für jeden Vergleichsparser gelten in `$resolved` exakt die Mengengleichungen für `format_errors`, `resolved`, `prop_resolved`, `new_failures` und `changed_values`.

---

## 4. Befunde (rote Tests)

**Keine Befunde.** Alle Spezifikationsanforderungen (`K-M4b-1` bis `K-M4b-5`), Protokollgrenzen, Fehlerpfade (`conditionCall == NULL`) und Invarianten werden von der Implementierung eingehalten.

| ID | Testpfad | Beobachtet / Erwartet | Schwere-Vorschlag |
| :--- | :--- | :--- | :--- |
| — | — | Keine Abweichungen zwischen beobachtetem und erwartetem Verhalten gefunden. | — |

---

## 5. Ausführungsergebnisse

- **Fester Seed:** `20261215` (`set.seed(20261215L)` in allen Testblöcken von `tests/e2e/test-m4b-qa-e2e.R` und `tests/fuzz/test-m4b-qa-fuzz.R`)
- **Ergebnis der angepassten und neuen QA-Suiten sowie der Gesamtsuiten `tests/e2e` und `tests/fuzz`:**

```
tests/fuzz/test-m3d-qa-fuzz.R: 2 Blöcke, 195 PASS, 0 FAIL, 0 ERROR, 0 SKIP, 1 WARN
tests/fuzz/test-m4p-qa-fuzz.R: 3 Blöcke, 5003 PASS, 0 FAIL, 0 ERROR, 0 SKIP, 0 WARN
tests/e2e/test-m4b-qa-e2e.R:   3 Blöcke, 51 PASS, 0 FAIL, 0 ERROR, 0 SKIP, 0 WARN
tests/fuzz/test-m4b-qa-fuzz.R: 3 Blöcke, 1648 PASS, 0 FAIL, 0 ERROR, 0 SKIP, 0 WARN
Gesamtsuite tests/e2e:        46 Blöcke, 3296 PASS, 0 FAIL, 0 ERROR, 0 SKIP, 0 WARN
Gesamtsuite tests/fuzz:       31 Blöcke, 16453 PASS, 0 FAIL, 0 ERROR, 0 SKIP, 1 WARN
```
