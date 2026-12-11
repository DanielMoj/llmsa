# QA — M4r (Red Team)

Rolle: QA / Red Team (keine Verdict-Macht; Schweregrade sind Vorschläge für den Reviewer) · Meilenstein: `M4r` · Stand: 11.12.2026 · Fester, geloggter Seed aller neuen QA-Tests: `20261211` (`set.seed(20261211L)`)

## 1. Geprüfter Kontext und Artefakte

- **Manifest & Verträge:** `AGENTS.md`, `IMPLEMENTATION-RULES.md`, `contracts/PROTOCOLS.md`, `orchestrator/handoff/SCHEMA.md`, `orchestrator/handoff/M4r/CRITERIA.json`, `orchestrator/handoff/M4r/PLAN.md`, `orchestrator/handoff/M4r/PLAN-REVIEW.md`, `docs/05-ausbau-stufe1-2.md` (§M4r, K-M4r-1 bis K-M4r-5), `docs/decisions/ADR-065-betreiberentscheidungen-vor-m4r.md`, `docs/decisions/ADR-066-m4r-reviewer-auslegungen.md`, `reference/anchors/ANK-37.json`, `reference/anchors/ANK-96.json`.
- **Produktdiff seit `plan/M4r`:** `R/agreement.R`, `inst/templates/validation_report.Rmd`, `vignettes/validation.Rmd`, `NEWS.md`, `PROGRESS.md` sowie die Abnahme- und Unit-Tests zu M4r (`tests/acceptance/setup-m4r.R`, `tests/acceptance/test-m4r-1-agreement-levels.R` bis `test-m4r-5-report-counts-section.R`, `tests/testthat/test-agreement-m4r.R`, `tests/testthat/test-bias-m4r.R`, `tests/testthat/test-report-m4r.R`).
- **Gates & Logs (nur gelesen):** `orchestrator/state/M4r/gates.json` (`result: "pass"`, `lint: "pass"`, `tests: "pass"`, `deps: "pass"`, `trace: "pass"`, `territory: "pass"`, `mutgate: "pass"` mit Vorlauf und `mutation_deferred: true`, `golden-adr: "pass"`, `mutfull: "pass"`) und zugehörige `gate-*.log`-Dateien.
- **Visuelle Artefakte:** `orchestrator/state/M4r/shots/` geprüft (leer; HTML-Berichtsausgaben zu Abschnitt 2, 4 und 5 direkt aus dem echten R-Markdown-/Pandoc-Renderpfad von `msa_report()` geprüft).

## 2. Befunde

Keine offenen Produktbefunde (`0 blocking`, `0 minor`, `0 nit`). Alle untersuchten Gegenbeispiel-Kandidaten an Nutzerflüssen, Protokollgrenzen, Extremwerten, IEEE-754-Exponentenrändern, Typ- und Sortierkombinationen sowie Seeds erfüllen die Spezifikation K-M4r-1 bis K-M4r-5 sowie die Festlegungen aus ADR-065 und ADR-066.

| ID | Testpfad | Kriterium | Beobachtet / Erwartet | Schwere-Vorschlag |
| --- | --- | --- | --- | --- |
| — | `tests/e2e/test-m4r-qa-e2e.R`, `tests/fuzz/test-m4r-qa-fuzz.R` | K-M4r-1 .. K-M4r-5 | Beobachtet = Erwartet (keine Abweichung in allen E2E- und Fuzz-Prüfungen mit festem Seed `20261211`). | — (kein Befund) |

## 3. Neue QA-Testsuiten (`tests/e2e/` und `tests/fuzz/`)

### `tests/e2e/test-m4r-qa-e2e.R` (Seed `20261211`)

1. **`QA-M4r-E2E-1` (`msa_agreement` Skalenprüfung, Prioritätsordnung und Randtypen, K-M4r-1 & ADR-066 Nr. 2):**
   - Prüft fehlerhafte `levels`-Skalen über alle Referenzformen (`NULL`, Spaltenname, benannter Vektor, `data.frame`, sowie ungültige Referenzspalte), alle `weights`-Stufen (`"unweighted"`, `"linear"`, `"quadratic"`) und beide `fleiss`-Werte (`FALSE`, `TRUE`): Einzel-`NA`-Varianten (`NA`, `NA_character_`, `NA_integer_`, `NA_real_`, `factor(NA, exclude = NULL)`), Mehrfachduplikate, leere Strings `""`, Strings mit eingebetteten Anführungszeichen (`'q"1'`), Faktoren mit `addNA()` und numerische Skalen mit gleicher Textdarstellung (`c(1, 2, 0.1 + 0.2, 0.3)`).
   - Verifiziert, dass die Fehlermeldung `levels` und jedes doppelte Label exakt einmal in `encodeString(..., quote = '"')`-Form nennt (`call. = FALSE`), ohne vorangehende Warnungen oder Meldungen, und dass die Prüfungen von `weights`, `fleiss` und `runs`-Spalten vor `levels` sowie die Referenzauflösung nach `levels` liegen.
   - Prüft gültige Randskalen (Faktor mit unbenutztem `NA`-Level, leere Skala `character(0)`, einelementige Nicht-`NA`-Skala `"B"`).
2. **`QA-M4r-E2E-2` (`msa_bias` Kombinationsfälle aus Steigungsunterlauf, zwei konstanten Zielgrößen und Bedingungsreihenfolge, K-M4r-2, K-M4r-3 & K-M4r-4):**
   - Prüft den kombinierten Extremfall mit zwei Referenzwerten (`0` und `1e200`) und je zwei identischen Replikaten pro Item: `linearity` ($N = 4$, `df = 2`, Residuenstreuung 0) und `linearity_item_means` ($g = 2$, `df = 0`, keine Residuenfreiheitsgrade) erleiden beide einen Steigungsunterlauf auf `0` bei skaliertem Koeffizienten `b != 0`, bewahren das Achsenmaß `1e-200` innerhalb `ANK-TOL.package_compare`, geben sowohl die Steigungsunterlauf-Meldung als auch die jeweilige Freiheitsgrad-/Residuenmeldung in `messages` und `linearity_note` aus und ordnen `by_condition` nach `(model_id, prompt_id)`.
   - Prüft den Fall, in dem `linearity` ($N = 3$) nicht-konstante Zielgrößen hat, während `linearity_item_means` ($g = 2$) exakt konstante Itemmittel besitzt, sowie den Schwellenrand `SE < 10 * eps * |mean|` vs. `SE > 10 * eps * |mean|` bei $N = 2$: Der Zusatzsatz `"R-squared is undefined for numerically constant targets."` steht genau bei numerisch konstanten Zielgrößen mit zwei Beobachtungen unmittelbar hinter dem bestehenden Satz in derselben Meldung und in `linearity_note`.
3. **`QA-M4r-E2E-3` (`msa_report` HTML-Rendering für Abschnitt 2 und Abschnitt 5, K-M4r-2, K-M4r-3 & K-M4r-5):**
   - Rendert über `msa_report()` echte HTML-Berichte ohne `runs` (`runs = NULL`) und mit umgeordneten `runs` sowie einem `msa_bias()`-Objekt mit Steigungsunterlauf.
   - Verifiziert in Abschnitt 2 ohne `runs` den kursiven Absatz `<p><em>Not assessed in this validation.</em></p>` außerhalb jedes `<pre>`/`<code>`-Blocks (analog Abschnitt 4), in Abschnitt 2 mit `runs` die `knitr::kable()`-Tabelle mit `<caption>Planned and valid responses per prompt variant and model.</caption>` samt `counts-note`-Satz, und in Abschnitt 5 die nach `(model_id, prompt_id)` geordnete `by_condition`-Tabelle sowie den Steigungsunterlauf-Satz in `linearity_note`.

### `tests/fuzz/test-m4r-qa-fuzz.R` (Seed `20261211`)

1. **`QA-M4r-FUZZ-1` (Randomisiertes Skalen-Fuzzing für `msa_agreement`, K-M4r-1):**
   - 120 zufällige Skalen der Längen $0$ bis $7$ über die Typen `character`, `numeric` (inkl. `0`, `-0`, `0.1 + 0.2`, `0.3`, `NaN`, `Inf`, `-Inf`, `NA_real_`), `integer`, `logical`, `factor` und `addNA(factor(...))`. Prüft gegen das unabhängige Text-Orakel `as.character(levels)`, dass genau die Skalen mit fehlendem oder doppeltem Textwert abgewiesen werden und alle gültigen Skalen ihren Originaltyp in `$levels` bewahren.
2. **`QA-M4r-FUZZ-2` (Randomisiertes Exponenten- und Steigungsunterlauf-Fuzzing für `msa_bias`, K-M4r-2):**
   - 60 zufällige Datensätze mit Zweierpotenz-Skalen $u \in \{2^{500}, 2^{550}, 2^{600}, 2^{700}\}$ und $v \in \{2^{-700}, 2^{-650}, 2^{-600}, 2^{-564}, 2^{-530}\}$ (inklusive subnormaler Steigungen, Unterlauf auf `0` und symmetrischer Konstruktionen mit exakt $b = 0$ auf den skalierten Daten). Prüft `intercept` und `t_intercept` für `linearity` und `linearity_item_means` gegen die geschlossene OLS-Formel und `stats::lm()` auf den skalierten Daten sowie das exakte Auftreten der Steigungsmeldung.
3. **`QA-M4r-FUZZ-3` (Randomisiertes Bedingungs- und Permutations-Fuzzing für `msa_bias`, K-M4r-3):**
   - 40 zufällige Designs ($18$ bis $30$ Zeilen) über `character`-, `numeric`- und `factor`-Kennungen (mit nicht-alphabetischer Level-Reihenfolge, unbenutzten Levels, `NA` in `prompt_id` und/oder `model_id` sowie gestreuten `NA`-Antworten). Prüft die Sortierordnung von `by_condition` gegen das Rang-Orakel sowie die Invarianz der Zeilen und Meldungen unter zufälligen Zeilenpermutationen.

## 4. Ausführungsergebnis

```text
tests/e2e/test-m4r-qa-e2e.R: 3 Blöcke, 1890 PASS, 0 FAIL, 0 ERROR, 0 SKIP, 0 WARN
tests/fuzz/test-m4r-qa-fuzz.R: 3 Blöcke, 1746 PASS, 0 FAIL, 0 ERROR, 0 SKIP, 0 WARN
Gesamtsuite tests/e2e: 40 Blöcke, 3190 PASS, 0 FAIL, 0 ERROR, 0 SKIP, 0 WARN
Gesamtsuite tests/fuzz: 26 Blöcke, 13567 PASS, 0 FAIL, 0 ERROR, 0 SKIP, 1 WARN
```
