# QA — M4q (Red Team)

Rolle: QA / Red Team (keine Verdict-Macht; Schweregrade sind Vorschläge für den Reviewer) · Meilenstein: `M4q` · Stand: 09.12.2026 · Fester, geloggter Seed aller neuen QA-Tests: `20261209` (`set.seed(20261209L)`)

## 1. Geprüfter Kontext und Artefakte

- **Manifest & Verträge:** `AGENTS.md`, `IMPLEMENTATION-RULES.md`, `contracts/PROTOCOLS.md`, `orchestrator/handoff/SCHEMA.md`, `orchestrator/handoff/M4q/CRITERIA.json`, `orchestrator/handoff/M4q/PLAN.md`, `orchestrator/handoff/M4q/PLAN-REVIEW.md`, `docs/05-ausbau-stufe1-2.md` (§M4q, K-M4q-1 bis K-M4q-7), `docs/decisions/ADR-063-betreiberentscheidungen-vor-m4q.md`, `docs/decisions/ADR-064-m4q-reviewer-auslegungen.md`, `reference/anchors/ANK-36.json`, `reference/anchors/ANK-96.json`.
- **Produktdiff seit `plan/M4q`:** `R/design.R`, `R/utils.R`, `R/plan.R`, `inst/templates/validation_report.Rmd`, `inst/validation/m1d/findings.R`, `inst/validation/sim/ordinal_recovery_convergence.csv`, `inst/validation/sim/ordinal_recovery_convergence_diagnostics.csv`, `inst/validation/m1d/README.md`, `vignettes/validation.Rmd`, `.Rbuildignore`, `NEWS.md`, `PROGRESS.md`, `BACKLOG.md`, `man/llmsa-package.Rd`, `man/msa_design.Rd`, `man/msa_run.Rd` sowie die Abnahme- und Unit-Tests zu M4q.
- **Gates & Logs (nur gelesen):** `orchestrator/state/M4q/gates.json` (`result: "pass"`, `lint: "pass"`, `tests: "pass"`, `deps: "pass"`, `trace: "pass"`, `territory: "pass"`, `mutgate: "pass"`, `golden-adr: "pass"`, `mutfull: "pass"`) und zugehörige `gate-*.log`-Dateien.
- **Visuelle Artefakte:** `orchestrator/state/M4q/shots/` geprüft (leer; HTML-Berichtsausgaben zu Abschnitt 3, 7 und 9 direkt aus dem echten R-Markdown-/Pandoc-Renderpfad von `msa_report()` geprüft).

## 2. Befunde

Keine offenen Produktbefunde (`0 blocking`, `0 minor`, `0 nit`). Alle untersuchten Gegenbeispiel-Kandidaten an Nutzerflüssen, Protokollgrenzen, Extremwerten, Kodierungen, Seeds und Kombinationen erfüllen die Spezifikation K-M4q-1 bis K-M4q-7 sowie die Festlegungen aus ADR-063 und ADR-064.

| ID | Testpfad | Kriterium | Beobachtet / Erwartet | Schwere-Vorschlag |
| --- | --- | --- | --- | --- |
| — | `tests/e2e/test-m4q-qa-e2e.R`, `tests/fuzz/test-m4q-qa-fuzz.R` | K-M4q-1 .. K-M4q-7 | Beobachtet = Erwartet (keine Abweichung in allen E2E- und Fuzz-Prüfungen mit festem Seed `20261209`). | — (kein Befund) |

## 3. Neue QA-Testsuiten (`tests/e2e/` und `tests/fuzz/`)

### `tests/e2e/test-m4q-qa-e2e.R` (Seed `20261209`)

1. **`QA-M4q-E2E-1` (`msa_design` Fehlende Vorlagen & genutzte Feldwerte + RNG-Schutz + `msa_run` `prompt_hash`, K-M4q-1 & K-M4q-2):**
   - Prüft die kombinierte Fehlermeldung von `msa_design()` bei gleichzeitigem `NA_character_`-Template, einer Spalte mit $> 10$ betroffenen Items (exakt die ersten 10 `item_id`s in Zeilenreihenfolge plus Gesamtanzahl `11`; Items 11 und 12 erscheinen nicht) und mehreren Feldtypen (`NA_character_`, `NaN`, `NA_integer_`, `NA`, `addNA(factor(...))`, Spaltenname mit Leerzeichen in Doppelklammern `{{gene symbol}}`).
   - Verifiziert über alle Stufen von `placeholders` (`NULL`, `"warn"`, `"error"`, `"keep"`), dass der Abbruch vor der Warnung/Fehlermeldung zu unbekannten Platzhaltern (`{unknown_field}`) und vor jeder Veränderung von `.Random.seed` erfolgt (`call. = FALSE`).
   - Prüft für gültige Eingaben mit ungenutzten `NA`/`NaN`/`addNA`-Spalten, literalem `"NA"`, leerem String `""`, Latin-1-kodierten Item-Texten sowie eingebetteten Zeilenumbrüchen (LF `0x0A`, CRLF `0x0D 0x0A`, CR `0x0D`) den vollständigen Lauf durch `msa_design()` und `msa_run()`, einschließlich exakter Übereinstimmung von `runs$prompt_hash` mit beiden Referenzwegen (`writeBin` + `tools::md5sum` und `digest::digest(..., algo = "md5", serialize = FALSE)` über UTF-8-Bytes plus `0x0a`).
2. **`QA-M4q-E2E-2` (`msa_plan` Randfälle & `msa_report` HTML-Abschnitte 3 und 7, K-M4q-3, K-M4q-4 & K-M4q-5):**
   - Prüft `msa_plan()` am oberen Rand Item-Varianz $= 0$ (`grr_true == 100`, `estimate == 100` in `attr(plan, "replicates")`), endliche `empse`, `mcse_bias`, `mcse_empse` bei `nsim = 2` gegen `sd(z)` bzw. `sd(z) / sqrt(2)`, `NA`-Ausgabe bei `nsim = 1`, einzeiligen `print.msa_plan()`-Rückgabevertrag (`invisible(x)`, Zeile `true %GRR (study variation): 100.0 %`) sowie die Zurückweisung komplexer `nsim`-Werte (`2+0i`, `1+2i`, `0i`, `NA_complex_`) mit ``"`nsim` must be a positive integer."``.
   - Rendert drei HTML-Berichte über `msa_report()` und prüft in Abschnitt 3 das kursive `<p><em>Not assessed in this validation.</em></p>` ohne `<pre>`/`<code>` bei `boot = NULL` bzw. die `<caption>Parametric bootstrap, 6 replicates, 95 % percentile intervals.</caption>` bei übergebenem `msa_boot()`-Objekt sowie in Abschnitt 7 das Auftreten des `R_4s`-Lesartsatzes (`"range"` vs. `"westgard"`) genau dann, wenn `"R_4s" %in% control_chart$rules`.
3. **`QA-M4q-E2E-3` (`m1d_convergence_sensitivity` Offline-Fallback & Provenienz, K-M4q-6 & K-M4q-7):**
   - Simuliert in einem isolierten Verzeichnis ohne `ordinal_recovery_replicates.csv` den Paket-Fallback auf `ordinal_recovery_convergence.csv` und `ordinal_recovery_convergence_diagnostics.csv`, prüft `available == TRUE`, `source == "results"`, Zeilenzahlen (`50` bzw. `4`), Spaltenschemata (ohne angehängtes `replicates_sha256` in den zurückgegebenen Dataframes) und vergleicht Werte sowie `replicates_sha256` mit der direkten Auswertung der Replikatdatei im Repo.

### `tests/fuzz/test-m4q-qa-fuzz.R` (Seed `20261209`)

1. **`QA-M4q-FUZZ-1` (Randomisierte `msa_design`-Tabellen & Templates, K-M4q-1):**
   - 80 zufällige Kombinationen aus Item-Tabellen ($N \in \{3, 10, 11, 14\}$) mit Unicode-/Sonderzeichen-Spaltennamen (`gene symbol`, `1st_col`, `_under`, `a-b`, `Größe`), zufällig injizierten `NA`-, `NaN`- und `addNA()`-Faktorwerten sowie Templates mit einfachen/doppelten Klammern, unbekannten Platzhaltern und `NA_character_`-Vorlagen. Prüft gegen eine unabhängige Referenzfunktion für genutzte Spalten, dass Fehlermeldungen exakt die betroffenen Prompts, Spalten, bis zu 10 Item-IDs und bei $>10$ Items die Gesamtzahl nennen.
2. **`QA-M4q-FUZZ-2` (Randomisiertes UTF-8-/Latin-1-/Zeilenumbruch-Fuzzing für `hash_text`, K-M4q-2):**
   - 120 zufällig generierte Strings aus ASCII, Steuerzeichen (TAB `0x09`, VT `0x0B`, FF `0x0C`), gemischten Zeilenenden (LF, CRLF, CR, doppelte LF, CR+CRLF), Umlauten, griechischen/mathematischen Symbolen, CJK und 4-Byte-Emojis sowie explizite Latin-1-Strings; prüft für jeden String die Identität von `llmsa:::hash_text()` mit beiden unabhängigen MD5-Referenzwegen.
3. **`QA-M4q-FUZZ-3` (Schema-, Schlüssel- und Provenienz-Korruptionsfuzzing für `m1d_convergence_sensitivity`, K-M4q-6):**
   - Erzeugt über `m1d_write_convergence_sensitivity()` ein gültiges CSV-Paar und injiziert systematisch 13 Korruptionsfälle (negative Zählwerte `n = -1`, `nonconverged = -2`, `singular_unknown = -1`, nicht-ganzzahlige Zähler `"1.5"`, leere Schlüsselzellen, doppelte Schlüssel in `tables` und `diagnostics`, ungültige oder zwischen beiden Dateien abweichende `replicates_sha256`, Zusatzspalten, leere Tabellen). Prüft, dass jeder Fall mit einem benannten Fehler abgewiesen wird.

## 4. Ausführungsergebnis

```text
tests/e2e/test-m4q-qa-e2e.R: 3 Blöcke, 196 PASS, 0 FAIL, 0 ERROR, 0 SKIP, 0 WARN
tests/fuzz/test-m4q-qa-fuzz.R: 3 Blöcke, 1063 PASS, 0 FAIL, 0 ERROR, 0 SKIP, 0 WARN
Gesamtsuite tests/e2e: 37 Blöcke, 1300 PASS, 0 FAIL, 0 ERROR, 0 SKIP, 0 WARN
Gesamtsuite tests/fuzz: 23 Blöcke, 11821 PASS, 0 FAIL, 0 ERROR, 0 SKIP, 1 WARN
```
