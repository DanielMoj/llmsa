# REVIEW — M4r, Runde 1

Rolle: Reviewer · Phase: `50-code-review` · Runde: 1 · Stand: 11.12.2026 · Gegenstand: Diff seit `plan/M4r` (Commit `09158b0`) bis HEAD `706e199` (Gates r1 nach QA) · Gate-Fakten: `orchestrator/state/M4r/gates.json`, Runde 1, 11.12.2026 16:18, SHA `bed831b`. Es gibt keine `ARBITER.md`, keine `PLAN-UPDATE.md`, keine `REVIEW-INPUT.md` und keine `MUT-EQUIV.json`. Keine Git-Kommandos; den Diff habe ich ohne Git aus den Objekten unter `.git` gelesen (Prüflauf A).

## Ergebnis

**Verdict PASS, blocking leer.**

- **Gates:** alle acht `pass`, `result = pass`.
  - mutgate 92,65 bei verlangten 80. Für den Umfang `R/agreement.R` gab es noch keine Baseline; das Gate hat sie mit diesem Lauf angelegt (ADR-065 Nr. 12).
  - mutfull ist in M4r nicht fällig.
- **Spec:**
  - K-M4r-1 bis K-M4r-5 sind erfüllt, ihre Abnahmetests im Gate grün.
  - ADR-066 Nr. 1 bis 9 sind eingehalten. Die drei Punkte, die nach ADR-066 (Konsequenzen) nur das Code-Review prüft, stimmen: Unit-Test zu `levels = NA` (Nr. 2.4), ein Ausdruck für den Achsenabschnitt (Nr. 9), keine Radix-Sortierung der Zeichenkennungen (Nr. 11.6).
- **Eigene Belege:**
  - K-M4r-2 an 1.400 Regressionen mit einer Steigung unter 2^−1022, gegen eine eigene geschlossene Rechnung und `stats::lm()`: größte Abweichung 8,9e-16 beim Achsenabschnitt in Einheiten von v und 1,4e-14 beim t-Wert (Prüflauf B).
  - Gegen done/M4q: 500 Datensätze nach Nr. 2.7, 220 Pläne nach K-M4r-3 und 180 Aufrufe nach K-M4r-1, ohne unerlaubte Abweichung (Prüfläufe B bis D).
  - `man/` und `NAMESPACE` gleichen einer Neuerzeugung mit roxygen2 (Prüflauf E). Abschnitt 2 des Berichts zeigt das Verlangte (Prüflauf F).
  - Alle 64 überlebenden Mutanten habe ich einzeln gegen das Original ausgeführt (Prüflauf G).
- **BL-134 Nr. 2:** Die vier Tests sind vorhanden, ihre benannten Mutanten sind `Killed` (Abschnitt „Mutation und MUT-EQUIV“).
- **MUT-EQUIV:** keine Anträge, daher keine `MUT-EQUIV-APPROVED.json`.
- **Nonblocking, alle minor:**
  - E1: drei Überlebende zum Wortlaut der neuen Meldung zu `levels`;
  - E2: drei Überlebende am Rückfall der Steigung (`R/agreement.R:545`); einer ändert gewöhnliche Steigungen in den letzten Bits;
  - E3: fünf Überlebende am inneren Scheitel (`:609`);
  - E4: drei Überlebende an `:403`, `:189` und `:151`; `:151` hatte M3a als gleichwertig geführt;
  - E5: Der Unit-Test zu „b exakt null“ prüft den Achsenabschnitt nur mit Toleranz;
  - E6: Leerzeile in der Liste von `NEWS.md`;
  - E7: [INFRA] Socket in der Builder-Sandbox (M4r-BUILD-INFRA-01).
- **Backlog:**
  - Erledigt: BL-132, BL-133, BL-152, BL-164 und BL-167.
  - Abgeschlossene M4r-Teile: BL-134 Nr. 1 und die vier Tests aus Nr. 2, BL-165 Nr. 2 und Nr. 3, BL-166 Nr. 3 (Vignette).
  - Neu: BL-169 (E1, E2, E5, E6). E3 und E4 stehen bei BL-134, E7 bei BL-86.

### An den Betreiber

1. **Prüfung auf drei Betriebssystemen nach DONE** (docs/05 §M4r, Release-Bedingungen; BL-138).
   - Zeichenkennungen ordnet `msa_bias()` nach der Sortier-Locale wie `sort()` (Nr. 3.5). Gate und Proben hatten nur C.UTF-8; ADR-066 Nr. 11.6 habe ich am Code geprüft (Prüflauf D). Die Tests nutzen Kennungen ohne Abhängigkeit von der Locale; eine Abweichung zeigte auch die CI nicht.
   - Der Rückfall `msa_bias_scaled_mean()` wirkt nur ohne long double. Drei Überlebende an `:471` und `:490` sind deshalb im Gate nicht beobachtbar. Auf macOS (arm64) waren die Tests `test-bias-linearity.R:224–265` ohne diesen Rückfall rot (BL-137); dort träfen sie diese Mutanten (gefolgert, nicht ausgeführt).
2. **docs/05 §M4r Nr. 1.4:** Der Wortlaut nimmt die einelementige Skala mit fehlendem Eintrag noch aus. Vorschlag aus ADR-066 (Konsequenzen): „Eine leere Skala und eine einelementige Skala ohne fehlenden Eintrag sind keine Fälle dieses Fehlers; ihr Verhalten bleibt wie nach M4q.“ Produkt, Hilfe und Unit-Test folgen ADR-066 Nr. 2.
3. **BL-166 Nr. 3:** Den Inhalt von Kapitel 3 bei van der Vaart (1998) am Buch prüfen. Der Vignettentext folgt ADR-065 Nr. 10.
4. **Vor dem Tag der Version 0.3.0:** Live-Lauf von `backend_ellmer()` (BL-17) und Prüfung mit Handbuch (BL-157), docs/05 Z. 305; dazu die Entscheidung zu BL-168 Nr. 6 und Nr. 7 (ADR-065 Nr. 13).

### Ablauf

Mit PASS setzt der Orchestrator `done/M4r`. Nach docs/05 folgt danach die Prüfung auf drei Betriebssystemen (Punkt 1).

## Gelesen

- **Rollen und Protokoll:** `AGENTS.md`, `CLAUDE.md`, `IMPLEMENTATION-RULES.md`, `contracts/PROTOCOLS.md`, `orchestrator/handoff/SCHEMA.md`, `orchestrator/LESSONS.md`.
- **Spezifikation und ADRs:** docs/05 §M4r ganz (Z. 217–305), ADR-065 und ADR-066 ganz.
- **Handoff:**
  - `PLAN.md`, `PLAN-REVIEW.md` und `verdict-plan.json` (M4r, Runde 1);
  - `QA.md`;
  - `CRITERIA.json` mit K-M4r-1 bis K-M4r-5.
- **Builder:** `PROGRESS.md`, Abschnitt M4r, und `NEWS.md`.
- **Gates:** `gates.json` und alle `gate-*.log` unter `orchestrator/state/M4r/`, dazu `reports/mutation/mutation.json`. `orchestrator/state/M4r/shots/` ist leer.
- **Diff:** jede geänderte Datei ganz (Prüflauf A), dazu der Diff von `ffb138d` (BL-167, Prüflauf H).
- **Früher:** Mutationstabelle und Einwände E12 bis E16 aus `orchestrator/handoff/M3a/REVIEW.md`; die Backlog-Einträge aus docs/05 §M4r „Backlog in diesem Meilenstein“, dazu BL-86, BL-137, BL-166 und BL-168.

## Gates (Fakten)

| Gate | Status | Detail |
| --- | --- | --- |
| deps | pass | |
| lint | pass | zwei Läufe `R CMD check`, je „Status: 1 NOTE“ (`gate-lint.log` Z. 89, 182): Versionsnummer 0.2.0.9000 |
| tests | pass | siehe unten |
| trace | pass | „alle Kriterien sind wörtlich und beidseitig verknüpft“ |
| territory | pass | letzter Diff sauber (QA, Runde 1, Basis `791cfd7`) |
| mutgate | pass | score 92,65, verlangt 80, Baseline 92,65, Floor 80 |
| golden-adr | pass | „keine Golden-/Ankeränderung“ |
| mutfull | pass | „nicht fällig in M4r“ |

- **tests** (Erwartungen):

  | Ordner | PASS | FAIL | WARN | SKIP |
  | --- | ---: | ---: | ---: | ---: |
  | testthat | 12.347 | 0 | 0 | 1 |
  | acceptance | 20.648 | 0 | 8 | 0 |
  | fuzz | 13.567 | 0 | 1 | 0 |

  - Dazu simulation 257 und e2e 3.190 Erwartungen, ohne Fehler und ohne Warnung.
  - Der Skip ist der ellmer-Test `test-backends.R:32` (`gate-tests.log` Z. 900–902).
  - Die Warnungen stehen nur in Tests früherer Meilensteine, wie in M4q: m1b-4 (zwei), m2-3 (sechs) und m3d-qa-fuzz (eine).
  - M4r-Abnahme: K-M4r-1 44, K-M4r-2 49, K-M4r-3 40, K-M4r-4 16 und K-M4r-5 28 Erwartungen.
  - Unit-Tests des Builders: neu `test-agreement-m4r.R` 2.086, `test-bias-m4r.R` 369 und `test-report-m4r.R` 16; geändert `test-agreement-m3a.R` 177, `test-bias-linearity.R` 352 und `test-report-m4q.R` 89 Erwartungen.
  - QA: `test-m4r-qa-e2e.R` 1.890 und `test-m4r-qa-fuzz.R` 1.746 Erwartungen.
- **mutgate:** 928 Mutanten in `R/agreement.R`. Der Lauf ohne Mutant dauerte 381,2 s mit 856 Tests ohne Fehler, der ganze Lauf 49.477,8 s (`gate-mutgate.log` Z. 3, 937). Einzelheiten im Abschnitt „Mutation und MUT-EQUIV“.

## Einwände (Runde 1)

- [E1] (minor) Gate mutgate (pass, `gate-mutgate.log` M4r r1 Z. 1015–1023); ADR-066 Nr. 1.1; ADR-035 Nr. 1 — **Befund:** Drei Überlebende in der neuen Prüfung von `levels` (`R/agreement.R:76–85`), ohne Approval, alle zum Wortlaut der Meldung:
  - `:81` „<non-empty string> → ""“: Präfix „ Duplicated entries: “;
  - `:82` zweimal „<non-empty string> → ""“: Trenner „, “ und Schlusspunkt.
  - Die Tests prüfen `levels` und jeden mehrfachen Eintrag einzeln mit `fixed = TRUE` (`tests/testthat/test-agreement-m4r.R:45–51`). Das genügt ADR-066 Nr. 1.1 („Klasse und übriger Wortlaut sind frei“), und das Produkt ist richtig. Es fehlt nur ein Test des eigenen Formats, wie in M4q E1.

  — **Vorschlag:** beim nächsten Eingriff in `R/agreement.R` ein Unit-Test, der die ganze Meldung für zwei mehrfache Einträge als gekennzeichneten eigenen Formatvertrag vergleicht (neu BL-169).
- [E2] (minor) Gate mutgate (pass, `gate-mutgate.log` M4r r1 Z. 988–990, 1006–1008, 1024–1026); docs/05 §M4r Nr. 2.7; M3a REVIEW r1, Mutationstabelle (damals Z. 505) — **Befund:** Drei Überlebende am Rückfall der Steigung `if (!is.finite(slope) || slope == 0) slope <- (b * yc$scale) / xc$scale` (`R/agreement.R:545`, seit M3a unverändert), ohne Approval und nicht gleichwertig:
  - „== → !=“ rechnet jede endliche Steigung ungleich 0 über den Rückfall. Das ändert gewöhnliche Steigungen in den letzten Bits: in 304 von 1.000 Regressionen aus Prüflauf B und in 168 von 360 Aufrufen aus Prüflauf G. Nach Nr. 2.7 („Die übrigen Felder sind wie nach M4q“) wäre das ein Fehler. Die fünf Fälle der Abnahme zu Nr. 2.7 und die Unit-Tests treffen keinen solchen Datensatz.
  - „<n> - 1 → <n> - 1“ (`slope == -1`) und „<n> + 1 → <n> + 1“ (`slope == 1`) schalten den Rückfall für eine unterlaufene Steigung ab. Sichtbar wird das, wenn `b * (yc$scale / xc$scale)` zu 0 rundet, `(b * yc$scale) / xc$scale` aber nicht. Beispiel aus Prüflauf G: Referenzen 0, 0 und viermal 2^100, Abweichungen 1,192 · 2^−974 und fünfmal 0. Das Produkt gibt die Steigung −2^−1074 (−4,94e-324) ohne Meldung aus. Die Mutanten geben 0 aus und für beide Regressionen die Meldung zur Steigung.
  - Das Produkt ist richtig: Prüflauf B findet gegen done/M4q keine Abweichung außer bei `intercept` und `t_intercept`, beide innerhalb von ANK-TOL.arithmetic.

  — **Vorschlag:** (1) Abnahme oder QA: Nr. 2.7 an mehr Datensätzen der Größenordnung 1 gegen done/M4q vergleichen. (2) Unit-Test mit dem Beispiel oben: Steigung −2^−1074, auf die die geschlossene Rechnung −a / (2 · 2^100) rundet, und keine Meldung. Neu BL-169.
- [E3] (minor) Gate mutgate (pass, `gate-mutgate.log` M4r r1 Z. 952–954, 991–996, 1009–1014); BL-134 Nr. 2 („innerer Scheitel“); docs/05 §M4r, Backlog (Z. 288) — **Befund:** Fünf Überlebende in `a <- slope^2 - width^2 / sxx` (`R/agreement.R:609`, seit M3a unverändert), ohne Approval und nicht gleichwertig: „^ → *“ (`width*2`), „<n> - 1 → <n> - 1“ (`slope^1`, `width^1`) und „<n> + 1 → <n> + 1“ (`slope^3`, `width^3`).
  - In zwei Zufallsgittern von `msa_bias_in_band()` mit je rund 20.000 Aufrufen weichen sie ab: `width*2` 70 und 45, `slope^1` 151 und 127, `slope^3` 35 und 21, `width^1` 3 und 0, `width^3` 13 und 0 (Prüfläufe B und G).
  - Der verlangte Test mit einem Scheitel außerhalb des Bereichs (`tests/testthat/test-bias-m4r.R:216–224`) trifft den benannten Mutanten „&& → ||“ in Z. 613. Den inneren Scheitel prüfen die Tests weiter nur grob (M3a REVIEW r1). Das ist eine übrige Stelle nach docs/05 Z. 288; das Produkt ist richtig.

  — **Vorschlag:** beim nächsten Eingriff ein Scheitelzeuge mit innerem Scheitel, an dem allein q > 0 ist, mit Sollwert aus der geschlossenen Quadratik. Bleibt in BL-134 Nr. 2.
- [E4] (minor) Gate mutgate (pass, `gate-mutgate.log` M4r r1 Z. 1036–1038, 1072–1074, 1123–1125); BL-134 Nr. 2 und Nr. 3; docs/05 §M4r, Backlog (Z. 288) — **Befund:** Drei weitere Überlebende sind nicht gleichwertig; das Produkt ist an allen drei Stellen richtig (Prüflauf G):
  - `:403` „|| → &&“ (Klasse von `level`): Mit `level = as.difftime(0.95, units = "secs")` oder `factor(0.95)` endet das Original mit dem Fehler zu `level`. Der Mutant läuft an der Prüfung vorbei und endet später mit einem anderen Fehler, beim Faktor nach zwei Warnungen. Der Test `tests/testthat/test-bias-m4r.R:247–250` nutzt eine Klasse über einer Zahl, die beide annehmen.
  - `:189` „TRUE → FALSE“ (`trim`, Breite der Konfliktwerte): Mit den Konfliktwerten 1 und 10 nennt das Original `"1", "10"`, der Mutant `" 1", "10"`. Der Test (`:251–254`) nutzt zwei Werte gleicher Breite.
  - `:151` „NA_character_ → NA“: M3a hat die Stelle als gleichwertigen NA-Typ geführt (BL-134 Nr. 3, damals Z. 138). Sie ist es nicht: Hat kein Item eine gültige Antwort und gibt es eine Referenz, ist `modal$value` im Mutanten `logical` statt `character` (36 von 480 Aufrufen; kleinstes Beispiel: Antworten „X“, `NA` und „X“ mit `levels = c("A", "B")`).
  - `:403` und `:189` sind übrige Stellen nach docs/05 Z. 288; `:151` gehört zu den Spaltentypen aus BL-134 Nr. 2.

  — **Vorschlag:** beim nächsten Eingriff je ein Unit-Test: `level` als `difftime` oder Faktor; Konfliktwerte verschiedener Breite; Typ von `modal$value` ohne gültige Antwort. Bleibt in BL-134 Nr. 2; aus der Liste in Nr. 3 fällt Z. 138 (heute 151) heraus.
- [E5] (minor) ADR-066 Nr. 9.4; `PLAN.md` Z. 385 („b exakt null mit identischen Koeffizienten“); `tests/testthat/test-bias-m4r.R:43–48`, `:69`, `:85–87` — **Befund:** In den drei Fällen mit einem Koeffizienten von exakt 0 prüft der Unit-Test `slope` und `t_slope` mit `identical()`, `intercept` aber nur innerhalb von ANK-TOL.package_compare. Dass der ganze Koeffizientenvektor bitgleich bleibt, belegt nur die Abnahme (ADR-066 Nr. 3.4: `identical()` zu done/M4q, im Gate grün). Das Produkt ist richtig: Bei `b == 0` ist der Achsenabschnitt `yc$mean` wie im alten Weg (ADR-066 Nr. 9.2). — **Vorschlag:** beim nächsten Eingriff in diesen Fällen `intercept` mit `identical()` gegen den Mittelwert der Zielwerte prüfen (neu BL-169).
- [E6] (minor) `NEWS.md:17`; docs/05 §M4r, Dokumentation (Z. 277) — **Befund:** Eine Leerzeile trennt die fünf neuen Einträge von den älteren derselben Liste. In CommonMark und Pandoc wird die Liste dadurch „locker“: Jeder Eintrag der Entwicklungsversion erscheint als eigener Absatz mit größerem Abstand. Die fünf verlangten Einträge sind inhaltlich vollständig. — **Vorschlag:** die Leerzeile beim nächsten Eintrag in `NEWS.md` entfernen (neu BL-169).
- [E7] (minor) [INFRA] `PROGRESS.md` Z. 135–153 (M4r-BUILD-INFRA-01); BL-86 — **Befund:** In der Builder-Sandbox endet `tests/e2e/test-m3d-qa-e2e.R:180` (QA-M3d-E2E-2) mit „System failure for: socket() (Operation not permitted)“, weil dort kein lokaler Server starten darf. Die Ursache liegt außerhalb des Builder-Territoriums; im tests-Gate ist `tests/e2e` ganz grün (3.190 Erwartungen). Für den Builder nonblocking. — **Vorschlag:** keine Maßnahme am Produkt; Stand bei BL-86 nachgetragen.

## Prüfung nach Gesichtspunkten

### Spec- und Vertragstreue

- **K-M4r-1** (docs/05 §M4r Nr. 1; ADR-066 Nr. 1, 2):
  - Die Prüfung steht in `R/agreement.R:76–85`, nach `weights`, `fleiss` und `stop_if_missing_cols()` und vor `resolve_reference()` (Nr. 1.2).
  - Sie arbeitet auf `as.character(levels)` (Nr. 1.1, ADR-066 Nr. 11.1): `NaN` ist kein fehlender Eintrag, eine fehlende Faktorstufe ist einer, `""` ist gültig.
  - Die Meldung nennt `levels` und jeden mehrfachen Eintrag einmal mit `encodeString(quote = '"')`; `call. = FALSE` (Nr. 1.3).
  - Es gibt keine Mindestlänge: `levels = NA` endet mit dem Fehler (ADR-066 Nr. 2). Die leere Skala und einelementige Skalen ohne fehlenden Eintrag bleiben wie nach M4q (Abnahme).
  - Der Unit-Test nach ADR-066 Nr. 2.4 ist da: `tests/testthat/test-agreement-m4r.R:34–53` prüft `NA`, `NA_character_` und `factor(NA, exclude = NULL)` ohne und mit drei Formen von `reference`, mit allen drei `weights` und beiden Werten von `fleiss`. Verlangt sind der Fehler, `levels`, `conditionCall()` `NULL` und kein Signal davor.
- **K-M4r-2** (Nr. 2; ADR-066 Nr. 3, 9):
  - Der Achsenabschnitt entsteht für jedes `b` aus einem Ausdruck, `yc$mean - yc$scale * (b * (xc$mean / xc$scale))` (`:546`). Der Rückfall für einen nicht endlichen Wert (`:547`) und die Prüfung auf endliche Koeffizienten (`:548–550`) bleiben; einen Zweig für `b == 0` gibt es nicht (ADR-066 Nr. 9.1).
  - `t_intercept` ist unverändert `(intercept / yc$scale) / (sigma * sqrt(…))` (`:579–580`).
  - Die Meldung entsteht nach der Prüfung auf endliche Koeffizienten, genau bei `slope == 0 && b != 0` (`:551–554`; ADR-066 Nr. 9.3). Spätere Zweige hängen ihre Sätze an `out$note` an (`:565`, `:575`), und `msa_bias()` übernimmt alle Sätze in `linearity_note` (`:444`).
- **K-M4r-3** (Nr. 3; ADR-066 Nr. 4, 11.6):
  - `:422–424` ordnet die Bedingungsgruppen mit `order(d$model_id[first], d$prompt_id[first], na.last = TRUE)`, bevor je Bedingung gerechnet wird.
  - Ohne `method` sortiert `order()` Zeichenkennungen mit der Shell-Sortierung nach der Locale wie `sort()`; Radix nimmt es nur, wenn alle Schlüssel Zahlen, Faktoren oder logische Werte sind (ADR-066 Nr. 11.6).
  - Die Einheiten der Alpha-Rechnung und die Item-Gruppen sind unberührt (Nr. 3.4).
- **K-M4r-4** (Nr. 4; ADR-066 Nr. 5): Im Zweig `n == 2L` hängt `:564` den Satz zu R² nur bei Konstanz in derselben Meldung an (`msa_bias_constant()`, ADR-052 Nr. 17.3.2). Der bisherige Satz ist wortgleich.
- **K-M4r-5** (Nr. 5; ADR-066 Nr. 6, 11.7): Der Chunk `counts` hat `results='asis'` und `print(knitr::kable(…))` mit unveränderter Beschriftung, sonst `cat(na_text)` (`inst/templates/validation_report.Rmd:70–75`). `counts-note` ist unverändert.
- **Dateien** (docs/05 §M4r „Dateien“): Unter `R/` ändert sich nur `agreement.R`. Alle übrigen geänderten Dateien stehen in der Liste; dazu kommen `PROGRESS.md` (Builder) und die QA-Dateien. `acmg_modal()` steht weiter in der Hilfe (`R/agreement.R:48`).
- **Dokumentation** (docs/05 Z. 273–278): alle Punkte umgesetzt.
  - `?msa_agreement`: die Regel zu `levels` (`R/agreement.R:13–17`).
  - `?msa_bias`: die Überdeckung des Biasintervalls (`:347–348`, BL-152), der Satz zu R² bei zwei Beobachtungen (`:365–367`), Rechnung auf skalierten Daten und Meldung (`:371–374`) und die Folge von `by_condition` (`:380–384`).
  - `NEWS.md` Z. 3–16: die fünf verlangten Einträge, der zu `levels` als sofort wirkende Eingabeprüfung und der zur Folge mit dem Hinweis auf v0.2.0. E6 betrifft nur die Form.
  - `vignettes/validation.Rmd:460` und `:465`: „Cambridge University Press“ und „point to this method“. Sonst ist die Vignette unverändert (Prüflauf A).
- **Backlog in diesem Meilenstein** (docs/05 Z. 284–291): alle Punkte umgesetzt (Abschnitte „Mutation und MUT-EQUIV“ und „Backlog“).

### API-Diff

- `NAMESPACE`, `DESCRIPTION` und alle Signaturen sind unverändert; es gibt keine neue Funktion.
- **Verhaltensänderungen nach Spec:** der Fehler zu `levels` (K-M4r-1), `intercept`, `t_intercept` und die Meldung beim Unterlauf (K-M4r-2), die Folge von `by_condition` (K-M4r-3) und der Satz zu R² (K-M4r-4). Alle stehen in NEWS.

### Entkernte Tests

- In bestehenden Testdateien sind nur zwei Arten von Änderungen:
  - Kommentare zur Kennzeichnung nach BL-134 Nr. 1: `test-agreement-m3a.R:8` und `:219`, `test-bias-linearity.R:360` und `:383`.
  - `test-report-m4q.R:64–80`: Die Prüfung der Zellen „Model“ und „Provider“ der Metadatentabelle ersetzt das immer erfüllte `expect_match(html, "not reported", fixed = TRUE)` (BL-165 Nr. 2). Das ist strenger.
- Abnahmetests, QA-Tests früherer Meilensteine und Anker sind unverändert (Prüflauf A).

### Gelockerte Konfiguration

- `DESCRIPTION`, `NAMESPACE`, `.Rbuildignore`, `tests/acceptance/` und `reference/anchors/` sind unverändert (Prüflauf A).
- **Verlangter Score 80:** Für den Umfang `R/agreement.R` gab es keine Baseline (ADR-065 Nr. 12, ADR-066 Nr. 11.5); das Gate hat 92,65 angelegt. M3a hatte für dieselbe Datei 718 / 789 = 91,0 (M3a REVIEW r1). Dieser Lauf liegt darüber.
- `MUT_TEST_EXCLUDE` (`gate-mutgate.log` Z. 2) ist wie in M4q (ADR-065 Nr. 12). Die M4r-Abnahme läuft je Mutant mit (ADR-066 Nr. 7.1).

### Harte Erwartungswerte

- Die neuen Tests leiten ihre Sollwerte unabhängig ab:
  - K-M4r-2 aus geschlossener einfacher Regression und `stats::lm()` auf den skalierten Daten (`test-bias-m4r.R:22–33`, `:63–75`);
  - Alpha aus einer eigenen Aufzählung der Paare (`test-agreement-m4r.R:103`, `:131`);
  - `levels` aus `as.character()`, die mehrfachen Einträge als Testparameter (`:24–36`);
  - Scheitel und Restgrenze aus geschlossener Quadratik und exakten Summen (`test-bias-m4r.R:216–245`).
- Momentaufnahmen der eigenen Ausgabe sind gekennzeichnet: `test-bias-m4r.R:212` (Druckzeile), `test-report-m4r.R:20` (Markup) und die vier Stellen aus BL-134 Nr. 1.
- Toleranzen kommen aus ANK-TOL über `numeric_tolerance()` (`test-bias-m4r.R:50`).

### Erfundene Daten

- Alle Fixtures sind synthetisch und als Testparameter benannt (`test-agreement-m4r.R:1`, `test-bias-m4r.R:1` und `:36`). Keine Zahl wird als Messwert ausgegeben.

### Golden und Anker

- golden-adr ist `pass`, `reference/anchors/` ist unverändert.
- ANK-37 und ANK-96 stehen vor `plan/M4r` (ADR-066 Nr. 8.4).

### Sichtbare Defekte

- Abschnitt 2 des Berichts ist richtig (Prüflauf F). `orchestrator/state/M4r/shots/` ist leer.
- Sonst nur die Leerzeile in `NEWS.md` (E6).

## Mutation und MUT-EQUIV

- **mutgate** ist grün: 92,65 bei verlangten 80. **mutfull** ist in M4r nicht fällig.
- Es gibt keine `MUT-EQUIV.json`, daher schreibe ich keine `MUT-EQUIV-APPROVED.json`.
- **Bericht** (`reports/mutation/mutation.json`, Quelle gleich `R/agreement.R`; `gate-mutgate.log` Z. 939–1138):
  - 928 Mutanten, davon 807 Killed, 64 Survived, 0 NoCoverage und 57 RuntimeError.
  - Score nach der Gate-Formel 807 / 871 = 92,65 %; RuntimeErrors fallen aus dem Nenner. muttest zeigt 93,1 % (Z. 1134), weil es Fehler als erkannt zählt.
- **BL-134 Nr. 2, die vier Tests und ihre benannten Mutanten** (docs/05 Z. 288; ADR-066 Nr. 11.5):

  | Test | Stelle | Mutanten | Status |
  | --- | --- | --- | --- |
  | nicht gekreuzter Plan, `test-agreement-m4r.R:103` | `:200`, `split(…, drop = TRUE)` | „TRUE → FALSE“ | Killed |
  | Scheitel außerhalb des Bereichs, `test-bias-m4r.R:216` | `:613` | „&& → \|\|“ | Killed |
  | Restgrenze bei 9 ε, 10 ε und 11 ε, `test-bias-m4r.R:226` | `:558` | „<= → <“, Literal 9, Literal 11 | Killed |
  | eine Zeile unter einem zweiten Modell, `test-bias-m4r.R:195` | `:429`, Schlüssel | Index 2, 0, `1 + 1L` und `1 - 1L`, je für beide Kennungen | Killed |

  - Von den übrigen Stellen sind geschlossen: genau zwei paarbare Werte (`:253` „< → <=“ und Literal 3), Spaltentypen (`:135`, `:430`, `stringsAsFactors`) und das Etikett „overall“ (`:421`), alle Killed.
  - Offen bleiben die Klasse von `level` und die Breite der Konfliktwerte (E4) sowie der innere Scheitel (E3).
- **Einordnung der 64 Überlebenden**, ohne Approval (Prüflauf G):

  | Gruppe | Anzahl | Stellen |
  | --- | ---: | --- |
  | nicht gleichwertig, neuer Code (E1) | 3 | `:81`, `:82` (2): Wortlaut der Meldung |
  | nicht gleichwertig, unveränderter Code (E2 bis E4) | 11 | `:545` (3), `:609` (5), `:403`, `:189`, `:151` |
  | nur ohne long double beobachtbar | 3 | `:471` „!<condition> → <condition>“ und „> → <“, `:490` `1^…` |
  | gleichwertig | 47 | siehe unten |

  Die drei nur ohne long double beobachtbaren schalten den Rückfall `msa_bias_scaled_mean()` ab. Er greift nur, wenn `mean()` endlicher Werte überläuft; mit long double (Gate, x86_64) geschieht das nie (BL-137, An den Betreiber Nr. 1).

  Die 47 gleichwertigen gaben in Prüflauf G auf allen Eingaben in der dokumentierten Form dasselbe Ergebnis wie das Original:
  - NA-Typen (23): `:97` (3), `:100` (2), `:148` (2), `:101`, `:266`, `:461`, `:502` (4), `:503`, `:527` (3), `:528` (3), `:529` (2). Die Zuweisung in einen typisierten Vektor oder `c()` mit Zahlen wandelt um; `:100` und `:148` gehen nur in Mittelwerte ein.
  - Formel-Terme „+ → -“ (6): `:104` (2), `:106`, `:112`, `:113`, `:143`. `model.frame()` behält die Variable eines abgezogenen Terms (wie M3a).
  - `stringsAsFactors` (2): `:74`, `:407`. `as.data.frame()` übergeht das Argument bei einem Data Frame, und `runs` ist nach der Hilfe ein `msa_runs`-Objekt (`:12`, `:327`). Nur eine Liste als `runs` ergäbe Faktorspalten (120 von 120 Aufrufen mit Liste).
  - `drop = TRUE` auf mehreren Spalten (2): `:185`, `:426`.
  - Etikett einer Bedingung (4): `:427` und `:428`, je Index 2 und `1 + 1L`. Das Etikett erscheint nur in Meldungen von Bedingungen mit mindestens zwei gültigen Werten, und dort sind beide Zeilen gleich (Prüflauf C: 220 Pläne mit Einzelbedingungen, kein Unterschied).
  - Grenzen (4): `:613` „< → <=“ und „> → >=“ (ein Scheitel am Rand ist ein Endpunkt); `:253` `n < 1` (n ist nie 1); `:471` „> → >=“ (`length(x)` ist dort mindestens 2).
  - Übrige (6): `:288` „* → /“ (`(i == j) / 1` ist dieselbe Zahl); `:475` `scale <- 2` (skaliert nur Nullen); `:471` zweimal „&& → ||“ und „<condition> → !(<condition>)“ sowie `:490` `1022`. Die letzten vier rechnen den skalierten Mittelwert auch bei endlichem `mean()`. Die Skalierung mit einer Zweierpotenz ist exakt (BL-137); auf allen Eingaben war das Ergebnis bitgleich.

  Die gleichwertigen Gruppen dürfte ein späterer Antrag einzeln freigeben, wenn ein mutgate sie braucht (BL-134 Nr. 3).

## QA

- QA lief einmal (Runde 1) und meldet keinen Befund (`QA.md` Abschnitt 2: 0 blocking, 0 minor, 0 nit).
- Die neuen Suiten QA-M4r-E2E-1 bis -3 und QA-M4r-FUZZ-1 bis -3 sind im Gate grün (1.890 und 1.746 Erwartungen, Seed 20261211).
- Es gibt keinen reproduzierenden roten QA-Test. `tests/fuzz/test-m3a-qa-fuzz.R:296–301` (Nr. 4.2) ist grün.
- `QA.md` Abschnitt 1 beschreibt den Gate-Stand vor dem Mutationslauf (`mutation_deferred`). Der Lauf ist inzwischen abgeschlossen (Gates).

## Eigene Prüfläufe

Alle Proben lagen unter `orchestrator/handoff/M4r/.probe-review/` und sind gelöscht; die Kopie für roxygen2 lag im `tempdir()`. Den Paketstand habe ich mit `pkgload::load_all()` aus dem Arbeitsbaum geladen. done/M4q und die Mutanten habe ich wie in ANK-37 in eine Umgebung über dem Namensraum geladen.

**A. Diff ohne Git.**
- Eigener Leser für lose und gepackte Objekte unter `.git`: zlib, Pack-Index v2, OFS- und REF-Deltas, SHA-1 je Objekt geprüft.
- Erste Eltern ab HEAD: `706e199` (Gates r1) ← `bed831b` (QA r1) ← `791cfd7` (Gates r1 vor QA) ← `f1781a9` (Build r1) ← `09158b0` (`plan/M4r`).
- **Im Build geändert:**
  - `NEWS.md`, `PROGRESS.md`;
  - `R/agreement.R`;
  - `inst/templates/validation_report.Rmd`;
  - `man/msa_agreement.Rd`, `man/msa_bias.Rd`;
  - `vignettes/validation.Rmd`;
  - unter `tests/testthat/` geändert `test-agreement-m3a.R`, `test-bias-linearity.R` und `test-report-m4q.R`, neu `test-agreement-m4r.R`, `test-bias-m4r.R` und `test-report-m4r.R`.
- **Aus der QA:** `tests/e2e/test-m4r-qa-e2e.R`, `tests/fuzz/test-m4r-qa-fuzz.R` und `QA.md`. Dazu kommt Betreiberzustand unter `orchestrator/state/`, darunter `mut-baselines.json` und `mut-reuse.json`.
- **Unverändert:** `DESCRIPTION`, `NAMESPACE`, `.Rbuildignore`, alle übrigen Dateien unter `R/`, `tests/acceptance/` und `reference/anchors/`.
- Der Arbeitsbaum gleicht HEAD bis auf `STATUS.md` und `orchestrator/state/summary.json` (Orchestrator).
- done/M4q: `R/agreement.R` aus `c6cdb54`, SHA-256 `8087442e…b7e490` wie ANK-37.

**B. K-M4r-2 und Nr. 2.7.**
- 700 Datensätze mit Skalen aus Zweierpotenzen und Zehnerpotenzen (bis 2^500 / 2^−564 und 1e200 / 1e−200), darin 1.400 Regressionen mit einer Steigung unter 2^−1022; 896 davon gibt das Produkt als 0 aus, 504 subnormal:
  - `intercept / v` gegen eine eigene geschlossene Rechnung auf x / u und y / v: größte Abweichung 8,9e-16; `stats::lm()` stimmt mit der Rechnung überein.
  - `t_intercept`, wo bestimmt (1.381 Fälle): größte Abweichung 1,4e-14; `NA` genau dort, wo t nicht bestimmt ist.
  - Meldung genau bei der Steigung 0 und einem Koeffizienten ungleich 0 (1.323 Fälle geprüft, 806 mit Meldung), derselbe Satz in `linearity_note`; keine Warnung, kein Fehler. Der Bandwert an der Referenz 0 gleicht `intercept` (Nr. 2.4).
- 500 Datensätze der Größenordnung 1 und große Datensätze mit normaler Steigung gegen done/M4q: Fehler, Meldungen, Warnungen und alle übrigen Felder gleich; `intercept` weicht höchstens 4,4e-16 ab, `t_intercept` höchstens 1,4e-13 (ANK-TOL.arithmetic 1e-10).
- Der Mutant „== → !=“ an `:545` gibt auf denselben Daten in 304 von 1.000 Regressionen eine andere Steigung (E2).
- Zufallsgitter von `msa_bias_in_band()` mit 20.000 Aufrufen gegen die fünf Mutanten an `:609` (E3).

**C. K-M4r-3.** 220 Zufallspläne mit Zeichen-, Faktor- und Zahlkennungen, fehlenden Kennungen, fehlenden Werten und Einzelbedingungen, einige nahe dem Rand des Zahlbereichs, je gegen done/M4q:
- geprüft: Folge nach Nr. 3.1 aus einem eigenen Rang-Orakel; jede Zeile nach Abgleich der Schlüssel mit `identical()`; die Zählungen nach Nr. 3.3; die Meldungen der Bedingungen in der Folge von `by_condition`, die übrigen in alter Folge; Fehlerfälle. Keine Abweichung.
- Die Etikett-Mutanten an `:427` und `:428` geben auf allen 220 Plänen dasselbe Ergebnis.

**D. K-M4r-1 und Locale.**
- 90 Aufrufe mit gültiger Skala (Referenzformen, `weights`, `fleiss`) gleichen done/M4q in Wert, Meldungen und Warnungen. 90 Aufrufe mit fehlerhafter Skala enden mit dem Fehler, `conditionCall()` `NULL`, `levels` und jedem mehrfachen Eintrag einmal, ohne Signal davor.
- Installiert war nur die Locale C.UTF-8. ADR-066 Nr. 11.6 habe ich deshalb am Code von `order()` geprüft (Spec- und Vertragstreue, K-M4r-3).

**E. roxygen.** roxygen2 8.1.1 ändert in einer temporären Kopie keine Rd-Datei und `NAMESPACE` nicht.

**F. Bericht** (K-M4r-5), HTML-Berichte mit und ohne `runs`:
- ohne `runs` in Abschnitt 2 `<p><em>Not assessed in this validation.</em></p>`, kein `pre` und kein `code`;
- mit `runs` eine `<table>` mit `<caption>Planned and valid responses per prompt variant and model.</caption>`, dem Kopf `prompt_id`, `model_id`, `n`, `n_valid` und den Zählungen.

**G. Überlebende Mutanten.** Jeder der 64 Mutanten aus `gate-mutgate.log` Z. 939–1131 ersetzt seine Zeile; die „-“-Zeile des Logs gleicht jeweils dem Quelltext. Verglichen habe ich mit dem Original über `identical()` auf Wert, Meldungen, Warnungen und Fehlertext:
- 600 Aufrufe von `msa_agreement()`: 480 mit Data Frame, 120 mit Liste; alle Referenzformen, `weights` und `fleiss`, nicht gekreuzte Pläne, Faktoren, Antworten außerhalb der Skala und Pläne ohne gültige Antwort;
- 480 Aufrufe von `msa_bias()`: 360 mit Data Frame, 120 mit Liste; Zeichen-, Faktor- und Zahlkennungen, konstante Abweichungen und Referenzen ohne Spannweite;
- neun gezielte Fälle: Konfliktwerte verschiedener Breite, fünf Klassen von `level`, der Rückfall der Steigung (E2) und Werte nahe dem Rand des Zahlbereichs;
- 20.002 Aufrufe von `msa_bias_in_band()`, darunter die zwei Scheitelzeugen.

Das Ergebnis steht in der Tabelle unter „Mutation und MUT-EQUIV“. `:81` und `:82` ändern nur den Fehlertext bei mehrfachen Einträgen; diese Eingaben lösen ihn nicht aus (Code-Lesung, E1).

**H. BL-167.** Diff von `ffb138d` gegen `c6cdb54`: Geändert ist nur `tests/testthat/test-m1d-findings.R`.
- Statt eines `expect_identical()` über die gelesenen Pfade vergleicht der Test die Namen und die mit `normalizePath(winslash = "/")` normalisierten Pfade getrennt (Z. 192–195).
- Das schwächt nichts ab; die Datei ist bis HEAD unverändert. Kein Einwand.

## Backlog

- **Erledigt** (Vermerk „M4r REVIEW r1, PASS“):
  - BL-132: `levels` und Achsenabschnitt beim Unterlauf;
  - BL-133: Folge von `by_condition` und Satz zu R²;
  - BL-152: Satz zur Überdeckung in `?msa_bias`;
  - BL-164: Chunk `counts`;
  - BL-167: Diff von `ffb138d` mitgelesen.
- **Abgeschlossene M4r-Teile:**
  - BL-134 Nr. 1 und die vier Tests aus Nr. 2; offen bleiben die Stellen aus E3 und E4.
  - BL-165 Nr. 2 und Nr. 3; Nr. 1 und Nr. 4 bleiben beim nächsten Eingriff.
  - BL-166 Nr. 3, Vignettentext; die Prüfung von Kapitel 3 am Buch bleibt beim Betreiber.
- **Nachgetragen:** BL-86 (E7).
- **Neu:** BL-169 (E1, E2, E5, E6).
