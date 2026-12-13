# ADR-070 — M4a: Zeilen mit gemeldeter leerer Antwort sind auch ohne Spalte `response` `empty` (ACC-5)

## Status

Angenommen (Betreiber, 13.12.2026). Betreiber-Commit vor `20-plan` von M4a, außerhalb des Harness, ohne Mutationslauf. Ändert keine Datei unter `R/`, `inst/`, `man/`, `tests/` oder `vignettes/`.

## Kontext

- `docs/05-ausbau-stufe1-2.md` §M4a Nr. 1.3 (Z. 344): „Eine leere Antwort meldet ein Fehlertext, der mit `Empty response:` beginnt“, und: „Solche Zeilen sind kein Backendfehler: Mit `finish_reason` `length` sind sie `truncated`, mit `content_filter` `content_filter`, sonst `empty`.“
- §M4a Nr. 1.4 (Z. 345): „Der Inhalt ist leer, wenn `error` eine leere Antwort meldet oder `response` fehlt (`NA`) oder nur aus Leerraum besteht. Fehlt die Spalte `response`, gilt kein Inhalt als leer, und kein Muster trifft.“
- Die zwei Stellen widersprechen sich für eine Zeile, deren `error` eine leere Antwort meldet, wenn `runs` keine Spalte `response` hat und weder ein gültiger Wert noch `finish_reason` `length` oder `content_filter` vorgeht. Nach Nr. 1.3 ist sie `empty`. Nach dem letzten Satz von Nr. 1.4, wörtlich gelesen, gilt ihr Inhalt nicht als leer; sie wäre dann `parse_error` und mit einem belegten Wert außerhalb der übergebenen Stufen `out_of_scale`.
- Der Reviewer hat das in der ACCEPTANCE-Phase von M4a als offenen Punkt ACC-5 festgehalten (`orchestrator/handoff/M4a/CRITERIA.json`: Art „Lücke“, zuständig der Betreiber, für den Builder nicht blockierend).
- Kein Abnahmetest entscheidet den Fall. Die Referenz der Abnahme gibt solchen Zeilen keinen Status (`tests/acceptance/setup-m4a.R:261` und `:275`), und die Variante ohne Spalte `response` lässt sie weg (`:511–516`; nach ACC-5 336 Zeilen, mit und ohne `levels`). Alle übrigen Zeilen ohne die Spalte werden verglichen. Die Zeilenangaben gelten am Stand `6521e8b`.
- Der Fall entsteht nur in übernommenen Läufen: `msa_run()` schreibt die Spalte `response` immer (`R/run.R:107`). `as_msa_runs()` verlangt sie nicht, und nach §M4a Nr. 1.10 braucht `msa_failures()` nur die Spalten `item_id`, `prompt_id`, `model_id`, `rep` und `value`.

## Entscheidung

1. Meldet `error` eine leere Antwort (§M4a Nr. 1.3), ist der Inhalt der Zeile leer, auch wenn `runs` keine Spalte `response` hat. Rang 5 der Vorrangfolge trifft dann vor den Rängen 6 bis 9: Die Zeile ist `empty`, nicht `out_of_scale` und nicht `parse_error`. Die Ränge 2 bis 4 gehen unverändert vor: Ein gültiger Wert ergibt `ok`, `finish_reason` `length` ergibt `truncated`, und `content_filter` ergibt `content_filter`.
2. Der letzte Satz von §M4a Nr. 1.4 gilt für die zwei Bedingungen, die `response` lesen: „`response` fehlt (`NA`)“ und „nur aus Leerraum“. Ohne die Spalte trifft keine von beiden, und kein Muster trifft.

## Begründung

Nr. 1.3 regelt genau diese Zeilen und stellt keine Bedingung an die Spalte `response`. Der erste Satz von Nr. 1.4 nennt die gemeldete leere Antwort („wenn `error` eine leere Antwort meldet“) als eigenen Grund neben den zwei Gründen, die an `response` hängen; der letzte Satz passt als Aussage über diese zwei. Mit der wörtlichen Lesart des letzten Satzes hinge der Status desselben Aufrufs davon ab, ob die Spalte `response` beim Übernehmen mitkam: mit der Spalte `empty`, ohne sie `parse_error`.

## Konsequenzen

- Der Builder setzt Nr. 1 und Nr. 2 um. Eine eigene Lesart des Builders zu ACC-5 entfällt; ACC-5 sah vor, dass er sie im ADR des Meilensteins festhält.
- Kein Abnahmetest prüft diese Zeilen. Ob einer dazukommt, ist mit diesem ADR nicht entschieden (ACC-5: „der Betreiber entscheidet, ob ein Test dazukommt“).
- Der Wortlaut von §M4a Nr. 1.4 bleibt; dieses ADR legt ihn aus.
