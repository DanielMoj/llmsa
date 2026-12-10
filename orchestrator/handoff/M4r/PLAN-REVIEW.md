# PLAN-REVIEW — M4r, Runde 1

Rolle: Reviewer · Phase: `30-plan-review` · Runde: 1 (von `MAX_ROUNDS_PLAN=2`) · Stand: 10.12.2026 · Gegenstand: `orchestrator/handoff/M4r/PLAN.md` (Runde 1, 530 Zeilen). Es gibt keine `ARBITER.md` und keine `PLAN-UPDATE.md`. Keine Git-Kommandos.

## Ergebnis

**Verdict PASS.** Kein blocking-Befund; zwei minor-Befunde (E1, E2), beide in ADR-066 entschieden. Der Plan muss dafür nicht geändert werden: Wo `PLAN.md` und ADR-066 abweichen, gilt das ADR.

- **Der Plan trägt:**
  - Schnitt: unter `R/` nur `R/agreement.R` (ADR-065 Nr. 1), dazu Vorlage, Vignette, zwei Rd-Dateien, `NEWS.md` und Unit-Tests (docs/05 §M4r, Dateien);
  - Prüfung von `levels` über `as.character()` nach `weights`, `fleiss` und den Spalten von `runs`, vor der Referenz (K-M4r-1);
  - Achsenabschnitt auf den skalierten Daten, Meldung zur Steigung und gesammelte Hinweise (K-M4r-2);
  - Ordnung der Bedingungsgruppen vor der Rechnung je Bedingung, ohne Eingriff in `msa_agreement_groups()` (K-M4r-3);
  - der Satz zu R² in derselben Meldung (K-M4r-4) und der Chunk `counts` wie `boot` (K-M4r-5);
  - die Dokumentationsliste aus docs/05, die vier Tests aus BL-134 Nr. 2 und die 106 offenen Backlog-Einträge.
  - Eine Attrappe des Plans macht alle 20 M4r-Abnahmetests grün und ändert kein anderes Testergebnis (Prüfläufe C und D).
- **Minor, in ADR-066 festgelegt:**
  - **E1:** Der Achsenabschnitt entsteht für jedes `b` mit dem skalierten Ausdruck. Ein eigener Zweig für `b == 0` entfällt, und `t_intercept` bleibt wie in done/M4q.
  - **E2:** `levels = NA` endet mit dem benannten Fehler; ein Unit-Test des Builders sichert den Fall (ACC-3).
- **Neu in dieser Phase:**
  - `docs/decisions/ADR-066-m4r-reviewer-auslegungen.md`: das ADR, das ACC-1 ankündigt. Es enthält:
    - die Auslegungen ACC-2 bis ACC-9 (Nr. 1 und 3 bis 7);
    - die Entscheidung zu ACC-3 (Nr. 2);
    - die Anker ANK-37 und ANK-96 (Nr. 8);
    - die Festlegung zum Plan (Nr. 9) und Hinweise (Nr. 11).
  - `CRITERIA.json`: Status von ACC-1 und ACC-3 nachgeführt, ACC-10 neu (Hinweise an Builder und QA nach ADR-066). Die fünf Kriterien und alle übrigen Felder sind unverändert (Prüflauf J).

### An den Betreiber

1. **Skala `levels = NA` (ACC-3, E2).**
   - Dem Wortlaut nach kollidieren zwei Stellen für die einelementige Skala, deren Eintrag fehlt:
     - K-M4r-1: „… wenn ein übergebenes `levels` einen fehlenden Eintrag enthält …“;
     - §M4r Nr. 1.4: „Eine leere und eine einelementige Skala sind keine Fälle dieses Fehlers; ihr Verhalten bleibt wie nach M4q.“
   - Verschiedene Folgen haben beide nur ohne `reference`. done/M4q gibt dort ein Ergebnis mit Alpha `NA` zurück; mit Referenz endet done/M4q schon mit einem Fehler (Prüflauf E).
   - ADR-066 Nr. 2 entscheidet nach K-M4r-1, §M4r Nr. 1.1, ADR-065 Nr. 2 und dem Ergebnis in einem Satz: Der Aufruf endet mit dem benannten Fehler. Nr. 1.4 gilt als Aussage über die Länge der Skala.
   - **Kein ESCALATE.**
     - Plan und Review streiten nicht, und kein Abnahmetest berührt den Fall.
     - ACC-3 hat diesen Weg vorgeschlagen, bevor der Betreiber den Builder freigegeben hat (`orchestrator/config.env:213`).
     - Ein ESCALATE ginge an den Arbiter, der je Meilenstein einmal zur Verfügung steht (`orchestrator/orchestrate.sh` Z. 1006–1009); meldet er HUMAN, wird M4r geparkt (Z. 1133–1139).
   - **Vorschlag für den Wortlaut von Nr. 1.4:** „Eine leere Skala und eine einelementige Skala ohne fehlenden Eintrag sind keine Fälle dieses Fehlers; ihr Verhalten bleibt wie nach M4q.“
   - **Andere Entscheidung:** Soll `levels = NA` ohne Referenz wie nach M4q bleiben, genügt ein Betreiber-ADR vor dem Code-Review. Die Prüfung bekommt dann eine Ausnahme für die Länge 1, und der Unit-Test aus ADR-066 Nr. 2.4 kehrt sich um. Mit `AUTONOMY_LEVEL=1` folgt BUILD ohne Halt.
2. **ANK-96 (ACC-1).** Die Lücke aus ADR-064 Nr. 9.2 ist geschlossen. Die lokale Kopie der Policy hat Größe und SHA-256 aus `source_copy` (Prüflauf A); zu tun ist nichts.

### Ablauf

- Mit PASS gibt der Orchestrator den Plan frei, committet und setzt `plan/M4r`; mit `AUTONOMY_LEVEL=1` folgt BUILD ohne Halt.
- BUILD folgt `PLAN.md` (Runde 1) und ADR-066; wo beide abweichen, gilt das ADR.
- Das Code-Review prüft gegen ADR-066 Nr. 1 bis 9, ausdrücklich gegen Nr. 2.4, Nr. 9 und Nr. 11.6, weil die Abnahmetests das nicht prüfen. Es liest den Diff von `ffb138d` mit (BL-167).

## Gelesen

- **Rollen und Protokoll:** `AGENTS.md`, `CLAUDE.md`, `IMPLEMENTATION-RULES.md`, `contracts/PROTOCOLS.md`, `orchestrator/handoff/SCHEMA.md`, `orchestrator/LESSONS.md`.
- **Orchestrator:**
  - `orchestrator/orchestrate.sh`: Autonomiestufen Z. 43–62, `path_allowed` Z. 551–574 (Pfade dieser Phase Z. 556), `arbiter` Z. 1004–1042, Planschleife Z. 1119–1151;
  - `orchestrator/config.env`: Z. 200, 205–206, 213–214, 229–242, 268 und 275;
  - `orchestrator/lib/r-mutation.R` Z. 80–114.
- **Spezifikation:** `docs/05-ausbau-stufe1-2.md` §M4r vollständig (Z. 217–305), dazu Z. 4.
- **ADRs:** ADR-065 vollständig; ADR-064 (Vorbild); ADR-050 (Widersprüche der Spec in M3b).
- **Handoff:** `CRITERIA.json` und `PLAN.md` vollständig; `orchestrator/handoff/M4q/PLAN-REVIEW.md` und `verdict-plan.json` (Form).
- **Abnahmetests:** `setup-m4r.R` und `test-m4r-1` bis `test-m4r-5`, soweit für die Prüfungen nötig, darunter `acc_m4r_levels_flaws()` (`setup-m4r.R:110–118`).
- **Anker:** ANK-37, ANK-96; `ANKER-TODO.md` Z. 150 und 155–168.
- **Produktcode:**
  - `R/agreement.R` Z. 60–194 (`msa_agreement()`, `resolve_reference()`, Gruppen) und Z. 370–582 (`msa_bias()` bis `msa_bias_in_band()`);
  - `inst/templates/validation_report.Rmd` Z. 40–130;
  - `vignettes/validation.Rmd` Z. 454–467.
- **Bestandstests:** `tests/testthat/test-bias-linearity.R` Z. 220–269; `tests/testthat/test-report-m4q.R` (Schutz der Suggests, Z. 64).
- **Backlog:** `BACKLOG.md`, Einträge BL-132 bis BL-134, BL-152 und BL-164 bis BL-168; Inventar per Probe (Prüflauf I).

## Eigene Prüfläufe

Rahmen:

- Neun Probe-Skripte und das Skript zur Nachführung von `CRITERIA.json` (J) lagen unter `orchestrator/handoff/M4r/.probe-plan-review/` und liefen mit `Rscript`; R 4.6.1, Sortier-Locale C.UTF-8. Die Paketkopien lagen unter `/tmp/m4r-pr-mock/`. Beides ist danach gelöscht.
- Zwei schlanke Kopien des Arbeitsbaums: „Produkt“ unverändert, „Attrappe“ mit dem geplanten Stand (B).
  - Kopiert sind `DESCRIPTION`, `NAMESPACE`, `R`, `inst`, `data`, `man`, `vignettes`, `docs`, `tests`, die Anker und `reference/quellen/data`.
  - In beiden bildet `tests/acceptance/setup-zz-probe.R` den Leser `acc_m1c_baseline_text()` für done/M4q aus dem Arbeitsbaum nach, der done/M4q gleicht (A).
- Testläufe mit `testthat::test_dir(load_package = "source")`, `NOT_CRAN=true`, `TZ=Europe/Berlin`.
- Kein Git-Aufruf; Produktcode, Tests und Anker im Repo bleiben unverändert.

A. **Stand.**
   - `R/agreement.R` (30.924 Byte) und `inst/templates/validation_report.Rmd` (14.422 Byte) gleichen ANK-37 nach SHA-256 und Größe (2 von 2), wie `PLAN.md` Z. 514–515.
   - Die lokale Kopie der CRAN Repository Policy hat 30.933 Byte und die SHA-256 `724da832…7c38` aus `source_copy` von ANK-96.

B. **Attrappe des Plans** (`R/agreement.R` und Vorlage):
   - Prüfung von `levels` nach `stop_if_missing_cols()` über `as.character()`. Der Fehler hat `call. = FALSE` und nennt jeden mehrfachen Eintrag einmal mit `encodeString(quote = '"')`.
   - Bedingungsgruppen mit `order()` nach `model_id` und `prompt_id` der jeweils ersten Zeile, vor `lapply()`;
   - Achsenabschnitt bei `b != 0` mit dem skalierten Ausdruck, sonst der bisherige Weg (`PLAN.md` Z. 98–110);
   - Meldung zur Steigung bei `slope == 0 && b != 0` nach der Prüfung auf endliche Koeffizienten; Hinweise gesammelt;
   - R²-Satz im Zweig `n == 2L` bei Konstanz;
   - `t_intercept` über `intercept / yc$scale` („ratio“) oder über den direkten skalierten Ausdruck („direct“);
   - Chunk `counts` mit `results='asis'` und `print(knitr::kable(…))`.

C. **M4r-Abnahme.**
   - Produkt: 20 Tests, 11 rot, 0 Fehler, 0 übersprungen, 5,3 s, wie ACC-9.
   - Attrappe: 20 Tests, alle grün, mit „ratio“ und mit „direct“ (je 4,1 s).

D. **Kollaterallauf, Produkt gegen Attrappe.**

   | Verzeichnis | Auswahl | Tests | Erwartungen | Ergebnis |
   | --- | --- | ---: | ---: | --- |
   | `tests/testthat` | 19 Dateien zu Agreement, Bias, Bericht und acmg | 105 | 1.902 | in beiden 105 grün |
   | `tests/e2e` | M3a, M3d, M4p, M4q | 12 | 503 | in beiden 12 grün |
   | `tests/fuzz` | M3a, M3d | 4 | 1.088 | in beiden 4 grün; je eine Warnung in QA-M3d-FUZZ-1 |
   | `tests/acceptance` | M3a-1 bis M3a-6, M3d-4, M4r | 61 | 1.542 / 1.544 | Produkt 11 rot (nur M4r), Attrappe 61 grün |

   - Je Test sind Status und Zahl der Erwartungen gleich, außer bei den 11 M4r-Tests. K-M4r-5 hat im Produkt 14 und in der Attrappe 16 Erwartungen.
   - Kein Bestandstest schreibt die alte Folge, den alten Achsenabschnitt oder den Hinweis ohne R²-Satz fest. Das bestätigt docs/05 §M4r, Dateien: „bekannt ist keiner“.

E. **`levels = NA`** (ACC-3, E2), geprüft mit `NA`, `NA_character_` und `factor(NA, exclude = NULL)`:
   - done/M4q ohne `reference`: ein Ergebnis, Alpha in allen Bereichen `NA`, keine Meldung; mit `fleiss = TRUE` eine Meldung.
   - done/M4q mit der Spalte `reference`: „`reference` contains values outside `levels`: "A", "B", "C", "D".“, Aufruf `NULL`.
   - Attrappe: in allen Fällen „`levels` must not contain a missing entry.“, `conditionCall()` `NULL`, keine Warnung oder Meldung davor.
   - Mehrfaches A mit Referenz und `fleiss = TRUE`: done/M4q gibt „factor level [3] is duplicated“ mit Aufruf, die Attrappe den benannten Fehler mit „"A"“.

F. **Numerik der Attrappe (K-M4r-2, K-M4r-4).**
   - **Referenzfall (Nr. 2.2):**
     - `intercept / 1e-200` = 0,69999999999999984 (done/M4q: 0,25);
     - `t_intercept` = 2,1602468994692865 bei √(14/3) = 2,1602468994692869 (done/M4q: 0,7715);
     - `slope` 0, je Regression eine Meldung, beide Sätze in `linearity_note`.
   - **Nr. 2.5** (Referenzen 0 und R, je zwei gleiche Werte):
     - Achsenabschnitt a in beiden Regressionen (done/M4q: a/2);
     - Meldungen: Unterlauf und „numerically zero residual spread …“ in der Handbuchregression, Unterlauf und „no residual degrees of freedom …“ auf Item-Mittelwerten.
   - **Zwei konstante Zielwerte:** „… has no residual degrees of freedom; inference and the confidence band are undefined. R-squared is undefined for numerically constant targets.“ in einer Meldung, für beide Regressionen.

G. **Achsenabschnitt ohne Zweig für b == 0 (E1).** Variante „immer“ aus der Attrappe: skalierter Ausdruck für jedes `b`, `t_intercept` über `intercept / yc$scale`.
   - Gegen die Attrappe bitgleich mit `identical(num.eq = FALSE)`, also auch im Vorzeichen der Null:
     - 456 von 456 Regressionen mit `b == 0`: orthogonale Pläne, Skalen von 1e-300 bis 1e300, darunter `test-bias-linearity.R:224–230`;
     - 303 von 303 Regressionen mit `b != 0`.
   - Kollaterallauf wie D: 105, 12, 4 und 61 Tests, alle grün.
   - Mutanten der Gate-Mutatoren (`r-mutation.R:80–88`, `muttest_plan()`) auf der Zeile des Achsenabschnitts, je gegen ein Gitter aus 175 Regressionen:

     | Stand | Mutanten | verhaltensgleich auf dem Gitter |
     | --- | ---: | --- |
     | Plan (Zweig für `b == 0`) | 10 | 4: im Zweig `-` zu `+` und `*` zu `/`; dazu `b != 1` und `b != -1` |
     | ein Ausdruck | 4 | keiner |

H. **BL-134 Nr. 2, Konstruktionen aus `PLAN.md` Z. 403–404** (done/M4q):
   - **Restgrenze** mit x = (−1, 0, 1, 0), y = (−1, kε, 1, −kε):
     - k = 8 und 9: Die Reststreuung verschwindet.
     - k = 10: `residual_norm` gleicht der Grenze exakt (14,142135623730951 ε); sie verschwindet also mit `<=`, nicht mit `<`.
     - k = 11 und 12: Die Inferenz ist bestimmt.
     - Die Summen sind exakt.
   - **Scheitel** außerhalb des Bereichs, links und rechts: `msa_bias_in_band()` gibt TRUE, der Mutant `&&` zu `||` FALSE.

I. **Backlog.**
   - 168 Einträge, davon 62 mit gestrichenem Befund und 106 offen.
   - Die Tabelle `PLAN.md` Z. 223–330 hat 106 Zeilen: keine fehlt, keine ist zusätzlich, keine doppelt (wie `PLAN.md` Z. 510–511).

J. **`CRITERIA.json`.**
   - Vorher gab `jsonlite::toJSON(auto_unbox = TRUE, pretty = TRUE, null = "null")` mit abschließendem LF die Datei byte-gleich wieder (26.982 Byte).
   - Danach ist sie gültiges JSON mit abschließendem LF (28.928 Byte).
   - Die fünf Kriterien sind unverändert (`identical()`), ebenso ACC-2 und ACC-4 bis ACC-9. Geändert sind nur die Felder `status` von ACC-1 und ACC-3; ACC-10 ist neu.

Keine eigene Schätzung des Mutationsscores; über das Bestehen entscheidet das Gate (ADR-066 Nr. 11.5).

## Antworten auf die Einwand-IDs

- **Runde 1:** Es gibt noch keine Einwand-IDs.
- **ACC-1:** ADR-066 Nr. 8 (ANK-37, ANK-96). `PLAN.md` Z. 245 (BL-25) und P-M4r-02 (Z. 359) behandeln ACC-1 richtig: nonblocking, keine Ankeränderung durch den Builder, Wert, Einheit und Toleranz von ANK-96 unverändert.
- **ACC-2 und ACC-4 bis ACC-9:** ADR-066 Nr. 1 und 3 bis 7, mit den Notizen der ACC-Einträge übereinstimmend. Der Plan nimmt sie auf:
  - ACC-2: Z. 60–86 und 384;
  - ACC-4: Z. 88–132 und 385;
  - ACC-5: Z. 134–160 und 386;
  - ACC-6: Z. 162–179 und 387;
  - ACC-7: Z. 181–189 und 388;
  - ACC-8: Z. 487–489;
  - ACC-9: Z. 378–380.
- **ACC-3 und P-M4r-01:** ADR-066 Nr. 2 (E2). Der Vorschlag aus Z. 346–349 ist übernommen, bis auf den Abnahmetest. `tests/acceptance/` ist erst im Code-Review Reviewer-Pfad; bis dahin tritt ein Unit-Test des Builders an seine Stelle (ADR-066 Nr. 2.4).
- **P-M4r-02 bis P-M4r-11:** ADR-066 Nr. 10.
- **BACKLOG:** Die Tabelle (Z. 223–330) führt die 106 offenen Einträge (Prüflauf I). Die Zuordnung der M4r-Einträge stimmt mit docs/05 §M4r, „Backlog in diesem Meilenstein“, überein:
  - BL-132, BL-133, BL-152, BL-164, BL-165 Nr. 2 und 3, BL-166 Nr. 3 (Z. 310–328);
  - BL-134 Nr. 1 bis 3 (Z. 312 und 400–421);
  - BL-167 im Code-Review (Z. 329);
  - BL-168 ganz außerhalb von M4r (Z. 330; ADR-065 Nr. 13); BL-165 Nr. 1 und 4 beim nächsten Eingriff in die Dateien (ADR-065 Nr. 7).

## Einwände (Runde 1)

- [E1] (minor) docs/05 §M4r Nr. 2.7 („… weil der Plan den Achsenabschnitt immer auf den skalierten Daten rechnen kann“) und Nr. 2.8; BL-134 Nr. 3; `orchestrator/lib/r-mutation.R:80–88`; `PLAN.md` Z. 98–110 — **Befund:** Der Plan behält bei exakt `b == 0` den bisherigen Koeffizientenpfad (Z. 108–110), damit Nr. 2.8 identische Koeffizienten behält. Der skalierte Ausdruck gibt bei `b == 0` aber schon bitgleich `yc$mean`, wie der bisherige Weg (Prüflauf G: 456 von 456 Regressionen, auch im Vorzeichen der Null). Der Zweig ändert also kein Ergebnis. Im ganz mutierten `R/agreement.R` bringt er Mutanten, die sich nicht oder nur in Sonderfällen vom Original unterscheiden: 4 von 10 auf dieser Zeile sind auf dem Gitter verhaltensgleich, mit einem Ausdruck 0 von 4. Ebenso unnötig ist ein eigener Rechenweg für `t_intercept` (Z. 103–105): Mit dem neuen Achsenabschnitt ist `intercept / yc$scale` schon der skalierte Achsenabschnitt, und die Attrappe ist mit beiden Wegen grün (Prüflauf C). — **Vorschlag:** ADR-066 Nr. 9: `intercept <- yc$mean - yc$scale * (b * (xc$mean / xc$scale))` für jedes `b`; Rückfall und Prüfung auf endliche Werte bleiben. `t_intercept` bleibt `(intercept / yc$scale) / (…)` wie in done/M4q; `b` entscheidet nur über die Meldung zur Steigung.
- [E2] (minor) K-M4r-1; docs/05 §M4r Nr. 1.1 und 1.4; ADR-065 Nr. 2; ACC-3; `PLAN.md` Z. 82–86, 334–353 und 384 — **Befund:** Für die einelementige Skala mit fehlendem Eintrag (`levels = NA`) lässt der Plan Verhalten und Test offen („Einzelfall NA nach P-M4r-01“, Z. 384). Er schlägt einen Abnahmetest des Reviewers vor (Z. 348–349). Den kann der Reviewer in dieser Phase nicht schreiben, weil `tests/acceptance/` erst im Code-Review Reviewer-Pfad ist (`orchestrator/orchestrate.sh` Z. 556 und 558), und kein Abnahmetest prüft den Fall (ACC-3). Ohne Festlegung bliebe der Fall ungeprüft; der geplante Guard ohne Längenausnahme (Z. 80) gibt dort schon den Fehler (Prüflauf E). — **Vorschlag:** ADR-066 Nr. 2: `levels = NA` endet mit dem benannten Fehler, mit und ohne `reference`. Ein Unit-Test des Builders deckt `NA`, `NA_character_` und `factor(NA, exclude = NULL)` ab, je ohne und mit der Spalte `reference` und mit `fleiss` FALSE und TRUE. Er verlangt den Fehler, `levels` in der Meldung, `conditionCall()` `NULL` und keine Bedingung davor. Die Hilfe nennt die Regel ohne Längenausnahme.

## Prüfung nach Gesichtspunkten

- **Spec-Treue:**
  - **K-M4r-1:**
    - Prüfung über `as.character()` an der Stelle aus Nr. 1.2;
    - Fehler mit `call. = FALSE`, jeder mehrfache Eintrag einmal (Nr. 1.3);
    - Typ frei und keine Längenbeschränkung (Nr. 1.1, 1.5; Z. 62–80).
    - Faktoren: Eine verwendete fehlende Stufe ist ein fehlender Eintrag, eine unbenutzte nicht, wie in der Mini-Referenz (ACC-2).
    - Einzelfall `levels = NA`: E2.
  - **K-M4r-2:**
    - Rechnung aus `b` vor der Rundung der Steigung und Rückfall gegen Zwischenüberlauf, in allen Zweigen mit Koeffizienten (Nr. 2.5);
    - Meldung genau bei Steigung 0 und `b != 0`, derselbe Satz in `linearity_note` (Nr. 2.8);
    - keine neue Schwelle (Z. 96–123).
    - Zweig für `b == 0`: E1.
  - **K-M4r-3:**
    - Nur die Liste der Bedingungsgruppen wird vor der Rechnung geordnet; `msa_agreement_groups()` bleibt (Nr. 3.4).
    - Geordnet wird nach den typisierten Spalten, eine fehlende Kennung zuletzt (Nr. 3.1, 3.3).
    - `print()` und Bericht übernehmen die Folge (Nr. 3.6).
    - Für Zeichenkennungen keine Radix-Sortierung (ADR-066 Nr. 11.6).
  - **K-M4r-4:** Der Satz steht in derselben Meldung unmittelbar hinter dem bisherigen. Konstanz wie bisher (Nr. 4.1 bis 4.3), je Regression (Nr. 4.4; Z. 164–179).
  - **K-M4r-5:** `results='asis'` und `print(knitr::kable(…))` mit derselben Beschriftung, `counts-note` unverändert (Nr. 5.1; Z. 183–189).
  - **Dokumentation** (Z. 191–199):
    - `?msa_agreement`;
    - `?msa_bias` mit BL-152, der Folge, der Meldung und dem R²-Satz;
    - fünf Einträge in `NEWS.md`;
    - zwei Stellen der Vignette;
    - `acmg_modal()` bleibt.
- **Architektur:**
  - Unter `R/` ändert sich nur `R/agreement.R` (ADR-065 Nr. 1). Keine Exporte, Importe, Suggests, Anker oder Golden-Daten (Z. 50–56).
  - `R/report.R` und `R/report-data.R` bleiben (Z. 207); die Vorlage ändert sich nur im Chunk `counts`.
- **Verträge:**
  - Signaturen und ANK-02 bleiben (Z. 62–63, 86, 90). Die Eingabeprüfung wirkt ohne Übergangsfrist (Nr. 1.5).
  - „Wie nach M4q“ gilt mit den Ausnahmen aus Nr. 2.7 und 3.4 (Z. 24–28).
  - Unit-Tests mit eigenen Fehlertexten werden als Ausgabeverträge gekennzeichnet, nicht gelockert (Z. 416–421).
- **Vollständigkeit:**
  - Die Dateiliste aus docs/05 §M4r steht vollständig in der Tabelle (Z. 36–48).
  - BL-134 Nr. 2: alle vier Tests, mit Konstruktionen, die die genannten Mutanten trennen (Prüflauf H).
  - BL-165 Nr. 2: die Zelle der Metadatentabelle (Z. 423–430).
  - Neu kommt der Unit-Test aus ADR-066 Nr. 2.4 hinzu.
- **Risiken:**
  - P-M4r-01 bis P-M4r-11 decken die Hauptwege ab (ADR-066 Nr. 10).
  - **LESSONS:** Der Plan prüft die numerischen Randfälle als Klasse (P-M4r-03; Z. 206): beide Regressionen, subnormale Werte, `b == 0`, zwei Beobachtungen, verschwindende Reststreuung, noLD-Fälle. E1 verkleinert die Zahl der Rechenwege.
  - Der Kollaterallauf zeigt keinen Bestandstest, der die alte Folge, den alten Achsenabschnitt oder den alten Hinweis festschreibt (Prüflauf D).
- **Gate-Abdeckung:**

  | Gate | Abdeckung |
  | --- | --- |
  | tests | die fünf M4r-Abnahmedateien (20 Tests), dazu Bestand, Klasse A, E2E und Fuzz (`config.env:205`); in der Probe ändert sich außerhalb von M4r kein Ergebnis (D) |
  | lint | zweimal, der zweite Lauf ohne Suggests (`config.env:206`); der neue Unit-Test zum Bericht braucht den Schutz aus ADR-066 Nr. 11.2 |
  | mutgate, mutfull | `R/agreement.R` ganz. `MUT_SCORE_MIN` und `MUT_SCORE_FLOOR` 80 ohne Baseline (`config.env:229–230`; ADR-065 Nr. 12). Je Mutant laufen alle fünf M4r-Dateien (ACC-8). E1 nimmt verhaltensgleiche Mutanten aus der Zeile des Achsenabschnitts |
  | trace | jede K-M4r-Nummer hat ihre Abnahmedatei |
  | territory | Dateiliste in `PLAN.md` Z. 36–48; alle Pfade liegen in `BUILDER_EXTRA_PATHS_REGEX` (`config.env:200`) oder sind Builder-Handoff (`PROGRESS.md`) |
  | deps | keine neue Abhängigkeit |
  | golden-adr | `GOLDEN_PATH_REGEX='^inst/extdata/'` (`config.env:275`); BUILD ändert dort nichts. ANK-37, ANK-96 und ADR-066 liegen vor `plan/M4r` |

## Hinweise für BUILD

- **Vertrag:** `PLAN.md` (Runde 1) und ADR-066 Nr. 1 bis 9; bei Abweichung gilt das ADR.
- **K-M4r-1:**
  - Prüfung auf `as.character(levels)`, nicht `is.na(levels)` (ADR-066 Nr. 11.1); keine Längenausnahme, also endet auch `levels = NA` mit dem Fehler (E2).
  - Unit-Test nach ADR-066 Nr. 2.4; Hilfe nach Nr. 2.5.
- **K-M4r-2:**
  - Ein Ausdruck für den Achsenabschnitt; Rückfall und Prüfung auf endliche Werte bleiben, die Zeile zu `t_intercept` bleibt wie in done/M4q (E1).
  - Meldung genau bei Steigung 0 und `b != 0`, nach der Prüfung auf endliche Koeffizienten. Hinweise sammeln, nicht überschreiben.
- **K-M4r-3:** `order()` über die typisierten Kennungen je einer Zeile der Gruppe, ohne `method = "radix"` (ADR-066 Nr. 11.6); `msa_agreement_groups()` bleibt unverändert.
- **K-M4r-5:** wie der Chunk `boot` (ADR-066 Nr. 11.7).
- **Tests:**
  - `test-report-m4r.R` schützt Suggests und pandoc wie `test-report-m4q.R` (ADR-066 Nr. 11.2).
  - Die Konstruktionen für Restgrenze und Scheitel aus `PLAN.md` Z. 403–404 trennen die genannten Mutanten (Prüflauf H).
  - Rd-Dateien nach ADR-066 Nr. 11.3.
- **Prüfumfang** laut Testplan (`PLAN.md` Z. 432–494). Abnahmewege, die Git verwenden, bleiben beim Orchestrator (P-M4r-08).
