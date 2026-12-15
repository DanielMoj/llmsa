# STATUS — llmsa

Stand: 2026-12-15T13:01:05+01:00 · Fortschritt: **14/22 fertig**

`▓▓▓▓▓▓▓▓▓▓▓▓▓▓▒░░░░░░░`  (▓ fertig · ▒ in Arbeit · ░ offen · ✖ geparkt)

| Paket | Inhalt | Status | Detail |
|---|---|---|---|
| M0 | Gerüst steht: Toolchain, Preset r-paket und alle gewählten Gates laufen grün auf v0.1.0, ohne Änderung an R/ | ✅ | fertig |
| M2 | Pipeline für das Anwendungsbeispiel ACMG/AMP: Itemsatz mit SHA-256, Prompt-Vorlagen, Backends mit festem Routing, Auswertung, Validierungsplan; läuft vor dem Statistikkern, damit die AP1-Erhebung parallel zu M1 beginnt | ✅ | fertig |
| M1a | Statistikkern numerisch nach Prüfstandard: Varianzkomponenten gleich ANOVA, AIAG-Beispiel, Gegenrechnung, NIST StRD, Kennzahlen und Verdikt, Invarianzen | ✅ | fertig |
| M1b | Statistikkern ordinal und binär: Engine-Gleichheit, Recovery- und β²/2-Studien als Skripte mit reproduziertem Kurzlauf, rptR, Randfälle | ✅ | fertig |
| M1c | Bootstrap wie lme4::bootMer, Überdeckungsstudie als Skript mit reproduziertem Kurzlauf, Mutationslauf über R/fit.R und R/grr.R | ✅ | fertig |
| M1d | Vignetten auf echten Daten ohne Modellaufruf (llm-stability, ClinVar-Einreichungen) und Abnahme der Klasse-B-Simulationsergebnisse aus M1b und M1c | ✅ | fertig |
| M3a | Übereinstimmung (Cohen, Fleiss, Krippendorff, Attributkennzahlen), Bias und Linearität nach Prüfstandard | ✅ | fertig |
| M3b | Robustheit: Plackett-Burman-Pläne, Lenth, Half-Normal-Plot, Fehlalarmrate | ✅ | fertig |
| M3c | Systemeignung: Westgard-Regelkarte, Simulator und Fallzahlplanung | ✅ | fertig |
| M3d | Ausführung mit Fortsetzen, Parser, Backends gegen Aufzeichnungen, zahlentreuer Bericht mit SHA-256 | ✅ | fertig |
| M4p | Stille Fehlwerte und Vorgabepfad: Parser mit Übergangsfrist, Platzhalter und Einmal-Ersetzung in msa_design(), Zufallsstrom in msa_boot(), Eingabeprüfung in msa_control_chart(), Ablageort von msa_report() | ✅ | fertig |
| M4q | CRAN-Vorbereitung, Teil 2: benannter Fehler bei fehlenden Feldwerten in msa_design(), plattformunabhängiger prompt_hash, Ränder von msa_plan(), Bericht und Vignette ohne Volllauf-Dateien, Paketgröße | ✅ | fertig |
| M4r | CRAN-Vorbereitung, Teil 3: benannter Fehler bei fehlenden oder mehrfachen Einträgen in levels von msa_agreement(), Achsenabschnitt beim Unterlauf der Steigung, Folge der Bedingungen und Hinweis zu R² in msa_bias(), Abschnitt 2 des Berichts | ✅ | fertig |
| M4a | Ausfallarten: msa_failures() mit elf Codes in fester Vorrangfolge und exakter Grenze auf Itemebene, Abschnitt Non-evaluable responses, Argument sections in msa_report() | ✅ | fertig |
| M4b | Parser-Sensitivität: msa_parse_sensitivity() ohne Modellaufruf, parse_lenient() mit vier schaltbaren Regeln, Vektoreingaben der Parser elementweise | 🔨 | Phase 30-plan-approved · Runde 1 |
| M4c | Laufbedingungen: fünf neue Spalten im Store, Versuchsarme mit msa_arms(), Kennung je Aufruf, msa_run_diagnostics() und Abschnitt Run conditions | ⬜ | offen |
| M4j | Siegel für Testfälle, Pläne und Konfigurationen: msa_seal() und msa_verify_seal() mit kanonischer Form und SHA-256 | ⬜ | offen |
| M6a | Datenaustausch: JSONL-Format llmsa-run-v1 mit Schema, msa_write_jsonl(), msa_read_jsonl(), msa_export_plan() und ein Protokollierer für Python | ⬜ | offen |
| M4d | Kritische Fehler: msa_critical() mit exakten einseitigen Grenzen auf Itemebene, msa_critical_plan(), msa_critical_acmg(), Abschnitt Critical errors, Kurzlauf der Studie critical_cov | ⬜ | offen |
| M5a | Versionsvergleich und Änderungskontrolle: msa_bridge_plan(), msa_bridge() gepaart je Item, Annahmepläne mit msa_bridge_n(), msa_bridge_report() | ⬜ | offen |
| M4k | Rückführbarkeits-Übersicht: msa_traceability() mit neun Angaben und Status, msa_traceability_json() mit Schema, Abschnitt Metrological traceability summary | ⬜ | offen |
| M4e | Modellfreie Wiederholbarkeit: msa_repeatability() mit dem Anteil identischer Zellen und exakter Grenze auf Itemebene, msa_repeatability_compare() für zwei Versuchsarme, Abschnitt Model-free repeatability | ⬜ | offen |

_Automatisch aus `orchestrator/state/` erzeugt; Maschinenvertrag: `orchestrator/state/summary.json`._
