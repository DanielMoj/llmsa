# LESSONS — kuratiertes Destillat

Besitz: Betreiber/Analystenkanal. Diese Datei wird von den Modellphasen nur
gelesen. Sie ist auf 16.000 Zeichen gedeckelt und enthält ausschließlich
übertragbare Lehren; keine neuen Normen, Schwellen oder stillen Spec-
Änderungen. Solche Änderungen benötigen ein ADR beziehungsweise eine Spec.

Numerische Randfälle als Klasse beheben. Meldet das Review eine rohe Engine-Meldung
(lme4, Matrix, CHOLMOD), sichert der Rework alle Engine-Aufrufe desselben Pfads nach
ADR-018 Nr. 3 ab, nicht nur die gemeldete Stelle, und belegt das mit einem Rastertest
über Pläne, Rauschstufen bis an die Arbeitsgenauigkeit und mehrere Seeds, wie ihn das
Review verwendet. In M1a kamen E20, E44, E50 und E54 einzeln, je eine Runde zu sechs
Stunden; erst die Absicherung des ganzen Abschnitts in Runde 5 beendete die Serie.

Ankerkopien folgen dem Original. Ändert eine ACCEPTANCE einen Anker, nennt der Plan
die betroffenen Kopien (Fundstellen der Kennung in `inst/validation/*/SOURCES.json`)
und ihre Neuerzeugung mit den vorhandenen Erzeugern im selben Meilenstein; das
Plan-Review prüft das (ADR-073 Nr. 1 und Nr. 5). In M4a ergänzte die ACCEPTANCE
ANK-TOL; ADR, Plan und Plan-Review ließen die drei Kopien unverändert und übersahen
die Hashprüfung im vollen Modus. Die Gates lint, tests und mutgate waren in Runde 1
aus dieser einen Ursache rot.
