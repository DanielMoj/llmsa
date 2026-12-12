# ADR-068 — Harness auf Template 1.2.1

## Status

Angenommen (Betreiber, 12.12.2026). Betreiber-Commit außerhalb des Harness, ohne Mutationslauf. Ändert keine Datei unter `R/`, `inst/`, `man/`, `tests/` oder `vignettes/`.

## Kontext

- Seit Template 1.2.0 (ADR-059) durchläuft jeder Mutant alle Tests aus `MUT_TEST_DIRS`. Der mutgate-Lauf in M4p r2 brauchte damit für 1074 Mutanten mit 14 Workern 51 637 s (14 h 20 min 37 s).
- Template 1.2.1 (Tag `v1.2.1` auf `e6db780`, Adapter aus `e73b683`, DOI 10.5281/zenodo.25132824) beendet den Testlauf eines Mutanten vor der nächsten Testdatei, sobald testthat einen Test mit Fehlschlag verbucht hat (`MUT_FAIL_FAST`, Vorgabe 1; 0 = alle Tests wie bis 1.2.0). Entschieden wird über die Spalte `failed`, die auch muttest liest, und nur an Dateigrenzen; der unmutierte Vorlauf läuft immer über alle Tests. Die Einstufung bleibt gleich, außer eine ausgelassene Testdatei hätte den Testlauf beendet: Ein Hänger über das Zeitlimit ergibt dann `Killed` statt `Timeout`, ein Absturz `Killed` statt `RuntimeError`. Keine Schnittstellenänderung.
- Belege: zwei Läufe außerhalb des Harness am Stand von M4p (`22b3480`), mit den Einstellungen von M4p und 14 Workern, je Mutant verglichen mit dem Bericht von M4p r2:

  | Lauf | Adapter | Killed | Survived | RuntimeError | Timeout | Score | Dauer |
  |---|---|---|---|---|---|---|---|
  | M4p r2 (Referenz, mutgate) | 1.2.0 | 970 | 57 | 44 | 3 | 94,47 | 51 637 s = 14 h 20 min 37 s |
  | 09.12.2026 | `b2c09fa`, `MUT_FAIL_FAST=1` | 971 | 57 | 44 | 2 | 94,47 | 14 688 s = 4 h 04 min 48 s (28,4 %) |
  | 12.12.2026 | `e73b683`, `MUT_FAIL_FAST=1` | 972 | 57 | 43 | 2 | 94,47 | 14 387 s = 3 h 59 min 47 s (27,9 %) |

  - `b2c09fa` ist ein Entwicklungsstand des Templates mit demselben Abbruch, dazu Testauswahl und Ergebnisspeicher, beide im Lauf aus. 1073 Mutanten sind gleich eingestuft; R/parse.R:148:14 wechselt von `Timeout` zu `Killed`, der beschriebene Hänger nach dem ersten Fehlschlag (mit `MUT_FAIL_FAST=0` am selben Tag wieder `Timeout`).
  - 12.12. mit genau dem Adapter von 1.2.1: 1072 gleich, derselbe Wechsel `Timeout` → `Killed`, dazu R/report.R:146:26 (`&& → ||`) von `RuntimeError` zu `Killed`.
- Befund R/report.R:146:26: Die Ausnahme `RuntimeError` → `Killed` setzt einen schon verbuchten Fehlschlag voraus. Nach dem Kriterium des Betreibers vom 08.12.2026 zählt der Wechsel nur dann als Ausnahme, wenn ein voller Lauf des Mutanten vor dem Fehler einen fehlgeschlagenen Test zeigt. In M4p ist der Mutant `RuntimeError` ohne Fehlschlag. Zwei Einzelläufe am 12.12. mit `MUT_FAIL_FAST=0` und `=1` ergeben beide `RuntimeError`: 782 Tests, kein Fehlschlag, fünf Tests mit Fehler, die Ergebnisse je Test gleich. In zehn Rechnungen dieses Mutanten (M4p, sechs Stufen am 09.12., der Lauf am 12.12. und die zwei Einzelläufe) war er neunmal `RuntimeError` und nur am 12.12. `Killed`. Der Wechsel ist daher ein Befund. Der Abbruch war nicht die Ursache; welcher Test am 12.12. fehlschlug, zeigt der Bericht nicht (je Mutant nur Ort, Mutator, Ersetzung und Status).
- Prüfung ohne Rechnung am Code von muttest 0.3.0 und des Adapters `e73b683`, ob der Abbruch eines Mutanten Rückstände hinterlässt, die den Testlauf eines anderen stören: kein solcher Weg.
  - Die Tests jedes Mutanten laufen in einem eigenen R-Prozess (`callr::r()` mit `cleanup_tree = TRUE`); dessen Prozessbaum endet mit dem Aufruf, auch nach Abbruch oder Zeitlimit.
  - Jeder Mutant hat eine eigene Kopie des Pakets im temporären Ordner seines Workers, die muttest am Ende der Aufgabe löscht.
  - Der Abbruch geschieht nur in diesem Prozess und nur an Dateigrenzen; der Prozess endet regulär. Gegenüber 1.2.0 ändert sich nur, was dieser Prozess tut; Worker und Steuerprozess reichen den Schalter nur weiter.
  - Gemeinsam sind nur die Worker, die selbst nicht testen, die Paketkopie des Adapters, die nur gelesen wird, und der Arbeitsstand, der sich während des Laufs nicht änderte.
  - Der Mutant davor in der Reihenfolge des Plans, R/report.R:94:31 (`&& → ||`), war in M4p, am 09.12. mit und ohne Abbruch und am 12.12. `Killed`; am 12.12. endete sein Testlauf regulär über den Abbruch.

## Entscheidung

1. Aus Template 1.2.1 unverändert übernommen: `orchestrator/lib/r-mutation.R`, `RUNBOOK.md`, `config.env.example` und `projektierung/presets/r-paket/PRESET.md`. llmsa führte sie in der Fassung 1.2.0 (ADR-059); weitere Harness-Dateien ändert 1.2.1 nicht.
2. Unverändert bleiben `orchestrator/gates.d/86-mutgate.sh` (die Vorlage `86-mutgate.sh.example` ist in 1.2.1 gleich; `gate_load_config` exportiert `MUT_FAIL_FAST` mit `set -a` an den Adapter), `88-mutfull.sh`, `_lib.sh` und `orchestrator/lib/r-tests.R`. Nicht übernommen: `README.md`, `CITATION.cff`, `.zenodo.json`, `PROGRESS.md` und `tests/template/` (wie ADR-059 Nr. 3).
3. `orchestrator/config.env` (git-ignoriert) erhält `MUT_FAIL_FAST=1` mit Kommentar; bestehende Werte bleiben. Ohne die Zeile gälte ebenfalls 1; sie macht die Wahl und den Rückweg sichtbar.
4. `docs/gates-auswahl.md`: Die Zeile zu mutgate nennt den Abbruch, die Tabelle der Wechsel je Phase die Umstellung nach M4r.
5. Nicht übernommen: Testauswahl und Ergebnisspeicher aus dem Entwicklungsstand `b2c09fa`. Die Testauswahl ist für Template 1.3.0 vorgesehen; einen Ergebnisspeicher gibt es nach Entscheidung des Betreibers nicht.
6. Abnahme trotz Befund: Weil die Prüfung ohne Rechnung keinen Weg fand, auf dem ein Abbruch einen anderen Mutanten stört, nimmt der Betreiber 1.2.1 trotz des Befunds R/report.R:146:26 ab, als ausdrückliche Entscheidung. Restrisiko: Die Ursache des einen Fehlschlags ist unbekannt. Er wirkte in Richtung `RuntimeError` → `Killed`, also zu „entdeckt“; ein solcher Fehlschlag könnte auch einen überlebenden Mutanten verdecken. Am 12.12. geschah das nicht: `Survived` ist in beiden Läufen 57, der Score in beiden 94,47, auch wenn man den Fall als `RuntimeError` zählt (973/1030 wie in M4p r2).
7. BACKLOG: BL-176 (T) für Template 1.3.0: Der Adapter hält je Mutant den ersten fehlgeschlagenen Test mit seiner Meldung fest, damit sich ein Wechsel wie dieser ohne Einzellauf klären lässt.

## Konsequenzen

- Der nächste Mutationslauf rechnet neu, ohne Übernahme. Der Schlüssel in `orchestrator/state/mut-reuse.json` (`mut_reuse_key()` in `86-mutgate.sh`) hasht alle Dateien unter `MUT_REUSE_PATHS`, darunter `orchestrator/lib` und `orchestrator/config.env`, und jede gesetzte `MUT_*`-Variable außer den Schwellen und Schaltern des Urteils (`compgen -v MUT_`); `MUT_FAIL_FAST` gehört dazu. Neuer Adapter und neue Zeile ändern den Schlüssel; `mut-reuse.json` muss nicht entfernt werden. Der Schlüssel `report.key` für `88-mutfull` enthält HEAD und den Hash von `config.env` und ändert sich ebenso.
- Ein Mutant endet mit der ersten Testdatei, in der seinetwegen ein Test fehlschlägt; überlebende Mutanten und solche, die nur Fehler auslösen, durchlaufen weiter alle Tests. Am Stand von M4p sank die Dauer auf rund 28 %.
- Gegenüber Berichten vor 1.2.1 kann ein Mutant als `Killed` statt `Timeout` erscheinen (Score gleich) und selten als `Killed` statt `RuntimeError` (er zählt dann mit). Wer Berichte vergleicht, fasst `Killed` und `Timeout` als entdeckt zusammen.
- Das Gate-Log nennt den Modus: „r-mutation: Testlauf je Mutant endet nach der ersten Testdatei mit Fehlschlag (MUT_FAIL_FAST=1)“.
- 1.2.1 wirkt ab dem nächsten Meilenstein; M4r ist abgeschlossen.
- Rückweg: `MUT_FAIL_FAST=0` in `config.env` stellt den vollen Testlauf je Mutant wieder her; auch das ändert den Schlüssel, der nächste Lauf rechnet neu.
