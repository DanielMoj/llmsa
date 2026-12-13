# PLAN-REVIEW — M4a, Runde 1

Rolle: Reviewer · Phase: `30-plan-review` · Runde: 1 (von `MAX_ROUNDS_PLAN=2`) · Stand: 13.12.2026 · Gegenstand: `orchestrator/handoff/M4a/PLAN.md` (Runde 1, 351 Zeilen). Es gibt keine `ARBITER.md` und keine `PLAN-UPDATE.md`. Keine Git-Kommandos.

## Ergebnis

**Verdict PASS.** Es gibt keinen blocking-Befund und vier minor-Befunde (E1 bis E4); alle vier entscheidet ADR-071. Der Plan muss dafür nicht geändert werden: Wo `PLAN.md` und ADR-071 abweichen, gilt das ADR.

- **Der Plan trägt:**
  - **Schnitt:** Unter `R/` ändern sich genau `R/failures.R` (neu), `R/report-sections.R` (neu) und `R/report.R` (ADR-069 Nr. 2). Dazu kommen Vorlage, Golden-Ordner mit Builder-ADR im selben Diff, zwei Rd-Dateien, `NAMESPACE`, Vignette, `NEWS.md`, `_pkgdown.yml` und Unit-Tests (docs/05 §M4a, „Dateien“).
  - **Einstufung:** die Vorrangtabelle wie Nr. 1.1, mit ACC-4 und ADR-070 (PLAN.md Z. 58–74). Dazu „belegt“ und Leerraum (ACC-6), `finish_reason` (ACC-7), die Stufensuche wie `parse_choice(whole_word = TRUE)` (Nr. 1.5; Prüflauf F), der Import (ACC-11) und die Liste nach Nr. 2.
  - **Auswertung:** `$summary` und `upper` nach Nr. 3, `$backend` nach Nr. 4, Labels nach Nr. 7.3 und die Zerlegung nach Nr. 5. Der Fit-Datensatz gleicht dem direkten Aufruf der Abnahme (`setup-m4a.R:1424–1433`).
  - **Bericht:** `sections = NULL` am Ende der Signatur, ein Verteiler in `R/report-sections.R`, der Formatter in der Datei der Klasse und eine Schleife in der Vorlage (Nr. 6). Der benannte Formals-Test wird angepasst; BL-57, BL-158 und BL-172 sind eingeplant.
  - **Backlog:** Alle 111 nicht gestrichenen Einträge sind behandelt (Prüflauf A).
- **Anker:** ANK-97 und ANK-98 habe ich mit einem eigenen Skript ohne Paketcode und ohne Mini-Referenz nachgerechnet; es gibt keine Abweichung (Prüfläufe B und C, ADR-071 Nr. 2).
- **Minor, in ADR-071 festgelegt:**
  - **E1:** Hat genau eines von `runs` und Plan die Spalte `arm`, endet der Aufruf mit einem benannten Fehler (ADR-071 Nr. 4).
  - **E2:** Die Spalten von `$calls` sind festgelegt: Schlüssel nach ACC-9, `block` auch ohne Spalte in `runs`, je genau eine Spalte `status` und `status_detail` (ADR-071 Nr. 5).
  - **E3:** Zahlformate im Bericht: kein `1e+05`, Dezimalpunkt trotz `OutDec`, im Satz zur Zerlegung nur Zahlen aus `f` (ADR-071 Nr. 6).
  - **E4:** Feste Typen für die Felder, die K-M4a-3 mit `identical()` vergleicht (ADR-071 Nr. 7).
- **Neu in dieser Phase:**
  - `docs/decisions/ADR-071-m4a-reviewer-auslegungen.md`, das ADR, das ACC-4 und ACC-6 bis ACC-19 ankündigen. Es enthält:
    - die Auslegungen (Nr. 1);
    - die Anker (Nr. 2);
    - P-M4a-01 bis P-M4a-03 (Nr. 3);
    - die Festlegungen E1 bis E4 (Nr. 4 bis 7);
    - Hinweise (Nr. 8).
  - `CRITERIA.json`: Status von ACC-1 bis ACC-19 nachgeführt und ACC-23 neu (Festlegungen ohne Abnahmetest). Die sieben Kriterien und alle übrigen Felder sind unverändert (Prüflauf H).

### An den Betreiber

1. **Keine Entscheidung nötig, kein ESCALATE.**
   - Kein Satz der Spec widerspricht wörtlich einem anderen; ACC-5 hat ADR-070 geschlossen.
   - Die vier Befunde betreffen Stellen, zu denen die Spec schweigt. Die Reviewer-Entscheidung bindet nach den Planrunden.
2. **BUILD folgt ohne Halt.** `AUTONOMY_LEVEL=1` (`orchestrator/config.env:213`, von Hand gesetzt am 13.12.2026) lässt BUILD ohne Halt auf dieses PASS folgen. Ab dann bindet ADR-071.
3. **Prüfgrenze dieser Runde.**
   - Anders als in M4r habe ich keine Attrappe des Plans gebaut und keine Tests des Pakets ausgeführt.
   - Dass die 39 Abnahmeblöcke erfüllbar sind, belegt ACC-22 (Attrappe aus ACCEPTANCE mit derselben Stufensuche von links).
   - Die Folgen für bestehende Tests habe ich statisch geprüft (Prüflauf D).

## Ablauf

1. Kontextmanifest gelesen, dazu die Stellen im Produkt und in den Tests, die der Plan berührt (Abschnitt „Gelesen“).
2. Plan gegen Spec, ADR-069, ADR-070, `CRITERIA.json` und die Mini-Referenz in `tests/acceptance/setup-m4a.R` abgeglichen.
3. Eigene Prüfläufe A bis H mit Rscript ausgeführt. Die Skripte lagen unter `orchestrator/handoff/M4a/.probe-plan-review/` und sind gelöscht.
4. ADR-071, dieses Handoff und `verdict-plan.json` geschrieben, `CRITERIA.json` nachgeführt.

## Gelesen

- **Regeln und Schema:** `AGENTS.md`, `IMPLEMENTATION-RULES.md`, `contracts/PROTOCOLS.md`, `orchestrator/handoff/SCHEMA.md`, `orchestrator/LESSONS.md`.
- **Spec und Entscheidungen:**
  - `docs/05-ausbau-stufe1-2.md` §M4a Z. 309–449 (K-M4a-1 bis K-M4a-7 in Z. 315–321, Nr. 1 bis 7, Dokumentation, Tests, Dateien, Backlog, Release-Bedingungen);
  - ADR-069 (Nr. 2 bis 10 und 19 bis 22), ADR-070;
  - ADR-066 und `orchestrator/handoff/M4r/PLAN-REVIEW.md` als Formvorlage.
- **Handoff:** `orchestrator/handoff/M4a/CRITERIA.json` (7 Kriterien, ACC-1 bis ACC-22) und `PLAN.md`.
- **Abnahme:**
  - `tests/acceptance/test-m4a-1` bis `-7` und `setup-m4a.R`;
  - `setup-acceptance.R`;
  - die Helfer zu alten Vorlagen in `setup-m4q.R` und `setup-m4r.R`;
  - `setup-m1c.R:719–726`.
- **Produkt:** `R/report.R`, `R/parse.R` (`parse_choice()`), `R/fit.R` (`msa_fit()`), `R/run.R` (`msa_run()`, `meta_to_json()`, `as_msa_runs()`), `R/backends.R` (`backend_mock`), `R/utils.R`, `inst/templates/validation_report.Rmd`, `DESCRIPTION`.
- **Unit-Tests:** `tests/testthat/test-report*.R`, `test-control-chart.R`, `helper-cran-check.R`.
- **Backlog, Anker, Gates:**
  - `BACKLOG.md` (BL-57, BL-158, BL-172 und die Zählung);
  - die Anker ANK-97, ANK-98 und `ANK-TOL.decompose_min_events`;
  - `orchestrator/config.env` (Gates, Mutation, LINT) und `orchestrator/gates.d/` (86-mutgate, 88-mutfull).

## Eigene Prüfläufe

- **A — Backlog.**
  - `BACKLOG.md` hat 180 Einträge, davon 69 gestrichen und 111 offen, ohne doppelte Kennung.
  - Die Tabelle in PLAN.md Z. 145–257 hat 111 Zeilen, ohne Dublette, ohne fehlenden und ohne fremden Eintrag.
- **B — ANK-97, eigene Nachzählung.** Ein R-Skript ohne Paketcode und ohne Mini-Referenz; Einzelheiten in ADR-071 Nr. 2.1.
  - SHA-256 der Vorgabeliste aus dem Codeblock gleich Nr. 2.1.
  - Beide AP1-Dateien gleich dem Anker in SHA-256, Bytes und Zeilen.
  - en: 8992 `ok`, 52 `truncated`, 46 `backend_error`; de: 8988 `ok`, 75 `truncated`, 21 `refusal` (`de-01`), 6 `backend_error`.
  - Je Lauf sind 54 von 54 Aufrufgruppen und 45 von 45 Itemgruppen in jeder Zahl gleich dem Anker.
  - Laufzeit je Lauf: Einstufung 0,36 s, darin `jsonlite::parse_json()` über 9044 bzw. 9084 verschiedene `meta` 0,16 bzw. 0,20 s.
- **C — ANK-98.**
  - `status` und `status_detail` der 12 Zeilen sind mit und ohne `levels` gleich dem Anker.
  - Gewichtet: tp 5, fp 3, fn 5, also P = 5/8 und R = 1/2. Ungewichtet: tp 4, fp 2, fn 2, also 2/3 und 2/3.
- **D — Folgen für bestehende Tests (statisch).**
  - Die Formals von `msa_report()` legt nur `tests/testthat/test-report-provenance.R:117–118` fest; die Stelle ist in docs/05 benannt und eingeplant.
  - `test-m0-api-snapshot` prüft eine Obermenge.
  - `test-m4p-7-report-output-file.R` prüft die `msa_report()`-Aufrufe der Vignette; der Plan fügt keinen hinzu. Z. 103 dort betrifft `assessment$sections`, das eigenständig bleibt.
  - Die git-gestützten Helfer `acc_m4q_m4p_template()` und `acc_m4r_m4q_template()` lesen nur die Chunks `setup`, `boot` und `control-chart` alter Vorlagen; die Schleife hinter Abschnitt 9 berührt sie nicht.
  - Kein Test legt die volle Parameterliste der Vorlage oder ihren ganzen Text fest. Ohne `sections` entsteht keine Ausgabe.
  - Erwartet wird deshalb kein roter Test außer der benannten Stelle; das deckt sich mit docs/05 („nicht bekannt“).
- **E — Formate (R, `Rscript --vanilla`).**
  - `as.character(1e5)` und `format(1e5)` ergeben `1e+05`; `formatC(1e5, format = "d", big.mark = "")` ergibt `100000`.
  - Unter `OutDec = ","` ergibt `formatC(12.345, digits = 1, format = "f")` `12,3`, mit `decimal.mark = "."` `12.3`; `formatC(NA_real_, …)` ergibt `NA`.
  - `list(reason = NULL)` behält das Element.
  - `jsonlite::parse_json('["length"]')` ergibt eine Liste, und `parse_json('{"finish_reason":null}')$finish_reason` ergibt `NULL`.
- **F — Stufensuche.** `R/parse.R:136–163` sucht von links mit Vorrang der längeren Stufe und verbraucht die Wörter. Das gleicht PLAN.md Z. 78; ACC-8 zeigt die Gleichheit mit der Mini-Referenz für ANK-69.
- **G — Arme.** Die Mini-Referenz lehnt einen Plan mit Armen ab (`setup-m4a.R:296–298`), und die Variante mit Armen hat keinen Plan (Z. 523–528). ADR-071 Nr. 4 berührt also keinen Abnahmetest.
- **H — `CRITERIA.json`.**
  - Vor dem Schreiben gibt `jsonlite::toJSON(pretty = TRUE, auto_unbox = TRUE, null = "null")` plus LF die Datei bytegleich wieder.
  - Danach: `criteria` ist `identical()` zum Stand vorher; geändert sind nur die Felder `status` von ACC-1 bis ACC-19; ACC-23 ist neu.
- **Grenzen.** Keine Attrappe des Produkts, kein Test des Pakets, kein `R CMD check` und keine Schätzung der Mutationslaufzeit.

## Antworten auf die Einwand-IDs

- **Einwände früherer Runden:** keine; es ist die erste Runde.
- **ACC-1 bis ACC-3:** Die Anker sind begründet und nachgerechnet (ADR-071 Nr. 2).
- **ACC-4 und ACC-6 bis ACC-19:** übernommen (ADR-071 Nr. 1). Der Plan folgt ihnen: PLAN.md Z. 63, 74–82 und 86–110.
- **ACC-5:** Der Betreiber hat mit ADR-070 entschieden; PLAN.md Z. 68 folgt.
- **ACC-20:** Der Plan schließt die Lücken mit Unit-Tests (R-M4a-02, Z. 297–300). Den Pfad ohne jsonlite prüft er über eine lokal ersetzte eigene Abhängigkeitsprüfung, ohne Pakete zu entfernen; das ist der zulässige Weg.
- **ACC-21:** Laufzeit je Mutant. Der Plan nimmt die Angabe nicht als Budgetnachweis (R-M4a-07); dazu ADR-071 Nr. 8.9.
- **ACC-22:** Die Attrappe aus ACCEPTANCE nutzte dieselbe Stufensuche von links wie der Plan.
- **P-M4a-01 bis P-M4a-03:** angenommen (ADR-071 Nr. 3.1 bis 3.3; Nr. 3.3 präzisiert „leer“).
- **R-M4a-01 bis R-M4a-08:** zur Kenntnis genommen.
  - R-M4a-01 ist mit ADR-071 erledigt.
  - R-M4a-05: Die AP1-Dateien sind vorhanden und unverändert (Prüflauf B).
  - R-M4a-08: dazu ADR-071 Nr. 8.1 (Vignette und Beispiel ohne jsonlite).

## Einwände (Runde 1)

- [E1] (minor) docs/05 §M4a Nr. 1.6 Z. 347 und Nr. 1.10 Z. 351; PLAN.md Z. 56 — Der Plan legt nicht fest, was geschieht, wenn genau eines von `runs` und Plan die Spalte `arm` hat. Der Schlüsselabgleich fände dann keinen Planaufruf: Jeder erschiene als `not_run`, daneben stünden ebenso viele ungeplante Zeilen, ohne Meldung. — ADR-071 Nr. 4: benannter Fehler, der `runs` und `arm` nennt; ein Unit-Test für beide Richtungen.
- [E2] (minor) K-M4a-1; ACC-9; docs/05 §M4a Nr. 1.8 Z. 349; PLAN.md Z. 56 und 80 — Der Plan nennt die Spalten von `$calls` nicht. Mit importierten Spalten `status` und `status_detail` in `runs` drohen doppelte Spaltennamen, und ohne Spalte `block` in `runs` fehlte ein Schlüssel nach ACC-9. — ADR-071 Nr. 5.
- [E3] (minor) K-M4a-6; docs/05 §M4a Nr. 6.4 Z. 398; PLAN.md Z. 128; `R/report.R:124` — Der Plan nennt das Ziel der Formate, nicht die zwei Fallen: `as.character()` und `format()` schreiben 100000 als `1e+05`, und `formatC()` folgt `OutDec`, das `msa_report()` erst vor dem Rendern setzt (Prüflauf E). Außerdem darf der Satz zur Zerlegung nur Zahlen aus `f` drucken. — ADR-071 Nr. 6; Unit-Tests mit einer Zählung ab 100000 und mit `OutDec = ","`.
- [E4] (minor) K-M4a-3; ACC-14; PLAN.md Z. 88 und 98–110 — `identical()` vergleicht auch Typen und Listennamen. Ein logisches `NA` statt `NA_real_` oder ein entferntes Element `reason` machte gleiche Werte ungleich. — ADR-071 Nr. 7.

## Prüfung nach Gesichtspunkten

### Spec-Treue

- **Vorrangtabelle:** Die Tabelle des Plans gibt Nr. 1.1 Zeile für Zeile wieder (PLAN.md Z. 60–72), mit der Lesart von ACC-4 und dem Präfixfall nach ADR-070.
- **Belegt und gültiger Wert:** „Belegt“, Leerraum und „ein gültiger Wert geht vor“ stehen wie in Nr. 1.2 bis 1.4 (Z. 74).
- **Teilregeln:**
  - `finish_reason` nach Nr. 1.7;
  - `status_detail` nach Nr. 1.8;
  - Signatur und Prüfungen nach Nr. 1.10;
  - Lesart ohne Schreiben nach Nr. 1.11 (Unit-Test mit `identical()` auf der Eingabe).
- **Liste:** Pfad, Inhalt und Treffer nach Nr. 2.1 bis 2.4; die SHA-256 ist richtig wiedergegeben (Prüflauf B).
- **Grenze:**
  - Formel und Sonderfälle wie Nr. 3.3.
  - Die Einheit ist das Item; Wiederholungen, Blöcke und Arme vermehren kein Item (Nr. 3.2).
  - Gruppen nur aus Backendfehlern oder `not_run` behalten ihre Zeile (ACC-13).
- **Backend, Zerlegung, Bericht, Labels:**
  - Backend nach Nr. 4.1 und 4.2.
  - Zerlegung nach Nr. 5.1 bis 5.3: zuerst die Mindestzahl, dann die Trennung; der Block zählt nicht; Fit mit den Vorgaben.
  - Bericht nach Nr. 6.1 bis 6.5.
  - Labels nach Nr. 7.3 und 7.5.
- **Abgrenzung:** „Nicht in M4a“ ist eingehalten: keine Änderung an `R/run.R`, `R/backends.R`, `R/report-data.R` oder `R/parse.R`, keine Übersetzung weiterer `finish_reason`, kein Ersetzen von Antworten.

### Architektur

- **Interner Einstieg:** Ein Helfer in `R/failures.R` übernimmt Prüfung, Planabgleich und Einstufung (Z. 54). Das ist die eine Einstufung, die M4b Nr. 5, M4d Nr. 7 und M4e Nr. 3 wiederverwenden („keine zweite“).
- **Verteiler:** Er sucht `msa_report_section_<Klasse>` im Paketnamensraum, in der Folge des Klassenvektors. Spätere Klassen bringen ihren Formatter in der eigenen Datei mit; `R/report.R`, `R/report-sections.R` und die Vorlage bleiben dann unberührt (Nr. 6.3). Es gibt keinen Export und keinen öffentlichen Registrierungspunkt.
- **Ort von Rechnung und Ausgabe:** Rechnung und Formatierung liegen in `R/`, die Vorlage gibt nur aus (ADR-053 Nr. 18.6). Die Prüfung der Titel nach Nr. 6.5 im Verteiler schützt die Abnahmetests, die Abschnitte über ihre Überschrift suchen.
- **Laufzeit:** Das Produkt liest zur Laufzeit keinen Anker; die Konstante 10 ist benannt und im Builder-ADR belegt (Z. 100).

### Verträge

- **Fehler:** Alle Fehler von `msa_failures()` sind benannt und haben `conditionCall()` `NULL` (Nr. 1.10, ACC-12). Ein ungültiges Element von `sections` nennt `sections` und seine Position, vor dem Rendern und vor der Anlage eines Ausgabeziels.
- **Ausgabe:** `print()` gibt das Objekt unsichtbar zurück. Bedingungen des Fits werden durchgereicht.
- **Unverändert:** Ohne `sections` bleibt der Bericht wie in 0.3.0. `assessment$sections` behält seine Bedeutung.
- **Neu festgelegt:** Die offenen Formen (`$calls`, Typen, Arme, leere Eingaben) legt ADR-071 Nr. 3 bis 7 fest.

### Vollständigkeit

- **Dateien:** Die Dateiliste deckt docs/05 §M4a „Dateien“ ab.
- **Dokumentation:** Die Liste der Dokumentationspunkte (Z. 137) deckt `?msa_failures`, `?msa_report`, Vignette, `NEWS.md` und `_pkgdown.yml` ab.
- **Tests:** Je Kriterium sind Abnahmedatei und Ergänzung benannt (Z. 283–291). ACC-20 ist mit Unit-Tests geschlossen (Z. 297–300).
- **Backlog:** Die drei zugewiesenen Einträge BL-57, BL-158 und BL-172 sind konkret eingeplant; alle 111 offenen Einträge haben eine Disposition (Prüflauf A).

### Risiken

- **P-M4a-01 bis P-M4a-03:** in ADR-071 Nr. 3 entschieden.
- **R-M4a-01 bis R-M4a-08:** zutreffend; R-M4a-03 setzt die Lehre aus `orchestrator/LESSONS.md` um (Raster statt Einzelfälle).
- **Ergänzte Risiken:**
  - Zahlformate (E3);
  - Typen für `identical()` (E4);
  - jsonlite im zweiten LINT-Lauf, über die Metadaten von `backend_mock` (ADR-071 Nr. 8.1);
  - Kodierung der Liste unter `C`/`POSIX` (Nr. 8.3);
  - Mutanten in Vorratszweigen (Nr. 8.9).

### Gate-Abdeckung

| Gate | Bezug in M4a | Bewertung |
| --- | --- | --- |
| `10-deps` | Keine neue Abhängigkeit (PLAN.md Z. 36; ADR-069 Nr. 21) | trägt |
| `20-lint` | `R CMD check` zweimal, der zweite Lauf ohne Suggests (`config.env:206`): Beispiel ohne `meta`, Fit und Bericht (R-M4a-08); Vignette geschützt (ADR-071 Nr. 8.1) | trägt mit Hinweis |
| `30-tests` | Alle Testverzeichnisse; sieben M4a-Abnahmedateien und neue Unit-Tests; die AP1-Dateien liegen vor (Prüflauf B) | trägt |
| `70-trace` | K-M4a-1 bis K-M4a-7 und `ankerRef` stehen in den Abnahmedateien; der Plan ändert sie nicht | trägt |
| `82-territory` | Builder-Dateien laut Plan; `_pkgdown.yml` nach ADR-069 Nr. 21; nichts unter `tests/acceptance/`, `reference/`, `BACKLOG.md` | trägt |
| `86-mutgate` | `R/failures.R`, `R/report-sections.R` und `R/report.R` werden ganz mutiert; Schwelle 80, ohne Baseline (ADR-069 Nr. 7); `MUT_FAIL_FAST=1`. `MUT_TEST_EXCLUDE` (`config.env:270`) trifft keine M4a-Datei, alle sieben laufen je Mutant | trägt; Laufzeit offen (ACC-21) |
| `87-golden-adr` | `inst/extdata/llmsa-refusal_2026-12-12/` mit Builder-ADR im selben Diff (`GOLDEN_PATH_REGEX`, `config.env:277`) | trägt |
| `88-mutfull` | Fällig nur in `MUTFULL_MILESTONES='M1c'` (`config.env:273`) | pass |

## Hinweise für BUILD

1. ADR-071 vor dem ersten Schreiben lesen. Nr. 3 bis 7 binden, Nr. 8 sind Hinweise. Das Builder-ADR erhält die Nummer ADR-072.
2. Für ADR-071 Nr. 4 bis 7 gibt es keinen Abnahmetest. Die Unit-Tests dazu sind in `CRITERIA.json` als ACC-23 vermerkt.
3. Der Satz zur Zerlegung und die Beschriftungen drucken nur Zahlen, die in `f` stehen (ADR-071 Nr. 6). Auch die Zeitfenster und Zeitstempel der Backendtabelle sind Werte aus `f$backend`.
4. Prüfzeit nach ADR-069 Nr. 6 messen: Beispiel, Vignettenabschnitt und nicht übersprungene Blöcke zusammen. Die tatsächlichen Zeiten gehören in das BUILD-Handoff.
