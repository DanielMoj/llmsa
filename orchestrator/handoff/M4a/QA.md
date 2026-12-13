# QA — M4a (Red Team)

Rolle: QA / Red Team (keine Verdict-Macht; Schweregrade sind Vorschläge für den Reviewer) · Meilenstein: `M4a` · Stand: 13.12.2026 · Fester, geloggter Seed aller neuen QA-Tests: `20261213` (`set.seed(20261213L)`)

## 1. Geprüfter Gegenstand und Kontext

- **Kriterien:** `K-M4a-1`, `K-M4a-2`, `K-M4a-3`, `K-M4a-4`, `K-M4a-5`, `K-M4a-6`, `K-M4a-7` (`orchestrator/handoff/M4a/CRITERIA.json`, `docs/05-ausbau-stufe1-2.md` §M4a) sowie die Festlegungen aus `ADR-069` Nr. 8/9/19/22, `ADR-070` (ACC-5), `ADR-071` Nr. 1 bis 8 (ACC-4, ACC-6 bis ACC-19, ACC-23) und `ADR-072`.
- **Produktdiff seit `plan/M4a`:** `R/failures.R`, `R/report-sections.R`, `R/report.R`, `inst/templates/validation_report.Rmd`, `inst/extdata/llmsa-refusal_2026-12-12/refusal_patterns.csv` (samt `SHA256SUMS` und `QUELLE.txt`), `NAMESPACE`, `man/msa_failures.Rd`, `man/msa_report.Rd`, `vignettes/llm-stability.Rmd`, `NEWS.md`, `_pkgdown.yml`.
- **Gates und Artefakte (nur gelesen):**
  - `orchestrator/state/M4a/gates.json`: Alle M4a-Abnahmetests (`test-m4a-1-precedence-calls.R` bis `test-m4a-7-decomposition.R`) und M4a-Unit-Tests (`test-failures.R`, `test-failures-decomposition.R`, `test-report-sections.R`, `test-report-output-file.R`) sind in `gate-tests.log` grün.
  - Die Fehlschläge in `gate-lint.log`, `gate-tests.log` und `gate-mutgate.log` rühren ausschließlich daher, dass die älteren Simulationsartefakte unter `inst/validation/` (`validation_numeric.rds`, `validation_latent.rds`, `validation_planning.rds`, `validation_m1d.rds`) im Arbeitsbaum fehlen (Vignettenbau `validation.Rmd` sowie M1a/M1b/M1c/M1d-Tests); kein M4a-Test und keine M4a-Produktfunktion ist dort fehlgeschlagen.
  - `orchestrator/state/M4a/shots/`: leer (keine visuellen Artefakte in M4a).

## 2. Red-Team-Suchdimensionen und geprüfte Angriffsflächen

1. **Vorrangfolge, Leerraum- und JSON-Grenzen (`K-M4a-1`, `ACC-4`, `ACC-5`/`ADR-070`, `ACC-6`, `ACC-7`, `ACC-8`, `ACC-11`, `ADR-071` Nr. 4/5):**
   - `http_status` 408 und 504 bei fehlendem `error` (`NA` oder `""`) oder bei `error` mit Präfix `"Empty response:"`: ergibt keinen `timeout`, sondern fällt wie gefordert in die nachgelagerten Ränge (`ok`, `truncated`, `empty`, …).
   - Leerraum-Semantik nach `ACC-6`: `error = "   "` oder `" 	 "` ist belegt (`!is.na & != ""`) und ergibt `backend_error` bzw. mit `http_status = 504` `timeout`; `"Upstream reported: Empty response: no choices."` beginnt nicht mit `"Empty response:"` und wird als `backend_error` eingestuft.
   - `value = " "` (nur Leerraum) ist nach `ACC-6` belegt: ohne `levels` ist der Aufruf `ok` (Rang 2), mit `levels` (sofern `" "` keine Stufe ist) fällt er durch Rang 2, sodass `truncated`, `content_filter`, `empty` und `refusal` Vorrang vor `out_of_scale` (Rang 7) haben.
   - `meta`-JSON-Randformen mit `jsonlite::parse_json()`: verschachteltes `finish_reason` plus Array `["length"]` auf oberster Ebene, `null`, Zahl `123`, unlesbares JSON `{malformed` und `" LENGTH "` (mit Leerzeichen, kein Treffer auf `"length"` -> `empty`, aber `finish_reason` ist als Einzeltext bekannt, daher `status_detail = NA` statt `"finish_reason_unknown"`).
   - Stufensuche (`ambiguous`, Rang 8): Links-nach-rechts-Wortverbrauch bei überlappenden Mehrwortstufen (`"Likely benign and benign"` -> 2 Stufen -> `ambiguous`; `"Likely pathogenic and likely pathogenic"` -> 1 Stufe -> `parse_error`).
   - Importierte `status`-Werte (`not_run` auf ausgeführter Zeile, `ok` mit `value` außerhalb von `levels`), mit und ohne Spalte `status_detail` (`ADR-071` Nr. 3.2), sowie einseitige Spalte `arm` nur in `runs` oder nur im Plan (`ADR-071` Nr. 4).
   - RNG-Isolation: `msa_failures()` verändert `.Random.seed` nicht.

2. **Clopper-Pearson-Grenzen, Leereingaben und Extremgewichte (`K-M4a-2`, `K-M4a-3`, `K-M4a-5`, `ADR-071` Nr. 3.3, Nr. 7):**
   - Leerer Lauf (`0` Zeilen in `runs`, kein Plan) mit `by = c("model", "prompt")` (`0` Zeilen in `$summary`, exakte Spaltentypen `integer` und `double`) und `by = character()` (`1` Zeile mit `0L` und `NA_real_`), kombiniert mit leerer `labels`-Tabelle (`0` Zeilen -> `status = "validated"`, `n_labelled = 0L`, viermal `NA_real_`).
   - Subnormale Auswahlwahrscheinlichkeiten (`prob = 1e-310` und `3e-310`): Die Skalierung `min(prob[selected]) / prob[selected]` in `msa_failure_validation()` verhindert `1 / prob`-Überlauf nach `Inf`/`NaN` und liefert exakte gewichtete Precision (`0.75`) und Recall (`0.5`).
   - Zufällige Fuzz-Läufe (45 Kombinationen aus Planabdeckung, fehlender `response`-Spalte, `by`-Gruppierungen, `conf_level` und `levels`): exakte Übereinstimmung mit unabhängigem Klassifikations-Orakel, Clopper-Pearson-Vergleich gegen `stats::binom.test()` und `identical()`-Invarianz von Itemzahlen und `$decomposition` beim Entfernen von `backend_error`, `timeout` und `not_run` (`K-M4a-3`).

3. **Varianzzerlegung und Berichtsabschnitte (`K-M4a-6`, `K-M4a-7`, `ADR-071` Nr. 3.1, Nr. 6):**
   - Fuzzing der Ereignisschwelle (`min_events = 10L * parameters`) und der Trennungsprüfung (`too_few_events` strikt vor `separation`) über 40 zufällige Faktor- und Ausfallkonfigurationen mit eingestreuten Backendfehlern.
   - End-to-End-HTML-Bericht (`msa_report(..., sections = list(f1, f2))`) unter `options(OutDec = ",", scipen = -3L)` mit Zählungen `>= 100000` (keine wissenschaftliche Notation `1e+05`), Dezimalpunkt in Prozentwerten (`90.0 %`), Wiederherstellung von `OutDec` und Maskierung von Markdown-/HTML-Sonderzeichen (`|`, `&`, `<tag>`, `` ` ``, `*`, `_`, `[`, `]`, ``) in Kennungen.

## 3. Befunde (rote Tests)

Keine produktseitigen Gegenbeispiele oder Spezifikationsverletzungen gefunden (`0` rote Befunde). Alle neuen Red-Team-Tests unter `tests/e2e/test-m4a-qa-e2e.R` und `tests/fuzz/test-m4a-qa-fuzz.R` sind reproduzierbar grün.

| ID | Testpfad | Beobachtet / Erwartet | Schwere-Vorschlag |
|---|---|---|---|
| — | `tests/e2e/test-m4a-qa-e2e.R`, `tests/fuzz/test-m4a-qa-fuzz.R` | Alle E2E- und Fuzz-Prüfungen zu `K-M4a-1` bis `K-M4a-7` sowie `ADR-070` und `ADR-071` bestehen ohne Abweichung. | — |

## 4. Testausführung und Seed-Protokoll

- **Fester Seed:** `20261213` (`set.seed(20261213L)` in jedem Testblock von `tests/e2e/test-m4a-qa-e2e.R` und `tests/fuzz/test-m4a-qa-fuzz.R`).
- **Neue Testdateien:**
  - `tests/e2e/test-m4a-qa-e2e.R` (`QA-M4a-E2E-1`, `QA-M4a-E2E-2`, `QA-M4a-E2E-3`)
  - `tests/fuzz/test-m4a-qa-fuzz.R` (`QA-M4a-FUZZ-1`, `QA-M4a-FUZZ-2`)
- **Ergebnis der neuen M4a-QA-Suiten:**

```
tests/e2e/test-m4a-qa-e2e.R: 3 Blöcke, 55 PASS, 0 FAIL, 0 ERROR, 0 SKIP, 0 WARN
tests/fuzz/test-m4a-qa-fuzz.R: 2 Blöcke, 1238 PASS, 0 FAIL, 0 ERROR, 0 SKIP, 0 WARN
```
