# ADR-066 — Auslegungen des Reviewers zu M4r: Prüfformen K-M4r-1 bis K-M4r-5 (ACC-2 bis ACC-9), Skala `levels = NA` (ACC-3), Anker ANK-37 und ANK-96, Festlegungen zum Plan

## Status

Angenommen (Reviewer, `30-plan-review` M4r, Runde 1, 10.12.2026). Bindet nach dem Ende der Planrunden (AGENTS.md, Handoff-Disziplin; `contracts/PROTOCOLS.md` §3).

- Nr. 1 und Nr. 3 bis 7 halten die Auslegungen fest, die `orchestrator/handoff/M4r/CRITERIA.json` unter `open` als ACC-2 und ACC-4 bis ACC-9 führt. ACC-1 kündigt dieses ADR an, weil `10-acceptance` `docs/decisions/` nicht schreiben darf (`orchestrator/orchestrate.sh`, `path_allowed`); Vorbild ist ADR-064.
- Nr. 2 entscheidet ACC-3, die einelementige Skala mit fehlendem Eintrag.
- Nr. 8 hält die Anker fest (ACC-1): ANK-37 und den Nachtrag zu ANK-96 nach ADR-065 Nr. 9.
- Nr. 2.4 und Nr. 9 präzisieren den Plan. Die Befunde in `orchestrator/handoff/M4r/PLAN-REVIEW.md` (Runde 1) verweisen hierher: E1 auf Nr. 9, E2 auf Nr. 2. Wo `PLAN.md` und dieses ADR abweichen, gilt das ADR.
- Nr. 10 nimmt P-M4r-01 bis P-M4r-11 zur Kenntnis. Nr. 11 enthält Hinweise, keine neuen Regeln.
- Kein Abnahmetest ändert sich durch dieses ADR. Einzelheiten der Prüfreihen stehen im Feld `note` des jeweiligen ACC-Eintrags; weicht ein Eintrag von diesem ADR ab, gilt dieses ADR.
- Schreibweise: Unter „Status“ meint „Nr.“ Punkte dieses ADR. Sonst meint „Nr. x.y“ die Liste in docs/05 §M4r, und Verweise auf Punkte dieses ADR heißen „ADR-066 Nr.“. Ausgenommen sind die Nummern 6 bis 11, die in docs/05 §M4r nicht vorkommen.

## Kontext

- **Die Spec schweigt** (docs/05 §M4r) zu folgenden Punkten:
  - K-M4r-1: zur Form des benannten Fehlers, zu den geprüften Skalen und zur Prüfung der Reihenfolge der Prüfungen.
  - K-M4r-2: zu den Fällen im Einzelnen, zur Erkennung der Meldung und zur Prüfung von „derselbe Satz“; dazu, auf welchem Rechenweg der Achsenabschnitt bei einem Koeffizienten von exakt 0 entsteht. Nr. 2.8 verlangt dort nur das Ergebnis („die Koeffizienten sind wie nach M4q“).
  - K-M4r-3: zu den Daten, den Permutationen, der Zuordnung der Meldungen und der Prüfung der Ausgabe.
  - K-M4r-4: zu den Fällen und zur Prüfung von „unmittelbar nach“ und „enthalten ihn“.
  - K-M4r-5: dazu, wie die Darstellung im HTML geprüft wird (Nr. 5.2 verweist auf K-M4q-4 und ADR-064 Nr. 5).
- **Der Wortlaut kollidiert in einem Fall (ACC-3).**
  - K-M4r-1: „`msa_agreement()` endet mit einem benannten Fehler, der `levels` nennt, und gibt kein Ergebnis zurück, wenn ein übergebenes `levels` einen fehlenden Eintrag enthält oder einen Eintrag mehrfach“.
  - §M4r Nr. 1.4: „Eine leere und eine einelementige Skala sind keine Fälle dieses Fehlers; ihr Verhalten bleibt wie nach M4q.“
  - Beide Sätze treffen auf `levels = NA` zu, die einelementige Skala, deren einziger Eintrag fehlt.
  - Für denselben Fehler ohne Ausnahme sprechen:
    - §M4r Nr. 1.1: „Kein Eintrag ist `NA`, kein Eintrag steht mehrfach.“
    - ADR-065 Nr. 2, eine Betreiberentscheidung, die nach docs/05 Z. 4 und Z. 221 für M4r gilt: „Enthält ein übergebenes `levels` einen fehlenden oder einen mehrfachen Eintrag, endet `msa_agreement()` mit einem benannten Fehler“, begründet mit „Eine Skala mit fehlendem oder mehrfachem Eintrag hatte keine sinnvolle Bedeutung“.
    - Ergebnis in einem Satz (docs/05 Z. 219): „`msa_agreement()` rechnet nicht mehr mit einer Skala, in der ein Eintrag fehlt oder mehrfach steht“.
  - Kein Abnahmetest prüft den Fall: Die einelementige Skala prüft der Test mit `levels = "A"`, fehlende Einträge nur in Skalen mit mindestens fünf Einträgen (ACC-3).
  - ACC-3 schlägt die Klärung im ADR des Meilensteins vor. Der Betreiber hat den Builder nach geprüfter Acceptance freigegeben (`orchestrator/config.env:213`).
- **Gemessen in dieser Phase.**
  - Rahmen: PLAN-REVIEW M4r r1, R 4.6.1, Sortier-Locale C.UTF-8.
    - Neun Probe-Skripte und das Skript zur Nachführung von `CRITERIA.json` lagen unter `orchestrator/handoff/M4r/.probe-plan-review/`, die Paketkopien unter `/tmp/m4r-pr-mock/`; beides ist danach gelöscht.
    - Zwei schlanke Kopien des Arbeitsbaums: „Produkt“ unverändert, „Attrappe“ mit dem geplanten Stand.
    - In beiden bildet `tests/acceptance/setup-zz-probe.R` den Baseline-Leser `acc_m1c_baseline_text()` für done/M4q aus dem Arbeitsbaum nach; ohne Git-Aufruf.
  - **Stand.**
    - SHA-256 und Größe von `R/agreement.R` und `inst/templates/validation_report.Rmd` gleichen ANK-37 (2 von 2).
    - Die lokale Kopie der CRAN Repository Policy hat 30.933 Byte und die SHA-256 aus `source_copy` von ANK-96.
  - **Attrappe des Plans:**
    - Prüfung von `levels` nach `stop_if_missing_cols()` über `as.character()`;
    - Ordnung der Bedingungsgruppen in `msa_bias()` nach `model_id` und `prompt_id` der jeweils ersten Zeile mit `order()`, vor `lapply()`;
    - Achsenabschnitt bei `b != 0` mit `yc$mean - yc$scale * (b * (xc$mean / xc$scale))`, sonst der bisherige Weg (`PLAN.md` Z. 98–110);
    - Meldung zur Steigung bei `slope == 0 && b != 0` nach der Prüfung auf endliche Koeffizienten, Hinweise gesammelt;
    - R²-Satz im Zweig `n == 2L` bei Konstanz;
    - `t_intercept` wahlweise über `intercept / yc$scale` oder über den direkten skalierten Ausdruck;
    - Chunk `counts` mit `results='asis'` und `print(knitr::kable(…))`.
  - **M4r-Abnahme.**
    - Produkt: 20 Tests, 11 rot, 0 Fehler, 0 übersprungen.
    - Attrappe: 20 Tests, alle grün, in beiden Varianten von `t_intercept` (je 4,1 s).
  - **Kollaterallauf, Produkt gegen Attrappe.** Kein Test ändert sein Ergebnis außer den 11 roten M4r-Tests, die grün werden.
    - `tests/testthat`: 19 Dateien um `R/agreement.R` und den Bericht, 105 Tests, 1.902 Erwartungen; je 105 grün.
    - `tests/e2e`: M3a, M3d, M4p, M4q; 12 Tests, 503 Erwartungen; je 12 grün.
    - `tests/fuzz`: M3a, M3d; 4 Tests, 1.088 Erwartungen; je 4 grün.
    - `tests/acceptance`: M3a-1 bis M3a-6, M3d-4 und M4r; 61 Tests. Die Zahl der Erwartungen ist gleich, nur K-M4r-5 hat im Produkt 14 und in der Attrappe 16.
  - **`levels = NA`.**
    - Geprüft mit `NA`, `NA_character_` und `factor(NA, exclude = NULL)`.
    - done/M4q ohne `reference`: ein Ergebnis mit Alpha `NA` in allen Bereichen; mit `fleiss = TRUE` dazu eine Meldung.
    - done/M4q mit der Spalte `reference`: der Fehler „`reference` contains values outside `levels`: "A", "B", "C", "D".“.
    - Attrappe: in allen Fällen der benannte Fehler zu `levels`, `conditionCall()` `NULL`, ohne Warnung oder Meldung davor.
  - **Numerik (Attrappe).**
    - Referenzfall nach Nr. 2.2:
      - `intercept / 1e-200` = 0,69999999999999984 statt 0,25 in done/M4q;
      - `t_intercept` = 2,1602468994692865 statt 0,7715; √(14/3) = 2,1602468994692869;
      - je Regression eine Meldung zur Steigung; beide Sätze stehen in `linearity_note`.
    - Fall nach Nr. 2.5: Achsenabschnitte 1 · 1e-200 in beiden Regressionen statt 0,5 · 1e-200.
    - Zwei konstante Zielwerte: „… has no residual degrees of freedom; inference and the confidence band are undefined. R-squared is undefined for numerically constant targets.“ in einer Meldung, für beide Regressionen.
  - **Achsenabschnitt ohne Zweig für b == 0 (E1).** Variante „immer“: der skalierte Ausdruck für jedes `b`, `t_intercept` wie in done/M4q über `intercept / yc$scale`.
    - Gegen die Attrappe: 456 Regressionen mit `b == 0` bitgleich, auch im Vorzeichen der Null (`identical(num.eq = FALSE)`). Darunter sind die Daten von `tests/testthat/test-bias-linearity.R:224–230` und Skalen von 1e-300 bis 1e300.
    - 303 Regressionen mit `b != 0` sind ebenfalls bitgleich.
    - Kollaterallauf der Variante: wie die Attrappe (105, 12, 4 und 61 Tests, alle grün).
    - Mutanten der Gate-Mutatoren (`orchestrator/lib/r-mutation.R:80–88`, `muttest_plan()`) auf der Zeile des Achsenabschnitts:
      - Attrappe: 10 Mutanten, davon 4 auf einem Gitter aus 175 Regressionen verhaltensgleich. Zwei liegen im Zweig für `b == 0` (`-` zu `+`, `*` zu `/`), wo `slope` ±0 ist. Die Literale `b != 1` und `b != -1` schicken nur b = ±1 in den alten Weg; kein Fall des Gitters hat diesen Wert.
      - Variante „immer“: 4 Mutanten, keiner verhaltensgleich.
  - **BL-134 Nr. 2, Konstruktionen aus `PLAN.md` Z. 403–404.**
    - Restgrenze mit x = (−1, 0, 1, 0), y = (−1, kε, 1, −kε):
      - k = 8 und 9: Reststreuung verschwindet;
      - k = 10: `residual_norm` gleicht der Grenze `10 * .Machine$double.eps * yy` exakt (14,142135623730951 ε), verschwindet also mit `<=` und nicht mit `<`;
      - k = 11 und 12: Inferenz bestimmt.
      - Die Summen sind exakt, das Ergebnis hängt nicht von long double ab.
    - Scheitel: Mittelwert 1, Steigung 1, Breite 2, Sxx 1, n 4, Bereich [1, 2] und gespiegelt. `msa_bias_in_band()` aus done/M4q gibt beide Male TRUE, der Mutant `&&` zu `||` beide Male FALSE.
  - **Backlog.** 168 Einträge, davon 62 mit gestrichenem Befund und 106 offen. Die Tabelle in `PLAN.md` Z. 223–330 hat 106 Zeilen, ohne fehlende, zusätzliche oder doppelte.

## Entscheidung

1. **(ACC-2) Benannter Fehler und Prüfform K-M4r-1.**
   1. Ein benannter Fehler ist wie in ADR-062 Nr. 1.1 eine Bedingung der Klasse `error`. Ihre Meldung enthält `levels` als Zeichenkette (`grepl(fixed = TRUE)`) und jeden mehrfachen Eintrag genau einmal als `encodeString(<Eintrag>, quote = '"')` (Nr. 1.3).
      - Mehrfach ist ein Eintrag von `as.character(levels)`, der nicht `NA` ist und öfter als einmal steht (Mini-Referenz `acc_m4r_levels_flaws()`).
      - `conditionCall()` ist `NULL`; vor dem Fehler entsteht weder eine Warnung noch eine Meldung (Nr. 1.2); es gibt kein Ergebnis. Klasse und übriger Wortlaut sind frei, die Sprache ist Englisch.
   2. **Geprüfte Skalen.**
      - 13 fehlerhafte Skalen mit je 24 Aufrufen: `reference` nicht übergeben, als Spaltenname, als benannter Vektor und als `data.frame`, je mit `weights` unweighted, linear und quadratic und `fleiss` FALSE und TRUE.
      - Bei zwei fehlenden Einträgen verlangt der Test den Fehler und `levels`, nicht die Nennung von `NA` als mehrfacher Eintrag.
      - 14 zulässige Skalen auf je vier der 24 Kombinationen, darunter die leere und die einelementige Skala `"A"` (Nr. 1.4) sowie ein Faktor mit unbenutzter fehlender Stufe.
      - Ohne `levels`: alle 24 Kombinationen auf vollständigen und auf unvollständigen Läufen.
   3. **Faktoren.** Ein Faktor mit einer unbenutzten fehlenden Stufe hat nach `as.character()` keinen fehlenden Eintrag und ist kein Fall des Fehlers (Nr. 1.1: geprüft wird nach der Umwandlung). Ein Eintrag, dessen Stufe die fehlende ist, ist ein fehlender Eintrag.
   4. **Reihenfolge (Nr. 1.2).** Mit `weights = "cubic"`, `fleiss = NA` oder `runs` ohne Spalte `rep` gleicht die Meldung bei fehlerhafter Skala der Meldung desselben Aufrufs ohne `levels`. Mit einer Referenz, bei der done/M4q mit einem Fehler endet, kommt der Fehler zu `levels`.
   5. **„Wie nach M4q“** (docs/05 Z. 221): Rückgabewert `identical()`, Warnungen und Meldungen gleich in Wortlaut und Folge. Endet done/M4q mit einem Fehler, genügt ein Fehler.
2. **(ACC-3, E2) Einelementige Skala mit fehlendem Eintrag.**
   1. **Auslegung von Nr. 1.4.** Eine leere und eine einelementige Skala sind wegen ihrer Länge keine Fälle des Fehlers; die Prüfung kennt keine Mindestlänge.
      - Eine einelementige Skala, deren Eintrag fehlt, ist eine Skala mit fehlendem Eintrag. Beispiele: `levels = NA`, `NA_character_`, `NA_real_`, ein Faktor, dessen einziger Eintrag die fehlende Stufe hat (`factor(NA, exclude = NULL)`, `addNA(factor(NA))`).
      - Sie endet mit dem benannten Fehler aus K-M4r-1, mit und ohne `reference`, für jede Stufe von `weights` und für beide Werte von `fleiss`.
      - Einelementige Skalen ohne fehlenden Eintrag und die leere Skala verhalten sich wie nach M4q.
   2. **Gründe.**
      - Die Auslegung folgt dem Wortlaut von K-M4r-1, Nr. 1.1, ADR-065 Nr. 2 und dem Ergebnis in einem Satz (Kontext).
      - Eine leere Skala kann weder einen fehlenden noch einen mehrfachen Eintrag haben, eine einelementige keinen mehrfachen. Für Skalen ohne fehlenden Eintrag sagt Nr. 1.4 also nur, dass die Länge allein kein Fehler ist.
      - Wörtlich auf den fehlenden Eintrag angewandt, machte Nr. 1.4 die einelementige Skala zur einzigen, in der ein Eintrag fehlen darf. Das widerspräche der Begründung in ADR-065 Nr. 2.
      - Mit einer bekannten Referenz decken sich beide Lesarten: done/M4q endet dort mit einem Fehler, und nach docs/05 Z. 221 genügt ein Fehler. Sie unterscheiden sich nur ohne `reference`, wo done/M4q ein Ergebnis mit Alpha `NA` in allen Bereichen zurückgibt (Kontext).
   3. **Kein ESCALATE.**
      - Plan und Review streiten nicht: Die geplante Prüfung ohne Längenausnahme (`PLAN.md` Z. 80 und 82–86) deckt sich mit K-M4r-1 und ADR-065 Nr. 2.
      - Kein Abnahmetest berührt den Fall (ACC-3).
      - ACC-3 hat diesen Weg vorgeschlagen, und der Betreiber hat den Builder nach geprüfter Acceptance freigegeben (Kontext).
      - Den abweichenden Wortlaut von Nr. 1.4 legt der Reviewer dem Betreiber vor (Konsequenzen).
   4. **Tests.** Einen Abnahmetest kann der Reviewer in dieser Phase nicht ergänzen: `tests/acceptance/` ist in `30-plan-review` kein Reviewer-Pfad, frühestens im Code-Review (`orchestrator/orchestrate.sh` Z. 556 und 558). Ein Unit-Test des Builders sichert die Regel:
      - Skalen `NA`, `NA_character_` und `factor(NA, exclude = NULL)`;
      - je ohne `reference` und mit der Spalte `reference`, mit `fleiss` FALSE und TRUE, mindestens mit `weights = "unweighted"`;
      - verlangt: der Fehler, `levels` in der Meldung, `conditionCall()` `NULL`, vorher keine Warnung und keine Meldung.
      - Dazu bleiben `levels = "A"` und `levels = character(0)` wie nach M4q; das prüft schon der Abnahmetest.
   5. **Hilfe.** `?msa_agreement` nennt die Regel ohne Längenausnahme: `levels` ohne fehlende und ohne mehrfache Einträge, verglichen als Text, sonst ein Fehler (docs/05 §M4r, Dokumentation).
3. **(ACC-4) Prüfform K-M4r-2.**
   1. **Fälle** (Testparameter; die Abweichungen sind neben ihrer Referenz exakt darstellbar, das prüft der Test):
      - Referenzfall nach Nr. 2.2 (u = 1e200, v = 1e-200);
      - mehrere verschiedene Werte am Item mit der Referenz 0 (Nr. 2.6);
      - subnormale Steigung mit u = 2^500 und v = 2^-564 (Nr. 2.6);
      - Referenzen 0 und 1e200 mit je zwei gleichen Werten (Nr. 2.5);
      - symmetrische Referenzen mit einem Koeffizienten von exakt 0 in beiden oder nur in der Handbuchregression (Nr. 2.8);
      - die Daten von `tests/testthat/test-bias-linearity.R:224–230`.
   2. **Sollwerte** aus der geschlossenen Rechnung auf x / u und y / v (`acc_m4r_slr()`) und aus `stats::lm()`. Verlangt innerhalb von ANK-TOL.package_compare: `intercept / v` gleich a′ und `t_intercept` gleich t′. t′ gilt nur bei mindestens einem Restfreiheitsgrad und einer Restquadratsumme über 0, sonst ist `t_intercept` `NA`.
   3. **Meldung.**
      - Eine `message()`, die das Etikett der Regression (`grepl(fixed = TRUE)`) und das Wort „slope“ am Wortanfang enthält, ohne Unterschied der Groß- und Kleinschreibung.
      - Ihre Sätze mit „slope“ stehen, Leerraum zusammengefasst, in `linearity_note`.
      - Verlangt genau dann, wenn die ausgegebene Steigung 0 ist und der Koeffizient auf den skalierten Daten nach der Konstruktion nicht exakt 0 ist.
      - Referenzfall: `slope` gleich 0 (`identical()`) und die Meldung für beide Regressionen. Subnormaler Fall: `slope` ungleich 0 mit Betrag unter 2^-1022 und keine Meldung.
   4. **Koeffizient exakt 0:** der Koeffizientenvektor `identical()` zu done/M4q (Nr. 2.8). Nr. 2.4 an der Handbuchregression in allen Fällen mit der Referenz 0, in Einheiten von v.
   5. **Nr. 2.7.**
      - Vier Fälle der Größenordnung 1 und ein großer Fall mit normaler Steigung.
      - Alle Felder `identical()` zu done/M4q außer `intercept` und `t_intercept`, die innerhalb von ANK-TOL.arithmetic bleiben.
      - Meldungen und Warnungen gleich.
4. **(ACC-5) Prüfform K-M4r-3.**
   1. **Läufe** (Testparameter):
      - elf beobachtete Bedingungen aus p01 bis p03 und m01 bis m03;
      - darunter fehlende Kennungen, nicht beobachtete Kombinationen, eine Bedingung ohne gültiges Paar und vier mit konstanten Abweichungen.
      - Drei Varianten der Kennungen: Zeichen; Faktoren mit nicht alphabetischer Stufenfolge und unbenutzter Stufe; Modellkennungen als Zahlen 100, 9 und 10.
   2. **Sollfolge** nach der Mini-Referenz `acc_m4r_condition_order()`:
      - je Spalte der Rang nach `sort()` bzw. nach der Stufenfolge;
      - eine fehlende Kennung hinter allen Werten;
      - aufsteigend nach `model_id`, darin nach `prompt_id`.
      - Zweiter Beleg für Bedingungen ohne fehlende Kennung: die Folge von `split()` und `stats::aggregate()`.
   3. **Permutationen** (Seed 20261213): verlangt nach Nr. 3.2, dazu dieselben Meldungen wie ohne Permutation (Nr. 3.4).
   4. **Gegen done/M4q:**
      - jede Zeile nach Abgleich über `prompt_id` und `model_id` `identical()`;
      - die übrigen Felder nach Nr. 2.7;
      - die Meldungen der Bedingungen in der Folge von `by_condition`, die übrigen in der Folge von done/M4q. Eine Meldung gehört zu der Bedingung, deren Etikett „(prompt …, model …)“ sie enthält.
      - Nr. 3.3 über Menge, n = 0 und `n + n_excluded`.
      - `print()`: Die Zeilen der Bedingungen steigen in der Folge nach Nr. 3.1 streng an.
5. **(ACC-6) Prüfform K-M4r-4.**
   1. **Fälle:**
      - zwei gleiche Abweichungen 0,5;
      - Abweichungen 1 und 1 + 4ε;
      - zwei Items mit je zwei Werten und gleichen Mittelwerten, sodass nur die Regression auf Item-Mittelwerten betroffen ist (Nr. 4.4);
      - zwei Fälle mit verschiedenen Zielwerten.
      - Konstant nach `acc_m4r_constant()` (ADR-052 Nr. 17.3.2).
   2. **Verlangt:**
      - `linearity_note` enthält den bisherigen Satz aus den Meldungen von done/M4q, danach nur Leerraum, danach „R-squared is undefined for numerically constant targets.“;
      - eine Meldung des Aufrufs enthält dieselbe Folge (Nr. 4.3);
      - `r_squared` ist `NA`.
      - Nicht konstant: Hinweis, Meldungen und Warnungen gleich done/M4q.
6. **(ACC-7) Prüfform K-M4r-5.**
   1. **Abschnitt 2** sind die Geschwister nach der Überschrift h2 mit „2.“ bis zur nächsten h2 (`acc_m4q_section()`); gelesen mit xml2.
   2. **Ohne `runs`** (Berichte none und westgard_r4s aus `setup-m4q.R`):
      - genau ein `p` mit genau einem Kind `em` oder `i` und dem Satz;
      - kein `pre` oder `code` mit dem Satz, der Satz genau einmal;
      - keine Markdown-Quelle mit Sternen;
      - Markup wie in Abschnitt 4.
   3. **Mit `runs`:**
      - genau eine Tabelle mit der Beschriftung, die done/M4q für dieselben `runs` erzeugt;
      - Kopfzeile wie die Spalten von `msa_counts(runs)`, Zeilen als Menge der mit `format()` geschriebenen Zellen;
      - die Sätze von `counts-note` aus done/M4q stehen im Abschnitt.
7. **(ACC-8, ACC-9) Hinweise an Builder, QA und Betreiber.**
   1. **Mutationslauf.** Die fünf M4r-Abnahmedateien (20 Tests, Hilfsdatei `setup-m4r.R`) enden nicht auf `-build`, passen nicht auf `MUT_TEST_EXCLUDE` (`orchestrator/config.env:268`) und laufen je Mutant mit, in den Proben 3,7 bis 5,3 s je Durchlauf. Kein Test baut das Paket oder rendert eine Vignette.
   2. **Ausgangslage.**
      - Am Stand done/M4q sind 11 von 20 Tests rot.
      - Die Attrappe aus ACCEPTANCE und die Attrappe des Plans aus dieser Phase machen alle 20 grün (Kontext).
      - 19 verfälschte Varianten der Attrappe aus ACCEPTANCE sind am vorgesehenen Test rot.
      - Außerhalb von M4r ändert die Attrappe kein Testergebnis.
8. **(ACC-1) Anker.**
   1. **ANK-37 neu** (ACCEPTANCE M4r, 10.12.2026; K-M4r-1 bis K-M4r-5): Vergleichsstand done/M4q, Tag-Objekt `073aedd0a20064eec1c54079132857435dbc91e2`, Commit `c6cdb54aad866d0e7764dcb76a450b23c4ef96ae`. Die Nummer war nach `ANKER-TODO.md` vorgemerkt.

      | Datei | SHA-256 | Byte | Git-Blob |
      | --- | --- | ---: | --- |
      | `R/agreement.R` | `8087442ef28f1aa60b5da37dad79e00da5a2dc816c010e871d3b57b264b7e490` | 30924 | `fcee53d857c40df0944ff9dd280cb5998e6e735f` |
      | `inst/templates/validation_report.Rmd` | `0a88853a3d9a808ea4f17150fa4d5c3855cf952b6487fd41872dcad6774878ea` | 14422 | `862d865f8855fa91c9cdb12df2b18058c1079b4b` |

      Die Abnahmetests lesen die Dateien mit `git cat-file` in temporäre Dateien (wie ANK-33 bis ANK-36), prüfen die SHA-256 und laden `R/agreement.R` in eine Umgebung über dem Namensraum unter Test. Weil M4r unter `R/` nur `agreement.R` ändert (docs/05 §M4r, Dateien; ADR-065 Nr. 1), sind die übrigen Helfer die von done/M4q. In dieser Phase gleichen beide Dateien im Arbeitsbaum diesen Werten (Kontext).
   2. **ANK-96, Nachtrag nach ADR-065 Nr. 9** (ACCEPTANCE M4r; K-M4q-7).
      - `value`, `unit` und `tolerance` sind unverändert: 5.000.000 und 10.000.000 Byte, Grenze eingeschlossen, Toleranz 0.
      - Neu ist `source_copy`:
        - CRAN Repository Policy, „Version $Revision: 6985 $“, Abschnitt „Source packages“;
        - 30.933 Byte, SHA-256 `724da8323aec9c1b70283dde5756e03ff4863b243236825452dc253470527c38`;
        - lokale, nicht versionierte Kopie unter `reference/quellen/text/cran_2026-12-09/`.
      - Neu sind auch die Zitate der zwei Sätze der Policy in `further_quotes`.
      - Damit ist die Lücke aus ADR-064 Nr. 9.2 geschlossen:
        - Den Abruf am Original belegt der Betreiber (ADR-065, Kontext).
        - Der Reviewer hat die lokale Kopie gelesen; ihre Größe und SHA-256 hat er in dieser Phase nachgeprüft.
   3. **Unverändert genutzt:** ANK-TOL.package_compare (`abs_tol` 1e-8; K-M4r-2) und ANK-TOL.arithmetic (`abs_tol` 1e-10; Nr. 2.7, Nr. 3.2).
      - Kein Anker sind die Werte des Referenzfalls (geschlossene Rechnung und `stats::lm()`, Nr. 2.3), −4/21 und −3/22 (Nr. 1.6), die Folge der Bedingungen und der Satz zu R².
   4. Die Anker und dieses ADR liegen vor `plan/M4r`. Das Gate golden-adr vergleicht ab diesem Tag mit `GOLDEN_PATH_REGEX='^inst/extdata/'` (`orchestrator/config.env:275`) und ist nicht berührt. BUILD ändert keinen Anker.
9. **(E1) Achsenabschnitt für jedes b** (Nr. 2.7: „weil der Plan den Achsenabschnitt immer auf den skalierten Daten rechnen kann“; Nr. 2.8).
   1. **Ausdruck.** `msa_bias_regression()` rechnet den Achsenabschnitt für jedes `b`, auch für `b == 0`, mit `yc$mean - yc$scale * (b * (xc$mean / xc$scale))`.
      - Der Rückfall `yc$scale * (yc$mean / yc$scale - b * (xc$mean / xc$scale))` für einen nicht endlichen Wert und die Prüfung auf endliche Koeffizienten bleiben.
      - Es gibt keinen eigenen Zweig für `b == 0`.
      - `t_intercept` bleibt `(intercept / yc$scale) / (sigma * sqrt(1 / n + (xc$mean / xc$scale)^2 / xx))` wie in done/M4q. Mit dem neuen Achsenabschnitt ist `intercept / yc$scale` der skalierte Achsenabschnitt; ein zweiter Rechenweg für t ist nicht nötig.
   2. **Grund.**
      - Bei `b == 0` ist `b * (xc$mean / xc$scale)` eine Null mit demselben Vorzeichen wie `slope * xc$mean` im bisherigen Weg, denn `xc$scale` und `yc$scale` sind positiv und der Quotient endlich.
      - Beide Wege geben also `yc$mean`, und Nr. 2.8 gilt bitgleich (Kontext: 456 von 456 Regressionen).
      - Ein eigener Zweig ändert kein Ergebnis. Er fügt dem ganz mutierten `R/agreement.R` aber Mutanten hinzu, die sich nicht oder nur in Sonderfällen vom Original unterscheiden (Kontext: 4 von 10 auf dieser Zeile, auf dem Gitter verhaltensgleich). Äquivalenzanträge gibt es nur einzeln (BL-134 Nr. 3; `orchestrator/handoff/SCHEMA.md`, MUT-EQUIV).
   3. **Wo b == 0 zählt.** `b` entscheidet nur noch über die Meldung zur Steigung: genau dann, wenn die endgültig ausgegebene Steigung 0 und `b` nicht 0 ist (K-M4r-2, Nr. 2.8).
      - Die Meldung entsteht nach der Prüfung auf endliche Koeffizienten.
      - Ihr Satz geht in `out$note` ein, ohne dass ein späterer Zweig ihn überschreibt (`PLAN.md` Z. 116–123).
   4. Die Unit-Tests aus `PLAN.md` Z. 385 bleiben, einschließlich „b exakt null mit identischen Koeffizienten“.
10. **(P-M4r-01 bis P-M4r-11) Zur Kenntnis.**
    1. P-M4r-01: ADR-066 Nr. 2.
    2. P-M4r-02: Nr. 8.
    3. P-M4r-03: wie geplant, mit Nr. 9; der Fall `b == 0` bleibt im Testgitter.
    4. P-M4r-04 bis P-M4r-11: wie geplant.
11. **Hinweise (keine neue Regel).**
    1. **NaN in der Skala.** `as.character(NaN)` ist „NaN“ und kein fehlender Eintrag (Nr. 1.1: geprüft wird nach der Umwandlung). Die Prüfung arbeitet deshalb auf `as.character(levels)`, nicht mit `is.na(levels)`. Bei einem Faktor mit fehlender Stufe weichen beide in die andere Richtung ab.
    2. **Unit-Test zum Bericht.** Das Gate lint prüft ein zweites Mal ohne Suggests (`orchestrator/config.env:206`; ADR-063 Nr. 6). `tests/testthat/test-report-m4r.R` schützt sich deshalb wie `tests/testthat/test-report-m4q.R`: `skip_if_not_installed()` für die benutzten Suggests-Pakete und `skip_if_not(rmarkdown::pandoc_available(), …)`.
    3. **Rd-Dateien.** Roxygen in der temporären Paketkopie. Übernommen werden nur `man/msa_agreement.Rd` und `man/msa_bias.Rd`, und deren Diff beschränkt sich auf die geänderten Abschnitte; `RoxygenNote` bleibt.
    4. **Vignette.** Außer den zwei Korrekturen in `vignettes/validation.Rmd` Z. 458–465 ändert sich nichts („Sonst ändert sich die Vignette nicht.“). BL-168 Nr. 3 bleibt vertagt (ADR-065 Nr. 13).
    5. **Mutationsumfang.**
       - Das Gate mutiert `R/agreement.R` ganz, ohne Baseline für diese Dateimenge (ADR-065 Nr. 12); `MUT_SCORE_MIN` und `MUT_SCORE_FLOOR` 80 (`orchestrator/config.env:229–230`).
       - Das Code-Review prüft, ob die vier Tests aus BL-134 Nr. 2 vorhanden sind und ihre Mutanten treffen (docs/05 §M4r, Backlog). Die Konstruktionen aus `PLAN.md` Z. 403–404 trennen die genannten Mutanten (Kontext).
       - Über das Bestehen entscheidet allein das Gate.
    6. **Folge der Bedingungen.**
       - `order()` über die typisierten Kennungsspalten je einer Zeile der Gruppe ergibt Nr. 3.1:
         - Zeichen nach der Locale wie `sort()`;
         - Zahlen nach ihrem Wert, Faktoren nach der Stufenfolge;
         - fehlende Kennungen zuletzt (`na.last = TRUE`).
       - Für Zeichenkennungen kein `method = "radix"`: Das sortiert wie die C-Locale und wiche außerhalb der C-Locale bei gemischter Groß- und Kleinschreibung von `sort()` ab (Nr. 3.5). Die Abnahmetests sähen das nicht, weil sie Kennungen ohne diese Abhängigkeit nutzen. ADR-064 Nr. 11.1 gilt nur für die Ergebnisdateien von M4q.
    7. **Chunk `counts`.** Gleiche Form wie der Chunk `boot` (`inst/templates/validation_report.Rmd:114–121`): `results='asis'`, `print(knitr::kable(…))`, sonst `cat(na_text)`.

## Konsequenzen

- **Plan.** PLAN-REVIEW M4r, Runde 1, endet mit PASS. Die Befunde E1 und E2 sind minor und hier entschieden (ADR-066 Nr. 9 und Nr. 2).
- **BUILD und Code-Review.** BUILD folgt `PLAN.md` und diesem ADR; wo beide abweichen, gilt das ADR. Das Code-Review M4r prüft gegen ADR-066 Nr. 1 bis 9. Ausdrücklich prüft es ADR-066 Nr. 2.4 (Unit-Test zu `levels = NA`), Nr. 9 (ein Ausdruck für den Achsenabschnitt) und Nr. 11.6 (keine Radix-Sortierung der Zeichenkennungen), weil die Abnahmetests das nicht prüfen.
- **Abnahmetests und QA.** Abnahme- und QA-Tests bleiben unverändert. Für `levels = NA` gibt es keinen Abnahmetest (ADR-066 Nr. 2.4).
- **Anker.** ANK-37 und ANK-96 stehen vor `plan/M4r`; golden-adr ist nicht berührt.
- **Betreiber.**
  - Vorschlag für den Wortlaut von §M4r Nr. 1.4: „Eine leere Skala und eine einelementige Skala ohne fehlenden Eintrag sind keine Fälle dieses Fehlers; ihr Verhalten bleibt wie nach M4q.“
  - Entscheidet der Betreiber anders (`levels = NA` ohne `reference` wie nach M4q), braucht die Prüfung eine Ausnahme für die Länge 1, und der Unit-Test aus ADR-066 Nr. 2.4 kehrt sich um. Ein Betreiber-ADR vor dem Code-Review genügt dafür.
- **Messwerte.** Die Werte im Kontext sind Proben des Reviewers am Stand done/M4q und an Attrappen des Plans, weder Ergebnisse des Builders noch Referenzwerte für Tests.
