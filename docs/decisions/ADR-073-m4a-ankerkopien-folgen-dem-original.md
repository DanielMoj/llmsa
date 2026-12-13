# ADR-073 — M4a: Die Kopien von ANK-TOL unter `inst/validation/` folgen dem Original

## Status

Angenommen (Reviewer, `50-code-review` M4a, Runde 1, 13.12.2026). Bindet den Builder im Rework von Runde 1 (AGENTS.md: schweigt die Spec, bindet das Urteil des Reviewers per ADR).

- Ersetzt den letzten Punkt von ADR-071 Nr. 2.3: „Die älteren installierten Kopien von ANK-TOL unter `inst/validation/` enthalten den Eintrag nicht und bleiben unverändert (PLAN.md Z. 100).“
- Insoweit gelten auch nicht mehr: der Satz „Die installierten älteren ANK-TOL-Kopien enthalten diesen neuen Eintrag nicht und werden für M4a nicht verändert.“ in `orchestrator/handoff/M4a/PLAN.md` Z. 100 und der Halbsatz „die älteren installierten Ankerkopien bleiben unverändert“ in ADR-072 Nr. 3.
- Der übrige Inhalt von ADR-071 Nr. 2.3 bleibt: Das Produkt liest zur Laufzeit keinen Anker, der Multiplikator 10 steht als Konstante in `R/failures.R`.
- Befund dazu: E1 in `orchestrator/handoff/M4a/REVIEW.md` (Runde 1).

## Kontext

- **Der Anker hat sich geändert.** Die ACCEPTANCE von M4a hat `reference/anchors/ANK-TOL.json` um `decompose_min_events` ergänzt (ACC-3, ADR-071 Nr. 2.3).
  - Geändert sind die Felder `title`, `criteria`, `value` (neuer Eintrag), `source` und `verification`.
  - Die 17 bisherigen Einträge unter `value` und das Feld `tolerance` sind unverändert.
  - SHA-256 des Originals: vorher `dfa241fe399a817e725091cafa6047e0054e0bd50f4b53813d48459a474451fd`, jetzt `5b8e2bd0a54a4481c45caabb578aa3bfc1e590e157479607a1c07e4d32a0f7b2`.
- **Kopien und Manifeste.**
  - Ganze bytegleiche Kopien von ANK-TOL liegen unter `inst/validation/numeric/anchors/` (ADR-021), `inst/validation/latent/anchors/` (ADR-026 Nr. 1) und `inst/validation/m1d/anchors/` (ADR-049 Nr. 6).
  - Ihre `SOURCES.json` halten `original_sha256` und `copied_sha256` fest, ebenso `inst/validation/planning/SOURCES.json` für die wiederverwendete numerische Kopie (ADR-055 Nr. 4). Alle vier nennen noch den alten Hash.
- **Driftsicherung.**
  - Mit gesetztem `REPO_ROOT` vergleichen die Leser das Original mit dem festgehaltenen Hash und brechen benannt ab (ADR-021; ADR-026 Nr. 2: „fehlende oder veränderte Eingaben brechen benannt ab“).
  - Unit-Tests vergleichen Kopie und Original.
  - Die Sicherung hat hier getan, wofür sie da ist.
- **Folge im Gate M4a r1:** lint, tests und mutgate sind aus dieser einen Ursache rot.
  - lint: `R CMD build`, Vignette `validation.Rmd`.
  - tests: 15 Testdateien in vier Ordnern.
  - mutgate: Der unmutierte Vorlauf scheitert in 26 Tests.
  - Code und Tests von M4a sind im Gate grün.
- **Fehler in ADR-071 Nr. 2.3.** Der Reviewer hat übersehen, dass der volle Modus Kopie und Original über den Hash koppelt. Der Builder hat sich an das ADR gehalten und den Konflikt gemeldet (`PROGRESS.md`, M4a-BUILD-01).
- **Die Spec schweigt.** docs/05 §M4a nennt `inst/validation/` nicht. ADR-069 Nr. 8 und Nr. 19 regeln nur den Eintrag im Original. Zwei Spec-Stellen widersprechen sich nicht; ein ESCALATE ist deshalb nicht angezeigt.
- **Verworfen:**
  - Den Eintrag aus ANK-TOL wieder entfernen: K-M4a-7 liest ihn, und Anker ändern sich nach dem Start nicht.
  - Die Driftprüfung auf die genutzten Einträge beschränken: Das lockert eine Prüfung.
  - Den vollen Modus im Gate abschalten: Das verdeckt den Befund.

## Entscheidung

1. **Kopien folgen dem Original.** Ändert sich ein Anker, von dem unter `inst/validation/` eine Kopie liegt, erzeugt derselbe Meilenstein Kopien und Manifeste mit den vorhandenen Erzeugern neu („Nur der Erzeuger schreibt die Kopien“, ADR-021). In M4a gilt das für ANK-TOL; der Builder setzt es im Rework von Runde 1 um.
2. **Erzeuger und Reihenfolge.** Aus der Repo-Wurzel:
   1. `Rscript data-raw/make_validation_numeric.R`
      - Liest `../quellen/daten/nist-strd-anova_2026-10-22/`.
      - Schreibt auch `inst/extdata/nist-strd-anova_2026-10-22/` neu; der Ordner muss bytegleich bleiben.
   2. `Rscript data-raw/make_validation_latent.R`
   3. `Rscript data-raw/make_validation_m1d.R`

   Je Ordner ändern sich nur `anchors/ANK-TOL.json` und in `SOURCES.json` die zwei Hashwerte von ANK-TOL. Ist `../quellen/` für den Builder nicht erreichbar, endet der Erzeuger benannt. Der Builder meldet das dann als `[INFRA]` und kopiert nicht von Hand.
3. **Planungsmanifest.** `inst/validation/planning/SOURCES.json` schreibt zuletzt `inst/validation/sim/planning_rule.R` (Z. 130–139). Dieser Lauf ergänzt `generator`, `study`, `provenance` und `results`.
   - `make_validation_planning.R` ins Repo zu schreiben, ließe diese Felder fallen. Ein neuer Simulationslauf ist nicht nötig: Der Lauf übernimmt nur den Block `anchors` des Erzeugers, und die Werte unter `value` und `tolerance` von ANK-TOL sind unverändert.
   - Deshalb ruft der Builder nach Nr. 2 `Rscript data-raw/make_validation_planning.R --out <temporäres Verzeichnis>` auf. Der Block `anchors` dieses Manifests gleicht dem im Repo bis auf die zwei Hashwerte von ANK-TOL.
   - Genau diese zwei Werte übernimmt er in die Datei im Repo (Z. 26–27). Alle übrigen Bytes bleiben.
4. **Unverändert bleiben:**
   - `reference/anchors/`;
   - alle Dateien unter `tests/`;
   - die Driftprüfungen der Leser, Toleranzen und Gate-Konfiguration;
   - `inst/extdata/` und die übrigen Kopien unter `inst/validation/`;
   - alle Ergebnisdateien.

   Ändert ein Erzeuger eine weitere Datei, übernimmt der Builder diese Änderung nicht und meldet sie in `PROGRESS.md`.
5. **Künftige Meilensteine.** Ändert eine ACCEPTANCE einen Anker, nennt der Plan die betroffenen Kopien (Fundstellen der Kennung in `inst/validation/*/SOURCES.json`) und ihre Neuerzeugung. Das Plan-Review prüft das.

## Belege

Probe des Reviewers am 13.12.2026 in einer Kopie des Arbeitsbaums außerhalb des Repos, ohne Git (Einzelheiten: `REVIEW.md`, Prüfläufe B und C):

- **Erzeuger:** Alle drei endeten mit Exit 0:
  - „Numeric validation inputs: 11 NIST tables; 5 byte-identical anchors; 224678 stored data bytes“;
  - „Latent validation inputs: 5 byte-identical anchors; SHA-256 provenance recorded“;
  - „M1d validation inputs: 11 byte-identical anchors; SHA-256 provenance recorded“.
- **Planung:** Der Aufruf mit `--out` endete mit „Planning inputs: 1 byte-identical anchor; 3 existing anchor copies reused; SHA-256 provenance recorded.“
- **Wirkung auf die Dateien:**
  - Geändert sind genau sieben Dateien: drei Kopien und vier Manifeste, in den Manifesten nur die Hashzeilen. Keine Datei ist neu.
  - Die drei Kopien sind bytegleich mit dem Original.
  - `inst/extdata/nist-strd-anova_2026-10-22/` und die Kopie von ANK-89 sind unverändert.
- **Tests:** Jede im Gate rote Testdatei ist danach grün. `R CMD build` und beide Läufe von `R CMD check --as-cran` wie im Gate lint enden mit „Status: 1 NOTE“ (Versionsnummer).
- **Hashsuche:** Außer den vier Manifesten hält keine versionierte Datei den alten Hash oder einen Hash dieser sieben Dateien fest (`PROGRESS.md` zitiert ihn nur).

## Konsequenzen

- **Builder:** Rework nach Nr. 2 und Nr. 3. Beleg in `PROGRESS.md`:
  - die Ausgabezeilen der Erzeuger;
  - die Liste der geänderten Dateien;
  - der Hashvergleich der Kopien mit dem Original.

  Kein Test, keine Schwelle und keine Gate-Datei ändern sich.
- **Gates:** Danach sollten lint, tests und der Vorlauf von mutgate grün sein. Erst dann läuft die Mutation der 821 Mutanten in `R/failures.R`, `R/report-sections.R` und `R/report.R`.
- **Golden:** `inst/validation/` ist kein Golden-Pfad (`GOLDEN_PATH_REGEX`). `inst/extdata/` bleibt bytegleich.
- **ADR-071** gilt im Übrigen unverändert.
