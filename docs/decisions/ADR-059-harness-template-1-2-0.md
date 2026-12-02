# ADR-059 — Harness auf Template 1.2.0

## Status

Angenommen (Betreiber, 02.12.2026). Betreiber-Commit außerhalb des Harness, ohne Mutationslauf. Ändert keine Datei unter `R/`, `inst/`, `man/`, `tests/` oder `vignettes/`.

## Kontext

- Das Harness von llmsa stammt aus Template 1.1.1 und trägt Betreiber-Änderungen aus ADR-011, ADR-019, ADR-024, ADR-039 und ADR-041. Template 1.2.0 (Tag `v1.2.0`, Commit `f3755c8`, DOI 10.5281/zenodo.24748009) übernimmt sie in allgemeiner Form und behebt die Template-Befunde aus BL-70, BL-103 und BL-104.
- BL-70: Ein Timeout galt als Transportfehler. In M2 endete `10-acceptance` r1 nach 3600 s mit rc=124; die Arbeit wurde verworfen und mit gleichem Limit wiederholt (`orchestrate.log`, 26.10.2026, 23:20:57). Abhilfe bis 1.2.0 war `PHASE_TIMEOUT=28800`. Außerdem zählte `orchestrator/STOP` in der Territoriumsprüfung, der Status entstand erst nach der Phase, und `status.sh` zeigte nach „Lauf beendet“ den nächsten Meilenstein als in Arbeit.
- Mutationsläufe: In M3d band Mutant 848 einen Worker 10,6 h. Mit aktiver QA rechneten beide Gate-Läufe einer Runde die volle Mutation (M3c r1: 6 h 49 min vor und 7 h 35 min nach QA, BL-13). Die globale Baseline musste vor M3a, M3d und M3c von Hand entfernt werden (BL-123). M1b r8 und M1d r3 bis r5 hatten gegenüber der Vorrunde keine geänderte Eingabe; einen erneuten Mutationslauf vermied dort nur eine Scope-Attrappe (ADR-038, ADR-047), die mutgate still abschaltet (BL-107).
- Alle zehn Meilensteine sind abgeschlossen; 1.2.0 wirkt ab dem nächsten.

## Entscheidung

1. Aus Template 1.2.0 unverändert übernommen: `orchestrator/orchestrate.sh`, `orchestrator/status.sh`, `orchestrator/verifier.sh`, `orchestrator/lib/r-mutation.R`, `orchestrator/lib/mut-watch.sh` (neu, Modus 100755), `orchestrator/gates.d/86-mutgate.sh.example`, `orchestrator/gates.d/README.md`, `RUNBOOK.md`, `config.env.example`, `contracts/PROTOCOLS.md` und `projektierung/presets/r-paket/PRESET.md`. Wo llmsa diese Dateien geändert hatte (`orchestrate.sh`, `r-mutation.R`, `RUNBOOK.md`, `config.env.example`), enthält 1.2.0 die Änderungen; der Dreiwegevergleich mit Basis 1.1.1 ergibt mit allen Konflikten zugunsten von 1.2.0 jeweils die Template-Fassung. Den festen Pfad `tests/fixtures` der Paketkopie (ADR-019, Befund 2) ersetzt `MUT_STAGE_EXTRA_PATHS` (Nr. 4).
2. Übernommen mit llmsa-Anteil:
   - `orchestrator/gates.d/86-mutgate.sh`: Vorlage 1.2.0 und der Schlüssel `report.key` neben dem Bericht, den `88-mutfull` vergleicht (ADR-041 Nr. 5).
   - `orchestrator/lib/r-tests.R`: Fassung 1.2.0 und `NOT_CRAN=true` im tests-Gate (BL-56, ADR-011).
   - `orchestrator/prompts/50-code-review.md` und `60-rework.md`: Fassung 1.2.0, dazu „mutgate oder mutfull“; Tests gegen überlebende Mutanten entstehen unter `tests/testthat/`, weil nur dieser Builder-Ordner unter `TEST_CMD` und `MUT_TEST_DIRS` läuft (ADR-019, zweiter Nachtrag).
3. Unverändert bleiben die llmsa-spezifischen Dateien `orchestrator/gates.d/_lib.sh`, `88-mutfull.sh` und die übrigen aktivierten Gates, `AGENTS.md`, `IMPLEMENTATION-RULES.md`, `LESSONS.md` und `orchestrator/artifact-paths.allowlist`; das Template ändert sie nicht. `.gitignore` enthält die neue Template-Zeile `orchestrator/logs/qa-probe-*.md` seit ADR-011. Nicht übernommen: `README.md`, `CITATION.cff`, `.zenodo.json`, `PROGRESS.md` (Identität und Historie des Templates) und `tests/template/` (Selbsttests des Templates).
4. `orchestrator/config.env` (git-ignoriert) erhält neue Zeilen; bestehende Werte bleiben:

   | Variable | Wert | Grund |
   |---|---|---|
   | `PHASE_IDLE_TIMEOUT` | 10800 | Nr. 5 |
   | `MUT_STAGE_EXTRA_PATHS` | `tests/fixtures` | ersetzt den festen Pfad aus ADR-019, Befund 2; ohne ihn fehlen die Testdaten in der Paketkopie, und der unmutierte Vorlauf wird rot |
   | `MUT_WATCH_SECONDS`, `MUT_WATCH_CPU`, `MUT_WATCH_MAXKILL` | 1200, 90, 5 | Wache für hängende Worker (M3d, Mutant 848) |
   | `MUT_ONLY_BEFORE_REVIEW` | 1 | ein voller Mutationslauf je QA-Runde statt zwei; vor QA nur der unmutierte Vorlauf |
   | `MUT_BASELINE_SCOPE` | `files` | Baseline je Menge der mutierten Dateien (BL-123) |
   | `MUT_REUSE_PATHS` | Paket, Tests, `reference`, fünf Dateien unter `docs/`, `orchestrator/config.env`, `orchestrator/lib`, `orchestrator/gates.d` | Übernahme bei unveränderten Eingaben statt Scope-Attrappe (BL-107 Nr. 3); die Liste umfasst, was Tests im Mutationslauf außerhalb der Paketkopie lesen |

5. Zeitgrenzen der Modellphasen:
   - `PHASE_IDLE_TIMEOUT=10800`. Die Wache wertet als Aktivität, dass das Modell-Log wächst oder sich im Arbeitsbaum (ohne `.git` und `orchestrator/logs/`) eine Datei ändert. Der Reviewer (`claude -p`, Textmodus) schreibt sein Log erst am Ende; bei ihm zählt nur der Arbeitsbaum. Die längsten Planprüfungen dauerten 71 min (M3b) und 104 min (M3c); 7200 ließe nur 16 min Abstand. Seit der Anhebung in M2 lief keine Phase in `PHASE_TIMEOUT`. Ein falscher Halt kostet einen Neustart und eine wiederholte Review-Phase, ein spät erkannter Hänger nur Wartezeit. 10800 erkennt einen Hänger weiterhin 5 h vor `PHASE_TIMEOUT`.
   - `PHASE_TIMEOUT=28800` bleibt. Eine Überschreitung hält den Lauf jetzt mit NEEDS_HUMAN an, ohne Rollback und ohne Wiederholung; der Kommentar in `config.env` sagt das.
6. BACKLOG: BL-70, BL-103, BL-104 und BL-123 sind erledigt. Bei BL-107 ist Nr. 3 mit `MUT_REUSE_PATHS` erledigt, Nr. 2 bleibt offen. BL-13, BL-55 und BL-106 erhalten Stand-Vermerke.

## Konsequenzen

- Hängt eine Modellphase, hält der Lauf nach 3 h ohne Aktivität oder nach 8 h insgesamt mit NEEDS_HUMAN an. Der Arbeitsbaum bleibt zur Sichtung stehen (RUNBOOK, HALT); einen automatischen Retry gibt es dafür nicht mehr. Echte Transportfehler werden weiter wiederholt.
- Beide Zeitgrenzen gelten nur für Modellphasen. Die Gate-Läufe des Verifiers haben weiter keine Gesamtgrenze; hängende Mutations-Worker beendet die Worker-Wache.
- QA sieht vor dem Review den unmutierten Vorlauf, aber weder Score noch Überlebende des aktuellen Stands. Beide stehen im Gate-Lauf nach QA, den das Code-Review liest.
- Neue versionierte Zustandsdateien des Harness: `orchestrator/state/mut-baselines.json` und `orchestrator/state/mut-reuse.json` (`contracts/PROTOCOLS.md`). Für eine Dateimenge ohne Eintrag gilt `MUT_SCORE_MIN` (80). `orchestrator/state/mut-baseline` wird nicht mehr gelesen und bleibt bis zu einem eigenen Aufräum-Commit liegen.
- Ändert der Betreiber Eingaben außerhalb von `MUT_REUSE_PATHS`, entfernt er `orchestrator/state/mut-reuse.json` (RUNBOOK, Mutationstests).
- `88-mutfull` kennt weder die Zurückstellung noch die Übernahme über Runden. Das betrifft nur Meilensteine in `MUTFULL_MILESTONES`, derzeit nur das abgeschlossene M1c.
- Leerlaufwache, Halt, Zurückstellung, Worker-Wache, Baseline je Menge und Übernahme zeigen sich erst im nächsten Meilenstein.
- Rückweg: Ein leeres `MUT_ONLY_BEFORE_REVIEW`, `MUT_BASELINE_SCOPE`, `MUT_REUSE_PATHS` oder `MUT_WATCH_SECONDS` stellt jeweils das Verhalten von 1.1.1 her; bei `MUT_BASELINE_SCOPE` gilt dann wieder `orchestrator/state/mut-baseline`. `PHASE_IDLE_TIMEOUT=0` schaltet die Leerlaufwache ab. `MUT_STAGE_EXTRA_PATHS` muss gesetzt bleiben.
