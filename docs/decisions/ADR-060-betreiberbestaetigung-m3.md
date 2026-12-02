# ADR-060 — Betreiberbestätigung der ADRs aus M3 und Festlegungen vor dem nächsten Meilenstein

## Status

Angenommen (Betreiber, 02.12.2026). Betreiber-Commit außerhalb des Harness, ohne Mutationslauf. Ändert keine Datei unter `R/`, `inst/`, `man/`, `tests/` oder `vignettes/`.

## Kontext

- ADR-051 bis ADR-055 entstanden in den Läufen von M3b, M3a, M3d und M3c zwischen dem 04.11. und dem 08.11.2026 ohne Betreiberfreigabe: ADR-051 (M3b), ADR-053 (M3d) und ADR-054 (M3c) vom Reviewer in `30-plan-review` Runde 1, ADR-052 (M3a) vom Reviewer in `30-plan-review` Runde 1 und 2, ADR-055 (M3c) vom Builder in `40-build` Runde 1, geprüft vom Reviewer in `50-code-review` Runde 1. ADR-050 ist ein Betreiber-ADR.
- Alle vier Meilensteine sind mit PASS abgenommen (`done/M3b`, `done/M3a`, `done/M3d`, `done/M3c`). Seit `done/M3c` hat sich unter `R/` nur der Berichtstitel in `R/acmg.R` geändert (ADR-057).
- Offen beim Betreiber sind ADR-053 Nr. 19.2 (AP1 nach M3d) und Nr. 19.4 (Laufzeit; `CRITERIA.json` M3d ACC-15), ADR-054 Nr. 9.3 (`CRITERIA.json` M3c ACC-9, BL-147) und Nr. 10.3 sowie die nicht blockierenden Befunde BL-127 bis BL-130 (M3b), BL-132 bis BL-138 (M3a), BL-139 bis BL-144 (M3d) und BL-145 bis BL-148 (M3c).
- ADR-035 gilt seit dem 26.11.2026 nicht mehr. Nr. 5 verlangt für die zurückgestellten Befunde ein eigenes Arbeitspaket vor der nächsten Version. Für Dateien, die ohnehin geändert werden, hieße das einen zweiten vollen Mutationslauf.
- Prüfung vom 02.12.2026 (Betreiberunterlage außerhalb des Repos).

## Entscheidung

1. ADR-051 bis ADR-055 sind vom Betreiber geprüft und bestätigt, ADR-053 in den Nummern 1 bis 18 und den Hinweisen 19.1 und 19.3. Die Dateien bleiben unverändert, auch die Statuszeile von ADR-055; die dort genannte Prüfung durch den Reviewer liegt seit `50-code-review` M3c Runde 1 vor. ADR-050 gilt fort.
2. (ADR-053 Nr. 2 und Nr. 3) Bestätigt ist der Prüfumfang von K-M3d-2. Für Eingaben außerhalb der Grammatik aus Nr. 2.3, darunter die Formen aus Nr. 2.5, und für die Teilzeichenkettensuche von `parse_choice()` über Nr. 3.2 hinaus ist keine Richtigkeit belegt. Eine Änderung ihres Verhaltens braucht ein eigenes ADR mit Übergangsfrist.
3. (ADR-053 Nr. 19.2) Die Erhebungen nach ADR-044 und ADR-056 sind beendet und stammen vollständig vom Stand vor M3d; gemischte Stores gibt es nicht. Neue Läufe sind damit weder beschlossen noch ausgeschlossen. Sie gehen in neue Stores, und ein Store enthält Läufe genau eines Codestands. Stores, die Läufe von vor und nach M3d mischen, werden nicht ausgewertet. Stores von vor M3d werden nicht umklassifiziert; an ihrer Auswertung (ADR-057, ADR-058) ändert sich nichts. Eine andere Behandlung leerer Antworten in alten Stores braucht ein eigenes ADR.
4. (ADR-053 Nr. 19.4, ADR-054 Nr. 10.3, ACC-15 aus M3d) Die Abnahmetests von M3a bis M3d laufen weiter je Mutant, `MUT_TEST_EXCLUDE` bleibt. Sie brauchen zusammen etwa 58 s von 322 s des unmutierten Vorlaufs (M3c Runde 1). Ein Ausschluss kann Scores nur senken und macht sie mit den Läufen aus M3 unvergleichbar. Der Betreiber prüft die Laufzeit vor jedem Meilenstein; ein Ausschluss braucht ein ADR.
5. (ADR-054 Nr. 9.3, ACC-9 aus M3c, BL-147) Die Frage bleibt offen, längstens bis zur Einreichung bei CRAN. Bis dahin gelten ADR-054 Nr. 9.1 und 9.2 und ADR-055 Nr. 5: benannte Delta-Methode in eigener Tabelle, ohne Bestehensschwelle.
6. (ADR-052 Nr. 12) Die Überdeckung der Intervalle aus `msa_bias()` ist nur für unabhängige Abweichungen belegt. Die Vignette sagt das, die Hilfeseite nicht. Der Satz wird ergänzt (BL-152).
7. (ADR-035 Nr. 5) An die Stelle des eigenen Arbeitspakets tritt die Zuordnung je Datei: Ein zurückgestellter Befund wird in dem Meilenstein behoben, der seine Datei ohnehin ändert. Befunde in Dateien ohne solchen Meilenstein erhalten vor der nächsten Version eine eigene Zuordnung (derzeit BL-110, BL-115, BL-117). Vor der Einreichung bei CRAN werden aus diesen Befunden behoben: BL-132 Nr. 2, BL-139, BL-145 und BL-146. Zurückgestellt heißt weiter nicht gestrichen.
8. Befunde aus M3:
   - bestätigt und offen, Zuordnung nach Nr. 7: BL-127, BL-128, BL-129, BL-130, BL-132, BL-133, BL-134, BL-139, BL-140, BL-141, BL-142, BL-143, BL-145, BL-146;
   - Dauerhinweise: BL-136 (Orakel irr), BL-138 (CI nach jedem Push, vor dem Start des nächsten Meilensteins);
   - erledigt: BL-135, BL-137, BL-144, BL-148;
   - offen beim Betreiber: BL-147 (Nr. 5).
9. Die veralteten Textfelder in ANK-81 (`tolerance_note`, `observations.unrepx`; ADR-051 Nr. 8.4) und ANK-74 bis ANK-76 (`data_file.status`; ADR-052 Nr. 15.4) werden mit der nächsten inhaltlichen Änderung dieser Anker nachgeführt. Kein Ankerwert ändert sich.

## Konsequenzen

- Betreiber-Commit außerhalb des Harness, ohne Mutationslauf, mit diesem ADR und `BACKLOG.md`: BL-137 und BL-148 durchgestrichen, BL-147 mit Verweis auf Nr. 5, BL-150 mit Stand-Vermerk, BL-152 neu, Stand-Vermerke bei den Befunden aus Nr. 8.
- Unverändert: ADR-050 bis ADR-055, `R/`, `inst/`, `man/`, `tests/`, `vignettes/`, `reference/anchors/`, alle Kriterien und `config.env.example`.
