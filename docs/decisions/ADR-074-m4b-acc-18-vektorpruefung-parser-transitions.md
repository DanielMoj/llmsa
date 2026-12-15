# ADR-074 — M4b: Der Builder passt auch den Unit-Test ab `tests/testthat/test-parser-transitions.R:115` an (ACC-18)

## Status

Angenommen (Betreiber, 15.12.2026). Betreiber-Commit vor `20-plan` von M4b, außerhalb des Harness, ohne Mutationslauf. Ändert keine Datei unter `R/`, `inst/`, `man/`, `tests/` oder `vignettes/`.

## Kontext

- `docs/05-ausbau-stufe1-2.md` §M4b Nr. 3.4 (Z. 494) nennt die Tests, die das bisherige Verhalten für Eingaben der Länge 2 festschreiben, und schließt: „Der Builder ändert den Unit-Test `tests/testthat/test-parser-transitions.R:67` mit.“
- K-M4b-4 (§M4b Z. 461): Die Parser liefern „für einen Vektor der Länge n ≥ 2 ein Ergebnis der Länge n, das gleich der Verkettung der Aufrufe je Element ist“; für `NULL`, Länge 0 und Länge 1 bleibt die Rückgabe wie in 0.3.0.
- Der Reviewer hat in der ACCEPTANCE-Phase von M4b mit einer Attrappe des geplanten Verhaltens eine zweite Stelle gefunden (`orchestrator/handoff/M4b/CRITERIA.json`, ACC-18: Hinweis, für den Builder nicht blockierend). Es ist der Block ab `tests/testthat/test-parser-transitions.R:115` („whole-word choices are invariant to case and separators and preserve missing paths“). Seine Z. 130–131 erwarten für `parser(c("Amber", "Blue"))` mit `whole_word` `NULL` oder `FALSE` einen Fehler und mit `TRUE` ein einzelnes `NA`. Ohne Anpassung bleibt das Test-Gate rot. Die Zeilenangaben gelten am Stand `df6dadf`.
- ADR-069 Nr. 3: „Eine Stelle, die keine Spec nennt, wird nicht angepasst, sondern dem Betreiber gemeldet.“ Die Spec nennt den Block ab Z. 115 nicht.

## Entscheidung

1. Der Builder ändert in M4b auch den Block ab `tests/testthat/test-parser-transitions.R:115` mit, wie §M4b Nr. 3.4 es für Z. 67 vorsieht. Die Erwartung in Z. 130–131 prüft für `parser(c("Amber", "Blue"))` in allen drei Varianten von `whole_word` das Ergebnis je Element nach K-M4b-4, also die Verkettung von `parser("Amber")` und `parser("Blue")`, weiterhin ohne Warnung und ohne Meldung.
2. Alles Übrige im Block bleibt, wie es ist: die Prüfung der Trennzeichen und der Groß- und Kleinschreibung und die Eingaben `NULL`, Länge 0, `NA`, `NA_character_`, `5` und `TRUE`.

## Begründung

Der Block schreibt dasselbe alte Verhalten fest wie die Stelle Z. 67, die §M4b Nr. 3.4 nennt; die Anpassung ist von derselben Art. Wie die Stellen aus Nr. 3.4 ist sie keine Abschwächung nach ADR-003 Nr. 4 (ADR-069 Nr. 3 und Nr. 11): Die Stelle prüft danach das Ergebnis je Element statt eines Fehlers oder eines einzelnen `NA`. Ohne diese Entscheidung stünde der Builder zwischen ADR-069 Nr. 3 und einem roten Test-Gate.

## Konsequenzen

- ACC-18 ist damit für den Block ab Z. 115 entschieden; das ADR aus `30-plan-review` braucht dazu keine eigene Lesart.
- Die Fuzz-Tests, die ACC-18 ebenfalls nennt, bleiben wie in §M4b Nr. 3.4 geregelt ([QA-PENDING], Anpassung durch QA).
