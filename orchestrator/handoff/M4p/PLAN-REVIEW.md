# PLAN-REVIEW — M4p, Runde 2

Rolle: Reviewer · Phase: `30-plan-review` · Runde: 2 (von `MAX_ROUNDS_PLAN=2`) · Stand: 06.12.2026 · Gegenstand: `orchestrator/handoff/M4p/PLAN.md` (Runde 2, 697 Zeilen) und `PLAN-UPDATE.md` (250 Zeilen). Es gibt keine `ARBITER.md`. Keine Git-Kommandos. Die Runde 1 dieses Dokuments liegt im Phasen-Commit `bba24f7`.

## Ergebnis

**Verdict PASS.** Kein blocking-Befund; zwei minor-Befunde (E4, E5), beide in ADR-062 entschieden. Der Plan muss dafür nicht geändert werden: Wo `PLAN.md` und ADR-062 abweichen, gilt das ADR.

- **E1 bis E3 aus Runde 1 sind erledigt.** Der Builder hat alle drei akzeptiert und `PLAN.md` angepasst.
  - **E1:** Ersetzungsstellen sind alle Vorkommen von `{` + Spaltenname + `}`, unabhängig vom Diagnosemuster (`PLAN.md` Z. 158–164). Ein Nachbau des geplanten Wegs gleicht auf 20.000 Zufallsfällen einer zeichenweisen Umsetzung von ADR-062 Nr. 13.1 (Prüflauf C).
  - **E2:** Muster `\{\p{L}[\p{L}0-9._]*\}` mit `perl = TRUE` auf UTF-8 (Z. 165–175). Es gleicht auf 20.000 Zufallsvorlagen einer Zeichenprüfung über ICU (Prüflauf D). Ein Zeilenscan aller `.R`- und `.Rmd`-Dateien unter `R/`, `tests/`, `vignettes/` und `inst/` fand keinen Namen, den nur das Unicode-Muster meldet (Prüflauf G); zusätzliche Warnungen in Bestandstests sind durch E2 nicht zu erwarten.
  - **E3:** zwei neue Unit-Dateien, alle zehn Teilpunkte zugeordnet (Z. 67–68, 537–609); die Namen liegen außerhalb von `MUT_TEST_EXCLUDE`. Die geplante MD5-Erwartung stimmt unter Linux (Prüflauf F).
- **E4 (minor):** Der Folgesatz in ADR-062 Nr. 13.4 (Fassung Runde 1), den `PLAN.md` Z. 194–195 übernimmt, ist zu weit. Steht eine Ersetzungsstelle in weiteren Klammern der Vorlage (`{{gene}}`), weicht die Einmal-Ersetzung von v0.2.0 ab, auch ohne Klammern in Feldwerten und Spaltennamen (Prüfläufe B und C). Die Regel selbst ist richtig und von K-M4p-4 und ADR-061 Nr. 4 gedeckt. ADR-062 Nr. 13.4 ist berichtigt.
- **E5 (minor):** Eine fehlende Vorlage (`NA_character_` in `prompts`) gibt in v0.2.0 den Prompt `NA` ohne Bedingung. Der Plan sagt dazu nichts, und der naheliegende Vergleich mit dem Ergebnis von `gregexpr()` bricht mit einer rohen R-Meldung ab (Prüflauf E). Festlegung in ADR-062 Nr. 12.3: Bestand bis zur Entscheidung des Betreibers zu BL-153.
- **Sonst trägt der Plan wie in Runde 1:** Schnittstellen, Stufen und Übergangswarnungen (K-M4p-1 bis K-M4p-3), Zufallsstrom (K-M4p-5, BL-155), Regelkarte (K-M4p-6), Berichtsablage (K-M4p-7, ADR-062 Nr. 14) und die Zuordnung der 108 offenen Backlog-Einträge.
- **Neu in dieser Phase:**
  - `docs/decisions/ADR-062-m4p-reviewer-auslegungen.md`: Nr. 13.4 berichtigt, Nr. 12.3 neu, Kontext „Gemessen in Runde 2“, Fundstellen in `PLAN.md` nach Runden; Status, Nr. 16.3 und Konsequenzen nachgeführt.
  - `CRITERIA.json`: Status von ACC-6 (ADR-062 Nr. 13.4) und ACC-12 (ADR-062 Nr. 12.3) ergänzt. Die sieben Kriterien und alle übrigen Felder sind unverändert (Prüflauf H).

### An den Betreiber

1. **Wortlaut von docs/05 §M4p Nr. 4.4 (nonblocking).**
   - Nr. 4.4: „Die Änderung betrifft nur Feldwerte, die selbst eine Zeichenfolge `{spalte}` enthalten: v0.2.0 ersetzte sie beim nächsten Feld, jetzt bleiben sie stehen.“
   - Betroffen sind auch Vorlagen mit einer Ersetzungsstelle in weiteren Klammern. Beispiel (Prüflauf B): „Classify {{text}}.“ mit `text` = „reference“ brachte in v0.2.0 den Wert der Spalte `reference` in den Prompt; nach K-M4p-4 bleibt „{reference}“ stehen.
   - Kein Widerspruch der Anforderungen, daher kein ESCALATE: Nr. 4.4 beschreibt, K-M4p-4 regelt, ADR-061 Nr. 4 deckt die Änderung ohne Übergangsfrist, und die Bytegleichheit von K-M4p-4 gilt nur für Vorlagen nach Nr. 4.1 und 4.2, die keine solche Stelle haben.
   - Vorschlag für die Spec: Nr. 4.4 um „und Platzhalter, die in der Vorlage in weiteren Klammern stehen (etwa `{{spalte}}`)“ ergänzen.
2. **BL-153 zusammen mit der fehlenden Vorlage.** Über einen benannten Fehler bei fehlenden Feldwerten (ADR-062 Nr. 12.1) und bei einer fehlenden Vorlage (Nr. 12.3) entscheidet der Betreiber, mit eigenem ADR. Bis dahin gilt der Bestand.
3. **Weiter offen aus Runde 1:** Laufzeit der M4p-Abnahme je Mutant (ACC-13, ADR-062 Nr. 11.2); Lücke von ANK-95 (Nr. 10.3).
4. **Beobachtung, vorbestehend, nicht M4p.**
   - `prompt_hash` (`R/run.R:106`) ist `hash_text()` des Prompts. `hash_text()` schreibt mit `writeLines()` über eine Textverbindung; nach `?writeLines` endet jede Zeile auf Windows mit CRLF, sonst mit LF.
   - Damit unterscheidet sich jeder Prompt-Hash zwischen Windows und Linux/macOS. Gelesen, nicht unter Windows ausgeführt.
   - Der Plan schreibt das Verhalten im E3-Test je Plattform fest und ändert die Hash-Semantik nicht. Das ist für M4p richtig, weil docs/05 es nicht zuweist.
   - Vorschlag: Eintrag in `BACKLOG.md` im Code-Review M4p.

### Ablauf

- Mit PASS gibt der Orchestrator den Plan frei, committet und setzt `plan/M4p`.
- BUILD folgt `PLAN.md` (Runde 2) und ADR-062 einschließlich der berichtigten Nr. 13.4 und der neuen Nr. 12.3; wo beide abweichen, gilt das ADR. Das Code-Review prüft gegen ADR-062 Nr. 1 bis 14.

## Gelesen

- **Rollen und Protokoll:** `AGENTS.md`, `CLAUDE.md`, `IMPLEMENTATION-RULES.md`, `contracts/PROTOCOLS.md`, `orchestrator/handoff/SCHEMA.md`, `orchestrator/LESSONS.md`.
- **Orchestrator:**
  - `orchestrate.sh`: `path_allowed` Z. 551–580 (Pfade dieser Phase Z. 556), `verdict` Z. 899–921, `arbiter` Z. 1004–1042, Planschleife Z. 1119–1151;
  - `config.env` (Planrunden und Mutation, Z. 214–267); Marker in `state/M4p/`.
- **Spezifikation:** `docs/05-ausbau-stufe1-2.md` vollständig; docs/01 §§1 bis 5.
- **ADRs:** ADR-061 und ADR-062 vollständig; ADR-054 Nr. 18.
- **Handoff:** `CRITERIA.json`, `PLAN.md` und `PLAN-UPDATE.md` vollständig; `PLAN-REVIEW.md` und `verdict-plan.json` der Runde 1.
- **Abnahmetests:** vollständig `setup-m4p.R` und `test-m4p-1` bis `test-m4p-7`; Fundstelle `test-m2-6-evaluate.R` Z. 75–85.
- **Produktcode:**
  - vollständig `R/parse.R`, `R/utils.R`, `R/design.R`, `R/spc.R`, `R/report.R`;
  - `R/grr.R` Z. 195–221, `R/acmg.R` Z. 267–299, `R/backends.R` Z. 143–153 und `R/run.R` Z. 106 und 133 (Fundstellen).
- **Anker und sonstiges:** ANK-35, ANK-69 (json-Vorlage); `DESCRIPTION` (Suggests); `BACKLOG.md` Zeile BL-153.

## Eigene Prüfläufe

Rahmen:

- Ein R-Skript unter `orchestrator/handoff/M4p/.probe-plan-review-r2/`, aufgerufen mit `Rscript --vanilla`; R 4.6.1, `LC_CTYPE` C.UTF-8. Das Verzeichnis ist danach gelöscht.
- Das Paket ist mit `pkgload::load_all()` aus dem Arbeitsbaum geladen. Der Arbeitsbaum ist v0.2.0 (A), so dass `render_prompt()` und `msa_design()` die Funktionen von v0.2.0 sind.
- Kein Git-Aufruf: `setup-m4p.R` wird nur geladen, `acc_m4p_v020()` nicht aufgerufen. Produktcode, Tests und Anker bleiben unverändert.
- Die Werte stammen aus dem zweiten Lauf (9,3 s), nachdem B um die fehlenden Spalten ergänzt war; der erste Lauf gab in A und C bis G dieselben Werte.

A. **Stand des Produkts.** Die SHA-256 von `R/parse.R`, `R/utils.R`, `R/design.R`, `R/grr.R` und `R/spc.R` gleichen ANK-35 (5 von 5).

B. **Verschachtelte Klammern** (Werte und Spaltennamen ohne Klammern):

| Eingabe | v0.2.0 | Einmal-Ersetzung: Nachbau des Plans, zeichenweise Umsetzung von Nr. 13.1 und `acc_m4p_render()`, alle drei gleich |
| --- | --- | --- |
| „{{gene}}“, `gene` = „x“, spätere Spalte `x` = „boom“ | „boom“ | „{x}“ |
| dasselbe, Spalte `x` vor `gene` | „{x}“ | „{x}“ |
| „Classify {{text}}.“, `text` = „reference“, Spalte `reference` = „Pathogenic“ | „Classify Pathogenic.“ | „Classify {reference}.“ |

C. **Zufallsfälle für E1 und E4.** 20.000 Fälle, Seed 20261206.
   - **Eingaben:**
     - Spaltennamen aus einem Vorrat mit Leerzeichen, Bindestrich, führender Ziffer, Unterstrich, Punkt, Nicht-ASCII-Buchstaben und Metazeichen regulärer Ausdrücke (`x$`, `a\b`, `(p)`, `[q]`, `*`, `+`, `?`, `^`, `|`);
     - Feldwerte: in 5 % fehlend, in 30 % der Name einer Spalte, sonst kurze Zeichenfolgen mit Leerzeichen, Backslash, Dollarzeichen, runden Klammern, Nicht-ASCII-Zeichen und Zeilenumbruch. In 30 % der Fälle (Klammermerkmal) erhält jede dieser Zeichenfolgen mit Wahrscheinlichkeit 1/2 zusätzlich `{spalte}`;
     - Vorlagen aus Text, Stellen, `{{spalte}}`, `{a{spalte}b}`, `{ spalte}`, unbekannten Namen, einzelnen und leeren Klammern und dem JSON-Objekt.
   - **Nachbau des geplanten Wegs** (Kandidaten `\{([^{}]*)\}`, exakter Abgleich, NA-Regel vor dem Zusammensetzen) gegen eine zeichenweise Umsetzung von ADR-062 Nr. 13.1: 0 Abweichungen, auch in den 1.174 Fällen mit Prompt `NA`.
   - **v0.2.0 gegen Nr. 13.1**, nur die 13.951 Fälle ohne Klammermerkmal, also ohne Klammern in Feldwerten:

     | Fälle | Zahl | verschieden von v0.2.0 |
     | --- | ---: | ---: |
     | keine Ersetzungsstelle in weiteren Klammern | 6.868 | 0 |
     | mit einer solchen Stelle | 7.083 | 100 |

   - Erste Abweichung: Vorlage „{{Text}}{a{item_id}b}“, Spalten `item_id`, `Text` = „*“, `text`, `*`. v0.2.0 bildet aus „{*}“ einen neuen Platzhalter und ersetzt ihn; Nr. 13.1 lässt „{*}“ stehen.

D. **Diagnosemuster (E2)** gegen eine Zeichenprüfung über ICU (`stringi::stri_detect_charclass(, "\\p{L}")`, dann Name aus Kategorie L, 0–9, `.` und `_`):
   - 20.000 Zufallsvorlagen aus ASCII-Buchstaben, ä, ß, µ, é, Ω, ж, 中, ², Ⅳ, ª, Ziffern, Klammern und Satzzeichen, Seed 20261207: 0 Abweichungen;
   - dieselben Vorlagen, soweit in latin1 darstellbar, latin1-kodiert und nach `enc2utf8()` geprüft: 0 Abweichungen;
   - „{Größe} {Gewebe.ä} {µg} {gene_symbol} {²x} {Ⅳ}“ meldet `Größe`, `Gewebe.ä`, `µg`, `gene_symbol` (² und Ⅳ sind keine Buchstaben);
   - Zeichenpositionen nach Mehrbyte-Präfix: „äöü{Größe} µ{gene}“ ergibt „äöü12 mm µPAH“.

E. **Fehlende Vorlage (E5).**
   - `msa_design(c(a = "x"), c(p = NA_character_, q = "{text}"), models = "m", reps = 1, order = "fixed")` aus v0.2.0 gibt die Prompts `NA` und „x“, ohne Bedingung.
   - `gregexpr("\\{([^{}]*)\\}", NA_character_, perl = TRUE)` liefert `NA`; `if (m[1] == -1L)` endet dann mit „missing value where TRUE/FALSE needed“.

F. **`hash_text()` (E3 Nr. 5).** Unter Linux gleicht `hash_text(c("a", "b"))` dem MD5 der Bytes „a\nb\n“ (`digest::digest(charToRaw(…), algo = "md5", serialize = FALSE)`) und unterscheidet sich von `hash_text("ab")`.

G. **Neue Meldungen durch E2 in Bestandsdateien.** Alle 222 `.R`- und `.Rmd`-Dateien unter `R/`, `tests/`, `vignettes/` und `inst/` (ohne Probe-Verzeichnisse), Zeile für Zeile: keine Zeile mit einem Namen, den das Unicode-Muster meldet und das ASCII-Muster nicht.

H. **`CRITERIA.json`.**
   - Vorher gab `jsonlite::toJSON(auto_unbox = TRUE, pretty = TRUE, null = "null")` mit abschließendem LF die Datei byte-gleich wieder.
   - Danach ist sie gültiges JSON mit abschließendem LF. Die sieben Kriterien sind unverändert (`identical()`), ebenso alle 14 offenen Einträge bis auf den Status von ACC-6 und ACC-12.

Keine neue Mutationsschätzung. Der Plan ersetzt `render_prompt()` und die Seed-Behandlung von `msa_design()`; eine Schätzung am Stand v0.2.0 sagte über den neuen Code nichts. Über das Bestehen entscheidet das Gate (ADR-062 Nr. 16.1).

## Antworten auf die Einwand-IDs

- **E1 (Runde 1, blocking): erledigt.**
  - Antwort „akzeptiert“ (`PLAN-UPDATE.md` Z. 32–46).
  - Nachgeführt: `PLAN.md` Z. 59, 66, 158–164, 187–195 und 498.
  - Prüflauf C belegt die Regel; eine Probe der Runde 1 ergab für die Regel auf 24.018 Abnahme-Prompts dieselben Werte wie `acc_m4p_render()`.
  - Unit-Test und Hilfe nach ADR-062 Nr. 13.5 sind geplant (Z. 66, 175, 498). Zum Folgesatz Z. 194–195 siehe E4.
- **E2 (Runde 1, minor): erledigt.**
  - Antwort „akzeptiert“ (`PLAN-UPDATE.md` Z. 47–56).
  - Nachgeführt: `PLAN.md` Z. 165–175 und 497.
  - Unit-Tests mit `{Größe}`, `{Gewebe.ä}`, `{µg}` ohne und mit passender Spalte, in allen Stufen und bei impliziter Vorgabe; die Hilfe nennt die Regel. Prüfläufe D und G.
- **E3 (Runde 1, minor): erledigt.**
  - Antwort „akzeptiert“ (`PLAN-UPDATE.md` Z. 57–71).
  - Nachgeführt: `PLAN.md` Z. 67–68 und 537–609; die zehn Teilpunkte sind zugeordnet.
  - Keiner der sieben neuen Testnamen trifft `MUT_TEST_EXCLUDE` (`config.env:267`). Die Tests werden vor dem ersten Gate-Lauf am Ausgangsstand geprüft (`PLAN-UPDATE.md` Z. 127–128).
  - Äquivalenzanträge nur einzeln mit Beweis; keine Umbauten für den Score (Z. 601–609).
  - Prüflauf F stützt die MD5-Erwartung unter Linux. Die Windows-Erwartung folgt `?writeLines`; sie ist gelesen, nicht ausgeführt.
- **ACC-1 bis ACC-14, P-M4p-01 bis P-M4p-08:** wie in Runde 1 beantwortet.
  - Die Nachführung in `PLAN-UPDATE.md` Z. 75–86 und `PLAN.md` Z. 421–487 stimmt mit ADR-062 Nr. 1 bis 16 überein.
  - Neu kommt ADR-062 Nr. 12.3 hinzu (E5).
- **BACKLOG:** Die Tabelle (`PLAN.md` Z. 310–419) führt weiter die 108 offenen Einträge. BL-25 und BL-153 sind nach ADR-062 Nr. 10 und 12 nachgeführt; BL-143 bleibt bei M4b, BL-142 Nr. 3 bei M4g (ADR-061 Nr. 11).

## Einwände (Runde 2)

- [E4] (minor) ADR-062 Nr. 13.4; K-M4p-4 („eingesetzter Text wird nicht erneut nach Platzhaltern durchsucht“); docs/05 §M4p Nr. 4.4; ADR-061 Nr. 4; `PLAN.md` Z. 194–195 — **Befund:** Der Plan schreibt nach ADR-062 Nr. 13.4 (Fassung Runde 1): „Ohne Klammern in Feldwerten und Spaltennamen bleiben die Prompts bytegleich mit v0.2.0, auch außerhalb der Diagnosegrammatik.“ (Z. 194–195). Das gilt nicht, wenn eine Ersetzungsstelle in weiteren Klammern der Vorlage steht. v0.2.0 bildete dort aus den äußeren Klammern und eingesetztem Text einen neuen Platzhalter und ersetzte ihn erneut. Die Einmal-Ersetzung lässt ihn nach K-M4p-4 stehen (Prüflauf B; Prüflauf C: 100 von 7.083 solchen Fällen verschieden, 0 von 6.868 ohne solche Stelle). Ein Unit-Test, der Bytegleichheit mit v0.2.0 auf solchen Vorlagen verlangt, schlüge fehl und könnte zu einem erneuten Durchsuchen verleiten; Hilfe oder NEWS mit diesem Satz wären falsch. — **Vorschlag:** ADR-062 Nr. 13.4 ist berichtigt; keine Planänderung. Einzelheiten:
  - **Bedingung:** Bytegleichheit mit v0.2.0 nur, wenn keine Ersetzungsstelle in weiteren Klammern steht. Gemeint ist ein `{` vor und ein `}` nach der Stelle, die zu keiner Ersetzungsstelle gehören, ohne andere Klammern dazwischen.
  - **Verschachtelte Vorlagen:** Fälle wie `{{gene}}` oder `{a{gene}b}` erhalten unabhängig gebildete Erwartungen; „{x}“ bleibt stehen.
  - `?msa_design` und `NEWS.md` nennen beide Fälle, in denen das Ergebnis von v0.2.0 abweicht: Feldwerte mit `{spalte}` und Stellen in weiteren Klammern.
  - Der Wortlaut von §M4p Nr. 4.4 geht an den Betreiber (oben, Nr. 1).
- [E5] (minor) docs/01 §2 Nr. 4 („Randfälle sind Pflicht: fehlende Werte …“; „Ergebnis ist eine richtige Zahl oder eine klare Fehlermeldung“); docs/01 §4; ADR-062 Nr. 12; BL-153; `PLAN.md` Z. 152–204 — **Befund:** Der Plan regelt fehlende Feldwerte (Z. 197–204), nicht aber eine fehlende Vorlage. `as_named()` lässt `NA_character_` in `prompts` zu, und v0.2.0 gibt dafür den Prompt `NA` ohne Bedingung (Prüflauf E). Die geplante Kandidatensuche liefert für `NA` den Wert `NA`; ein Vergleich wie `m[1] == -1L` endete mit „missing value where TRUE/FALSE needed“. Das wäre eine unbenannte Änderung des Verhaltens ohne ADR. — **Vorschlag:** ADR-062 Nr. 12.3 (neu):
  - Bis zur Entscheidung des Betreibers zusammen mit BL-153 ist jeder Prompt einer fehlenden Vorlage `NA_character_` wie in v0.2.0.
  - Dabei kein Abbruch mit roher R-Meldung, keine neue Bedingung und keine Meldung als unbekannter Platzhalter; die übrigen Vorlagen werden wie sonst geprüft und ersetzt.
  - Ein Unit-Test sichert das, etwa in `test-design-placeholders.R`.

## Prüfung nach Gesichtspunkten

- **Spec-Treue:**
  - K-M4p-1, K-M4p-2 und K-M4p-5 bis K-M4p-7 sind gegenüber Runde 1 unverändert geplant (dort geprüft).
  - K-M4p-3 und K-M4p-4 folgen jetzt ADR-062 Nr. 4.2 und Nr. 13: getrennte Diagnose und Ersetzung, beide auf der ursprünglichen Vorlage nach `as_items()` und `as_named()`.
  - Die verschachtelte Vorlage folgt K-M4p-4 (E4).
- **Architektur:**
  - Unter `R/` ändern sich nur die sechs Dateien aus docs/05, „Dateien“. Die RNG-Helfer aus `R/backends.R` werden aufgerufen, nicht geändert.
  - Keine neuen Exporte, Importe oder Suggests; `digest` steht schon in Suggests.
- **Verträge:**
  - Neue letzte Argumente mit Vorgabe (`ambiguous`, `placeholders`); die Vorgabewechsel in 0.4.0 und `output_file = NULL` stehen in ADR-061, ANK-02 ist nach ADR-062 Nr. 10 geändert.
  - Die Einmal-Ersetzung einschließlich verschachtelter Vorlagen deckt ADR-061 Nr. 4.
  - Fehlende Feldwerte und Vorlagen behalten ihr Verhalten (ADR-062 Nr. 12.2 und 12.3).
- **Vollständigkeit:** Alle Unit-Tests, die ADR-062 verlangt, sind geplant: Nr. 12.2 (Z. 498), Nr. 13.5 (Z. 66, 498) und Nr. 14.2 (Z. 501). Dazu kommen die Unit-Tests zu E2 (Z. 497) und die Bestandstests nach E3. Neu kommt der Test nach Nr. 12.3 hinzu (E5).
- **Risiken:**
  - P-M4p-01 bis P-M4p-08 sind fortgeschrieben; P-M4p-06 nennt jetzt Unicode-Diagnose, Zeichenpositionen und die plattformabhängigen Zeilenenden von `hash_text()`.
  - Hinzu kommen eine falsche Bytegleichheits-Erwartung bei verschachtelten Klammern (E4) und der Abbruch bei fehlender Vorlage (E5).
  - LESSONS: Der Plan prüft Fehlerklassen ganz, etwa Parsergrenzen, RNG-Fehlerpfade und Eingabetypen (Z. 31–34).
- **Gate-Abdeckung:**
  - Die Tabelle aus Runde 1 gilt weiter (K-M4p-1 bis K-M4p-7 je mit ihrer Abnahmedatei im tests-Gate und je Mutant; K-M0-7 gegen ANK-02; trace, territory, deps, lint, golden-adr).
  - Die sieben neuen Unit-Dateien laufen im tests-Gate und je Mutant, weil `MUT_TEST_DIRS` `tests/testthat` enthält und `MUT_TEST_EXCLUDE` sie nicht trifft.
  - Die Änderungen dieser Phase berühren keinen Anker; golden-adr ist nicht betroffen.

## Hinweise für BUILD

- **Vertrag:** `PLAN.md` (Runde 2) und ADR-062 Nr. 1 bis 14, einschließlich der berichtigten Nr. 13.4 und der neuen Nr. 12.3; bei Abweichung gilt das ADR.
- **Verschachtelte Klammern (E4):**
  - Tests, die mit v0.2.0 vergleichen, nutzen Vorlagen ohne Klammern außerhalb der Platzhalter (wie §M4p Nr. 4.1).
  - `{{gene}}` und `{a{gene}b}` mit einem Feldwert, der eine spätere Spalte nennt, prüfen gegen unabhängig gebildete Bytes.
  - Kein erneutes Durchsuchen, um v0.2.0 nachzubilden.
- **Fehlende Vorlage (E5):** Diagnose und Ersetzung prüfen auf `NA`, bevor sie mit dem Ergebnis von `gregexpr()` vergleichen; Unit-Test nach ADR-062 Nr. 12.3.
- **Aus Runde 1 weiter gültig:** NA-Regel vor dem Zusammensetzen der Segmente; Positionen durchgehend in Zeichen; `enc2utf8()` vor Suche und Abgleich; `perl = TRUE` für das Diagnosemuster.
- **Optional zu E3 Nr. 5:** `tools::md5sum()` über eine mit `writeBin()` geschriebene Datei gibt eine unabhängige Erwartung ohne Suggests-Paket; der Test liefe dann auch ohne `digest`.
- **Prüfumfang** laut Testplan (`PLAN.md` Z. 611–652): `REPO_ROOT`, `NOT_CRAN=true`, `options(testthat.progress.max_fails = Inf)`. Git verwendende Abnahmewege bleiben beim Orchestrator (P-M4p-08).
