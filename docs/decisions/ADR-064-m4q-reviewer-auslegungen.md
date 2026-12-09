# ADR-064 — Auslegungen des Reviewers zu M4q: Prüfformen K-M4q-1 bis K-M4q-7 (ACC-2 bis ACC-9), Anker ANK-36 und ANK-96, Festlegungen zum Plan

## Status

Angenommen (Reviewer, `30-plan-review` M4q, Runde 1, 09.12.2026). Bindet nach dem Ende der Planrunden (AGENTS.md, Handoff-Disziplin; docs/01 §1).

- Nr. 1 bis 8 halten die Auslegungen fest, die `orchestrator/handoff/M4q/CRITERIA.json` unter `open` als ACC-2 bis ACC-9 führt. ACC-1 kündigt dieses ADR an, weil `10-acceptance` `docs/decisions/` nicht schreiben darf (`orchestrate.sh`, `path_allowed`); Vorbild ist ADR-062 Nr. 10.
- Nr. 9 hält die Anker fest (ACC-1). Es ist das ADR zu ANK-96, das ADR-063 (Konsequenzen) für das Gate golden-adr ankündigt, und das ADR zu ANK-36.
- Nr. 10 hält die Hinweise ACC-10 und ACC-11 fest.
- Nr. 2.4 und Nr. 11 bis 13 präzisieren den Plan. Die Befunde in `orchestrator/handoff/M4q/PLAN-REVIEW.md` (Runde 1) verweisen hierher: E1 auf Nr. 12.3 und 12.4, E2 auf Nr. 13, E3 auf Nr. 11.2, E4 auf Nr. 11.1, E5 auf Nr. 12.1 und 12.2, E6 auf Nr. 2.4. Wo `PLAN.md` und dieses ADR abweichen, gilt das ADR.
- Nr. 14 nimmt P-M4q-01 bis P-M4q-13 zur Kenntnis. Nr. 15 enthält Hinweise, keine neuen Regeln.
- Kein Abnahmetest ändert sich durch dieses ADR. Einzelheiten der Prüfreihen stehen im Feld `note` des jeweiligen ACC-Eintrags; weicht ein Eintrag von diesem ADR ab, gilt dieses ADR.
- Schreibweise: „Nr. x.y“ hinter einem Kriterium oder mit „§M4q“ meint die Liste in docs/05 §M4q; Verweise auf Punkte dieses ADR heißen „ADR-064 Nr.“. Ausgenommen sind die Nummern 9 bis 15, die in docs/05 §M4q nicht vorkommen.

## Kontext

- **Die Spec schweigt** (docs/05 §M4q) zu folgenden Punkten:
  - K-M4q-1: zur Form des benannten Fehlers, zur Prüfung der Zuordnung zur Prompt-Kennung, zur Bedeutung von „die Anzahl“ (Nr. 1.4), zu Meldungen neben Warnungen, zu NaN, zu Items als Zeichenvektor, zu Spaltennamen außerhalb der Platzhaltergrammatik und zum Prüfumfang von „für jede Eingabe“; dazu, was bei einer Faktorspalte „der Feldwert“ ist, wenn die Stufe selbst fehlt (`addNA()`).
  - K-M4q-2: zu den geprüften Prompts, zur Zuordnung der Hashes und zur Prüfung von „unverändert“.
  - K-M4q-3: Nr. 3.1 überträgt die Erzeugung der Randwerte dem Reviewer.
  - K-M4q-4: dazu, wie „kursiv als Fließtext wie in den übrigen Abschnitten“, „Code- oder Ausgabeblock“ und „mit ihrer Beschriftung“ im HTML geprüft werden.
  - K-M4q-5: zu den geprüften Regelkarten und zur Zählung der Sätze.
  - K-M4q-6: zu Prozess und Umgebung der Prüfung, zu Schlüsseln, Spaltenfolge und Bezeichnungen, zur Form der Quellnennung; dazu, wie `m1d_convergence_sensitivity()` die Tabellen aus den Ergebnisdateien zurückgibt, was bei nur einer vorhandenen Ergebnisdatei gilt, wie sich der Rückfallsatz zu bestehenden Prüfungen verhält und wie „deterministisch sortiert“ und „Zahlen mit `format(x, digits = 15)`“ (Nr. 6.1) umzusetzen sind.
  - K-M4q-7: zu den Messverfahren im Einzelnen.
- **Gemessen in dieser Phase.** Rahmen: PLAN-REVIEW M4q r1, R 4.6.1, Locale C.UTF-8. Drei Probe-Skripte lagen unter `orchestrator/handoff/M4q/.probe-plan-review/` und liefen mit `Rscript --vanilla`; das Verzeichnis ist danach gelöscht. Das Paket war mit `pkgload::load_all()` aus dem Arbeitsbaum geladen. Kein Git-Aufruf; am Produkt hat sich nichts geändert.
  - **Stand.** SHA-256 und Größe der fünf Dateien aus ANK-36 gleichen dem Arbeitsbaum (5 von 5). Die Replikatdatei `inst/validation/sim/ordinal_recovery_replicates.csv` hat die SHA-256 `03e64d7f6188fb81f85e94cc3c8548753cd1bd5748e3bbf69dfd97ad7541b5f4` und 3.548.216 Byte; die zwei Ergebnisdateien aus Nr. 6.1 gibt es noch nicht.
  - **Hash.** Der Weg aus `PLAN.md` (UTF-8-Bytes, ein Byte 0x0A, `writeBin()`, `tools::md5sum()`) gleicht unter Linux `hash_text()` aus done/M4p in 12 von 12 festen Fällen (latin1, CRLF, CR, leerer Text, Vektor, `NA`) und in 2.000 von 2.000 Zufallsprompts. Der Rechenweg über `digest::digest(serialize = FALSE)` gleicht dem Dateiweg.
  - **Zahlformat.**
    - `format()` auf einen ganzen Vektor mit `digits = 15` gibt allen Zellen dieselbe Breite und Form: „1.00000000000000e+00“, „1.05000000000000e+01“ und „                  NA“. `write.csv()` setzt diese Zeichenketten in Anführungszeichen; `read.csv()` liest eine Zeichenspalte, und das eingerückte „NA“ bleibt Text.
    - Eine Zahlspalte, die `write.csv()` selbst schreibt, ergibt „1“, „10.5“, „NA“, „0.123456789012346“, „1e-20“ und liest sich als Zahl zurück. Jede Zelle gleicht `format()` des einzelnen Werts mit `digits = 15`, wie es `sim_merge()` prüft (`inst/validation/sim/simulation_helpers.R:402–416`) und `inst/validation/sim/README.md:76–79` beschreibt.
    - Die Option `scipen` wirkt auf beide Wege: Mit `options(scipen = 100)` wird aus „1e-20“ „0.00000000000000000001“, mit `scipen = -5` ändert sich fast jede Zelle.
  - **Sortierung.** Die Replikatdatei hat die Szenarien S-ord-1 bis S-ord-4 und die Schätzziele block, grr_pct_study_var, icc_items, item, item:model, model und prompt. `order()` ergibt in C und C.UTF-8 dieselbe Folge wie `order(method = "radix")`. Die bestehenden Schreibfunktionen sortieren mit `order()` ohne Methode (`simulation_helpers.R:165`, `:369`, `:388`).
  - **Faktor mit fehlender Stufe.** Für `addNA(factor(c("a", NA)))` ist `is.na()` FALSE, FALSE und `as.character()` „a“, `NA`. Items mit dieser Spalte `grp` und die Vorlage „G={grp} T={text}“ ergeben mit `msa_design()` aus done/M4p (Arbeitsbaum gleich ANK-36) für das zweite Item den Prompt `NA_character_`, ohne Bedingung; `render_prompt()` gibt dort `NA` zurück (`R/utils.R:53`).
  - **AP1.** Die Vorlagen main (100 Items), pilot (10) und pb01 bis pb12 nutzen nur die Spalten gene und hgvs, und keiner dieser Werte fehlt. K-M4q-1 ändert diese Pläne nicht.
  - **Bestehende Prüfungen am Leser.**
    - QA-M1d-FUZZ-2 (`tests/fuzz/test-m1d-qa-fuzz.R:163–165`) ruft `m1d_convergence_sensitivity(tempfile(fileext = ".csv"))` und verlangt `available` FALSE und im `reason` die Zeichenfolge „not available: ordinal_recovery_replicates.csv is missing“ (`fixed = TRUE`). Der Unit-Test `tests/testthat/test-m1d-findings.R:102–105` löscht seine Replikatdatei unter `tempdir()` und verlangt dasselbe für „replicates.csv is missing“.
    - Der Abnahmehelfer `acc_m4q_expect_reference_table()` (`tests/acceptance/setup-m4q.R:646–`) verlangt nur, dass die nötigen Spalten vorhanden sind, und wandelt Werte mit `as.numeric()`. Zusätzliche Spalten und Zahlen in Zeichenspalten erkennt er nicht; die Notiz zu ACC-8 überlässt Sortierung und Zahlformat dem Code-Review.
    - Kein Test zählt die Dateien unter `inst/validation/sim/` auf.
  - **Gate lint.** `orchestrator/lib/r-check.sh` prüft den Tarball; `.Rbuildignore:41` nimmt die acht Volllauf-Dateien aus. In `R CMD check` laufen die Tests unter `tests/testthat` also gegen ein installiertes Paket ohne Replikatdatei. Im Gate tests (`load_package = "source"`) und im Mutationslauf liegt sie vor.
  - **Berichtsvorlage.** Der Chunk `counts` (Abschnitt 2, `inst/templates/validation_report.Rmd:70–75`) hat wie `boot` kein `results = 'asis'` und gibt ohne `params$runs` `cat(na_text)` aus.

## Entscheidung

1. **(ACC-2) Benannter Fehler und Meldung zu K-M4q-1.**
   1. Ein benannter Fehler ist wie in ADR-062 Nr. 1.1 eine Bedingung der Klasse `error`, deren Meldung jeden verlangten Namen als Zeichenkette enthält (`grepl(fixed = TRUE)`). Klasse und übriger Wortlaut sind frei, die Sprache ist Englisch; `msa_design()` gibt keinen Plan zurück.
   2. **Verlangt** sind im ersten Fall alle Prompt-Kennungen mit fehlender Vorlage. Im zweiten Fall sind es je betroffener Prompt-Kennung die Kennung selbst, jede von ihrer Vorlage genutzte Spalte mit mindestens einem fehlenden Wert und die Kennungen der Items, bei denen mindestens eine dieser Spalten fehlt, in der Zeilenfolge von `items`.
   3. **Zuordnung.** Der Test prüft die Zuordnung zur Prompt-Kennung nur über verlangte und verbotene Namen (je Spaltentyp ein Aufruf mit einer Vorlage; drei Vorlagen, davon zwei mit verschiedenen Spalten und Items betroffen). Reihenfolge und Gruppierung im Text verlangt er nicht.
   4. **Verboten** sind in den Testfällen Prompt-Kennungen ohne einen der beiden Fälle, Item-Kennungen ohne fehlenden genutzten Wert, nicht genutzte Spalten mit fehlenden Werten und Item-Kennungen nach den ersten zehn.
   5. **Mehr als zehn betroffene Items** (Nr. 1.4): die ersten zehn in der Zeilenfolge und die Anzahl aller betroffenen Items dieser Prompt-Kennung als freistehende Zahl, also bei 13 betroffenen Items die 13. Bei genau zehn werden alle zehn genannt; eine Anzahl ist dann nicht verlangt.
2. **(ACC-3, E6) Prüfform K-M4q-1: fehlende Werte, genutzte Spalten, „wie nach M4p“.**
   1. **Keine Bedingung vor dem Fehler.** Vor dem Fehler entsteht weder eine Warnung noch eine Meldung (`message`), in allen vier Stufen von `placeholders` (nicht übergeben, `"warn"`, `"error"`, `"keep"`). Steht in einer anderen Vorlage ein unbekannter Platzhalter, endet der Aufruf auch mit `"error"` mit dem Fehler zu den fehlenden Werten und deren Namen.
   2. **Fehlend** ist `is.na()` des Feldwerts: `NA` in Zeichen-, Zahl-, Ganzzahl-, Logik- und Faktorspalten und `NaN` in Zahlspalten. `""` und die Zeichenkette „NA“ fehlen nicht.
   3. **Genutzte Spalten** bestimmt die Mini-Referenz `acc_m4q_used_columns()` unabhängig vom Produkt nach ADR-062 Nr. 13.1: jede Stelle aus `{`, Spaltenname und `}` in der ursprünglichen Vorlage, von links nach rechts und ohne Überlappung. Geprüft wird auch mit Spaltennamen außerhalb der Grammatik, mit Umlaut und ß, mit Ersetzungsstellen in einem JSON-Beispiel und in doppelten Klammern und mit Klammern, die keine Ersetzungsstelle sind. Spaltennamen mit geschweiften Klammern prüft der Test nicht. Items als Zeichenvektor und unbenannte Vorlagen tragen die Kennungen, die done/M4p vergibt (`as_items()`, `as_named()`).
   4. **Faktor mit fehlender Stufe (E6).** In einer Faktorspalte fehlt ein Feldwert auch dann, wenn seine Stufe fehlt: `is.na(as.character(x))` ist TRUE, obwohl `is.na(x)` FALSE ist (`addNA()`, `factor(…, exclude = NULL)`). Nutzt eine Vorlage eine solche Spalte, endet `msa_design()` mit dem benannten Fehler wie bei jedem anderen fehlenden genutzten Wert.
      - Grund: Der eingesetzte Feldwert eines Faktors ist seine Stufe. Ohne diese Regel bliebe der Prompt `NA_character_` wie in done/M4p (Kontext). Das widerspräche dem Ziel „`msa_design()` erzeugt keinen fehlenden Prompt mehr“ (docs/05 §M4q, Ergebnis in einem Satz) und ADR-063 Nr. 3, wonach `msa_run()` einen solchen Prompt ohne Meldung an das Backend gab.
      - Eine solche Eingabe ist damit ein Fall von K-M4q-1 und keine „Eingabe ohne einen der beiden Fälle“; der Vergleich mit done/M4p gilt für sie nicht. Die Abnahmetests enthalten keinen Faktor mit fehlender Stufe (`setup-m4q.R:293` setzt `NA` als Code, nicht als Stufe) und gelten unverändert.
      - Für andere Spaltentypen legt dieses ADR nichts über `is.na()` hinaus fest.
      - Ein Unit-Test des Builders sichert die Regel mit `addNA()` in einer genutzten und einer nicht genutzten Spalte.
   5. **„Wie nach M4p“** (docs/05 Z. 115): Rückgabewert `identical()` und dieselben Warnungen und Meldungen wie `msa_design()` aus done/M4p (ANK-36). Geprüft wird das für feste Eingaben in allen vier Stufen, für zufällige Reihenfolge mit Seed und zwei Blöcken und für 100 Zufallsgruppen mit zusammen 10.000 Vorlagen aus dem Generator von K-M4p-6 (Zahl und Seed nach ANK-TOL.parser_cases). Die Gruppen erhalten fehlende Werte in nicht genutzten Spalten, eine zusätzliche Spalte mit `NA` und `""` in genutzten Zeichenspalten (Seed 20261209); dazu kommen die Gruppen mit Klammern in Feldwerten. Dieselben Gruppen mit fehlenden Werten in einer zufälligen genutzten Spalte enden mit dem benannten Fehler, ohne Warnung und mit den verlangten Namen.
3. **(ACC-4) Prüfform K-M4q-2.**
   1. **Vorlagen** (Testparameter): ASCII; Zeichen mit zwei, drei und vier Byte in UTF-8; eingebettete LF, CRLF und CR; Zeilenumbrüche an beiden Enden; leere Vorlage; Tabulator, vertikaler Tabulator und Seitenvorschub. **Items:** ein ASCII-Text und ein als latin1 markierter Text, der nach UTF-8 zu wandeln ist.
   2. `msa_run()` läuft mit einem Test-Backend, das jeden gesendeten Prompt aufzeichnet. Die Hashes werden über Block und Position zugeordnet.
   3. **Verlangt:** `prompt_hash` gleich beiden Rechenwegen aus Nr. 2.3 über `charToRaw(enc2utf8(Prompt))` und das Byte 0x0A; die Rechenwege stimmen überein; unter Linux ist der Wert zusätzlich gleich `hash_text()` aus done/M4p (ANK-36).
   4. **„Zeilenumbrüche gehen unverändert ein“:** Fünf Prompts, die sich nur in ihren Zeilenumbrüchen unterscheiden (LF, CRLF, CR, keiner, LF am Ende), haben fünf verschiedene Hashes, je gleich dem Rechenweg.
   5. Der Abnahmetest läuft im Gate unter Linux; Windows prüft die CI auf drei Betriebssystemen (Nr. 2.4, Release-Bedingung).
4. **(ACC-5) Prüfform K-M4q-3 nach Nr. 3.1.**
   1. **Wert 100 auf dem echten Rechenweg:** ein Szenario mit Item-Varianz null (6 Items, 2 Prompts, 2 Modelle, 2 Wiederholungen, `nsim = 2`, Seed 2), dessen REML-Fits die Item-Varianz genau null schätzen. Verlangt sind ein Plan, ein Schätzwert gleich 100 und `grr_true` gleich 100.
   2. **Testattrappe:** `testthat::local_mocked_bindings()` ersetzt `grr_stats()` im Namensraum unter Test. Die Attrappe ruft das echte `grr_stats()`, setzt `summary$grr_pct_study_var` der Reihe nach auf vorgegebene Werte und zählt die Aufrufe. Hinweis an den Builder: `msa_plan()` bezieht den Schätzwert wie in done/M4p über `grr_stats()`; ein Weg daran vorbei umgeht die Attrappe, und der Test ist rot.
   3. **Gültig:** 0, 100, 1e-300 und 100 − 1e-12. **Ungültig:** −`.Machine$double.xmin`, −1e-9, −0,5, 100 · (1 + `.Machine$double.eps`), 100 + 1e-9, 100,5, 1e300, `NaN`, `NA`, `Inf` und −`Inf`, je in der ersten Simulation, drei davon zusätzlich in Szenario 2, Simulation 2. Verlangt ist dieselbe Meldung wie von `msa_plan()` aus done/M4p unter derselben Attrappe („bestehender Fehler“).
   4. **`nsim = 2`:** `empse`, `mcse_bias` und `mcse_empse` endlich und gleich `stats::sd()`, `empse / sqrt(nsim)` und `empse / sqrt(2 * (nsim - 1))` der Schätzwerte innerhalb ANK-TOL.arithmetic, auf dem echten Weg und mit der Attrappe; zusätzlich `nsim = 3`. Mit `nsim = 1` sind `empse` und `mcse_empse` `NA`.
   5. **Druck eines Plans mit genau einer Zeile:** genau eine Zeile mit „true %GRR (study variation)“, die `grr_true` mit einer Nachkommastelle (`sprintf("%.1f")`) als freistehende Zahl enthält.
   6. **Komplexes `nsim`** (`2+0i`, `complex(real = 2, imaginary = 1)`, `1i`, `c(1+0i, 2+0i)`, `complex(real = NA_real_, imaginary = 0)`): dieselbe Meldung wie von `msa_plan()` aus done/M4p.
5. **(ACC-6) Prüfform K-M4q-4.**
   1. Der HTML-Bericht von `msa_report()` wird in eine temporäre Datei geschrieben und mit xml2 gelesen. Abschnitt 3 sind die Geschwister nach der Überschrift `h2`, die mit „3.“ beginnt, bis zur nächsten `h2`.
   2. **Ohne Ergebnis von `msa_boot()`** (vier Berichte, einer ohne und drei mit verschiedenen Regelkarten): genau ein Element `p`, dessen Text gleich dem Satz ist und das genau ein Kind `em` oder `i` mit demselben Text hat. Kein `pre` oder `code` enthält den Satz, er steht genau einmal im Abschnitt, und seine Markdown-Quelle mit Sternen erscheint nicht als Text. Das Markup gleicht dem des Satzes in Abschnitt 4 („wie in den übrigen Abschnitten“). Satz und Markdown-Quelle entnimmt der Test der Vorlage von done/M4p (`na_text` im Chunk `setup`, ANK-36).
   3. **Mit Ergebnis:** genau eine Tabelle in Abschnitt 3. Ihre Beschriftung (`caption`) gleicht der, die der Chunk `boot` von done/M4p mit demselben Ergebnis erzeugt, und kein `pre` oder `code` enthält sie. Der Satz fehlt, die Kopfzeile gleicht den Spalten von `as.data.frame(boot)`, und die Werte je Kennzahl sind nach ANK-93 gerundet (`acc_m3d_expect_rounded()`).
6. **(ACC-7) Prüfform K-M4q-5.**
   1. Die zwei Sätze (Lesart `range` und `westgard`) entnimmt der Test der Vorlage von done/M4p, deren Chunk zur Regelkarte er je Lesart auswertet (ANK-36).
   2. **Berichte** (Testparameter): westgard mit `1_3s` und `R_4s`; range mit allen sechs Regeln; range ohne `R_4s` (`1_2s`, `2_2s`, `10_x`); westgard ohne Regeln.
   3. **Verlangt:** Der Satz der eigenen Lesart steht genau einmal im Bericht, wenn `R_4s` in der Spalte `Rule` der Regeltabelle des HTML-Berichts steht, sonst nie; der Satz der anderen Lesart steht nie im Bericht. Die Regeltabelle enthält `R_4s` genau dann, wenn die übergebene Regelkarte die Regel hat (Probe der Bedingung aus Nr. 5.1).
   4. Ohne Regelkarte besteht Abschnitt 7 wie nach M4p aus genau einem `p` mit dem kursiven Satz zum fehlenden Ergebnis und ohne Satz zu `R_4s`. Das ist eine Strukturprüfung, kein Vergleich mit einem Bericht aus done/M4p.
7. **(ACC-8) Prüfform K-M4q-6.**
   1. **„Heutige Rückgabe“:** die Spaltennamen von `tables` und `diagnostics`, die `m1d_convergence_sensitivity()` aus `findings.R` von done/M4p (ANK-36) auf der Replikatdatei im Repo liefert. Die Spalte `status` ist eine Bezeichnung und wird gegen deren Werte verglichen.
   2. **Ergebnisdateien im Repo:** genau diese Spalten und `replicates_sha256`, Spaltenfolge frei; `replicates_sha256` in jeder Zeile gleich der SHA-256 der Replikatdatei im Repo. Jede Zeile (Schlüssel scenario, estimand, selection; bei den Diagnosen scenario) steht genau einmal und gleicht der Mini-Referenz innerhalb ANK-TOL.arithmetic, `NA` gleich `NA`.
   3. **Mini-Referenz** `acc_m4q_convergence_reference()` nach `inst/validation/m1d/README.md`: Gruppen scenario × estimand; Auswahl aller endlichen Schätzwerte und der konvergierten (`converged` TRUE) endlichen; n, Verzerrung, relative Verzerrung, empirischer SE und je ihr MCSE; `NA` unter zwei Werten; Diagnosen je Szenario über die eindeutigen Zeilen aus scenario, rep, converged und singular.
   4. **Bau** nach Nr. 7.1, einmal je Testlauf (`acc_m4q_build()`): beide Dateien im Tarball (Nr. 6.4); im installierten Paket fehlt die Replikatdatei, die Ergebnisdateien gleichen byte für byte denen im Repo.
   5. **Leser im installierten Paket:** Ein eigener R-Prozess (`Rscript --vanilla`, `R_LIBS` mit der temporären Bibliothek zuerst, `REPO_ROOT` entfernt) lädt `findings.R` aus dem installierten Paket, ruft `m1d_convergence_sensitivity()` mit der Vorgabe des Pfads und verlangt `available` TRUE und die Werte der Mini-Referenz. Dann knittet er `vignettes/validation.Rmd` aus dem entpackten Tarball nach Markdown, mit dem Vignettenordner des Tarballs als Arbeitsverzeichnis.
   6. **„Zeigt diese Tabellen“:** Im Abschnitt „Ordinal convergence sensitivity“ steht jede Zeile genau einmal (Szenario aus der Spalte oder aus der Zeile davor), jede Zahl innerhalb einer halben Einheit der letzten gezeigten Stelle plus ANK-TOL.arithmetic, `status` als Bezeichnung von heute, dazu genau eine Diagnosetabelle mit allen Szenarien. **„Nennt die Ergebnisdateien als Quelle“:** Der Text des Abschnitts außerhalb der Tabellen enthält beide Dateinamen.
   7. **Nicht im Abnahmetest:** Sortierung der Zeilen und Zahlformat der Dateien. Beides legt ADR-064 Nr. 11 fest; das Code-Review prüft es.
8. **(ACC-9) Prüfform K-M4q-7.**
   1. Derselbe Bau wie Nr. 7.4: die versionierten Dateien (`git ls-files`), die im Arbeitsbaum vorhanden sind, in ein temporäres Verzeichnis außerhalb des Repos; `R CMD build --no-manual` mit Vignetten; `R CMD INSTALL` des Tarballs in eine temporäre Bibliothek.
   2. **Quelltarball:** `file.size()` der Datei, die `R CMD build` schreibt. **Installiertes Paket:** Summe von `file.size()` aller Dateien unter `<Bibliothek>/llmsa`, rekursiv und mit versteckten Dateien, nicht `du -k`.
   3. **Volllauf-Dateien:** Keiner der acht Pfade `llmsa/inst/validation/sim/<Studie>_replicates.csv` und `<Studie>_session.txt` (Nr. 7.2) steht in der Liste von `untar(list = TRUE)`.
   4. Grenzen eingeschlossen. Die Messung des Betreibers (Nr. 7.3) ist kein Anker.
9. **(ACC-1) Anker.**
   1. **ANK-36 neu** (ACCEPTANCE M4q, 09.12.2026; K-M4q-1 bis K-M4q-6): Vergleichsstand done/M4p, Tag-Objekt `17dbb4202720d6b38f7fbe0c6842c38e108157c1`, Commit `b7d4bdf1cb91851934479c3c7067d445ecf69d7c`. Die Nummer war nach `ANKER-TODO.md` frei („Nicht vergeben“).

      | Datei | SHA-256 | Byte | Git-Blob |
      | --- | --- | ---: | --- |
      | `R/design.R` | `6f931ff64401535e48cb5fbd1c5e3cca99e8c0fc117aadbb89976e1a6a45bbe3` | 7323 | `3ace21f9b40de7d10959e6f984975a65babbcb57` |
      | `R/utils.R` | `785853c1e817f9daa3e8fd58aeefea86ded81861a742cea1700d6c459a84cd14` | 3833 | `7463c655a2bc4f73045de854d8c9cbad570bc20b` |
      | `R/plan.R` | `da7973832f5eb7bd16e2e6369d0d94db6fccaf8b57629efdc3de823f1aecfb6a` | 8915 | `0fba7e87aaeee8ebc2c412bf4ad1ff8e0f81f715` |
      | `inst/templates/validation_report.Rmd` | `0af8d9ee7e70ed4468291482dbd9b96a075e0be809f856c2615b2ab19b568755` | 14274 | `a60ad4bf878c5ccdcbd2a10ee0cd9351dc5be254` |
      | `inst/validation/m1d/findings.R` | `9ca328a24416c9b7aa3639703481f48e95614865c8b300da8b332c52f1ddedf8` | 8322 | `11b7e56b08b250901f4287ec77ab0ffc2ddf2367` |

      Die Abnahmetests lesen die Dateien mit `git cat-file` in temporäre Dateien (wie ANK-33 bis ANK-35), prüfen die SHA-256 und laden die drei R-Dateien in eine Umgebung über dem Namensraum unter Test. Weil M4q unter `R/` nur diese drei Dateien ändert (ADR-063 Nr. 1), sind die übrigen Helfer die von done/M4p. In dieser Phase gleichen die fünf Dateien im Arbeitsbaum diesen Werten (Kontext).
   2. **ANK-96 neu** (ACCEPTANCE M4q, 09.12.2026; K-M4q-7): `installed_max_bytes` 5.000.000 und `tarball_max_bytes` 10.000.000 Byte, Grenzen eingeschlossen, MB als 10^6 Byte nach ADR-063 Nr. 5.
      - **Belege aus R 4.6.1, am Original gelesen:** `R-ints.html`, Kapitel „Tools“, Eintrag `_R_CHECK_PKG_SIZES_THRESHOLD_` („Default: 5“, in Mb); der Quelltext von `tools:::.check_package_CRAN_incoming` (Tarballgrenze 1e7 Byte) und `tools:::.check_packages` (1024 × 5 KB aus `du -k`). ANK-96 ist damit für das installierte Paket strenger als R selbst (5.242.880 Byte) und gleicht für den Tarball der Vorgabe von R.
      - **Lücke:** Wortlaut und Revision 6985 der CRAN Repository Policy hat der Reviewer weder in ACCEPTANCE noch in PLAN-REVIEW M4q am Original gelesen. Der Abruf der Seite war in beiden Sitzungen nicht freigegeben, und unter `../quellen/` liegt keine Kopie. Die Werte tragen die Betreiberentscheidung ADR-063 Nr. 5 und die Lesung des Betreibers vom 03.12. und 07.12.2026 (ADR-063, Kontext; `ANKER-TODO.md` Zeile 150).
      - **Zu tun (Betreiber):** die Seite gegenlesen und Wortlaut und Revision in ANK-96 nachtragen. Eine andere Lesart ändert nur den Anker, nicht den Test.
   3. **Unverändert genutzt:** ANK-TOL.arithmetic (`abs_tol` 1e-10; K-M4q-3, K-M4q-6), ANK-TOL.parser_cases (10.000 Vorlagen, Seed 20261024; K-M4q-1) und ANK-93 (Rundung der Bootstrap-Tabelle; K-M4q-4).
   4. Die Anker und dieses ADR liegen vor `plan/M4q`. Das Gate golden-adr vergleicht ab diesem Tag und ist nicht berührt. BUILD ändert keinen Anker.
10. **(ACC-10, ACC-11) Hinweise an Builder, QA und Betreiber.**
    1. **Mutationslauf.** `test-m4q-6-convergence-sensitivity-build.R` und `test-m4q-7-package-size-build.R` passen auf `m4q-[0-9]+-[a-z0-9-]+-build$` in `MUT_TEST_EXCLUDE` (`orchestrator/config.env:268`) und laufen je Mutant nicht. Die übrigen fünf M4q-Dateien laufen je Mutant mit: in der Probe 13 bis 14 s je Durchlauf, dazu rund 30 s für die Abnahmetests von M4p (ADR-063 Nr. 10). Die zwei `-build`-Dateien bauen einmal je Testlauf, in der Probe rund 95 s.
    2. **Ausgangslage der Abnahmetests (ACC-11).** Am heutigen Stand sind 13 von 26 Tests rot (K-M4q-1, K-M4q-4 ohne Ergebnis, K-M4q-5, K-M4q-6). Eine Attrappe des geplanten Stands macht alle 26 grün; vier verfälschte Varianten der Attrappe sind am vorgesehenen Test rot.
11. **(E3, E4) Schreiben der Ergebnisdateien** (Nr. 6.1, „Geschrieben wie die übrigen Ergebnisdateien“).
    1. **Sortierung (E4).** Die Tabellen werden nach scenario, estimand und selection sortiert, die Diagnosen nach scenario, jeweils mit `order(…, method = "radix")`. So hängen die Bytes nicht vom Sortier-Locale ab. Für die heutigen Werte ist die Folge dieselbe wie mit `order()` in C.UTF-8 (Kontext).
    2. **Zahlformat (E3).** „Zahlen mit `format(x, digits = 15)`“ heißt wie in `inst/validation/sim/README.md:76–79` und `sim_merge()`:
       - Zahlspalten bleiben Zahlen; `write.csv(row.names = FALSE)` schreibt sie selbst, unquotiert, mit `NA` als `NA`.
       - Kein vorheriges `format()` auf ganze Spalten; das ergäbe gemeinsame Breite, Exponentenform, Anführungszeichen und ein eingerücktes „NA“, das beim Lesen Text bleibt (Kontext).
       - Für die Dauer des Schreibens gilt `options(scipen = 0)`; die vorherige Einstellung wird wiederhergestellt, auch bei einem Fehler. `OutDec` wirkt auf `write.csv()` nicht, weil dessen Argument `dec` gilt.
       - Nach dem Schreiben liest die Funktion die Dateien zurück und prüft je Zelle, dass `format(x, digits = 15)` des gelesenen und des berechneten Werts gleich sind (Muster `format_cells()`, `simulation_helpers.R:404`).
    3. **Spaltenfolge** wie in `PLAN.md` Z. 223–228, mit `replicates_sha256` als letzter Spalte.
    4. Der Unit-Test schreibt zweimal in getrennte neue Verzeichnisse und verlangt gleiche Bytes. Er verlangt ein unquotiertes `NA` und Zahlspalten nach dem Zurücklesen; die Fixtures enthalten ein `NA` und einen Wert unter 1e-4.
12. **(E1, E5) Lesen und Rückfall** (Nr. 6.3).
    1. **Rückgabe aus den Ergebnisdateien (E5).** `tables` und `diagnostics` haben dieselben Spalten in derselben Folge und mit denselben Klassen wie die Rückgabe aus der Replikatdatei. `read.csv()` allein leitet die Klassen aus den Werten ab, etwa Ganzzahl für eine Spalte aus ganzen Zahlen; der Leser legt sie deshalb fest, zum Beispiel mit `colClasses`.
       - `replicates_sha256` ist keine Spalte dieser Tabellen; der Leser gibt den Wert als eigenes Feld zurück, etwa neben `source` und `source_files` (`PLAN.md` Z. 255–261).
       - So zeigt die Vignette dieselben Tabellen wie aus der Replikatdatei, ohne eine Spalte mit der Prüfsumme; diese prüft nach Nr. 6.3 der Abnahmetest, nicht die Vignette.
    2. **Dateipaar (E5).**
       - Beide Dateien müssen in jeder Zeile denselben Wert `replicates_sha256` tragen; sonst endet der Leser mit einem benannten Fehler, der beide Dateinamen nennt.
       - Fehlt nur eine der zwei Ergebnisdateien, gilt der Rückfall wie in `PLAN.md` Z. 531–532; der Rückfallsatz nennt dann zusätzlich die fehlende Ergebnisdatei.
    3. **Rückfallsatz (E1).** Der Wert `reason` beginnt unverändert mit „not available: ordinal_recovery_replicates.csv is missing“ wie in done/M4p (`findings.R:117`). Danach folgt der Satz aus Nr. 6.3, der sagt, dass die Volllauf-Dateien nicht im Paket liegen, sondern im Repository und im Zenodo-Archiv des Pakets (Concept-DOI 10.5281/zenodo.24143758). Grund: QA-M1d-FUZZ-2 verlangt diese Zeichenfolge (Kontext); der Test liegt im QA-Territorium und bleibt unverändert. Nr. 6.3 legt den Wortlaut nicht fest und schließt den Anfang nicht aus.
    4. **Verzeichnisse in Tests (E1).** Der Leser sucht bei einem ausdrücklichen Pfad die Ergebnisdateien in dessen Verzeichnis (`PLAN.md` Z. 244–248). Tests, die Ergebnisdateien schreiben, schreiben deshalb in ein neues Verzeichnis (`tempfile()` plus `dir.create()`) und nie unmittelbar nach `tempdir()`. Grund: QA-M1d-FUZZ-2 und `test-m1d-findings.R:102–105` erwarten unter `tempdir()` den Rückfall. Das Gate tests ruft alle Testverzeichnisse in einem R-Prozess auf, also mit einem gemeinsamen `tempdir()`. Liegt dort ein Dateipaar, wird der Rückfall dieser Tests zu `available` TRUE.
    5. **Leerer Pfad.** Ist `path` leer (`system.file()` ohne Treffer), sucht der Leser im installierten Verzeichnis `validation/sim` des Pakets (`PLAN.md` Z. 246–247), nicht in `dirname("")`.
13. **(E2) Unit-Tests ohne Replikatdatei** (Gate lint, K-M0-3).
    1. In `R CMD check` fehlt die Replikatdatei (Kontext). Ein Unit-Test, der die echte Replikatdatei braucht, insbesondere „Vergleich mit der einmal für das Paket erzeugten Fassung“ (`PLAN.md` Z. 527–529), überspringt deshalb mit einem benannten Grund (`skip()` mit Text), wenn `system.file()` sie nicht findet.
    2. Im Gate tests und im Mutationslauf liegt sie vor; dort läuft der Test. Alle übrigen neuen Unit-Tests zum Leser arbeiten mit kleinen synthetischen Dateien in neuen Verzeichnissen (Nr. 12.4) und laufen in allen Gates.
    3. Im installierten Paket ohne Replikatdatei liefert die Vorgabe des Pfads die Ergebnisdateien. Ein Unit-Test darf dort also keinen Rückfall erwarten.
14. **(P-M4q-01 bis P-M4q-13) Zur Kenntnis.**
    1. P-M4q-01: dieses ADR (Nr. 9); die Lücke zur CRAN Repository Policy bleibt beim Betreiber (Nr. 9.2).
    2. P-M4q-02 und P-M4q-03: wie geplant, mit Nr. 2.4.
    3. P-M4q-06 und P-M4q-07: wie geplant, mit Nr. 11 bis 13.
    4. P-M4q-04, P-M4q-05 und P-M4q-08 bis P-M4q-13: wie geplant.
15. **Hinweise (keine neue Regel).**
    1. **Mutationsumfang.** Das Gate mutiert `R/design.R`, `R/utils.R` und `R/plan.R` ganz.
       - Nach K-M4q-1 und Nr. 2.4 erreicht `msa_design()` drei Wächter in `R/utils.R` nicht mehr: `if (is.na(template))` in `unknown_placeholders()` (Z. 34) und in `render_prompt()` (Z. 44) sowie `if (anyNA(values))` in `render_prompt()` (Z. 53).
       - Mutanten dort können überleben. Direkte Unit-Tests der internen Helfer mit `NA` halten ihr Verhalten fest, ohne sie zu ändern; `R/utils.R` ändert sich nach Nr. 2.2 nur in `hash_text()`.
       - Äquivalenzanträge nur einzeln mit Beweis.
       - Letzte Gate-Läufe (erkannt zu überlebt): `R/plan.R` 232 zu 16, `R/design.R` 107 zu 4, `R/utils.R` 109 zu 5 (ADR-063, Kontext). Über das Bestehen entscheidet allein das Gate.
    2. **Eine Regel für Vorprüfung und Ersetzung.** Die Vorprüfung in `R/design.R` bestimmt die genutzten Spalten nach derselben Regel wie `render_prompt()` (Nr. 1.3), ohne `render_prompt()` zu ändern. Ein Unit-Test sichert die Übereinstimmung: Auf Zufallsvorlagen mit Spaltennamen außerhalb der Grammatik gleichen die genutzten Spalten der Vorprüfung den Spalten, deren Werte `render_prompt()` einsetzt.
       - Die übrigen Eingabeprüfungen und die Warnung zu unbekannten Platzhaltern enden mit `call. = FALSE`. Folgt der neue Fehler dem, prüft ein Unit-Test `conditionCall()` des Fehlers wie der Warnung (BL-158).
    3. **Backlog.** `BACKLOG.md` ist in dieser Phase nicht Reviewer-Pfad. Der Chunk `counts` in Abschnitt 2 der Berichtsvorlage hat denselben Fehler wie `boot` vor M4q (Kontext); er gehört nicht zu M4q (Nr. 4.1 nennt nur `boot`). Das Code-Review M4q trägt ihn als neuen Backlog-Eintrag ein.
    4. **Betreiber:**
       - Lesung der CRAN Repository Policy für ANK-96 (Nr. 9.2);
       - der Wortlaut von Nr. 1.2 zu Faktoren mit fehlender Stufe (Nr. 2.4);
       - der Chunk `counts` (Nr. 15.3).

## Konsequenzen

- **Plan.** PLAN-REVIEW M4q, Runde 1, endet mit PASS. Die Befunde E1 bis E6 sind minor und hier entschieden (Nr. 2.4, Nr. 11 bis 13).
- **BUILD und Code-Review.** BUILD folgt `PLAN.md` und diesem ADR; wo beide abweichen, gilt das ADR. Das Code-Review M4q prüft gegen Nr. 1 bis 13, ausdrücklich gegen Nr. 11 (Sortierung, Zahlformat), weil die Abnahmetests beides nicht prüfen (Nr. 7.7).
- **Abnahmetests und QA.** Abnahme- und QA-Tests bleiben unverändert. Nr. 2.4 berührt keinen Abnahmetest; Nr. 12.3 erhält QA-M1d-FUZZ-2.
- **Anker.** ANK-36 und ANK-96 stehen vor `plan/M4q`; golden-adr ist nicht berührt.
- **Messwerte.** Die Werte im Kontext sind Proben des Reviewers am Stand done/M4p, weder Ergebnisse des Builders noch Referenzwerte für Tests.
