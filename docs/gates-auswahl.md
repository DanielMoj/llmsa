<!-- projektierung_llmsa/gates-auswahl.md -->
# Gates-Auswahl

Typ-Grundsatz Software/R-Paket nach `PROJEKTIERUNG.md` und Preset `r-paket`. Sieben Gates aus dem Preset, dazu ein projektspezifisches Betreiber-Gate für den Mutationslauf über den Statistikkern (Entscheidung 24.10.2026, Frage 3). Jedes Gate trägt mindestens ein Kriterium; jedes Kriterium hat genau einen Prüfweg (Tabelle in Abschnitt 3).

## 1. Gewählte Gates

| Gate | Datei | Begründung | Prüfweg | Trägt |
| --- | --- | --- | --- | --- |
| deps | `10-deps.sh` (`DEPS_CMD='Rscript orchestrator/lib/r-deps.R'`) | Depends, Imports und Suggests aus `DESCRIPTION` müssen installiert sein, auch die Validierungssuite (VCA, irr, …); im Codex-Sandbox-Modus hat der Builder kein Netz, also installiert das Gate vorab | Exit 1 bei unerfüllter Anforderung, Versionen im Log | K-M0-1 (und Voraussetzung aller Tests) |
| lint | `20-lint.sh` (`LINT_CMD='bash orchestrator/lib/r-check.sh'`) | `R CMD build` + `R CMD check --as-cran --no-manual` außerhalb des Repos; ERROR oder WARNING ist `fail`; baut die Vignetten (validation, llm-stability, clinvar-raters) | Exit 1 bei ERROR/WARNING | K-M0-3, K-M1a-7, K-M1b-7, K-M1c-5, K-M1d-2, K-M1d-4, K-M1d-5 (Bauanteil) |
| tests | `30-tests.sh` (`TEST_CMD='Rscript orchestrator/lib/r-tests.R tests/testthat tests/acceptance tests/simulation tests/e2e tests/fuzz'`) | ein testthat-Lauf über alle Rollenordner plus `tests/simulation/` (Klasse A), Paket aus den Quellen geladen; `r-tests.R` setzt `NOT_CRAN=true`, damit auch Tests mit `skip_on_cran()` im Gate laufen (BL-56, ADR-011); jeder Abnahmetest trägt eine Kriteriums-ID | Exit 1 bei Fehlschlag oder Fehler; leere Ordner übersprungen | K-M0-2, K-M0-4, K-M0-5, K-M0-7 und alle Kriterien mit Prüfweg Test in 02–04 |
| trace | `70-trace.sh` (ohne `TRACE_CMD`) | `CRITERIA.json` muss jede Manifest-ID mit wörtlichem Spec-Zitat und Quelldatei führen, jede ID muss unter `tests/acceptance/` referenziert sein, jede dort gefundene ID bekannt sein | Exit 1 bei Waisen oder falschem Zitat | K-M0-6; Traceability aller Meilensteine (SPEC-KONTRAKT §3) |
| territory | `82-territory.sh` | der letzte Territoriums-Audit muss zu Runde und Basis passen; schützt `tests/acceptance/`, `reference/anchors/`, `orchestrator/**` vor dem Builder | Exit 1 bei Verstoß | K-M0-6; Gewaltenteilung aller Meilensteine |
| mutgate | `86-mutgate.sh` (`MUT_CMD='Rscript orchestrator/lib/r-mutation.R'`) | Mutation-Score der seit `plan/<MS>` geänderten Dateien im Scope; Scope in M0, M2 und M1a–M1d `R/fit.R` und `R/grr.R`, ab M3a alle `R/*.R`; Schwelle 80 % (`ANK-32`), Floor 80, Ratchet-Toleranz 2. Je Mutant laufen die Ordner aus `MUT_TEST_DIRS` ohne die M2-Abnahmetests und ohne `test-m0-testthat-count` (`MUT_TEST_EXCLUDE='^(m2-[0-9]\|m0-testthat-count$)'`) in einem eigenen R-Prozess mit Zeitlimit max(`MUT_TEST_TIMEOUT`, ⌈`MUT_TEST_TIMEOUT_FACTOR` × Vorlauf⌉), Faktor 5; ein Mutant darüber zählt als `Timeout`, also entdeckt. Vor dem ersten Mutanten läuft der Testsatz einmal unmutiert, auch ohne Zeitlimit; scheitern darin Tests, endet das Gate ohne Mutantenlauf und ohne Flake-Rerun mit `fail` und nennt Anzahl und Namen der Tests. Liegt der erste Score unter der Schwelle, läuft genau ein Flake-Rerun, aber nur bei höchstens `MUT_FLAKE_MARGIN` Punkten Abstand (5); weiter darunter endet das Gate sofort mit `fail` und dem Hinweis, dass keine Wiederholung lief. Seit 29.10.2026, ADR-019 mit erstem und drittem Nachtrag; gilt ebenso für mutfull. Seit Template 1.2.1 endet der Testlauf eines Mutanten vor der nächsten Testdatei, sobald ein Test fehlgeschlagen ist; der Vorlauf läuft weiter über alle Tests (`MUT_FAIL_FAST=1`, ADR-068) | Exit 1 unter Schwelle oder bei rotem unmutiertem Vorlauf; `pass` ohne geänderten Scope | K-M0-6 (leer), Prüfstandard Nr. 7 in M1a–M3d |
| golden-adr | `87-golden-adr.sh` (`GOLDEN_PATH_REGEX='^inst/extdata/'`) | Änderungen an eingefrorenen Daten (`inst/extdata/`) oder Ankern (`reference/anchors/`) verlangen ein ADR im selben Meilenstein | Exit 1 ohne ADR | K-M0-6; K-M1d-1, K-M1d-3, K-M2-1 (Datenänderungen), Ankerpflege 01 §6 |
| mutfull (projektspezifisch) | `88-mutfull.sh` (Betreiber, Abschnitt 4) | mutgate mutiert nur Diff-Dateien; der Prüfstandard verlangt einen Lauf über beide Kerndateien unabhängig vom Diff; nur in M1c fällig | Exit 1 unter `MUT_SCORE_MIN`; `pass (nicht fällig)` in anderen Meilensteinen | K-M1c-6 |

Nicht gewählt: smoke, graph, api, bench, e2e, shots, research, Text- und Datengates. Begründung: kein Server, keine Performance-Kriterien, kein sichtbarer Output; die API-Stabilität prüft der Snapshot-Abnahmetest (K-M0-7) statt eines api-Gates; QA schreibt e2e/fuzz-Tests, die das tests-Gate mitführt.

## 2. Konfiguration (`orchestrator/config.env`)

Preset-Block unverändert übernommen, Projektwerte darunter:

```sh
# Preset r-paket (geprüft 23.10.2026)
BUILDER_EXTRA_PATHS_REGEX='^(R/|man/|tests/testthat/|vignettes/|inst/|data/|data-raw/|DESCRIPTION$|NAMESPACE$|NEWS\.md$|\.Rbuildignore$)'
REVIEWER_EXTRA_PATHS_REGEX='^tests/simulation/'
QA_EXTRA_PATHS_REGEX=
REBUILD_PATHS='R tests/testthat'
DEPS_CMD='Rscript orchestrator/lib/r-deps.R'
TEST_CMD='Rscript orchestrator/lib/r-tests.R tests/testthat tests/acceptance tests/simulation tests/e2e tests/fuzz'
LINT_CMD='bash orchestrator/lib/r-check.sh'
MUT_CMD='Rscript orchestrator/lib/r-mutation.R'
MUT_REPORT=reports/mutation/mutation.json
GATE_ERROR_CODES='2 126 127'

# Projekt llmsa (Intake Abschnitt 5 und 8, Entscheidungen 24.10.2026)
PROJECT_SLUG=llmsa
AUTONOMY_LEVEL=0            # Vorgabe; höchstens 1 nach eigener Entscheidung. Kein Eingriff zwischen Phasen nötig: Klasse-B-Vollläufe liegen zwischen den Meilensteinen (01 §8)
MAX_ROUNDS_PLAN=2
MAX_ROUNDS_REWORK=5
REBUILD_ROUND=4
ARBITER_EXTRA_ROUNDS=2
PHASE_TIMEOUT=28800        # seit M2 (27.10.2026); bis Template 1.2.0 zählt ein Timeout als Transportfehler (BL-70)
WATCHDOG_STALE_SECONDS=4200
QA_ENABLED=0                # M0; ab M2: 1
QA_REQUIRED_FROM=M2
NOTIFY_ENABLED=1
NOTIFY_URL=https://ntfy.sh/<langer Zufalls-Topic>   # Topic wie ein Geheimnis behandeln
NOTIFY_TOPIC=llmsa
PUSH_REMOTE=0               # der Betreiber pusht nach jedem done/<MS>

# Mutationstests
MUT_SCOPE_REGEX='^R/(fit|grr)\.R$'   # M0, M2, M1a–M1d; ab M3a: '^R/.*\.R$' und orchestrator/state/mut-baseline zurücksetzen
MUT_SCORE_MIN=80
MUT_SCORE_FLOOR=80
MUT_RATCHET_TOL=2
# Flake-Rerun (Betreiber, 29.10.2026; ADR-019, dritter Nachtrag): Liegt der erste Score unter der verlangten
# Schwelle, wiederholen mutgate und mutfull den Lauf genau einmal, aber nur bei höchstens MUT_FLAKE_MARGIN
# Punkten Abstand; weiter darunter melden sie sofort fail mit Score, Schwelle und dem Hinweis, dass keine
# Wiederholung lief. Begründung: Die Wiederholung fängt Schwankungen von ein bis zwei Punkten ab.
# M1a Runde 1: beide Durchgänge 60,26 bei Schwelle 80 (19,74 Punkte darunter); die Wiederholung kostete
# rund 3 h 16 min (Vorlauf 88,1 s, muttest 11701,83 s) und änderte nichts. Leer = 5; 0 schaltet sie ab,
# 100 stellt das alte Verhalten her.
MUT_FLAKE_MARGIN=5
MUT_WORKERS=14
MUT_TEST_DIRS='tests/testthat tests/acceptance tests/e2e tests/fuzz'   # ohne tests/simulation
# Testauswahl und Zeitlimit je Mutant (Betreiber, 29.10.2026; E12 aus PLAN-REVIEW M1a Runde 2; ADR-019
# mit Nachtrag vom 29.10.2026).
# Entscheidung: Die sieben M2-Abnahmetests tests/acceptance/test-m2-1 bis -7 und test-m0-testthat-count.R
# laufen im Mutationslauf nicht mit; test-m2-qa-e2e.R und test-m2-qa-fuzz.R bleiben. Begründung: Weniger
# Tests senken den Score höchstens; ein Bestehen gilt damit auch für den vollen Testsatz.
# test-m0-testthat-count lässt tests/testthat ein zweites Mal laufen und zählt nur.
# Messung 29.10.2026 (unmutiert, Stand 485c960, Paketkopie wie r-mutation.R, test_dir je Ordner):
# voller Satz 1036,6 s, davon test-m2-1 bis -7 918,7 s (test-m2-3 allein 497,7 s); ohne sie 116,9 s,
# darin test-m0-testthat-count.R 46,4 s (setup-m2.R 0,01 s, die M2-QA-Tests rund 3 s). Ohne beides
# 116,9 s − 46,4 s = 70,5 s (gerechnet, nicht neu gemessen).
# MUT_TEST_TIMEOUT = ⌈5 × 70,5 s⌉ = 353; ein Mutant darüber zählt als Timeout (entdeckt).
# r-mutation.R misst vor jedem Lauf unmutiert nach; die Grenze ist max(MUT_TEST_TIMEOUT,
# ⌈MUT_TEST_TIMEOUT_FACTOR × Vorlauf⌉). Faktor 5 statt 3: Ein Timeout zählt als entdeckt, und unter Last
# braucht ein Mutant das 1,8-Fache des Einzellaufs; bei Faktor 3 bliebe nur das 1,7-Fache als Reserve.
# Scheitern schon im Vorlauf Tests, bricht r-mutation.R vor dem ersten Mutanten ab; mutgate und mutfull
# melden fail mit Anzahl und Namen der Tests, ohne Flake-Rerun. Der Vorlauf läuft immer; ein leeres
# MUT_TEST_TIMEOUT hebt nur das Zeitlimit auf.
# Probelauf R/grr.R (211 Mutanten, 14 Worker, noch mit '^m2-[0-9]' und Faktor 3): je Mutant Median 224 s,
# Maximum 260 s, kein Timeout, 58 min gesamt; Hochrechnung R/fit.R und R/grr.R (451 Mutanten vor M1a)
# rund 2 h je Lauf.
# Wirkung auf mutfull (M1c): 88-mutfull nutzt denselben Adapter mit dieser Datei; Auswahl, Grenze und
# Vorlauf gelten dort ebenso. Der Score über R/fit.R und R/grr.R ist höchstens niedriger als mit allen
# Testdateien; ein Bestehen von K-M1c-6 gilt auch für den vollen Testsatz.
MUT_TEST_EXCLUDE='^(m2-[0-9]|m0-testthat-count$)'
MUT_TEST_TIMEOUT=353
MUT_TEST_TIMEOUT_FACTOR=5
MUTFULL_MILESTONES='M1c'
MUTFULL_FILES='R/fit.R,R/grr.R'

# Golden-Daten
GOLDEN_PATH_REGEX='^inst/extdata/'
```

Rollenkommandos nach `config.env.example` (Block „drei Anbieter“): Builder `codex exec -m gpt-6-astra -c model_reasoning_effort=max --sandbox workspace-write`, Reviewer und Schiedsrichter `claude -p --model claude-opus-5-5 --effort max --permission-mode acceptEdits --allowedTools "Bash(Rscript:*)"`, QA `gemini -m gemini-4-argon --approval-mode auto_edit --policy orchestrator/policies/qa-gemini.toml` (Ersatz Weg C: Kimi K3 über Qwen Code). `BUILDER_MODEL`, `REVIEWER_MODEL`, `QA_MODEL` sind nur Bezeichnungen.

Wechsel je Phase (Betreiber-Commits zwischen Meilensteinen):

| Zeitpunkt | Änderung |
| --- | --- |
| vor M2 (zweiter Meilenstein, direkt nach M0) | `QA_ENABLED=1`; Validierungsplan Anhang A freigegeben; API-Aufzeichnungen unter `tests/fixtures/api/` (BL-26); Zugänge und Ausgabelimits angelegt; `--store`-Pfad außerhalb des Repos |
| vor M1a | Formelsammlung gegen Quellen geprüft (erledigt 24.10.) |
| M1a bis M1d, je Meilenstein | Start mit `AUTONOMY_LEVEL=0`: Halt nach der Acceptance; der Betreiber prüft `CRITERIA.json` und die Abnahmetests gegen Formelsammlung und Anker; danach `AUTONOMY_LEVEL=1` bis DONE; vor dem nächsten Meilenstein wieder 0 (ADR-011, Nachtrag 28.10.2026) |
| nach M1b | Vollläufe `ordinal_recovery`, `binary_recovery`, `two_level` mit den Builder-Skripten rechnen und `*_results.csv`, `*_replicates.csv`, `*_session.txt` committen (01 §8) |
| nach M1c, vor M1d | Volllauf `boot_coverage` rechnen (Nachtlauf, BL-12) und committen; erst dann M1d starten |
| vor M3a | `MUT_SCOPE_REGEX='^R/.*\.R$'`; `orchestrator/state/mut-baseline` entfernen oder zurücksetzen (BL-24) |
| nach M1d | `AUTONOMY_LEVEL` höchstens 1, wenn gewünscht |
| vor M4p | Die acht Volllauf-Dateien unter `inst/validation/sim/` in `.Rbuildignore` (BL-114), danach lint und tests von Hand; `MUT_REUSE_PATHS` ergänzt; Spec, Manifest, Projektblock, ANKER-TODO und ADR-061 eingebaut |
| nach M4p, vor M4q | Prüfung auf drei Betriebssystemen grün (BL-138) |
| nach M4r | Harness auf Template 1.2.1 (ADR-068): `MUT_FAIL_FAST=1`, der Testlauf je Mutant endet nach der ersten Testdatei mit Fehlschlag; der nächste Mutationslauf rechnet neu, ohne Übernahme |

## 3. Zuordnung Kriterium → Prüfweg (beidseitig)

| Prüfweg | Kriterien |
| --- | --- |
| Gate deps | K-M0-1 |
| Gate lint | K-M0-3; Bauanteil von K-M1a-7, K-M1b-7, K-M1c-5, K-M1d-2, K-M1d-4, K-M1d-5; Bauanteil von K-M4p-1 (Beispiele in `?parsers`) und K-M4p-7 (Vignette `llmsa.Rmd`); ab M4q zwei Läufe, der zweite ohne Suggests (ADR-063 Nr. 6) |
| Gate tests (Abnahmetests, Klasse-A-Simulationen, Kurzläufe der Klasse B) | K-M0-2, K-M0-4, K-M0-5, K-M0-7; K-M1a-1 bis K-M1a-7; K-M1b-1 bis K-M1b-7; K-M1c-1 bis K-M1c-5, K-M1c-7, K-M1c-8; K-M1d-1 bis K-M1d-8; K-M2-1 bis K-M2-7; K-M3a-1 bis K-M3a-7; K-M3b-1 bis K-M3b-6; K-M3c-1 bis K-M3c-6; K-M3d-1 bis K-M3d-6; K-M4p-1 bis K-M4p-7; K-M4q-1 bis K-M4q-7; K-M4r-1 bis K-M4r-5; K-M4a-1 bis K-M4a-7; K-M4b-1 bis K-M4b-5; K-M4c-1 bis K-M4c-7; K-M4j-1 bis K-M4j-7; K-M6a-1 bis K-M6a-7; K-M4d-1 bis K-M4d-7; K-M5a-1 bis K-M5a-7; K-M4k-1 bis K-M4k-6; K-M4e-1 bis K-M4e-7 |
| Gate trace, territory, golden-adr, mutgate | K-M0-6 (Aggregat); Querschnitt aller Meilensteine |
| Gate mutfull | K-M1c-6 |
| Judge | keines; alle Kriterien sind maschinell entscheidbar |

Gate-Kriterien erhalten im Abnahmetest einen ID-Verweis (`skip("K-M0-3: decided by the lint gate")`), damit der Trace-Fallback die Zuordnung sieht.

## 4. Betreiber-Gate `orchestrator/gates.d/88-mutfull.sh`

Seit ADR-041 übernimmt das Gate den Bericht von `86-mutgate`, wenn dieses in derselben Gate-Runde auf demselben Commit mit derselben Konfiguration genau die Dateien aus `MUTFULL_FILES` mutiert hat; sonst rechnet es selbst, ein Flake-Rerun immer. Der Code unten zeigt den Stand vor ADR-041.

```bash
#!/usr/bin/env bash
# Projektgate llmsa: Mutationslauf über feste Kerndateien, unabhängig vom Diff.
# Fällig nur in MUTFULL_MILESTONES (Vorgabe M1c); sonst pass. Zählung wie 86-mutgate
# (Killed und Timeout erkannt, RuntimeError nicht gezählt, Äquivalenz nur nach Reviewer-Approval;
# roter unmutierter Vorlauf fail ohne Flake-Rerun; Flake-Rerun nur bis MUT_FLAKE_MARGIN Punkte unter
# MUT_SCORE_MIN).
set -euo pipefail
source "$ORCH/gates.d/_lib.sh"
gate_load_config

MUTFULL_MILESTONES="${MUTFULL_MILESTONES:-M1c}"
MUTFULL_FILES="${MUTFULL_FILES:-R/fit.R,R/grr.R}"
MUT_REPORT="${MUT_REPORT:-reports/mutation/mutation.json}"
# Rote Tests des unmutierten Vorlaufs; MUT_CMD schreibt sie neben MUT_REPORT und endet mit rc=3.
MUT_UNMUTATED="$(dirname "$MUT_REPORT")/unmutated.json"
MUT_SCORE_MIN="${MUT_SCORE_MIN:-80}"
# Höchster Abstand des ersten Scores zur Schwelle, bei dem noch genau ein Flake-Rerun läuft.
MUT_FLAKE_MARGIN="${MUT_FLAKE_MARGIN:-5}"
APPROVED="$ORCH/handoff/$MILESTONE/MUT-EQUIV-APPROVED.json"

case " $MUTFULL_MILESTONES " in
  *" $MILESTONE "*) ;;
  *) echo "mutfull: pass (nicht fällig in $MILESTONE)"; exit 0 ;;
esac
[ -n "${MUT_CMD:-}" ] || { echo "mutfull: MUT_CMD ist leer" >&2; exit 2; }
[[ "$MUT_FLAKE_MARGIN" =~ ^[0-9]+([.][0-9]+)?$ ]] \
  || { echo "mutfull: MUT_FLAKE_MARGIN muss eine Zahl ab 0 sein: $MUT_FLAKE_MARGIN" >&2; exit 2; }
IFS=',' read -r -a files <<<"$MUTFULL_FILES"
for f in "${files[@]}"; do
  [ -f "$REPO_ROOT/$f" ] || { echo "mutfull: Datei fehlt: $f" >&2; exit 2; }
done

score_from_report() {
  local approved_json='[]'
  [ ! -f "$APPROVED" ] || approved_json="$(jq -c '.approved // []' "$APPROVED" 2>/dev/null || echo '[]')"
  jq -r --argjson approved "$approved_json" '
    [ .files | to_entries[] as $file
      | $file.value.mutants[]
      | . + {sourceFile:$file.key} ] as $mutants
    | ([ $mutants[] | select(.status=="Killed" or .status=="Timeout") ] | length) as $detected
    | ([ $mutants[] | select(.status=="Survived" or .status=="NoCoverage") ]) as $survivors
    | ([ $survivors[] | select(. as $m | any($approved[]; . as $a
        | ($m.sourceFile | endswith($a.file))
        and ($m.mutatorName == $a.mutator)
        and ($m.location.start.line == $a.line))) ] | length) as $equivalent
    | (($survivors|length)-$equivalent) as $undetected
    | if ($detected+$undetected)==0 then 100
      else 100*$detected/($detected+$undetected) end
    | (. * 100 | round) / 100
  ' "$REPO_ROOT/$MUT_REPORT"
}

red_tests_from_report() {
  jq -er '
    if (.tests | length) > 0 then
      "\(.tests | length) Tests: " + ([ .tests[] | "\(.file): \(.test) [\(.status)]" ] | join(" | "))
    else empty end
  ' "$REPO_ROOT/$MUT_UNMUTATED"
}

run_mutation() {
  rm -f "$REPO_ROOT/$MUT_REPORT" "$REPO_ROOT/$MUT_UNMUTATED"
  export MUT_FILES="$MUTFULL_FILES"
  set +e
  bash -c "$MUT_CMD"
  MUT_RC=$?
  set -e
  # Über einem roten Vorlauf zählte jeder Mutant als entdeckt; deshalb fail und kein Flake-Rerun.
  if [ "$MUT_RC" = 3 ]; then
    if RED="$(red_tests_from_report 2>/dev/null)"; then
      echo "mutfull: fail (unmutierter Vorlauf rot, kein Mutant gelaufen; $RED)"
      return 1
    fi
    echo "mutfull: Vorlauf rot gemeldet (rc=3), aber $MUT_UNMUTATED fehlt oder nennt keinen Test" >&2
    return 2
  fi
  if [ ! -f "$REPO_ROOT/$MUT_REPORT" ]; then
    echo "mutfull: Werkzeug starb vor der Mutation (rc=$MUT_RC, Report fehlt: $MUT_REPORT)" >&2
    return 2
  fi
  SCORE="$(score_from_report 2>/dev/null)" || {
    echo "mutfull: Report ist nicht im erwarteten Stryker-Format" >&2
    return 2
  }
  # Jede verlangte Datei muss im Bericht mit mindestens einem Mutanten erscheinen.
  for f in "${files[@]}"; do
    n="$(jq -r --arg f "$f" '[.files | to_entries[] | select(.key | endswith($f)) | .value.mutants[]] | length' "$REPO_ROOT/$MUT_REPORT")"
    [ "${n:-0}" -gt 0 ] || { echo "mutfull: keine Mutanten für $f im Bericht" >&2; return 2; }
  done
  return 0
}

run_mutation || exit $?
FIRST_SCORE="$SCORE"
if ! awk -v score="$SCORE" -v required="$MUT_SCORE_MIN" 'BEGIN {exit !(score>=required)}'; then
  GAP="$(awk -v score="$SCORE" -v required="$MUT_SCORE_MIN" 'BEGIN {printf "%.2f",required-score}')"
  # Der Rerun fängt Schwankungen von ein bis zwei Punkten ab; weiter unter der Schwelle kostet er
  # einen vollen Durchgang und kann das Ergebnis nicht drehen.
  if ! awk -v gap="$GAP" -v margin="$MUT_FLAKE_MARGIN" 'BEGIN {exit !(gap<=margin)}'; then
    echo "mutfull: fail (score=$SCORE required=$MUT_SCORE_MIN files=$MUTFULL_FILES; $GAP Punkte unter der Schwelle, mehr als MUT_FLAKE_MARGIN=$MUT_FLAKE_MARGIN, ohne Flake-Rerun)"
    exit 1
  fi
  echo "mutfull: $SCORE < $MUT_SCORE_MIN ($GAP Punkte darunter, höchstens MUT_FLAKE_MARGIN=$MUT_FLAKE_MARGIN); genau ein Flake-Rerun"
  run_mutation || exit $?
  SCORE="$(awk -v a="$FIRST_SCORE" -v b="$SCORE" 'BEGIN {printf "%.2f",(a>b)?a:b}')"
fi
if ! awk -v score="$SCORE" -v required="$MUT_SCORE_MIN" 'BEGIN {exit !(score>=required)}'; then
  echo "mutfull: fail (score=$SCORE required=$MUT_SCORE_MIN files=$MUTFULL_FILES)"
  exit 1
fi
cp "$REPO_ROOT/$MUT_REPORT" "$ORCH/state/$MILESTONE/mutfull-report.json" 2>/dev/null || true
echo "mutfull: pass (score=$SCORE required=$MUT_SCORE_MIN files=$MUTFULL_FILES)"
```

Hinweise: Das Gate läuft nach `86-mutgate` (Nummer 88) und benutzt denselben Adapter `orchestrator/lib/r-mutation.R` mit `MUT_WORKERS=14`; jeder Mutant führt die Testordner aus `MUT_TEST_DIRS` aus, deshalb bleibt `tests/simulation/` dort draußen. Es führt keine Baseline und keinen Ratchet, weil es genau einmal fällig ist. Der Bericht wird nach `orchestrator/state/M1c/mutfull-report.json` kopiert, damit der Reviewer ihn im Handoff zitieren kann. Betreiber-Territorium wie alle Gates; `git add --chmod=+x`.

## 5. Aktivierung (Schritt 5 der Startanleitung)

```bash
for gate in 10-deps 20-lint 30-tests 70-trace 82-territory 86-mutgate 87-golden-adr; do
  cp "orchestrator/gates.d/$gate.sh.example" "orchestrator/gates.d/$gate.sh"
  chmod +x "orchestrator/gates.d/$gate.sh"
  git add --chmod=+x "orchestrator/gates.d/$gate.sh"
done
# 88-mutfull.sh aus Abschnitt 4 anlegen, dann:
chmod +x orchestrator/gates.d/88-mutfull.sh && git add --chmod=+x orchestrator/gates.d/88-mutfull.sh
git ls-files -s orchestrator/gates.d/[0-9][0-9]-*.sh   # jede Zeile beginnt mit 100755
mkdir -p tests/acceptance tests/simulation tests/e2e tests/fuzz tests/fixtures && touch tests/simulation/.gitkeep tests/fixtures/.gitkeep
printf '%s\n' '^tests/simulation$' '^tests/fixtures$' >> .Rbuildignore
```

`orchestrator/artifact-paths.allowlist` um die Preset-Zeilen für `*.Rcheck/`, `<paket>_<version>.tar.gz`, `doc/`, `Meta/`, `pkgdown-site/` ergänzen; `reports/` ist schon enthalten.

## 6. Nachtrag M4p (03.12.2026)

Kein neues Gate. M4p läuft mit den sieben Gates des Presets `r-paket`; `mutfull` ist nicht fällig (`MUTFULL_MILESTONES='M1c'`).

### 6.1 Gates in M4p

| Gate | Was es in M4p entscheidet | Trägt |
| --- | --- | --- |
| deps | keine neue Abhängigkeit; `DESCRIPTION` bleibt in Imports und Suggests unverändert | K-M0-1 (Querschnitt) |
| lint | `R CMD build` und `R CMD check --as-cran --no-manual` auf dem Tarball; baut die Beispiele von `?parsers` und die Vignette `llmsa.Rmd` mit den neuen Aufrufformen; die acht Volllauf-Dateien fehlen im Tarball (Betreiber-Commit vor dem Start) | Bauanteil von K-M4p-1 und K-M4p-7 |
| tests | Abnahmetests `tests/acceptance/test-m4p-*.R`, Unit-Tests, QA-Tests; keine Simulation | K-M4p-1 bis K-M4p-7 |
| trace | jedes Kriterium aus `CRITERIA.json` steht mit seinem Zitat wörtlich in `docs/05-ausbau-stufe1-2.md` und mit seiner ID in einem Abnahmetest; jede ID aus dem Manifest steht in `CRITERIA.json` | Querschnitt |
| territory | Builder ändert keine Abnahmetests, Anker oder Harness-Dateien | Querschnitt |
| mutgate | Dateimenge `R/parse.R`, `R/design.R`, `R/utils.R`, `R/grr.R`, `R/spc.R`, `R/report.R`; für diese Menge gibt es keine Baseline, es gilt `MUT_SCORE_MIN` | Querschnitt |
| golden-adr | ANK-02 (Vorgabe von `output_file`) und ANK-95 (neu) ändern `reference/anchors/`; das Gate verlangt ein ADR im Diff des Meilensteins. ADR-061 liegt davor, der Reviewer legt sein ADR mit den Ankern an | K-M0-7 (Querschnitt) |

Neue Abnahmetests laufen im Mutationslauf mit (`MUT_TEST_EXCLUDE` nimmt nur ältere Dateien aus). Sie müssen kurz bleiben; jeder Test verlängert jeden der rund tausend Mutantenläufe.

### 6.2 Konfiguration (`orchestrator/config.env`), Betreiber vor dem Start

- `MUT_REUSE_PATHS`: `docs/05-ausbau-stufe1-2.md` hinter `docs/04-weitere-bausteine.md` ergänzen. Die Datei ist nicht versioniert; die Änderung ist lokal und kein Commit.
- `BUILDER_EXTRA_PATHS_REGEX`, `REVIEWER_EXTRA_PATHS_REGEX`, `MUT_SCOPE_REGEX`, `MUT_SCORE_MIN`, `QA_REQUIRED_FROM`: unverändert. `QA_REQUIRED_FROM=M2` schließt M4p ein, weil M4p im Manifest hinter M2 steht.

## 7. Nachtrag M4q (08.12.2026)

Kein neues Gate. Das Gate lint prüft ab M4q zweimal (ADR-063 Nr. 6); `mutfull` ist nicht fällig (`MUTFULL_MILESTONES='M1c'`).

### 7.1 Gates in M4q

| Gate | Was es in M4q entscheidet | Trägt |
| --- | --- | --- |
| deps | keine neue Abhängigkeit; `DESCRIPTION` bleibt in Imports und Suggests unverändert | K-M0-1 (Querschnitt) |
| lint | zwei Läufe von `orchestrator/lib/r-check.sh`: wie bisher und mit `_R_CHECK_DEPENDS_ONLY_=true` und `_R_CHECK_FORCE_SUGGESTS_=false` (Prüfung ohne Suggests, BL-156); baut die Vignetten `validation.Rmd` und `llmsa.Rmd` und die neu erzeugte Hilfeseite `llmsa-package.Rd`. Messung am 08.12.2026 auf `b7d4bdf`: der zweite Lauf brauchte 168 s, Status 1 NOTE (Versionsnummer) | K-M0-3 (Querschnitt) |
| tests | Abnahmetests `tests/acceptance/test-m4q-*.R`, darunter die Tests zu K-M4q-6 und K-M4q-7 mit Bau des Pakets (Name endet auf `-build`), Unit-Tests, QA-Tests; keine Simulation | K-M4q-1 bis K-M4q-7 |
| trace | wie in M4p: Zitat aus `CRITERIA.json` in `docs/05-ausbau-stufe1-2.md`, ID in einem Abnahmetest, jede ID aus dem Manifest in `CRITERIA.json` | Querschnitt |
| territory | Pfadregeln wie bisher; die zwei Ergebnisdateien nach docs/05 §M4q Nr. 6 liegen unter `inst/validation/**` (Builder). Dass die Volllauf-Dateien unverändert bleiben, prüft das Code-Review | Querschnitt |
| mutgate | Dateimenge `R/design.R`, `R/utils.R`, `R/plan.R`; für diese Menge gibt es keine Baseline, es gilt `MUT_SCORE_MIN`. In den letzten Läufen hatten die drei Dateien 489 Mutanten bei einem Score von 94,7. Die `-build`-Tests laufen im Mutationslauf nicht mit | Querschnitt |
| golden-adr | ANK-96 (neu) ändert `reference/anchors/`; das Gate verlangt ein ADR im Diff des Meilensteins. ADR-063 liegt davor; der Reviewer legt sein ADR mit dem Anker an, wie ADR-062 in M4p | K-M0-7 (Querschnitt) |

Neue Abnahmetests ohne Bau laufen im Mutationslauf mit und müssen kurz bleiben; jeder Test verlängert jeden Mutantenlauf.

### 7.2 Konfiguration (`orchestrator/config.env`), Betreiber vor dem Start

- `LINT_CMD` (letzte Zuweisung): `'bash orchestrator/lib/r-check.sh && _R_CHECK_DEPENDS_ONLY_=true _R_CHECK_FORCE_SUGGESTS_=false bash orchestrator/lib/r-check.sh'`.
- `MUT_TEST_EXCLUDE` (letzte Zuweisung): in der Gruppe am Ende `|m4q-[0-9]+-[a-z0-9-]+-build$` ergänzen.
- `AUTONOMY_LEVEL` (letzte Zuweisung): 0, für den Halt nach der ACCEPTANCE-Phase.
- Unverändert: `MUT_REUSE_PATHS`, `MUT_SCOPE_REGEX`, `MUT_SCORE_MIN`, `QA_REQUIRED_FROM`, `PUSH_REMOTE=0`.

Die Datei ist nicht versioniert; die Änderungen sind lokal und kein Commit. Der Stand, mit dem M4p lief, ist außerhalb des Repos gesichert.

## 8. Nachtrag M4r (10.12.2026)

Kein neues Gate und keine geänderte Gate-Konfiguration. `mutfull` ist nicht fällig (`MUTFULL_MILESTONES='M1c'`).

### 8.1 Gates in M4r

| Gate | Was es in M4r entscheidet | Trägt |
| --- | --- | --- |
| deps | keine neue Abhängigkeit; `DESCRIPTION` bleibt unverändert | K-M0-1 (Querschnitt) |
| lint | zwei Läufe wie seit M4q; baut die Vignette `validation.Rmd` mit dem geänderten Absatz zur Delta-Methode und die neu erzeugten Hilfeseiten `msa_agreement.Rd` und `msa_bias.Rd`. Im Gate von M4q am 09.12.2026 brauchte der erste Lauf 33 s für die Beispiele, 112 s für die Tests und 51 s für die Vignetten, Status 1 NOTE (Versionsnummer) | K-M0-3 (Querschnitt) |
| tests | Abnahmetests `tests/acceptance/test-m4r-*.R`, alle ohne Bau des Pakets und ohne Vignette; Unit-Tests, QA-Tests; keine Simulation | K-M4r-1 bis K-M4r-5 |
| trace | wie in M4p: Zitat aus `CRITERIA.json` in `docs/05-ausbau-stufe1-2.md`, ID in einem Abnahmetest, jede ID aus dem Manifest in `CRITERIA.json` | Querschnitt |
| territory | Pfadregeln wie bisher. Dass sich unter `R/` nur `agreement.R` ändert und in `vignettes/validation.Rmd` nur der Absatz zur Delta-Methode, prüft das Code-Review | Querschnitt |
| mutgate | Dateimenge `R/agreement.R`; für diese Menge gibt es keine Baseline, es gilt `MUT_SCORE_MIN`. Im Gate von M3a hatte die Datei 875 Mutanten bei einem Score von 91,9. Geschätzte Dauer eines Laufs: rund 14 Stunden | Querschnitt |
| golden-adr | ANK-37 (neu) und der Nachtrag zu ANK-96 ändern `reference/anchors/` in der ACCEPTANCE-Phase, also vor `plan/M4r`; das Gate vergleicht ab diesem Tag und ist davon nicht berührt (ADR-064 Nr. 9.4). Der Reviewer legt sein ADR mit den Ankern an. Ändert ein späterer Commit des Meilensteins einen Anker, verlangt das Gate ein ADR im selben Diff | K-M0-7 (Querschnitt) |

Jeder Abnahmetest von M4r läuft im Mutationslauf je Mutant mit und muss kurz bleiben. Der Test zu K-M4r-5 rendert den Bericht; den Bericht ohne `runs` rendern die Abnahmetests von M4q schon (`acc_m4q_report("none")`).

### 8.2 Konfiguration (`orchestrator/config.env`), Betreiber vor dem Start

- `AUTONOMY_LEVEL` (letzte Zuweisung): 0, für den Halt nach der ACCEPTANCE-Phase.
- Unverändert: `LINT_CMD`, `MUT_TEST_EXCLUDE`, `MUT_REUSE_PATHS`, `MUT_SCOPE_REGEX`, `MUT_SCORE_MIN`, `QA_REQUIRED_FROM`, `PUSH_REMOTE=0`.

Die Datei ist nicht versioniert; die Änderung ist lokal und kein Commit.

## 9. Nachtrag Block 1 (12.12.2026)

Kein neues Gate. M4a, M4b, M4c, M4j, M6a, M4d, M5a, M4k und M4e laufen je mit den sieben Gates des Presets `r-paket`; `mutfull` ist nicht fällig (`MUTFULL_MILESTONES='M1c'`). Betreiberentscheidungen: ADR-069. Seit ADR-068 endet der Testlauf eines Mutanten vor der nächsten Testdatei, sobald ein Fehlschlag verbucht ist (`MUT_FAIL_FAST=1`).

### 9.1 Gates in Block 1

| Gate | Was es in Block 1 entscheidet | Trägt |
| --- | --- | --- |
| deps | keine neue Abhängigkeit in allen neun Meilensteinen; `DESCRIPTION` bleibt in Imports und Suggests unverändert (ADR-069 Nr. 21). `python3`, das Modul `jsonschema` und `PropCIs` sind Werkzeuge der Abnahme: Sie stehen in der lokalen `toolchain.json`, nicht in `DESCRIPTION`, und der Orchestrator prüft sie bei jedem Start | K-M0-1 (Querschnitt) |
| lint | zwei Läufe wie seit M4q; baut die Beispiele der neuen Hilfeseiten und die Vignette `llmsa.Rmd` mit ihren neuen Abschnitten. Die Prüfzeit je Meilenstein begrenzt ADR-069 Nr. 6; gemessen wird sie zwischen zwei Meilensteinen am Tarball | K-M0-3 (Querschnitt) |
| tests | Abnahmetests `tests/acceptance/test-m4a-*.R`, `test-m4b-*.R`, `test-m4c-*.R`, `test-m4j-*.R`, `test-m6a-*.R`, `test-m4d-*.R`, `test-m5a-*.R`, `test-m4k-*.R` und `test-m4e-*.R`, Unit-Tests, QA-Tests. Der Abnahmetest zu K-M4d-4 rechnet den Kurzlauf der Studie `critical_cov`; sein Dateiname endet auf `-sim`. Die Abnahmetests zu K-M6a-3, K-M6a-4, K-M6a-5 und K-M4k-5 rufen `python3` auf, der zu K-M5a-2 rechnet mit `PropCIs` gegen; sie schlagen ohne das Werkzeug fehl. Die Abnahmetests zu K-M4a-4, K-M4d-3 und K-M4e-6 lesen lokale Dateien unter `reference/quellen/data/` und schlagen ohne sie fehl. In M4b und M4c ist der Lauf vor der QA-Phase in den QA-Tests rot, die das bisherige Verhalten festschreiben (§M4b Nr. 3.4, §M4c Nr. 1.7); das ist [QA-PENDING], und der Lauf nach der QA-Phase entscheidet | K-M4a-1 bis K-M4a-7; K-M4b-1 bis K-M4b-5; K-M4c-1 bis K-M4c-7; K-M4j-1 bis K-M4j-7; K-M6a-1 bis K-M6a-7; K-M4d-1 bis K-M4d-7; K-M5a-1 bis K-M5a-7; K-M4k-1 bis K-M4k-6; K-M4e-1 bis K-M4e-7 |
| trace | jedes Kriterium aus `CRITERIA.json` steht mit seinem Zitat wörtlich in der Datei, die es als Quelle nennt: `docs/05-ausbau-stufe1-2.md` für M4a, M4b, M4c, M4j, M4d, M4k und M4e, `docs/06-ausbau-stufe3-4.md` für M6a und M5a; dazu die ID in einem Abnahmetest und jede ID aus dem Manifest in `CRITERIA.json`. Das Gate braucht für die zweite Datei keine Einstellung | Querschnitt |
| territory | Pfadregeln wie bisher, dazu `_pkgdown.yml` für den Builder (9.2). Welche Dateien unter `R/` sich je Meilenstein ändern, nennt ADR-069 Nr. 2; das prüft das Code-Review. In M4b und M4c ändern Reviewer und QA bestehende Tests früherer Meilensteine in ihrem eigenen Territorium, der Reviewer in der ACCEPTANCE-Phase, QA in der QA-Phase (ADR-069 Nr. 3, Nr. 11 und Nr. 12) | Querschnitt |
| mutgate | Dateimenge je Meilenstein nach der Tabelle unten. Für keine dieser Mengen gibt es eine Baseline, es gilt `MUT_SCORE_MIN`. Abnahmetests, deren Name auf `-build` oder `-sim` endet, laufen je Mutant nicht mit; alle übrigen laufen mit und bleiben kurz | Querschnitt |
| golden-adr | Anker entstehen in der ACCEPTANCE-Phase, das ADR des Reviewers im Plan-Review, beide vor `plan/<MS>`; das Gate vergleicht ab diesem Tag und ist davon nicht berührt (ADR-064 Nr. 9.4). Im BUILD entstehen Golden-Dateien unter `inst/extdata/` (M4a, M6a) und unter `inst/schema/` (M6a, M4k); das Gate verlangt dafür ein ADR im Diff des Meilensteins, das der Builder anlegt (ADR-069 Nr. 9) | K-M0-7 (Querschnitt) |

Dateimengen des Mutationsgates und Schätzung der Läufe mit `MUT_FAIL_FAST=1` und 14 Workern (bestehende Dateien mit der Zahl ihres letzten Laufs und einem Zuschlag, neue Dateien mit 1,1 Mutanten je geschätzter Zeile; Dauer aus dem Lauf am Stand von M4p mit Template 1.2.1, 1 074 Mutanten in 3 h 59 min 47 s):

| Meilenstein | Dateien unter `R/` | Mutanten, geschätzt | Dauer, geschätzt |
| --- | --- | --- | --- |
| M4a | `failures.R`, `report-sections.R`, `report.R` | 625 | 3,0 h |
| M4b | `parse-sensitivity.R`, `parse-lenient.R`, `parse.R` | 585 | 3,0 h |
| M4c | `diagnostics.R`, `arms.R`, `run.R`, `backends.R`, `report-data.R` | 1 156 | 6,6 h |
| M4j | `seal.R` | 330 | 1,7 h |
| M6a | `jsonl.R` | 420 | 2,3 h |
| M4d | `critical.R`, `resample.R` | 565 | 3,2 h |
| M5a | `bridge.R`, `paired.R` | 920 | 5,3 h |
| M4k | `traceability.R` | 330 | 2,0 h |
| M4e | `repeatability.R` | 400 | 2,5 h |

Zusammen rund 5 300 Mutanten und 30 Stunden; ein Rework mit zweitem Lauf kommt dazu. Die Zahlen sind Schätzungen, kein Kriterium.

### 9.2 Konfiguration (`orchestrator/config.env`), Betreiber vor dem Start von M4a

- `AUTONOMY_LEVEL` (letzte Zuweisung): 0, für den Halt nach der ACCEPTANCE-Phase jedes Meilensteins.
- `MAX_MS_PER_RUN` (letzte Zuweisung): 1. Das Manifest enthält alle neun Einträge; der Orchestrator startet je Aufruf einen.
- `MUT_FAIL_FAST`: 1, wie seit ADR-068.
- `MUT_TEST_EXCLUDE` (letzte Zuweisung): in der Gruppe am Ende `m4q-[0-9]+-[a-z0-9-]+-build$` durch `m[456][a-z]-[0-9]+-[a-z0-9-]+-(build|sim)$` ersetzen. Das Muster trifft im Bestand dieselben zwei Dateien wie bisher.
- `MUT_REUSE_PATHS`: `docs/06-ausbau-stufe3-4.md` hinter `docs/05-ausbau-stufe1-2.md` ergänzen.
- `BUILDER_EXTRA_PATHS_REGEX`: in der Gruppe `|_pkgdown\.yml$` ergänzen. Ein neuer Export ohne Eintrag im Index der Hilfeseiten bricht den Bau der Dokumentationsseite.
- `GOLDEN_PATH_REGEX`: `'^inst/extdata/|^inst/schema/'`. Unter `inst/schema/` entsteht die erste Datei in M6a.
- Unverändert: `LINT_CMD`, `TEST_CMD`, `MUT_TEST_DIRS`, `MUT_STAGE_EXTRA_PATHS`, `MUT_SCOPE_REGEX`, `MUT_SCORE_MIN`, `MUT_TEST_TIMEOUT`, `REVIEWER_EXTRA_PATHS_REGEX`, `QA_REQUIRED_FROM`, `PUSH_REMOTE=0`.

Die Datei ist nicht versioniert; die Änderungen sind lokal und kein Commit. Dasselbe gilt für `toolchain.json`: Vor M6a stehen dort `python3` und das Modul `jsonschema`, vor M5a `PropCIs`, je mit Versionsabfrage und Muster.
