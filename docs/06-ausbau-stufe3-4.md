<!-- projektierung_llmsa/ausbau/block1/repo/docs/06-ausbau-stufe3-4.md -->
# 06 — Fachspezifikation Ausbau, Stufe 3 und 4 (M5, M6)

Gilt zusammen mit `01-fachspezifikation.md` (Prüfstandard §2, Schnittstellenregel §4, Konventionen §5), `05-ausbau-stufe1-2.md` und ADR-069. Die Meilensteine dieser Datei stehen im Manifest zwischen denen aus `05-ausbau-stufe1-2.md`; es gilt die Reihenfolge des Manifests. In dieser Fassung sind M6a und M5a beschrieben; weitere Abschnitte kommen mit ihrer Projektierung dazu.

Jeder Abschnitt nennt seinen Vergleichsstand. Verweise der Form „§M4a“ meinen einen Abschnitt in `05-ausbau-stufe1-2.md`, Verweise der Form „§M6a“ und „§M5a“ einen Abschnitt dieser Datei.

---

## M6a — Datenaustausch: JSONL-Format `llmsa-run-v1`, `msa_write_jsonl()`, `msa_read_jsonl()`, `msa_export_plan()` und ein Protokollierer für Python

Ergebnis in einem Satz: Ein versioniertes JSONL-Format verbindet Pipelines außerhalb von R mit dem Paket: `msa_export_plan()` schreibt den Plan, ein Protokollierer für Python (nur Standardbibliothek) schreibt je Aufruf eine Zeile, `msa_read_jsonl()` prüft die Datei gegen Format, Plan und Siegel und gibt einen Lauf zurück, und `msa_write_jsonl()` schreibt einen Lauf in demselben Format.

Vergleichsstand in diesem Abschnitt ist Version 0.3.0 (Commit `8f02cd1`). Betreiberentscheidungen dazu: ADR-069 (gemeinsame Regeln in Nr. 3 bis Nr. 9, dieser Meilenstein in Nr. 14). Verweise der Form „§M4a“ meinen `docs/05-ausbau-stufe1-2.md`.

- **K-M6a-1:** Für Läufe aus `msa_run()` und aus `as_msa_runs()` mit Zahlen, Text oder Wahrheitswerten in `value`, mit fehlenden Werten und mit Text, der Anführungszeichen, Zeilenumbrüche und Nicht-ASCII-Zeichen enthält, ergibt das Lesen der mit `msa_write_jsonl()` geschriebenen Datei einen Lauf, der dem geschriebenen in Spaltennamen, Spaltenfolge und jedem Wert gleicht, in den Spaltentypen nach §M6a Nr. 2.6. (Prüfweg: Test)
- **K-M6a-2:** Für jede Regel aus §M6a Nr. 1.5 und Nr. 1.6 endet `msa_read_jsonl(strict = TRUE)` an einer sonst gültigen Datei mit genau einer verletzenden Zeile mit einem benannten Fehler, der die Zeilennummer und das Feld nennt; mit `strict = FALSE` fehlt genau diese Zeile im Ergebnis und steht mit Zeilennummer, Feld und Befundcode im Attribut `problems` (Eigenschaftstest über Regeln, Felder und Positionen in der Datei). (Prüfweg: Test)
- **K-M6a-3:** Für jede Zeile der Fallliste nach §M6a Nr. 1.8 ist das Urteil von `msa_read_jsonl(strict = FALSE)` (angenommen oder verworfen) gleich dem Urteil eines Validators für JSON Schema 2020-12 am ausgelieferten Schema `inst/schema/llmsa-run-v1.schema.json`. (Prüfweg: Test)
- **K-M6a-4:** Ein mit `msa_export_plan(seal = )` exportierter Plan, den das ausgelieferte Beispielskript in Python mit dem Protokollierer gegen eine Modell-Attrappe abarbeitet, ergibt mit `msa_read_jsonl(plan = , seal = )` einen Lauf mit genau einer Zeile je geplantem Aufruf und null Zeilen in `problems` und `missing`; je Zeile sind `prompt_hash` und `prompt_sha256` aus Python gleich den Werten, die R für den Plan gerechnet hat. (Prüfweg: Test)
- **K-M6a-5:** `inst/python/llmsa_logger.py` importiert nur Module der Standardbibliothek von Python, geprüft am Syntaxbaum der Datei gegen `sys.stdlib_module_names`. (Prüfweg: Test)
- **K-M6a-6:** Die Feldnamen des Schemas sind die zwanzig Spaltennamen eines Laufs aus `msa_run()` und die fünf Felder `schema_version`, `status`, `status_detail`, `prompt_sha256` und `testset_seal`, sonst keine. (Prüfweg: Test)
- **K-M6a-7:** Mit `seal` nimmt `msa_read_jsonl()` eine Zeile genau dann an, wenn ihr Feld `testset_seal` der Gesamthash des Siegels ist; jede andere Zeile steht mit ihrer Zeilennummer, dem Feld `testset_seal` und dem Code `seal_mismatch` in den Befunden. (Prüfweg: Test)

### Festlegungen zu den Kriterien

**Nr. 1, Format `llmsa-run-v1` (K-M6a-2, K-M6a-3, K-M6a-6).**

1. Eine Datei ist UTF-8 ohne BOM; jede Zeile ist ein JSON-Objekt und beschreibt einen Aufruf. Zeilenende ist LF; der Leser nimmt auch CRLF. Zeilen, die nur Leerraum enthalten, überspringt der Leser; sie zählen in der Zeilennummer mit.
2. Felder, die Format und Store gemeinsam haben, heißen wie im Store und bedeuten dasselbe (§M4c Nr. 1.1). Fünf Felder gibt es nur im Format.

   | Feld | JSON-Typ | Regel |
   |---|---|---|
   | `schema_version` | Zeichenkette | Pflicht; der Wert `llmsa-run-v1` |
   | `run_id` | Zeichenkette oder null | wo belegt, in der Datei eindeutig |
   | `timestamp`, `finished_at` | Zeichenkette oder null | Zeitstempel nach Nr. 1.4 |
   | `block` | ganze Zahl | Pflicht; ab 1 |
   | `position` | ganze Zahl oder null | ab 1 |
   | `item_id`, `prompt_id`, `model_id` | Zeichenkette | Pflicht |
   | `rep` | ganze Zahl | Pflicht; ab 1 |
   | `model`, `response`, `error`, `arm`, `nonce` | Zeichenkette oder null | |
   | `prompt_hash` | Zeichenkette oder null | 32 Hexadezimalziffern in Kleinbuchstaben |
   | `value` | Zahl, Zeichenkette, Wahrheitswert oder null | je Datei ein Typ |
   | `latency_s` | Zahl oder null | ab 0 |
   | `meta` | Zeichenkette oder null | ein JSON-Objekt als Text, wie im Store |
   | `http_status` | ganze Zahl oder null | 100 bis 599 |
   | `request_hash`, `prompt_sha256`, `testset_seal` | Zeichenkette oder null | 64 Hexadezimalziffern in Kleinbuchstaben |
   | `status` | Zeichenkette oder null | einer der elf Codes aus §M4a Nr. 1 |
   | `status_detail` | Zeichenkette oder null | |
   | Namen mit dem Präfix `x_` | Zahl, Zeichenkette, Wahrheitswert oder null | eigene Felder; je Feld und Datei ein Typ |

3. `meta` bleibt Text, weil der Store es so führt und nur so die Rundreise zeichengleich ist; wer in Python das Objekt braucht, liest den Text als JSON. Welche Felder von `meta` das Paket auswertet, steht in Nr. 4.5. `prompt_sha256` ist die SHA-256 über dieselben Bytes wie `prompt_hash` (der Prompt in UTF-8 mit einem angehängten LF, ADR-063 Nr. 4). `value` ist in dieser Fassung ein einzelner Wert; Objekte und Listen sind kein gültiger Wert.
4. *Zeitstempel:* Datum und Uhrzeit mit Zonenangabe nach dem Muster `^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}(\.[0-9]+)?(Z|[+-][0-9]{2}:?[0-9]{2})$`. Der Store schreibt die Zone als `+0100`; der Leser bringt `+01:00` und `Z` in diese Form und lässt den Rest der Zeichenkette, wie er ist.
5. *Regeln je Zeile* (Befundcode in Klammern): (a) Die Zeile ist ein gültiges JSON-Objekt (`invalid_json`, Feld `NA`). (b) `schema_version`, `block`, `item_id`, `prompt_id`, `model_id` und `rep` sind vorhanden und nicht null (`missing_field`). (c) Mindestens eines der Felder `response`, `value`, `error` und `status` ist belegt (`missing_field`, Feld `response`). (d) Jedes Feld hat den Typ der Tabelle; eine Zahl ohne Nachkommaanteil gilt als ganze Zahl, auch in der Schreibweise `1.0`, und ein Wahrheitswert ist keine Zahl (`wrong_type`). (e) Jeder Wert liegt im Bereich oder entspricht dem Muster der Tabelle (`invalid_value`). (f) Die Zeile enthält kein Feld, das weder in der Tabelle steht noch mit `x_` beginnt (`unknown_field`). Hat eine Zeile mehrere Befunde, gilt der erste in dieser Folge, bei mehreren Feldern das erste in der Folge der Zeile.
6. *Regeln über die Datei:* (g) Ein belegter Wert von `run_id` kommt nur einmal vor (`duplicate_run_id`). (h) Die Kombination aus `block`, `item_id`, `prompt_id`, `model_id`, `rep` und `arm` kommt nur einmal vor (`duplicate_call`, Feld `rep`). (i) Die belegten Werte von `value` und von jedem eigenen Feld haben in der Datei denselben JSON-Typ (`wrong_type`). Den Befund trägt jeweils die spätere Zeile.
7. Das Schema `inst/schema/llmsa-run-v1.schema.json` (JSON Schema, Entwurf 2020-12) drückt die Regeln (b) bis (f) aus; die Regeln (g) bis (i) kann ein Schema nicht ausdrücken, sie stehen in seiner Beschreibung. Es nennt in `$id` den Namen `llmsa-run-v1` und enthält keine Schlüsselwörter, die ein Validator nur als Anmerkung behandelt (`format`).
8. *Fallliste des Abnahmetests zu K-M6a-3:* gültige Zeilen (nur die Pflichtfelder und `response`; alle 25 Felder belegt; jedes freiwillige Feld mit null; ein eigenes Feld; `rep` als `1.0`; jede der drei Schreibweisen der Zone) und ungültige Zeilen (je Regel (b) bis (f) mindestens eine; je Feld der Tabelle eine mit falschem Typ; je Bereich und Muster eine knapp außerhalb). Die Liste enthält keine Verstöße gegen (g) bis (i). Der Abnahmetest ruft den Validator über `python3` auf (`jsonschema.Draft202012Validator`) und schlägt ohne ihn fehl.

**Nr. 2, Schreiben und Lesen in R (K-M6a-1, K-M6a-2).**

1. Signaturen: `msa_write_jsonl(runs, path)` und `msa_read_jsonl(path, strict = TRUE, plan = NULL, seal = NULL)`. Beide brauchen jsonlite; ohne das Paket enden sie mit einem benannten Fehler, der es nennt.
2. `msa_write_jsonl()` schreibt die Datei neu und gibt `path` unsichtbar zurück. Jede Zeile beginnt mit `schema_version`; danach folgen die Spalten von `runs` in ihrer Folge, fehlende Werte als `null`. Spalten, die weder in der Tabelle stehen noch mit `x_` beginnen, sind ein benannter Fehler, der sie nennt; ebenso eine Spalte, deren Werte nicht zum Typ des Felds passen, eine nicht endliche Zahl und eine Zeile, die Regel (c) verletzt. Der Schreiber schreibt keine Datei, die der Leser verwirft.
3. Zahlen schreibt er so, dass das Lesen dieselbe Gleitkommazahl ergibt (17 signifikante Stellen, ganze Zahlen ohne Dezimalpunkt), unabhängig von `options(scipen)` und `options(OutDec)`. Text schreibt er in UTF-8 mit den Maskierungen von JSON.
4. `msa_read_jsonl()` gibt einen Lauf zurück (über `as_msa_runs()`). Seine Spalten sind die Felder, die in mindestens einer angenommenen Zeile vorkommen, in der Folge ihres ersten Auftretens und ohne `schema_version`; ein Feld, das einer Zeile fehlt, ist dort `NA`.
5. Mit `strict = TRUE` endet der Aufruf beim ersten Befund mit einem benannten Fehler der Form `line <n>, field <name>: <code>`. Mit `strict = FALSE` lässt er die Zeilen mit Befund weg und warnt einmal mit ihrer Zahl. In beiden Fällen trägt das Ergebnis das Attribut `problems`, eine Tabelle mit `line`, `field` und `problem`, ohne Befund mit null Zeilen.
6. *Spaltentypen beim Lesen:* `block`, `position`, `rep` und `http_status` ganze Zahlen; `latency_s` Gleitkommazahl; `value` und eigene Felder nach dem JSON-Typ ihrer Werte (Zahl als Gleitkommazahl, Zeichenkette als Text, Wahrheitswert als Wahrheitswert, ohne jeden belegten Wert als Wahrheitswert); alles andere Text. Die Rundreise ändert deshalb nur eines: Eine ganzzahlige Spalte `value` oder ein ganzzahliges eigenes Feld kommt als Gleitkommazahl zurück. Verglichen wird in K-M6a-1 je Spalte mit `identical()`; Zeilennamen und das Attribut `design` gehören nicht zum Vergleich, und die Läufe des Tests haben in `value` mindestens einen belegten Wert.

**Nr. 3, Plan und Siegel (K-M6a-4, K-M6a-7).**

1. Signatur: `msa_export_plan(design, path, render = TRUE, seal = NULL)`. `design` kommt aus `msa_design()` oder `msa_arms()`. Die Datei hat je geplantem Aufruf eine Zeile, geordnet nach `block` und `position`, mit `schema_version` (der Wert `llmsa-plan-v1`), `run_id` (`<block>-<position>`, wie `msa_run()` sie bildet), `block`, `position`, `item_id`, `prompt_id`, `model_id`, `rep`, `model`, `prompt` (der gerenderte Prompt; mit `render = FALSE` fehlt das Feld), `prompt_hash`, `prompt_sha256` und, wo der Plan sie hat, `arm`, `arm_seed`, `arm_temperature` und `arm_nonce`. Ohne digest endet der Aufruf mit einem benannten Fehler.
2. Mit `seal` (ein Siegel vom Typ `testset` oder der Pfad seiner Datei, §M4j) trägt jede Zeile des Plans den Gesamthash des Siegels im Feld `testset_seal`. Der Protokollierer übernimmt das Feld in jede Zeile, die er für diesen Plan schreibt. So nennt jede Zeile des Laufs die gesiegelte Menge von Testfällen, für die der Plan erstellt wurde; ob der Inhalt zum Siegel passt, prüft `msa_verify_seal()`.
3. `msa_read_jsonl(plan = )` nimmt einen Plan oder den Pfad einer mit `msa_export_plan()` geschriebenen Datei; eine fehlerhafte Plandatei ist immer ein benannter Fehler. Der Leser sucht zu jeder Zeile die Planzeile mit gleichem `block`, `item_id`, `prompt_id`, `model_id`, `rep` und, wo der Plan die Spalte hat, `arm`. Ohne Planzeile ist der Befund `not_in_plan` (Feld `rep`). Weichen ein belegtes `run_id`, `prompt_hash` oder `prompt_sha256` der Zeile vom Plan ab, ist der Befund `plan_mismatch` mit diesem Feld.
4. Das Ergebnis trägt dann den Plan als Attribut `design` (wie `as_msa_runs(design = )`), `position` aus dem Plan, wo die Zeile keine nennt, und das Attribut `missing`: die Planzeilen ohne angenommene Zeile, bei einem vollständigen Lauf mit null Zeilen. Fehlende Aufrufe sind kein Befund; `msa_failures()` zählt sie als `not_run`.
5. `msa_read_jsonl(seal = )` nimmt ein Siegel oder den Pfad seiner Datei und prüft jede Zeile nach K-M6a-7. Ein Siegel anderen Typs als `testset` ist ein benannter Fehler.
6. Die Folge der Prüfungen je Zeile ist: Regeln (a) bis (f), dann (g) bis (i), dann Plan, dann Siegel.

**Nr. 4, Protokollierer für Python (K-M6a-4, K-M6a-5).**

1. `inst/python/llmsa_logger.py` ist eine einzelne Datei für Python ab 3.10 und nutzt nur die Standardbibliothek. Das Paket ruft Python nie auf; `SystemRequirements` in `DESCRIPTION` bleibt leer.
2. Schnittstelle: `read_plan(path)` gibt die Zeilen einer Plandatei als Liste von Wörterbüchern zurück und prüft `schema_version`. `RunLogger(path)` hängt Zeilen an eine Datei an. `logger.call(row, prompt_text=None)` ist ein Kontextmanager, synchron und asynchron; `row` ist eine Planzeile oder ein Wörterbuch mit den Pflichtfeldern. Im Block meldet `rec.set_response(text, value=None, meta=None, status=None)` das Ergebnis. `llmsa_trace(logger)` ist ein Decorator für Funktionen, die zu einer Planzeile den Text oder Text und `meta` zurückgeben. `merge_logs(paths, out)` fügt Dateien mehrerer Prozesse zusammen.
3. Je Aufruf schreibt der Protokollierer eine Zeile: die Felder der Planzeile, die das Format kennt, `timestamp` beim Eintritt und `finished_at` beim Verlassen des Blocks in der Form des Stores, `latency_s`, `prompt_hash` und `prompt_sha256` aus dem tatsächlich verwendeten Text (`prompt_text`, sonst `prompt` der Planzeile) mit `hashlib` und das Gemeldete. Endet der Block mit einer Ausnahme, schreibt er eine Zeile mit `error` (Klasse und Meldung der Ausnahme) und reicht die Ausnahme weiter; endet er ohne Meldung, schreibt er `error` mit dem Text `No response recorded.`.
4. Das Anhängen ist sicher bei mehreren Threads (eine Sperre, ein Schreibvorgang je Zeile, danach Leeren des Puffers). Bei mehreren Prozessen schreibt jeder Prozess in eine eigene Datei.
5. `meta` nimmt der Protokollierer als Wörterbuch und schreibt es als JSON-Text. Das Paket wertet darin diese Namen aus, dieselben, die `backend_openai_compatible()` schreibt: `finish_reason`, `id`, `model_snapshot`, `provider`, `system_fingerprint`, `usage` (mit `prompt_tokens_details.cached_tokens`), `seed` und `temperature`. Vor dem Schreiben entfernt er auf jeder Ebene Schlüssel, die ohne Beachtung der Groß- und Kleinschreibung `authorization`, `proxy-authorization`, `api-key`, `api_key`, `apikey`, `x-api-key`, `cookie` oder `set-cookie` heißen. Mehr schreibt er nicht: keine Header, keine Umgebungsvariablen.
6. `inst/python/example_split_execution.py` liest einen Plan, ruft je Zeile eine Modell-Attrappe auf (eine feste Funktion der Planzeile, ohne Netz) und protokolliert; Aufruf: `python3 example_split_execution.py <plan.jsonl> <runs.jsonl>`. Der Abnahmetest zu K-M6a-4 nutzt genau dieses Skript; sein Plan enthält Prompts mit Nicht-ASCII-Zeichen, Anführungszeichen und Zeilenumbrüchen.

### Dokumentation in diesem Meilenstein (Code-Review, kein eigenes Kriterium)

- `?msa_read_jsonl` und `?msa_write_jsonl`: die Feldtabelle, die Regeln mit ihren Befundcodes, die Spaltentypen, der Satz zu `meta`. `?msa_export_plan`: die Felder der Plandatei, `render`, `seal`.
- `vignettes/llmsa.Rmd`: ein Abschnitt zur Ausführung außerhalb von R (Plan exportieren, in Python abarbeiten, lesen, auswerten); der Python-Teil wird gezeigt und nicht ausgeführt.
- Kopfkommentar von `llmsa_logger.py`: Zweck, Format, ein Beispiel, die Liste der entfernten Schlüssel.
- `NEWS.md`: je ein Eintrag für die drei Funktionen, das Schema und den Protokollierer. `_pkgdown.yml`: die drei neuen Exporte.
- Die Beispieldateien unter `inst/extdata/llmsa-jsonl_<Datum der Erzeugung>/` (`example_plan.jsonl`, `example_runs.jsonl`, `SHA256SUMS`, `QUELLE.txt`) sind mit dem Beispielskript erzeugt und haben zusammen höchstens vierzig Zeilen; `QUELLE.txt` nennt Befehl und Datum.
- Für alle neuen Texte gilt ADR-069 Nr. 5.

### Tests und Prüfzeit

- Regeln: ADR-069 Nr. 6 bis Nr. 9.
- Die Abnahmetests zu K-M6a-3, K-M6a-4 und K-M6a-5 brauchen `python3` ab 3.10, der zu K-M6a-3 dazu das Modul `jsonschema`; sie schlagen ohne beides fehl und laufen im Mutationslauf mit.
- Blöcke unter `tests/testthat/`, die `python3` aufrufen, beginnen mit `skip_in_cran_like_check()` und überspringen, wenn `python3` fehlt; sie laufen in einer Prüfung wie auf CRAN nie. Die Tests des Protokollierers sind `unittest`-Dateien unter `tests/testthat/python/` und werden aus einem solchen Block gestartet: Anhängen aus mehreren Threads, Ausnahme im Block, Block ohne Meldung, entfernte Schlüssel in `meta`, `merge_logs()`, der asynchrone Kontextmanager.
- Jeder Aufruf von `python3` aus einem Test oder Abnahmetest setzt die Option `-B`: Die Tests laden das Paket aus dem Quellbaum, und ohne die Option legte Python beim Import des Protokollierers ein Verzeichnis `__pycache__` unter `inst/python/` oder `tests/testthat/python/` an. `.Rbuildignore` schließt Verzeichnisse `__pycache__` und Dateien auf `.pyc` aus, damit ein solcher Rest nie im gebauten Paket liegt.
- In einer Prüfung wie auf CRAN laufen die drei Exporte in den Beispielen ihrer Hilfeseiten (nur mit jsonlite und digest, nur nach `tempfile()`) und in mindestens einem Block je Export ohne den Aufruf zum Überspringen; ein Block liest `example_runs.jsonl` mit `strict = TRUE` und vergleicht `SHA256SUMS`. Zusammen mit dem Vignettenabschnitt lokal höchstens rund 1,5 s.
- Kein Test dieses Meilensteins rechnet einen Fit, rendert einen Bericht, baut das Paket oder sendet eine Anfrage ins Netz.

### Dateien

Unter `R/` entsteht `jsonl.R`; keine bestehende Datei unter `R/` ändert sich, SHA-256 kommt aus dem Helfer in `R/seal.R` (ADR-069 Nr. 2). Dazu `inst/schema/llmsa-run-v1.schema.json`, `inst/python/llmsa_logger.py`, `inst/python/example_split_execution.py`, `inst/extdata/llmsa-jsonl_<Datum der Erzeugung>/`, `tests/testthat/python/`, `man/` (aus roxygen), `NAMESPACE`, `vignettes/llmsa.Rmd`, `tests/testthat/`, `NEWS.md`, `_pkgdown.yml` und zwei Zeilen in `.Rbuildignore` (Tests und Prüfzeit). Schema und Beispieldateien sind Golden-Dateien: Das Gate golden-adr verlangt im selben Diff ein ADR; es ist das ADR des Builders zu diesem Meilenstein. Die Größengrenzen aus `ANK-TOL.data_size` gelten. ANK-02 ändert sich nicht: Neue Exporte und neue Argumente am Ende bestehen die Obermengenprüfung ohne Änderung des Snapshots (ADR-069 Nr. 3).

### Backlog in diesem Meilenstein

- Kein Eintrag.

### Nicht in M6a

- Eine Fassung der statistischen Auswertung in Python oder einer anderen Sprache (`docs/00-vision.md`).
- Objekte und Listen als `value`; eigene Felder für das, was in `meta` steht: eine spätere Fassung des Formats.
- Ein Schema für die Plandatei; ein Aufruf von Python aus R; ein Paket für Python auf einem Paketindex.
- Senden von Anfragen, Wiederholungen und Zeitgrenzen im Protokollierer: Er protokolliert, was die Pipeline tut.

### Release-Bedingungen (Betreiber)

- Vor dem Start: M4j ist abgenommen und gepusht, die Prüfung auf drei Betriebssystemen für diesen Stand grün. Die lokale `toolchain.json` nennt `python3` und das Modul `jsonschema` mit ihren Versionen; installiert wird dafür nichts. `GOLDEN_PATH_REGEX` enthält `^inst/schema/` (`docs/gates-auswahl.md` §9.2). In `orchestrator/config.env` steht `AUTONOMY_LEVEL=0`.
- Nach DONE: Die Prüfung auf drei Betriebssystemen und der Bau der Dokumentationsseite sind grün (BL-138).
- Vor der nächsten Veröffentlichung: eine Prüfung des gebauten Pakets auf win-builder zeigt keine Meldung zu den Dateien unter `inst/python/` und `inst/schema/`.

---

## M5a — Versionsvergleich und Änderungskontrolle: `msa_bridge_plan()`, `msa_bridge()`, `msa_bridge_n()` und `msa_bridge_report()`

Ergebnis in einem Satz: `msa_bridge()` vergleicht nach einer Änderung an Modell oder Prompt zwei Läufe auf denselben Items, gepaart je Item, gegen eine Grenze, die `msa_bridge_plan()` vor dem neuen Lauf festgelegt und gesiegelt hat, neben der Grundlinie zweier Läufe derselben Version; `msa_bridge_n()` rechnet den Annahmeplan dazu, und `msa_bridge_report()` erzeugt den Bericht.

Vergleichsstand in diesem Abschnitt ist Version 0.3.0 (Commit `8f02cd1`). Betreiberentscheidungen dazu: ADR-069 (gemeinsame Regeln in Nr. 3 bis Nr. 9, dieser Meilenstein in Nr. 16). Verweise der Form „§M4a“ meinen `docs/05-ausbau-stufe1-2.md`.

- **K-M5a-1:** `msa_bridge()` gibt für die Daten aus `ankerRef: ANK-102` mittlere Differenz, Standardabweichung, Übereinstimmungsgrenzen und Intervall der mittleren Differenz, für die Daten aus `ankerRef: ANK-103` die Übereinstimmungsgrenzen bei Replikaten und für das Beispiel aus `ankerRef: ANK-106` das Score-Intervall der gepaarten Differenz so wieder, wie die Anker sie nennen, je innerhalb der dort genannten Toleranz. (Prüfweg: Test)
- **K-M5a-2:** Auf den Fällen nach §M5a Nr. 4.9 gleichen der Äquivalenztest zwei einseitigen `stats::t.test()`, der Symmetrietest auf Tafeln ohne leere Paare `stats::mcnemar.test(correct = FALSE)`, der Test auf Randhomogenität `irr::stuart.maxwell.mh()` und `DescTools::StuartMaxwellTest()` und der exakte Test der diskordanten Paare `stats::binom.test()`, je innerhalb `ankerRef: ANK-TOL.package_compare`, und das Score-Intervall gleicht `PropCIs::scoreci.mp()` innerhalb `ankerRef: ANK-TOL.iterative`. (Prüfweg: Test)
- **K-M5a-3:** Auf der Tafel mit leeren Paaren aus `ankerRef: ANK-104` gleichen Statistik, Freiheitsgrade und p-Wert des Symmetrietests dem von Hand gerechneten Anker innerhalb `ankerRef: ANK-TOL.arithmetic`. (Prüfweg: Test)
- **K-M5a-4:** Nur gültige Pläne laufen durch: `msa_bridge_plan()` weist eine ordinale oder binäre Zielgröße ohne `q0` und eine Itemzahl ohne Annahmezahl ab; `msa_bridge()` weist einen Plan ab, dessen Inhalt nach dem Siegeln geändert wurde, dessen Siegel nicht vor dem ersten Aufruf des neuen Laufs oder des zweiten Laufs der alten Version entstand oder dessen Items im Lauf fehlen, je mit einem benannten Fehler; ein gültiger Plan läuft durch (§M5a Nr. 1 und Nr. 2). (Prüfweg: Test)
- **K-M5a-5:** Bei ordinaler und binärer Zielgröße ist die Entscheidung `pass`, wenn die Zahl geänderter Items höchstens die Annahmezahl des Plans ist, und `fail` ab einem Item mehr; bei numerischer Zielgröße ist sie `pass` genau dann, wenn der p-Wert des Äquivalenztests unter 1 − `conf_level` liegt; ohne Plan gibt `msa_bridge()` dieselben Schätzwerte zurück und als Entscheidung `not planned`. (Prüfweg: Test)
- **K-M5a-6:** `msa_bridge_n()` gibt für die Pläne aus `ankerRef: ANK-105` dieselbe Itemzahl und Annahmezahl, denselben Abbruchpunkt und je Rate dieselbe Annahmewahrscheinlichkeit und mittlere Fallzahl wie der Anker, und Itemzahl und Annahmezahl erfüllen die zwei Bedingungen aus §M5a Nr. 5.2 in der Nachrechnung mit `stats::pbinom()`, während die nächstkleinere Itemzahl sie verletzt. (Prüfweg: Test)
- **K-M5a-7:** Der mit `msa_bridge_report()` erzeugte HTML-Bericht nennt Typ, Grenze, Itemzahl, Annahmezahl, Siegel und Entscheidung des Plans und jede Zahl aus den Tabellen des Ergebnisses von `msa_bridge()` in den Formaten von §M5a Nr. 6.2. (Prüfweg: Test)

### Festlegungen zu den Kriterien

**Nr. 1, Plan (K-M5a-4).**

1. Signatur: `msa_bridge_plan(items, margin, type = c("numeric", "ordinal", "binary"), conf_level = 0.95, q0 = NULL, power = 0.8, sealed_by)`. `items` sind die `item_id` der Items, die der neue Lauf umfasst (eindeutig, mindestens zwei). `margin` hat keine Vorgabe: Das Paket gibt keine Grenze vor.
2. *Numerisch:* `margin` ist die Äquivalenzgrenze Δ über null für die mittlere Differenz, in der Einheit der Werte. `q0` und `power` bleiben unbenutzt und stehen als `NA` im Plan.
3. *Ordinal und binär:* `margin` ist die größte noch annehmbare Rate geänderter Items q_max. `q0` ist Pflicht: die Rate geänderter Items zwischen zwei Läufen derselben Version (Grundlinie), mit 0 < `q0` < `margin` < 1. Die Annahmezahl c ist die größte Zahl, für die `pbinom(c, n, margin)` höchstens 1 − `conf_level` ist, bei n gleich der Zahl der Items; gibt es keine, endet der Aufruf mit einem benannten Fehler, der die kleinste Itemzahl mit Annahmezahl nennt. Der Plan nennt dazu `power_at_q0` (`pbinom(c, n, q0)`) und `n_required` (die Itemzahl aus `msa_bridge_n(margin, 1 - conf_level, q0, power)`); liegt `power_at_q0` unter `power`, warnt der Aufruf einmal und nennt `n_required`.
4. Das Ergebnis ist eine Liste der Klasse `msa_bridge_plan` mit `type`, `margin`, `conf_level`, `q0`, `power`, `n`, `c`, `power_at_q0`, `n_required`, `items` und `seal`. Gesiegelt (Typ `plan`, §M4j) wird die Tabelle mit je Item einer Zeile und den Spalten `item_id`, `type`, `margin`, `conf_level`, `q0`, `power` und `c`; jede Änderung an einem Item oder einer Festlegung ändert so den Hash.
5. Ein Hash belegt den Inhalt des Plans, nicht seinen Zeitpunkt; für `created_at` gilt §M4j Nr. 4.3.

**Nr. 2, Vergleich: Eingaben, Planprüfung, Schätzmodus (K-M5a-4, K-M5a-5).**

1. Signatur: `msa_bridge(runs_a, runs_b, plan = NULL, runs_a2 = NULL, critical = NULL, type = NULL, levels = NULL, conf_level = 0.95, loa_level = 0.95)`. `runs_a` ist der Lauf der alten Version, `runs_b` der Lauf der neuen, `runs_a2` ein zweiter Lauf der alten Version. Jeder Lauf enthält genau ein `model_id`, ein `prompt_id` und höchstens einen Versuchsarm; sonst endet der Aufruf mit einem benannten Fehler.
2. Mit `plan` kommen `type` und `conf_level` aus dem Plan; die gleichnamigen Argumente müssen dann fehlen oder dasselbe nennen. `levels` nennt bei ordinaler Zielgröße die Stufen in ihrer Ordnung, bei binärer genau zwei Stufen; die zweite ist die positive.
3. *Planprüfung, vor jeder Rechnung:* (a) Der Inhalt des Plans passt zu seinem Siegel (`msa_verify_seal()`). (b) `created_at` liegt vor dem ersten `timestamp` von `runs_b` und, wo übergeben, von `runs_a2`; ein Lauf ohne belegte Zeitstempel besteht diese Prüfung nicht. (c) Jedes Item des Plans kommt in `runs_a` und in `runs_b` vor. Jeder Verstoß ist ein benannter Fehler, der die Prüfung nennt. Items der Läufe, die der Plan nicht nennt, bleiben unbeachtet; ihre Zahl steht im Ergebnis.
4. *Ohne Plan* (Schätzmodus) ist `type` Pflicht. Ausgewertet werden die Items, die in `runs_a` und `runs_b` vorkommen. Die Rechnung ist dieselbe; die Entscheidung lautet `not planned`, und Zeitstempel braucht es nicht. So lassen sich auch zwei feste Stufen eines Faktors gepaart vergleichen (zwei Prompts, zwei Modelle); die Schleife über mehrere Paare zeigt die Vignette.
5. Einheit ist das Item. *Numerisch:* Der Wert eines Items in einem Lauf ist das Mittel seiner endlichen Werte; ein Item ohne solchen Wert in einem der zwei Läufe fällt weg und zählt in `n_missing`. *Ordinal und binär:* Der Wert ist die Modalantwort nach §M4d Nr. 3.5 über alle Aufrufe des Items im Lauf.
6. Das Ergebnis ist eine Liste der Klasse `msa_bridge` mit `type`, `decision` (`pass`, `fail` oder `not planned`), `plan` (die geprüften Angaben des Plans oder `NULL`), `n_items`, `items` (je Item die Werte beider Läufe und die Differenz oder das Merkmal „geändert“) und den Tabellen aus Nr. 3 und Nr. 4. Tabellen mit der Spalte `comparison` haben die Zeile `a_b` und, mit `runs_a2`, die Zeile `a_a2` für die Grundlinie, gerechnet auf dieselbe Art; entschieden wird nur an `a_b`.

**Nr. 3, Numerische Zielgröße (K-M5a-1, K-M5a-2, K-M5a-5).**

1. Für die Differenzen d_i (neu minus alt) der Itemwerte, i = 1 bis n: `mean_diff` ist ihr Mittel, `sd_diff_means` ihre Standardabweichung s mit Nenner n − 1. Das Intervall der mittleren Differenz ist `mean_diff` ± t · s/√n mit dem Quantil 1 − (1 − `conf_level`)/2 der t-Verteilung mit n − 1 Freiheitsgraden (`ci_lower`, `ci_upper`).
2. *Übereinstimmungsgrenzen ohne Replikate* (jedes Item hat in beiden Läufen genau einen Wert; Bland & Altman 1986): `mean_diff` ± z · s mit z gleich `qnorm(1 - (1 - loa_level) / 2)` (`loa_lower`, `loa_upper`, `sd_diff` gleich s). Der Aufsatz rechnet mit dem Faktor 2; das entspricht `loa_level = 2 * pnorm(2) - 1`, und so rechnet der Abnahmetest das Beispiel nach.
3. *Übereinstimmungsgrenzen mit Replikaten* (!) (mindestens ein Item hat in einem Lauf mehr als einen Wert; der wahre Wert je Item gilt als fest; Bland & Altman 2007, Abschnitt 3, mit der Berichtigung des Beispiels durch Jones 2019): Mit der Varianz s² der Differenzen der Itemmittel, den Varianzen innerhalb der Items s_a² und s_b² je Lauf (Summe der Abweichungsquadrate um das Itemmittel, geteilt durch die Summe der um eins verminderten Zahlen der Werte je Item) und den mittleren Kehrwerten der Zahl der Werte je Item h_a und h_b ist `sd_diff` die Wurzel aus s² + (1 − h_a) · s_a² + (1 − h_b) · s_b², und die Grenzen sind `mean_diff` ± z · `sd_diff`. Die Formel gilt bis zur Prüfung an der Quelle als ungeprüft (Release-Bedingungen). Replikate gehen nie als unabhängige Paare in die Grenzen ein.
4. *Äquivalenztest* (zwei einseitige Tests, Schuirmann 1987) zur Grenze Δ aus dem Plan: t_1 = (`mean_diff` + Δ)/(s/√n) mit p_1 als oberem Flächenanteil, t_2 = (`mean_diff` − Δ)/(s/√n) mit p_2 als unterem Flächenanteil der t-Verteilung mit n − 1 Freiheitsgraden; `tost_p` ist das Maximum. `tost_lower` und `tost_upper` sind das Intervall der mittleren Differenz zum Niveau 1 − 2 · (1 − `conf_level`). Ohne Plan sind die drei Werte `NA`. Die Hilfeseite sagt, dass ein zweiseitiges 95-%-Intervall innerhalb der Grenze dem Test mit dem Niveau 0,025 entspricht.
5. `$numeric` nennt je Zeile `comparison`, `n`, `n_missing`, `mean_diff`, `sd_diff_means`, `sd_within_a`, `sd_within_b`, `sd_diff`, `loa_lower`, `loa_upper`, `ci_lower`, `ci_upper`, `tost_p`, `tost_lower` und `tost_upper`. Bei n unter 2 sind alle Schätzwerte `NA`, und die Entscheidung ist `fail`.

**Nr. 4, Ordinale und binäre Zielgröße (K-M5a-1, K-M5a-2, K-M5a-3, K-M5a-5).**

1. Ein Item ist *geändert*, wenn sich seine Modalantworten in den zwei Läufen unterscheiden oder wenn es in mindestens einem der Läufe keine Modalantwort aus `levels` hat.
2. `$change` nennt je Zeile `comparison`, `n`, `x` (geänderte Items), `prop_changed`, `upper` (exakte einseitige obere Grenze nach §M4d Nr. 3.1 zu `conf_level`), `wilson_lower` und `wilson_upper` (zweiseitig, beschreibend), `n_no_modal` (Items ohne Modalantwort aus `levels` in mindestens einem Lauf) und, bei ordinaler Zielgröße, `n_far` (Items, deren Modalantworten mehr als eine Stufe auseinanderliegen).
3. *Entscheidung:* `pass`, wenn x der Zeile `a_b` höchstens die Annahmezahl c des Plans ist. Das ist dieselbe Aussage wie `upper` höchstens `margin`.
4. `$table` ist die Tafel der Modalantworten (alt in den Zeilen, neu in den Spalten, in der Folge von `levels`) über die Items mit Modalantwort aus `levels` in beiden Läufen. `$tests` nennt je Test `test`, `statistic`, `df` und `p_value`.
5. *Symmetrietest* (Bowker 1948), `bowker`: Summe von (n_ij − n_ji)²/(n_ij + n_ji) über die Paare i < j mit n_ij + n_ji über null; die Freiheitsgrade sind die Zahl dieser Paare; p-Wert aus der Chi-Quadrat-Verteilung. Ohne ein solches Paar ist die Statistik 0 und der p-Wert `NA`.
6. *Randhomogenität* (Stuart 1955, Maxwell 1970), `stuart_maxwell`: Stufen ohne ein Item in Zeile und Spalte fallen weg; mit den verbleibenden k Stufen ist d der Vektor der Differenzen von Zeilen- und Spaltensumme der ersten k − 1 Stufen und S die Matrix mit S_ii = n_i. + n_.i − 2 n_ii und S_ij = −(n_ij + n_ji); die Statistik ist d′ S⁻¹ d mit k − 1 Freiheitsgraden. Ist S nicht umkehrbar, sind Statistik und p-Wert `NA`.
7. *Binär zusätzlich:* b ist die Zahl der Items mit positiver Modalantwort im alten und negativer im neuen Lauf, c die Zahl in der anderen Richtung, n die Zahl der Items der Tafel. `mcnemar_exact` ist der zweiseitige p-Wert von `stats::binom.test(b, b + c, 0.5)`, bei b + c gleich null `NA`. `$tango` nennt die Differenz der Anteile positiver Items (c − b)/n mit dem Score-Intervall für gepaarte Anteile (!) (Tango 1998): Die Grenzen sind die Lösungen δ von z(δ) = ± `qnorm(1 - (1 - conf_level) / 2)` mit z(δ) = (c − b − nδ)/√(n(2q + δ(1 − δ))), q = (√(B² − 4AC) − B)/(2A), A = 2n, B = −b − c + (2n − c + b)δ und C = −bδ(1 − δ); bei c gleich n ist die obere Grenze 1, bei b gleich n die untere −1. Die Nullstellen werden auf mindestens 1e-10 genau bestimmt. Die Formel gilt bis zur Prüfung an der Quelle als ungeprüft (Release-Bedingungen).
8. `$kappa` nennt Cohens Kappa zwischen den Modalantworten der zwei Läufe, bei ordinaler Zielgröße mit linearen Gewichten, bei binärer ungewichtet (die interne Rechnung aus `R/agreement.R`, die Datei ändert sich nicht). Mit `critical` (eine Tabelle gerichteter Paare nach §M4d Nr. 1.4; `reference` ist hier die Modalantwort des alten, `value` die des neuen Laufs) nennt `$critical` die Zahl der Items mit einem solchen Wechsel.
9. *Fälle des Abnahmetests zu K-M5a-2:* für den Äquivalenztest mindestens drei Datensätze mit verschiedenem n und Δ; für den Symmetrietest und die Randhomogenität mindestens drei Tafeln mit drei bis fünf Stufen ohne leere Paare und ohne leere Stufen; für den exakten Test und das Score-Intervall zehn Fälle, je mit b, c, n und Niveau: (4, 14, 100, 0,95), (14, 4, 100, 0,95), (0, 5, 40, 0,95), (0, 0, 30, 0,95), (7, 7, 60, 0,95), (1, 20, 21, 0,95), (0, 25, 25, 0,95), (3, 9, 50, 0,90), (2, 1, 15, 0,99) und (12, 30, 300, 0,95); darunter b oder c gleich null, b gleich c und c gleich n. BL-136 gilt weiter: `irr` dient hier nur der Randhomogenität.

**Nr. 5, Annahmepläne (K-M5a-6).**

1. Signatur: `msa_bridge_n(q_max, alpha, q0 = NULL, power = NULL, q = NULL)`. Es gilt 0 < `q_max` < 1 und 0 < `alpha` < 1; `q0` und `power` kommen zusammen oder gar nicht, mit 0 < `q0` < `q_max` und 0 < `power` < 1.
2. Ohne `q0` ist c = 0 und n die kleinste ganze Zahl ab ln(`alpha`)/ln(1 − `q_max`). Mit `q0` und `power` ist n die kleinste Itemzahl, für die es eine Annahmezahl gibt, die beide Bedingungen erfüllt: `pbinom(c, n, q_max)` höchstens `alpha` und `pbinom(c, n, q0)` mindestens `power`; c ist die größte Zahl, die die erste Bedingung bei diesem n erfüllt. Gibt es bis n gleich 1 000 000 keinen Plan, endet der Aufruf mit einem benannten Fehler.
3. *Abbruchpunkt:* Mit dem (c + 1)-ten geänderten Item steht die Ablehnung fest (`stop_at` gleich c + 1); der Lauf kann dort enden.
4. Das Ergebnis nennt `n`, `c`, `stop_at`, `p_accept_qmax`, `p_accept_q0` und die Tabelle `curve` mit `q`, `p_accept` (`pbinom(c, n, q)`) und `asn`, der mittleren Fallzahl bei Abbruch nach Nr. 5.3: die Summe von k · C(k − 1, c) · q^(c+1) · (1 − q)^(k−c−1) über k von c + 1 bis n, zuzüglich n · `p_accept`. Ohne `q` enthält die Tabelle `q_max` und, wo angegeben, `q0`.

**Nr. 6, Bericht (K-M5a-7).**

1. Signatur: `msa_bridge_report(x, control_chart = NULL, title = "Bridging report: comparison of two versions", author = "", output_file = NULL, output_format = "html_document", quiet = TRUE)`. `x` kommt aus `msa_bridge()`, `control_chart` aus `msa_control_chart()`. Die Vorlage ist `inst/templates/bridge_report.Rmd`; Rendern, Ausgabedatei und Fehlermeldungen folgen `msa_report()`.
2. Der Bericht enthält in dieser Folge: die Angaben des Plans (Typ, Grenze, Niveau, Itemzahl, Annahmezahl, `q0`, die ersten zwölf Ziffern des Hashes, `created_at`, `sealed_by`) oder den Satz, dass ohne Plan nur geschätzt wurde; die Entscheidung; die Grundlinie neben dem Vergleich; die Tabellen aus Nr. 3 oder Nr. 4; mit `control_chart` dessen Tabelle. Formate: Zählungen als ganze Zahlen ohne Tausendertrennzeichen; Anteile und ihre Grenzen in Prozent mit einer Nachkommastelle; Differenzen, Standardabweichungen, Grenzen und Teststatistiken mit vier signifikanten Stellen (`formatC(x, digits = 4, format = "g")`); p-Werte mit drei Nachkommastellen, unter 0,001 als `< 0.001`; `NA` als `NA`.
3. Der Bericht nennt den Zeitpunkt des Siegels eine Angabe der siegelnden Person (§M4j Nr. 4.3) und enthält keinen Satz, der einer Norm eine Anforderung zuschreibt (ADR-069 Nr. 22).

### Dokumentation in diesem Meilenstein (Code-Review, kein eigenes Kriterium)

- `?msa_bridge`: Einheit, Grundlinie und warum eine Änderungsrate ohne sie wenig sagt; jede Kennzahl mit Formel und Quelle (Bland & Altman 1986 und 2007, Jones 2019, Schuirmann 1987, Bowker 1948, Stuart 1955, Maxwell 1970, Tango 1998, Clopper & Pearson 1934, Wilson 1927); `loa_level`; der Schätzmodus.
- `?msa_bridge_plan`: was festgelegt und was gesiegelt wird; der Satz, dass das Paket keine Grenze vorgibt. `?msa_bridge_n`: die zwei Bedingungen, Abbruchpunkt und mittlere Fallzahl. `?msa_bridge_report`: Inhalt des Berichts.
- `vignettes/llmsa.Rmd`: ein Abschnitt „Change control“ mit Plan, Lauf, Entscheidung und Bericht und dem Vergleich zweier fester Stufen ohne Plan.
- `NEWS.md`: je ein Eintrag für die vier Funktionen. `_pkgdown.yml`: die vier neuen Exporte.
- Für alle neuen Texte gilt ADR-069 Nr. 5.

### Tests und Prüfzeit

- Regeln: ADR-069 Nr. 6 bis Nr. 9.
- Der Abnahmetest zu K-M5a-2 braucht `irr`, `DescTools` und `PropCIs` und schlägt ohne sie fehl; `PropCIs` kommt nicht in `DESCRIPTION`. Unit-Tests unter `tests/testthat/` nutzen `PropCIs` nicht.
- Blöcke unter `tests/testthat/`, die einen Bericht rendern, beginnen mit `skip_in_cran_like_check()`. In einer Prüfung wie auf CRAN laufen `msa_bridge_plan()`, `msa_bridge()` und `msa_bridge_n()` je im Beispiel ihrer Hilfeseite und in mindestens einem Block ohne diesen Aufruf; das Beispiel von `msa_bridge_report()` steht in `\donttest{}`, und ein Block ohne den Aufruf prüft seine Eingaben, ohne zu rendern. Zusammen mit dem Vignettenabschnitt lokal höchstens rund 1,5 s.
- `print()` für Plan, Ergebnis und Annahmeplan hat Unit-Tests.
- Kein Test dieses Meilensteins liest geschützte Dateien, baut das Paket oder rechnet eine Simulation; alle laufen im Mutationslauf mit.

### Dateien

Unter `R/` entstehen `bridge.R` (Plan, Planprüfung, Entscheidung, Annahmepläne, Bericht) und `paired.R` (die gepaarten Kennzahlen aus Nr. 3 und Nr. 4; M4e ruft sie auf); keine bestehende Datei unter `R/` ändert sich (ADR-069 Nr. 2). Dazu `inst/templates/bridge_report.Rmd`, `man/` (aus roxygen), `NAMESPACE`, `vignettes/llmsa.Rmd`, `tests/testthat/`, `NEWS.md` und `_pkgdown.yml`. ANK-02 ändert sich nicht: Neue Exporte und neue Argumente am Ende bestehen die Obermengenprüfung ohne Änderung des Snapshots (ADR-069 Nr. 3).

### Backlog in diesem Meilenstein

- Kein Eintrag; BL-136 gilt als Hinweis (Nr. 4.9).

### Nicht in M5a

- Eine Vorgabe für die Grenze; eine Fallzahlplanung für numerische Zielgrößen.
- Ein Äquivalenztest für die Differenz gepaarter Anteile mit eigener Grenze; die Entscheidung bei binärer Zielgröße fällt an der Zahl geänderter Items.
- Eine Funktion, die alle Paare fester Stufen eines Faktors durchläuft (BL-180).
- Ein Vergleich über mehrere Modelle oder Prompts in einem Aufruf; die Läufe werden vorher geteilt.
- Übereinstimmungsgrenzen für Replikate mit veränderlichem wahrem Wert.

### Release-Bedingungen (Betreiber)

- Vor dem Start: M4d ist abgenommen und gepusht, die Prüfung auf drei Betriebssystemen für diesen Stand grün. Die Quellen zu ANK-103 und ANK-106 liegen lokal unter `reference/quellen/`, und die mit (!) markierten Formeln aus Nr. 3.3 und Nr. 4.7 sind an ihnen geprüft; weicht eine Quelle ab, entscheidet ein ADR vor dem Start. `PropCIs` ist installiert, und die lokale `toolchain.json` führt es mit seiner Version; die Messung zu `ANK-TOL.iterative` (eigene Rechnung gegen das Paket auf den zehn Fällen) ist nachgetragen. In `orchestrator/config.env` steht `AUTONOMY_LEVEL=0`.
- Nach DONE: Die Prüfung auf drei Betriebssystemen und der Bau der Dokumentationsseite sind grün (BL-138).
