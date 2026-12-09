# REVIEW — M4q, Runde 1

Rolle: Reviewer · Phase: `50-code-review` · Runde: 1 · Stand: 09.12.2026 · Gegenstand: Diff seit `plan/M4q` (Commit `f772a36`) bis HEAD `e364a23` (Gates r1 nach QA) · Gate-Fakten: `orchestrator/state/M4q/gates.json`, Runde 1, 09.12.2026 18:52, SHA `fc77063`. Es gibt keine `ARBITER.md`, keine `PLAN-UPDATE.md`, keine `REVIEW-INPUT.md` und keine `MUT-EQUIV.json`. Keine Git-Kommandos; den Diff habe ich ohne Git aus den Objekten unter `.git` gelesen (Prüflauf A).

## Ergebnis

**Verdict PASS, blocking leer.**

- **Gates:** alle acht `pass`, `result = pass`.
  - mutgate 94,94 bei verlangten 80. Für den Umfang `R/design.R`, `R/plan.R`, `R/utils.R` gab es noch keine Baseline; das Gate hat sie mit diesem Lauf angelegt (Abschnitt „Gelockerte Konfiguration“).
  - mutfull ist in M4q nicht fällig.
- **Spec:**
  - K-M4q-1 bis K-M4q-7 sind erfüllt, ihre Abnahmetests im Gate grün.
  - ADR-064 Nr. 1 bis 13 sind eingehalten. Nr. 11 (Sortierung, Zahlformat) prüft kein Abnahmetest; ich habe es an den Dateien selbst geprüft (Prüflauf B).
- **Eigene Belege:**
  - Ergebnisdateien gegen eine eigene Neuberechnung aus der Replikatdatei: größte Abweichung 1,42e-14 (Prüflauf B).
  - `man/` und `NAMESPACE` gleichen einer Neuerzeugung mit roxygen2 (Prüflauf D).
  - Berichte und Vignette zeigen das Verlangte (Prüfläufe E und F).
- **MUT-EQUIV:** keine Anträge, daher keine `MUT-EQUIV-APPROVED.json`.
- **Nonblocking, alle minor:**
  - E1: sieben Überlebende zum Wortlaut der Meldung in `check_design_fields()`;
  - E2: `test-report-m4q.R:64` ist durch den neuen Satz selbst erfüllt;
  - E3: Verlag fehlt in der Quelle zu van der Vaart;
  - E4: Bytevergleich der Reproduktion unter Windows;
  - E5: Chunk `counts` (ADR-064 Nr. 15.3);
  - E6: Betreiberpunkte aus ADR-064 Nr. 15.4.
- **Backlog:**
  - Erledigt: BL-114, BL-141, BL-146, BL-147, BL-153, BL-161 und BL-162.
  - Abgeschlossene M4q-Teile: BL-140 Nr. 2 und BL-158 für `R/design.R`.
  - Neu: BL-164 (E5), BL-165 (E1 bis E4) und BL-166 (E6).

### An den Betreiber

1. **Prüfung auf drei Betriebssystemen nach DONE** (docs/05 §M4q Release-Bedingungen, Nr. 2.4).
   - Unter Windows ändert sich `prompt_hash`. Dort prüft das `test-utils-contracts.R`, das jetzt auf jedem System dieselbe Bytefolge verlangt.
   - Der Abnahmetest K-M4q-2 läuft nur im Linux-Gate (ADR-064 Nr. 3.5).
   - E4 berührt die CI nicht, weil der betroffene Test in `R CMD check` überspringt.
2. **ANK-96:** Wortlaut und Revision der CRAN Repository Policy gegenlesen und nachtragen (ADR-064 Nr. 9.2, `ANKER-TODO.md` Z. 150). Die Grenzen halten mit großem Abstand: Tarball 1.069.568 Byte, installiert 2.536.574 Byte (Messung des Builders in `PROGRESS.md`; der Abnahmetest misst selbst).
3. **docs/05 §M4q Nr. 1.2:** Faktoren mit fehlender Stufe nennen (ADR-064 Nr. 2.4). Produkt, Hilfe und Unit-Test folgen schon dem ADR.
4. **Chunk `counts`:** neu als BL-164. Die Zuordnung zu einem Meilenstein trifft der Betreiber (ADR-064 Nr. 15.3).
5. **Quellen zu BL-147:** Die Vignette nennt Kapitel 3 (van der Vaart 1998) und §4.1 (Koehler, Brown und Haneuse 2009) wörtlich wie docs/05 Z. 180.
   - Am Original habe ich beides nicht geprüft; unter `../quellen/` liegt keine Kopie.
   - Die Formeln habe ich nachgerechnet (Spec-Treue, Dokumentation).
6. **Vor dem Tag der Version 0.3.0:** Live-Lauf von `backend_ellmer()` (BL-17) und Prüfung mit Handbuch (BL-157), docs/05 Z. 213.

### Ablauf

Mit PASS setzt der Orchestrator `done/M4q`. Nach docs/05 folgt danach die Prüfung auf drei Betriebssystemen (Punkt 1).

## Gelesen

- **Rollen und Protokoll:** `AGENTS.md`, `CLAUDE.md`, `IMPLEMENTATION-RULES.md`, `contracts/PROTOCOLS.md`, `orchestrator/handoff/SCHEMA.md`, `orchestrator/LESSONS.md`.
- **Spezifikation und ADRs:** docs/05 §M4q ganz (Z. 111–213), ADR-063 und ADR-064 ganz.
- **Handoff:**
  - `PLAN.md`, `PLAN-REVIEW.md` und `verdict-plan.json` (M4q, Runde 1);
  - `QA.md`;
  - `CRITERIA.json` mit K-M4q-1 bis K-M4q-7.
- **Builder:** `PROGRESS.md`, Abschnitt M4q (Z. 3–312), und `NEWS.md`.
- **Gates:** `gates.json` und alle `gate-*.log` unter `orchestrator/state/M4q/`; dazu `orchestrator/state/mut-baselines.json`.
- **Diff:** jede geänderte Datei ganz (Prüflauf A).
- **Backlog:** die Einträge aus docs/05 §M4q „Backlog in diesem Meilenstein“, dazu BL-17, BL-157 und BL-163.

## Gates (Fakten)

| Gate | Status | Detail |
| --- | --- | --- |
| deps | pass | |
| lint | pass | zwei Läufe `R CMD check --as-cran --no-manual`, je „Status: 1 NOTE“ (CRAN incoming feasibility: Versionsnummer 0.2.0.9000) |
| tests | pass | siehe unten |
| trace | pass | |
| territory | pass | |
| mutgate | pass | score 94,94, verlangt 80, Baseline 94,94, Floor 80 |
| golden-adr | pass | „keine Golden-/Ankeränderung“ |
| mutfull | pass | „nicht fällig in M4q“ |

- **lint:** Das Log zeigt zwei vollständige Prüfläufe. Der zweite ist nach docs/05 §M4q („Prüfung ohne Suggests“) der Lauf mit `_R_CHECK_DEPENDS_ONLY_=true`; die Variable selbst nennt das Log nicht. Installierte Größe und Vignetten sind in beiden Läufen OK.
- **tests** (Erwartungen):

  | Ordner | PASS | FAIL | WARN | SKIP |
  | --- | ---: | ---: | ---: | ---: |
  | testthat | 9.854 | 0 | 0 | 1 |
  | acceptance | 20.471 | 0 | 8 | 0 |
  | fuzz | 11.821 | 0 | 1 | 0 |

  - Dazu simulation 257 und e2e 1.300 Erwartungen, ohne Fehler.
  - Der Skip ist der ellmer-Test `test-backends.R:32`.
  - Die Warnungen stehen nur in Tests früherer Meilensteine: `test-m1b-4-two-levels.R:41–42` (zwei), `test-m2-3-prompts-parser.R:57` (sechs) und `test-m3d-qa-fuzz.R:22` (eine).
  - M4q-Abnahme: K-M4q-1 305, K-M4q-2 9, K-M4q-3 40, K-M4q-4 98, K-M4q-5 32, K-M4q-6 78 (100,8 s) und K-M4q-7 22 Erwartungen.
  - Unit-Tests des Builders: `test-design-placeholders.R` 529, `test-m1d-findings.R` 111, `test-plan.R` 220, `test-report-m4q.R` 68 und `test-utils-contracts.R` 98 Erwartungen.
  - QA: `test-m4q-qa-e2e.R` 196 und `test-m4q-qa-fuzz.R` 1.063 Erwartungen.
  - Der Reproduktionstest `test-m1d-findings.R:289` lief im Gate, wie ADR-064 Nr. 13.2 es vorsieht.
- **mutgate:** 528 Mutanten über `R/design.R`, `R/plan.R` und `R/utils.R`; Dauer 29.743 s. Einzelheiten im Abschnitt „Mutation und MUT-EQUIV“.

## Einwände (Runde 1)

- [E1] (minor) Gate mutgate (pass, `gate-mutgate.log` M4q r1 Z. 540–542, 546–563, 570–575); ADR-064 Nr. 1.1; ADR-035 Nr. 1 — **Befund:** Neun Überlebende im neuen `check_design_fields()` (`R/design.R:129–160`), ohne Approval.
  - Nicht äquivalent sind sieben, alle zum Wortlaut der Meldung:
    - `:135` zweimal „<non-empty string> → ""“: Präfix „Missing templates: “ und Trenner „, “;
    - `:152` „<non-empty string> → ""“: Trenner der Spalten;
    - `:154` „"" → "mutant"“: Zusatz bei höchstens zehn Items;
    - `:157` dreimal „<non-empty string> → ""“: Präfix „Cannot create design. “, Trenner „. “ und Schlusspunkt.
  - Die Tests prüfen verlangte und verbotene Namen mit `fixed = TRUE`. Das genügt ADR-064 Nr. 1.1 („Klasse und übriger Wortlaut sind frei“), und das Produkt ist richtig. Es fehlt nur ein Test des eigenen Formats.
  - Ohne Wirkung sind zwei:
    - `:139` „TRUE → FALSE“ (`perl`, dasselbe Muster wie `R/utils.R:47`);
    - `:159` „TRUE → FALSE“ (`invisible(TRUE)`; `R/design.R:78` verwirft den Rückgabewert).

  — **Vorschlag:** beim nächsten Eingriff in `R/design.R` (BL-165):
  - ein Unit-Test, der die ganze Meldung als gekennzeichneten eigenen Formatvertrag vergleicht, für zwei fehlende Vorlagen und für zwei betroffene Spalten mit höchstens zehn Items;
  - `invisible(TRUE)` entfernen oder `:139` und `:159` einzeln über `MUT-EQUIV.json` beantragen.
- [E2] (minor) `tests/testthat/test-report-m4q.R:64`; docs/05 §M4q Dokumentation Z. 181 (BL-140 Nr. 2) — **Befund:** `expect_match(html, "not reported", fixed = TRUE)` ist immer erfüllt, wenn Z. 62 erfüllt ist.
  - Der neue Satz der Vorlage enthält selbst „'not reported'“ (`inst/templates/validation_report.Rmd:277`), ebenso die Vorgaben der Seeds (Z. 25–27).
  - Ob die Metadatentabelle die Bezeichnung zeigt, prüft die Zeile daher nicht.
  - Das Produkt ist richtig: Prüflauf E zeigt „not reported; synthetic-snapshot“.

  — **Vorschlag:** beim nächsten Eingriff die Tabellenzelle prüfen, etwa mit `"not reported; "` oder über xml2 in der Tabelle (BL-165).
- [E3] (minor) `vignettes/validation.Rmd:459–461`; docs/05 §M4q Dokumentation Z. 180; BL-147 — **Befund:** Die Quelle zur Delta-Methode nennt Autor, Jahr, Titel, Kapitel und DOI. Der Verlag „Cambridge University Press“, den docs/05 Z. 180 nennt, fehlt. Die DOI bestimmt das Buch eindeutig. — **Vorschlag:** beim nächsten Eingriff in die Vignette ergänzen (BL-165).
- [E4] (minor) `inst/validation/m1d/findings.R:238`; `tests/testthat/test-m1d-findings.R:299`; ADR-064 Nr. 11, 13 — **Befund:**
  - `m1d_write_convergence_sensitivity()` schreibt mit `write.csv(fileEncoding = "UTF-8")` über eine Textverbindung. Unter Windows enden die Zeilen dann mit CRLF (gelesen, nicht unter Windows ausgeführt).
  - Der Reproduktionstest vergleicht Bytes mit den Dateien im Arbeitsbaum, die nach `.gitattributes` (`* text=auto eol=lf`) LF haben. In einem Quell-Checkout unter Windows mit Replikatdatei (`devtools::test()`) wäre er rot.
  - In `R CMD check` und damit in der CI überspringt er (ADR-064 Nr. 13.1). Die Dateien im Repo sind richtig (LF, Prüflauf B); Nr. 11 legt keine Zeilenenden fest.

  — **Vorschlag:** beim nächsten Eingriff entweder Zeilen statt Bytes vergleichen oder über eine binäre Verbindung mit LF schreiben, wie jetzt `hash_text()` (BL-165).
- [E5] (minor) ADR-064 Nr. 15.3; `inst/templates/validation_report.Rmd:70–75` — **Befund:** Der Chunk `counts` (Abschnitt 2) hat kein `results='asis'`. Ohne `params$runs` steht „Not assessed in this validation.“ deshalb in einem Ausgabeblock statt kursiv, wie bei `boot` vor M4q (ADR-064, Kontext). Das ist vorbestehend und nicht Teil von M4q, weil docs/05 §M4q Nr. 4.1 nur `boot` nennt. — **Vorschlag:** wie `boot` nach K-M4q-4: `results='asis'` und `print(knitr::kable(…))`. Die Zuordnung trifft der Betreiber (neu BL-164).
- [E6] (minor) ADR-064 Nr. 2.4, 9.2, 15.4; docs/05 §M4q Nr. 1.2; `ANKER-TODO.md` Z. 150 — **Befund:** Zwei Punkte liegen beim Betreiber:
  - Der Wortlaut von Nr. 1.2 nennt Faktoren mit fehlender Stufe nicht. Produkt, Hilfe und Unit-Test folgen ADR-064 Nr. 2.4.
  - ANK-96 trägt Wortlaut und Revision der CRAN Repository Policy noch nicht.

  — **Vorschlag:** Betreiber: Nr. 1.2 ergänzen, die Policy gegenlesen und ANK-96 nachtragen. Dazu, falls nicht schon geschehen, die Quellenangaben zu BL-147 am Original gegenlesen (An den Betreiber Nr. 5). Neu BL-166.

## Prüfung nach Gesichtspunkten

### Spec- und Vertragstreue

- **K-M4q-1** (docs/05 §M4q Nr. 1; ADR-064 Nr. 1, 2):
  - `msa_design()` ruft `check_design_fields()` in `R/design.R:78` auf: nach den Prüfungen von `reps` und `blocks`, vor Platzhalterdiagnose, Gitter und Zufallsstrom (Nr. 1.1, ADR-064 Nr. 2.1).
  - Fehlend ist `is.na()` des Feldwerts, bei Faktoren auch eine fehlende Stufe über `is.na(as.character())` (Nr. 1.2, ADR-064 Nr. 2.4). `""` und „NA“ fehlen nicht.
  - Die genutzten Spalten bestimmt dasselbe Muster wie in `render_prompt()` (`R/utils.R:47`; Nr. 1.3). Ein Eigenschaftstest gleicht sie mit den Ersetzungen von `render_prompt()` ab (ADR-064 Nr. 15.2).
  - Die Meldung nennt je Prompt-Kennung die Spalten und die ersten zehn Items, bei mehr Items die Gesamtzahl (Nr. 1.4, ADR-064 Nr. 1.5). `call. = FALSE` wie bei den übrigen Eingabeprüfungen; ein Test prüft `conditionCall()`.
  - Der alte Test zum fehlenden Prompt ist ersetzt (Nr. 1.6). Hilfe (`R/design.R`, `man/msa_design.Rd`) und NEWS nennen die Regel statt des Satzes zum fehlenden Prompt.
  - AP1: Die Aufrufe in `R/acmg.R:276` und `:286` nutzen nur die Spalten `gene` und `hgvs`, die keine fehlenden Werte haben (PLAN-REVIEW M4q, Prüflauf C).
- **K-M4q-2** (Nr. 2; ADR-064 Nr. 3):
  - `hash_text()` schreibt `charToRaw(enc2utf8(paste(x, collapse = "\n")))` und ein Byte 0x0A mit `writeBin()`; die Bytefolge hängt nicht mehr vom System ab.
  - In `R/utils.R` ändert sich nur `hash_text()`; `R/run.R` ist blobgleich (Nr. 2.2).
  - `test-utils-contracts.R` verlangt jetzt auf jedem System dieselbe Bytefolge, über zwei Rechenwege (Nr. 2.4).
- **K-M4q-3** (Nr. 3; ADR-064 Nr. 4):
  - `is.complex(nsim)` ist entfernt, die Meldung unverändert (Nr. 3.4).
  - Die Tests aus BL-146 Nr. 1 decken ab: die Grenzen 0 und 100 (Attrappe und echte Item-Varianz null), `nsim = 2` und den Druck einer Zeile. Die zugehörigen Mutanten sind jetzt Killed.
- **K-M4q-4** (Nr. 4; ADR-064 Nr. 5): Der Chunk `boot` hat `results='asis'` und `print(knitr::kable(…))`, die Beschriftung ist unverändert (`inst/templates/validation_report.Rmd:114–121`). Die Leser aus K-M1c-3 und K-M3d-4 sind im Gate grün.
- **K-M4q-5** (Nr. 5; ADR-064 Nr. 6): Beide Sätze stehen in `if ("R_4s" %in% params$control_chart$Rule)`. Der Wortlaut ist unverändert; `R/report.R` und `R/report-data.R` sind blobgleich (Nr. 5.1, 5.2).
- **K-M4q-6** (Nr. 6; ADR-064 Nr. 7, 11, 12, 13):
  - **Dateien:** Tabellen mit 50 Zeilen (S-ord-1 bis S-ord-3 je 12, S-ord-4 14 mit `block`), Diagnosen mit 4 Zeilen.
    - Die Spalten sind die der Rückgabe, `replicates_sha256` steht zuletzt.
    - `replicates_sha256` ist in jeder Zeile gleich der SHA-256 der Replikatdatei (`03e64d7f…41b5f4`).
  - **Nr. 11:** radix-Sortierung; Zahlen schreibt `write.csv()` selbst; `scipen = 0` mit Wiederherstellung über `on.exit`; Rücklesen mit `format(x, digits = 15)` je Zelle (Prüflauf B).
  - **Nr. 12:**
    - Der Leser setzt `colClasses` nach Schema und gibt die Prüfsumme als eigenes Feld zurück.
    - Ein ungleiches Paar endet mit einem benannten Fehler, der beide Dateinamen nennt.
    - Der Rückfallsatz beginnt wie bisher und nennt Repository, Zenodo, die Concept-DOI und die fehlende Ergebnisdatei.
    - Bei leerem Pfad sucht der Leser im installierten `validation/sim`.
  - **Nr. 13:** Der Test mit der echten Replikatdatei überspringt mit benanntem Grund (`test-m1d-findings.R:292`).
  - Die Dateinamen passen auf kein Muster in `.Rbuildignore` (unverändert); die Abnahme findet beide im Tarball (Nr. 6.4).
- **K-M4q-7** (Nr. 7; ADR-064 Nr. 8): Die Abnahme ist mit 22 Erwartungen grün; `.Rbuildignore` ist unverändert.
- **Dateien** (docs/05 §M4q „Dateien“): Unter `R/` ändern sich nur `design.R`, `plan.R` und `utils.R`. Alle übrigen geänderten Dateien stehen in der Liste; dazu kommen `PROGRESS.md` (Builder) und die QA-Dateien.
- **Dokumentation** (docs/05 Z. 175–183): alle Punkte umgesetzt.
  - `?msa_design` und NEWS: alle verlangten Einträge, der alte Satz ist ersetzt, BL-139 steht als bekannte Grenze. `vignettes/llmsa.Rmd` nennt dieselbe Grenze beim CSV-Speicher.
  - `vignettes/validation.Rmd`:
    - „must ensure“ (Z. 447) und der Quellensatz im Abschnitt zur Konvergenz-Sensitivität (Z. 283–285);
    - die Delta-Methode mit Quellen und DOIs, ohne Hinweis auf ACC-9 und ohne Bestehensschwelle.
  - **Formeln nachgerechnet:**
    - MCSE(1/ARL) = s_L / (√n · L̄²) ist die Delta-Methode für g(μ) = 1/μ.
    - Für CV = √v / m₁ mit v = m₂ − m₁² ist der Gradient (−m₂ / (m₁²√v), 1 / (2m₁√v)), und MCSE = √(gᵀ (S/n) g).
    - Es fehlt nur der Verlag (E3).
  - Berichtsvorlage: Satz zu „not reported“ (Z. 277, BL-140 Nr. 2).
  - READMEs: Ablage im Repository und bei Zenodo, Dateien im Paket, Schemata, Sortierung, Format, Befehl zur Neuerzeugung und Lesereihenfolge.
  - `man/llmsa-package.Rd` ist neu erzeugt (Prüflauf D).
- **Backlog in diesem Meilenstein** (docs/05 Z. 189–194): alle Punkte umgesetzt (Abschnitt „Backlog“).

### API-Diff

- `NAMESPACE`, `DESCRIPTION` und alle Signaturen sind unverändert. Neu sind nur die interne Funktion `check_design_fields()` und nicht exportierte Helfer in `inst/validation/m1d/findings.R`.
- **Verhaltensänderungen nach Spec:**
  - `msa_design()` endet jetzt mit einem Fehler, wo es vorher `NA`-Prompts lieferte (K-M4q-1).
  - `prompt_hash` ändert sich unter Windows (K-M4q-2).
  - Beides steht in NEWS.

### Entkernte Tests

- Geändert sind nur die zwei Stellen, die docs/05 nennt: `test-design-placeholders.R:100–115` (Nr. 1.6) und `test-utils-contracts.R:58–65` (Nr. 2.4). Beide sind durch strengere Tests ersetzt.
- Alle übrigen Testdateien sind nur erweitert. Neu ist allein der benannte Skip nach ADR-064 Nr. 13.1.
- Abnahmetests, QA-Tests früherer Meilensteine und Anker sind unverändert (Prüflauf A).

### Gelockerte Konfiguration

- `.Rbuildignore`, `DESCRIPTION`, `NAMESPACE`, `tests/acceptance/` und `reference/anchors/` sind unverändert (Prüflauf A).
- **Verlangter Score 80:** `mut-baselines.json` führt Baselines je Mutationsumfang.
  - Neben dem Schlüssel aus M4p (sechs Dateien, 94,56) steht jetzt `R/design.R,R/plan.R,R/utils.R` mit 94,94.
  - Für einen neuen Umfang gilt der Floor 80. Den Schlüssel schreibt das Gate selbst; er ist Betreiberzustand und nicht Teil des Builder-Diffs.
  - Zum Vergleich nennt ADR-064 Nr. 15.1 die letzten Gate-Läufe je Datei: zusammen 448 Killed zu 25 Survived, also 94,7 %. Dieser Lauf liegt mit 94,94 nicht darunter.
- `MUT_TEST_EXCLUDE` (Kopf von `gate-mutgate.log`) nimmt die `-build`-Tests und `m1d-` aus. Das ist Konfiguration des Betreibers (ADR-063 Nr. 10, ADR-064 Nr. 10.1) und nicht Teil des Diffs.

### Harte Erwartungswerte

- Die neuen Tests leiten ihre Sollwerte aus unabhängigen Wegen ab:
  - den Hash über zwei Rechenwege;
  - `empse` und die MCSE aus `stats::sd()` und den Formeln;
  - die genutzten Spalten aus `render_prompt()`;
  - die Ergebnisdateien aus synthetischen Fixtures.
- Wörtliche eigene Meldungstexte sind gekennzeichnet: `test-design-placeholders.R:19` („Own diagnostic contracts“, BL-158) und `:165` („Own formatting contract“).
- **Reproduktionstest** `test-m1d-findings.R:289–301`:
  - Er vergleicht die Neuerzeugung mit den versionierten Dateien. Das ist der Vergleich mit der einmal erzeugten Fassung, den der Plan verlangt (ADR-064 Nr. 13.1).
  - Die Werte selbst belegt unabhängig die Mini-Referenz der Abnahme K-M4q-6, dazu Prüflauf B.
- **Toleranz:** `expect_equal(tolerance = abs_tol)` in Z. 197 und 224 vergleicht relativ, wie schon die M1d-Tests derselben Datei (Z. 61–70). Bei Werten dieser Größe hat das keine Wirkung; kein Befund.

### Erfundene Daten

- Die Ergebnisdateien sind aus der versionierten Replikatdatei berechnet (SHA-256 geprüft, Prüflauf B), ohne neue Simulation (Nr. 6.2).
- Die Fixtures der Unit-Tests sind als synthetisch benannt.
- Die Größen in `PROGRESS.md` sind plausibel gegenüber der Messung des Betreibers vom 08.12. (docs/05 Nr. 7.3). Den Beleg führt der Abnahmetest, der selbst misst.

### Golden und Anker

- golden-adr ist `pass`, `reference/anchors/` ist unverändert.
- ANK-36 und ANK-96 stehen vor `plan/M4q` (ADR-064 Nr. 9.4).

### Sichtbare Defekte

- Berichte (Prüflauf E) und Vignette (Prüflauf F) zeigen das Verlangte.
- Offen und vorbestehend ist nur der Chunk `counts` (E5).

## Mutation und MUT-EQUIV

- **mutgate** ist grün: 94,94 bei verlangten 80, Baseline neu (oben). **mutfull** ist in M4q nicht fällig.
- Es gibt keine `MUT-EQUIV.json`, daher schreibe ich keine `MUT-EQUIV-APPROVED.json`.
- **Bericht** (`gate-mutgate.log` Z. 539–624): 528 Mutanten, davon 488 Killed, 26 Survived, 0 NoCoverage und 14 RuntimeError. Score nach der Gate-Formel 488 / 514 = 94,94 %; RuntimeErrors fallen aus dem Nenner.
- **Gegenüber M4p und M3c:**
  - Die Testlücken aus BL-146 Nr. 1 für `R/plan.R` sind geschlossen: Grenzen in Z. 113, `nsim > 2` und der Druck einer Zeile.
  - `call. = FALSE` der Warnung in `R/design.R` überlebt nicht mehr (BL-158).
  - Die drei Wächter aus ADR-064 Nr. 15.1 in `R/utils.R` überleben nicht.
- **Einordnung der 26 Überlebenden**, ohne Approval:

  | Gruppe | Anzahl | Stellen |
  | --- | ---: | --- |
  | nicht äquivalent, neuer Code (E1) | 7 | `R/design.R:135` (2), `:152`, `:154`, `:157` (3) |
  | ohne Wirkung, neuer Code (E1) | 2 | `R/design.R:139` (`perl`), `:159` (`invisible()`, Rückgabe verworfen) |
  | äquivalent, unveränderter Code | 15 | siehe unten |
  | nicht äquivalent, vorbestehend | 2 | `R/design.R:116` (`drop`), `R/plan.R:26` (`stringsAsFactors` in `msa_simulate()`) |

  Die 15 äquivalenten:
  - `R/plan.R:102` (3): Die Etiketten von `classify()` gehen nur in den Vergleich `!=` in Z. 137 ein. Ein leeres Etikett bleibt von den zwei anderen verschieden.
  - `R/plan.R:131` und `:140` (je „<n> - 1“ und „> → >=“): `nsim` ist mindestens 1. Bei `nsim = 1` ist `sd()` eines Werts `NA`, und `NA / 0` bleibt `NA`.
  - `on.exit(add = …)` (4): `R/plan.R:21`, `:96`, `R/design.R:103` und `R/utils.R:8` sind je der einzige Aufruf in ihrer Funktion.
  - `substr()` ab 0 wie ab 1 (2): `R/design.R:181`, `R/utils.R:99`.
  - `R/utils.R:47` (`perl`): Das Muster `\{([^{}]*)\}` hat weder Klassen noch Rückverweise, TRE und PCRE finden dieselben Stellen. Dasselbe gilt für `R/design.R:139`.
  - `R/utils.R:2`: `"_PACKAGE"` ist die roxygen-Marke und hat zur Laufzeit keine Wirkung.

## QA

- QA lief einmal (Runde 1) und meldet keinen Befund (`QA.md` Abschnitt 2: 0 blocking, 0 minor, 0 nit).
- Die neuen Suiten `QA-M4q-E2E-1` bis `-3` und `QA-M4q-FUZZ-1` bis `-3` sind im Gate grün (196 und 1.063 Erwartungen).
- Es gibt keinen reproduzierenden roten QA-Test. QA-M1d-FUZZ-2, der Grund für ADR-064 Nr. 12.3 und 12.4, ist unverändert grün.

## Eigene Prüfläufe

Alle Proben lagen unter `orchestrator/handoff/M4q/.probe-cr1/` und sind gelöscht. Den Paketstand habe ich jeweils mit `pkgload::load_all()` aus dem Arbeitsbaum geladen.

**A. Diff ohne Git.**
- Eigener Leser für lose und gepackte Objekte unter `.git`: zlib, Pack-Index v2, OFS- und REF-Deltas, SHA-1 je Objekt geprüft.
- Erste Eltern ab HEAD: `e364a23` (Gates r1) ← `fc77063` (QA r1) ← `5b16597` (Gates r1 vor QA) ← `973fca3` (Build r1) ← `f772a36` (`plan/M4q`).
- **Im Build geändert:**
  - `NEWS.md`, `PROGRESS.md`;
  - `R/design.R`, `R/plan.R`, `R/utils.R`;
  - `inst/templates/validation_report.Rmd`;
  - `inst/validation/m1d/README.md`, `inst/validation/m1d/findings.R`, `inst/validation/sim/README.md`;
  - `man/llmsa-package.Rd`, `man/msa_design.Rd`;
  - fünf Dateien unter `tests/testthat/`, davon neu `test-report-m4q.R`;
  - `vignettes/llmsa.Rmd`, `vignettes/validation.Rmd`;
  - neu die zwei Ergebnisdateien.
- **Aus der QA:** `tests/e2e/test-m4q-qa-e2e.R`, `tests/fuzz/test-m4q-qa-fuzz.R` und `QA.md`. Dazu kommt Betreiberzustand unter `orchestrator/state/`, darunter `mut-baselines.json` und `mut-reuse.json`.
- **Unverändert:** `.Rbuildignore`, `DESCRIPTION`, `NAMESPACE`, `tests/acceptance/`, `reference/anchors/`, `R/run.R`, `R/report.R` und `R/report-data.R`.
- Fünf QA-Dateien unterscheiden sich im Arbeitsbaum von ihren Blobs nur durch CRLF. `.gitattributes` (`* text=auto eol=lf`) normalisiert sie; im Git-Stand zu Sitzungsbeginn stehen sie nicht als geändert.

**B. Ergebnisdateien** (ADR-064 Nr. 11, 12; K-M4q-6).
- Eigene Neuberechnung aus `ordinal_recovery_replicates.csv` nach den Formeln aus `inst/validation/m1d/README.md`, ohne Produktcode. Die größte Abweichung beträgt 1,42e-14 (Tabellen) und 4,86e-17 (Diagnosen); die Grenze aus ANK-TOL.arithmetic ist 1e-10.
- Die Zeilen sind radix-sortiert, die Schlüssel eindeutig, `replicates_sha256` gleich der SHA-256 der Replikatdatei.
- Alle 386 Zahlzellen gleichen `format(x, digits = 15)` des Produktwerts.
  - Keine Zahl steht in Anführungszeichen, `NA` ebenfalls nicht.
  - Zeichenketten stehen in Anführungszeichen.
  - Die Dateien enthalten kein CR.
- Neu erzeugt unter `scipen = 100`, `OutDec = ","` und Sortier-Locale C sind die Dateien bytegleich mit denen im Repo.
- Im Ergebnismodus gleichen Spaltennamen und Klassen von `tables` und `diagnostics` dem Replikatmodus.

**C. `colClasses`.** Benannte `colClasses` in `read.csv()` wirken seit R 3.x; `DESCRIPTION` verlangt R ≥ 4.1.

**D. roxygen.** roxygen2 8.1.1 ändert in einer temporären Kopie keine Rd-Datei und `NAMESPACE` nicht. `man/llmsa-package.Rd` gleicht damit `DESCRIPTION` (BL-161).

**E. Berichte** (K-M4q-4, K-M4q-5, BL-140 Nr. 2). Geprüft habe ich HTML-Berichte mit und ohne `boot`, mit Regelkarten mit und ohne `R_4s` und ohne Regelkarte.
- Abschnitt 3: ohne `boot` ein kursives `<p>`; mit `boot` die Tabelle mit Beschriftung.
- Abschnitt 7: der Satz zur eigenen Lesart nur mit `R_4s`; ohne Regelkarte ein kursives `<p>`.
- Die Metadatentabelle zeigt „not reported; synthetic-snapshot“, darunter steht der neue Satz.

**F. Vignette** (K-M4q-6, Nr. 6.3).
- `validation.Rmd` im Ergebnismodus und im Replikatmodus: dieselben Tabellen, auch S-ord-4 mit `block`.
- Der Quellensatz nennt die genutzte Quelle. Ohne beide Quellen steht der Rückfallsatz.

## Backlog

- **Erledigt** (Vermerk „M4q REVIEW r1, PASS“):
  - BL-114: Ergebnisdateien, Größentest und Texte;
  - BL-141: Chunk `boot`;
  - BL-146: Rest (Nr. 1 für `R/plan.R`, Nr. 2 bis 4);
  - BL-147: Vignettentext;
  - BL-153: Fehler in `msa_design()`;
  - BL-161: `man/llmsa-package.Rd`;
  - BL-162: `prompt_hash`.
- **Abgeschlossene M4q-Teile:**
  - BL-140 Nr. 2; Nr. 1 und Nr. 3 bleiben in M4c.
  - BL-158 für `R/design.R`; die Teile für `R/parse.R` und `R/report.R` bleiben in M4b und M4g.
- **Neu:**
  - BL-164: Chunk `counts` (E5);
  - BL-165: Test- und Textpunkte E1 bis E4;
  - BL-166: Betreiberpunkte (E6).
