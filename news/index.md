# Changelog

## llmsa (development version)

- [`msa_parse_sensitivity()`](https://danielmoj.github.io/llmsa/reference/msa_parse_sensitivity.md)
  reads stored responses with several parsers without making model calls
  or writing a store. It compares failure classifications, resolved
  format errors, new failures and changed values, with optional variance
  decompositions for each parser.
- [`parse_lenient()`](https://danielmoj.github.io/llmsa/reference/parsers.md)
  is an explicitly selected category parser with four independently
  selectable rules: code fences, JSON fields, case folding and synonyms.
  Matching uses the entire extracted text and preserves the spelling of
  the supplied scale labels.
- All parsers now process vectors element by element, including their
  transition warnings, and return unnamed results. Previously, inputs of
  length two could raise an error, return a single `NA`, or return only
  the first element. This correction takes effect immediately; `NULL`,
  length-zero and scalar behavior and the defaults announced for version
  0.4.0 are unchanged.
- [`msa_failures()`](https://danielmoj.github.io/llmsa/reference/msa_failures.md)
  classifies executed and planned calls, separates content failures from
  backend errors, and reports an exact upper bound on the share of
  affected items. It also evaluates refusal detection against supplied
  labels and optionally fits a binary model when event counts and
  separation checks permit it.
- [`msa_report()`](https://danielmoj.github.io/llmsa/reference/msa_report.md)
  accepts `sections`, a list of result objects to display after the
  existing nine sections. Results from
  [`msa_failures()`](https://danielmoj.github.io/llmsa/reference/msa_failures.md)
  add a “Non-evaluable responses” section.

## llmsa 0.3.0

- [`msa_agreement()`](https://danielmoj.github.io/llmsa/reference/msa_agreement.md)
  rejects explicit scales with missing or duplicated entries, comparing
  labels as text and naming each duplicated label in the error. This
  input check takes effect immediately, without a transition warning.
- [`msa_bias()`](https://danielmoj.github.io/llmsa/reference/msa_bias.md)
  preserves the intercept and its t value when a slope underflows in the
  original units. A slope that rounds to zero from a nonzero scaled
  coefficient produces a message naming the regression, also in
  `linearity_note`.
- `msa_bias()$by_condition` is ordered by `model_id` and then
  `prompt_id`, with missing identifiers last in each column. Version
  0.2.0 used the order in which conditions first appeared in the input.
- With two numerically constant targets,
  [`msa_bias()`](https://danielmoj.github.io/llmsa/reference/msa_bias.md)
  explains the undefined R-squared in the same message as the missing
  residual degrees of freedom.
- Section 2 of the validation report displays its missing-results
  sentence as an italic paragraph and retains the labelled counts table
  when runs are supplied.
- [`parse_number()`](https://danielmoj.github.io/llmsa/reference/parsers.md)
  adds `ambiguous = c("warn", "na", "first")`. The default returns the
  previous first-number result and warns when a strict reading would
  reject it. `"na"` requires one freestanding valid number without a
  preceding comparison sign; `"first"` explicitly retains the old
  parser.
- [`parse_choice()`](https://danielmoj.github.io/llmsa/reference/parsers.md)
  warns when `whole_word` is omitted and substring and word matching
  disagree. Explicit `FALSE` and `TRUE` select their previous behavior
  without a transition warning. Neither mode interprets negation.
- [`msa_design()`](https://danielmoj.github.io/llmsa/reference/msa_design.md)
  adds `placeholders = c("warn", "error", "keep")`. Unknown placeholders
  in templates are reported together with their prompt ids; their names
  may contain Unicode letters. Actual item columns remain usable even
  when their names contain spaces or start with digits.
- Prompt substitution now processes each original `{column}` site once.
  Inserted text is never searched again. This can affect field values
  containing braces (`{` or `}`), such as `{column}`, and sites inside
  extra braces, such as `{{text}}`; outer braces remain around the
  inserted value. Prompt bytes remain unchanged from version 0.2.0 when
  field values and column names contain no braces and no substitution
  site is inside extra braces.
- [`msa_design()`](https://danielmoj.github.io/llmsa/reference/msa_design.md)
  rejects missing templates and missing values of fields used by a
  template before substitution or placeholder warnings. Its error names
  affected prompts, fields and items; above ten affected items per
  prompt it lists the first ten and their total count. Missing factor
  levels and `NaN` are included; unused missing fields, empty strings
  and literal `"NA"` are unchanged. This input check takes effect
  immediately.
- `prompt_hash` is now MD5 over the prompt’s UTF-8 bytes plus exactly
  one LF on every operating system. Embedded line endings are preserved.
  Values change under Windows; Linux and macOS retain their previous
  values. Existing stored hashes are kept; resume and evaluation do not
  read them.
- The report shows its missing-bootstrap sentence as an italic paragraph
  and retains the labelled bootstrap table when supplied. It describes
  the selected `R_4s` reading only when that rule is included, and
  explains that metadata labelled “not reported” can appear alongside
  observed values.
- Two derived convergence-sensitivity CSVs keep the ordinal diagnostic
  and performance tables available in the installed package without
  full-run replicates. The validation vignette names its actual data
  source; the CSVs record the source replicate file’s SHA-256. Full-run
  replicate and session files remain in the repository and Zenodo
  archive.
- [`msa_plan()`](https://danielmoj.github.io/llmsa/reference/msa_plan.md)
  retains its endpoint and small-simulation behavior, with additional
  tests for estimates at 0 and 100, invalid estimates, two repetitions
  and single-row printing. An unreachable complex-number check has been
  removed; complex `nsim` still gives its named input error.
- The validation vignette spells out the delta-method MCSE formulas for
  CV and inverse ARL and their sources, and clarifies the caller’s
  obligation to ensure that Westgard comparisons belong to the same run.
  Package help has been regenerated from the package description.
- Known CSV limitation: after `resume = TRUE`, a response consisting of
  exactly the text `"NA"` is read as missing. SQLite stores are not
  affected.
- With an explicit seed,
  [`msa_boot()`](https://danielmoj.github.io/llmsa/reference/msa_boot.md)
  and
  [`msa_design()`](https://danielmoj.github.io/llmsa/reference/msa_design.md)
  restore the caller’s random state, including its absence, on success
  and on error. Bootstrap statistics and the behavior of `seed = NULL`
  are unchanged.
- [`msa_control_chart()`](https://danielmoj.github.io/llmsa/reference/msa_control_chart.md)
  rejects unknown rule names, including incorrect case. When estimating
  a parameter, `n_baseline` must be one finite whole number: at least
  two for an estimated SD, otherwise at least one.
- [`msa_report()`](https://danielmoj.github.io/llmsa/reference/msa_report.md)
  defaults to `output_file = NULL` and writes an automatic target under
  [`tempdir()`](https://rdrr.io/r/base/tempfile.html), with an extension
  chosen by the output format. It returns the actual file path and names
  the normalized temporary directory in its warning. An explicit path
  still selects that path; explicit `NULL` selects a temporary target
  without a transition warning.
- [`?msa_grr`](https://danielmoj.github.io/llmsa/reference/msa_grr.md)
  explains that the model does not estimate the item-by-prompt-by- model
  interaction and includes its variation in Repeatability. The parser
  help documents limits concerning words, units and negation; its JSON
  example checks for jsonlite. The introduction selects whole-word
  matching and an explicit temporary report path.
- [`backend_ellmer()`](https://danielmoj.github.io/llmsa/reference/backends.md)
  requires R 4.3.0 or later. It reads the response from ellmer with `@`
  on an S7 object, and earlier versions of R support `@` only for S4
  objects. Version 0.2.0 had the same requirement without stating it.

The 0.3.x transition announces defaults of `ambiguous = "na"`,
`whole_word = TRUE` and `placeholders = "error"` for version 0.4.0.
Until then, calls use the warning behavior described above. Omitting
`output_file` also warns during 0.3.x, after input and
rendering-prerequisite checks; the report location changes to the
session’s temporary directory immediately.

## llmsa 0.2.0

- Reports of the internal AP1 pipeline no longer carry the label
  `provisional`. Milestone M1 accepted the statistical core, and the
  status line of the AP1 plan now says so. No statistic changes.

- [`msa_control_chart()`](https://danielmoj.github.io/llmsa/reference/msa_control_chart.md)
  adds `r4s = c("range", "westgard")`. The default retains the range
  rule; the Westgard reading requires opposite strict two-SD exceedances
  in adjacent controls. Printing and reports name the selected reading,
  including the original range reading for older objects.

- [`msa_plan()`](https://danielmoj.github.io/llmsa/reference/msa_plan.md)
  retains every fitted repetition in `attr(x, "replicates")` and adds
  Bias, EmpSE and their Monte Carlo standard errors. Singular fits
  remain in every summary. A plan with one prompt has no estimated
  prompt component (`NA`); one simulation has undefined EmpSE and MCSE.
  `nsim` now requires a positive integer instead of accepting unusable
  zero or fractional counts. Failed fits or invalid estimates stop with
  a diagnostic.

- The validation vignette documents the control-chart and simulator
  checks and reads reproducible planning results, including
  prompt-variance CV, exact-zero estimates and an explicitly labelled
  delta approximation for the CV’s MCSE. Building the vignette does not
  rerun the planning study.

- CSV resume preserves text identifiers and responses. Seeded mock
  responses depend on the complete call key, so a new backend reproduces
  an interrupted run. Backend errors and empty responses are recorded
  without calling the parser; interrupts leave the next call available
  for resume.

- Number parsing accepts Unicode minus. JSON field parsing uses
  `jsonlite` to validate the first object and decode a top-level string
  or number. The ellmer adapter retains response model, provider and
  usage metadata.

- Validation reports add optional Westgard rule counts and positions,
  explicit conventions and model limits, all recorded model metadata,
  seed provenance and a canonical SHA-256 hash covering the complete run
  table. Missing metadata and seeds are reported explicitly.

- [`pb_design()`](https://danielmoj.github.io/llmsa/reference/pb_design.md),
  [`msa_robustness()`](https://danielmoj.github.io/llmsa/reference/msa_robustness.md)
  and
  [`msa_boot()`](https://danielmoj.github.io/llmsa/reference/msa_boot.md)
  retain the supplied seed as provenance when used, without changing
  their numerical results.

- `msa_agreement(fleiss = TRUE)` adds Fleiss’ kappa without a standard
  error. Alpha counts excluded units at each scope. Empty items no
  longer count as fully correct, and degenerate Cohen kappas return `NA`
  with a message. References are checked for conflicts and for
  categories outside the scale. Help and reports distinguish the general
  modal tie rule from AP1 decisions.

- [`msa_bias()`](https://danielmoj.github.io/llmsa/reference/msa_bias.md)
  counts excluded pairs, retains empty conditions and supports studies
  with a single reference value. It reports both the handbook regression
  and the unweighted item-mean regression, with a confidence band and a
  handbook verdict checked throughout the reference range. Constant or
  numerically degenerate data have explicit undefined inference.

- The validation vignette computes seeded bias-interval coverage and
  MCSE for both specified scenarios from the loaded package at build
  time.

- [`msa_robustness()`](https://danielmoj.github.io/llmsa/reference/msa_robustness.md)
  accepts `transform = "logit"` for finite proportions strictly between
  zero and one. Effects and response summaries then use the logit scale;
  the default `transform = "none"` preserves existing results.

- The x-axis title of the robustness half-normal plot names the plotting
  convention of Daniel (1959). The help page explains that Lenth’s ME
  and SME are conservative and `alpha` is a nominal significance level.

- New offline `llm-stability` and `clinvar-raters` vignettes recompute
  agreement and latent variance components from reproducible, licensed
  frozen subsets. Data preparation records parsing failures, exclusions,
  selection rules and SHA-256 provenance. Missing answers stay missing;
  the stability article explains the source’s two non-label answer keys.

- The validation vignette reports all four full simulation studies with
  MCSE, dynamically identified component-bias and interval-coverage
  findings, and a separate ordinal convergence sensitivity. Help pages
  describe the observed underestimation of some prompt/model components
  and overcoverage of integer-valued ndc intervals. Core calculations
  and the operator’s simulation files are unchanged.

- Robustness printing and reports now state that no factor exceeding ME
  does not establish pipeline robustness. Every active factor is
  labelled `above ME only` or `also above SME`; results and AP1 bands
  are unchanged.

- [`msa_boot()`](https://danielmoj.github.io/llmsa/reference/msa_boot.md)
  records failed and singular replicates separately as `n_failed` and
  `n_singular`. Percentile intervals retain finite singular refits and
  omit only non-finite values. Printing always reports both counts;
  older objects identify singular counts as not recorded.

- Latent gauge R&R summaries, reports and
  [`?msa_grr`](https://danielmoj.github.io/llmsa/reference/msa_grr.md)
  explain that Repeatability is the residual variance fixed by the link.
  Observed agreement between replicates is available from
  [`msa_agreement()`](https://danielmoj.github.io/llmsa/reference/msa_agreement.md).

- Ordinal fits default to `iter.max = 2000` and `eval.max = 4000`.
  Explicit `control` replaces these limits; direct optimizer options in
  `...` follow
  [`ordinal::clmm()`](https://rdrr.io/pkg/ordinal/man/clmm.html)
  precedence. See
  [`?msa_fit`](https://danielmoj.github.io/llmsa/reference/msa_fit.md).

- The `boot_coverage` study and validation vignette report percentile
  interval coverage, width and bootstrap diagnostics with MCSE. The
  shipped short runs check reproducibility; full-run findings follow
  separately. All three latent recovery short runs are regenerated with
  the updated ordinal fitting limits.

- Ordinal and binary fits reject confounded random-effect variances
  before calling the engine, including interactions and terms spanned by
  fixed effects. The check includes the fixed latent residual variance
  and frequency weights: zero-weight rows contribute no information, and
  a random term with one observation per level cannot be separated from
  the residual. Errors name only the affected terms and explain residual
  confounding when present. Sparse cross-products preserve this check
  for designs with thousands of factor levels without dense projection
  blocks. Integer weights count as frequencies; if any retained weight
  is noninteger, each positive-weight row counts once in the check.
  Engine weights are unchanged. The help page documents the limitations
  of term selection with zero-weight rows. Identifiable designs retain
  their existing engine fits; ordinal singularity concerns random
  effects only.

- Latent fits apply `subset`, `weights`, `offset` and `na.action` before
  selecting model terms, so data and study counts describe the analysed
  rows. Ordinal offsets are kept in `data$.msa_offset`; with frequency
  weights, `n$observations` counts rows and `nobs(model)` reports the
  weight sum. Stored engine calls retain evaluated arguments and can be
  evaluated again outside the original caller, including for binary
  refits and bootstraps.

- Explicit ordinal and binary `levels` must contain distinct,
  non-missing, non-empty labels. They determine the coding independently
  of the response storage type and take precedence over an ordered
  factor’s levels.

- Ordinal and binary fits validate exact binary codes, explicit event
  labels, missing grouping values and constant categories. Dropped
  responses are counted in warnings and in the returned study size.

- [`msa_fit()`](https://danielmoj.github.io/llmsa/reference/msa_fit.md)
  now reports final-engine `converged` independently of `singular`. The
  actual clmm optimizer determines success, including its matrix
  fallback; stored ordinal and binary failure diagnoses produce
  warnings. Numeric fits retain their existing final-engine warning
  behavior.

- Two-level ordinal components always warn about the positive bias of
  the range method, `beta-hat^2 / 2`, which does not subtract the AIAG
  correction `EV^2 / (n * r)`. Both print methods identify every derived
  component;
  [`msa_grr()`](https://danielmoj.github.io/llmsa/reference/msa_grr.md)
  retains the component names in `derived`. The `two_level` study and
  the validation vignette document the method and its limitations.

- The validation vignette adds live ordinal and binary comparisons,
  separates latent ICC from rptR’s default scale convention, and reads
  reproducible recovery-study results with MCSE. Offline anchor copies
  carry SHA-256 provenance. Three simulation scripts retain fit failures
  and seeds, support separate scenario runs, and ship short
  reproducibility runs; full simulation findings require the operator’s
  later runs.

- Default numeric
  [`msa_fit()`](https://danielmoj.github.io/llmsa/reference/msa_fit.md)
  preserves numeric input precision and completes REML using
  balanced-design formulas or an analytic constrained solution. The
  returned lme4 model stays on the original scale; `numerics` reports
  the method and diagnostics. Explicit fitting arguments retain the
  direct lme4 path, and bootstrap refits use ordinary lme4 optimization.

- Numeric fits diagnose constant or non-finite responses, missing
  grouping values, degenerate residual variance and original-scale
  precision loss. The default path checks the residual model space
  before starting lme4, including unbalanced multi-factor studies with
  missing responses or cells. Failed initialization now gives a named
  error with the engine’s cause and preserves start warnings, including
  for small positive residual variance. Arithmetic warnings and errors
  while constructing the original-scale model become named precision
  errors; final convergence warnings remain active. Numeric `NaN` and
  the string `"NaN"` are treated as missing responses. Explicit
  `subset`, `weights` and `offset` expressions use the fitting data;
  counts and row mappings describe the observations actually analysed.
  Stored fitting controls remain usable outside the original caller’s
  scope. A failed fit stops
  [`msa_plan()`](https://danielmoj.github.io/llmsa/reference/msa_plan.md)
  with its diagnostic.

- [`msa_grr()`](https://danielmoj.github.io/llmsa/reference/msa_grr.md)
  applies the minimum ndc convention and reports undefined ratios as
  `NA` when total variance is zero, with verdict `undetermined`. Custom
  thresholds must be finite, numeric, nonnegative and nondecreasing.

- The numeric validation vignette computes literature, NIST and
  package-oracle comparisons offline. Public builds include verified
  free NIST inputs and complete anchor copies; protected AIAG data
  remain local and their public comparison is marked as not rerun.

- [`backend_openai_compatible()`](https://danielmoj.github.io/llmsa/reference/backends.md)
  now omits `temperature` from the request when `temperature = NULL`. It
  supports a per-row system message and records response IDs, model
  snapshots, usage, fingerprints and requested/reported provider
  routing.

- [`backend_openai_compatible()`](https://danielmoj.github.io/llmsa/reference/backends.md)
  records a non-empty `message.reasoning` of the reply as
  `meta$reasoning` (Qwen3-32B via OpenRouter returns its reasoning
  there). `reasoning_details` is not stored, and only `message.content`
  is parsed.

- [`backend_openai_compatible()`](https://danielmoj.github.io/llmsa/reference/backends.md)
  records `finish_reason` and `native_finish_reason` of the first choice
  as `meta$finish_reason` and `meta$native_finish_reason` when they are
  non-empty strings, and the request timeout as `meta$timeout_s`. The
  default `timeout = 120` is unchanged.

- `parse_choice(whole_word = TRUE)` matches whole phrases, preferring
  longer phrases and rejecting ambiguous classifications. The default
  remains unchanged.

- `msa_run(parse_by_prompt = ...)` can select a parser for each prompt
  while retaining the raw response and the existing resumable store
  format. Numeric JSON metadata are now stored without rounding; small
  recorded API costs previously could be rounded to zero.

- `msa_report(assessment = ...)` accepts validated application criteria,
  an overall decision and additional report sections, including a
  robustness half-normal plot.

- The internal AP1 pipeline adds frozen study inputs, a YAML plan, an
  explicit mock/API runner, pilot checks and per-model assessment. Its
  functions are not exported. AP1 results are provisional until the M1
  statistical validation.

- The AP1 plan requires a client timeout per model (`timeout_s`, 1800 s
  for all three models), which the runner passes to
  [`backend_openai_compatible()`](https://danielmoj.github.io/llmsa/reference/backends.md).
  The AP1 pilot has a fifth pass rule, `backend_errors`: a backend error
  share of at most `error_share_trigger` per model, unreadable answers
  not counted. The pilot summary reports the maximum latency.

- The internal AP1 runner repeats a call that failed before its request
  was sent (name resolution, connection, TLS handshake, or a timeout in
  these phases) after pauses of 30 s, doubling up to 600 s and at most
  12 h per call (plan field `network`), instead of storing it as a
  backend error; then it stops without a row for that call. Such calls
  record `network_retries` and `network_wait_s`. The runner logs its
  progress with timestamps to stderr.

## llmsa 0.1.0

First public release.

- Crossed study design
  ([`msa_design()`](https://danielmoj.github.io/llmsa/reference/msa_design.md)),
  execution with an audit trail and resumable store
  ([`msa_run()`](https://danielmoj.github.io/llmsa/reference/msa_run.md)),
  import of external results
  ([`as_msa_runs()`](https://danielmoj.github.io/llmsa/reference/as_msa_runs.md)).
- Backends:
  [`backend_mock()`](https://danielmoj.github.io/llmsa/reference/backends.md),
  [`backend_ellmer()`](https://danielmoj.github.io/llmsa/reference/backends.md),
  [`backend_openai_compatible()`](https://danielmoj.github.io/llmsa/reference/backends.md);
  parsers for numbers, labels and JSON fields.
- Variance components for numeric, ordinal and binary outcomes
  ([`msa_fit()`](https://danielmoj.github.io/llmsa/reference/msa_fit.md)),
  gauge R&R statistics with AIAG classification
  ([`msa_grr()`](https://danielmoj.github.io/llmsa/reference/msa_grr.md)),
  parametric bootstrap intervals
  ([`msa_boot()`](https://danielmoj.github.io/llmsa/reference/msa_boot.md)).
- Attribute agreement with Krippendorff’s alpha and Cohen’s kappa
  ([`msa_agreement()`](https://danielmoj.github.io/llmsa/reference/msa_agreement.md)),
  bias and linearity
  ([`msa_bias()`](https://danielmoj.github.io/llmsa/reference/msa_bias.md)).
- Plackett-Burman robustness screening with Lenth’s method
  ([`pb_design()`](https://danielmoj.github.io/llmsa/reference/pb_design.md),
  [`msa_robustness()`](https://danielmoj.github.io/llmsa/reference/msa_robustness.md)).
- Simulation-based study planning
  ([`msa_simulate()`](https://danielmoj.github.io/llmsa/reference/msa_simulate.md),
  [`msa_plan()`](https://danielmoj.github.io/llmsa/reference/msa_plan.md)).
- Westgard-rule control charts for system suitability
  ([`msa_control_chart()`](https://danielmoj.github.io/llmsa/reference/msa_control_chart.md)).
- Validation report template
  ([`msa_report()`](https://danielmoj.github.io/llmsa/reference/msa_report.md)).
- Simulated demonstration data `acmg_demo` and `ic50_demo`.

Known limitations: no bootstrap for ordinal fits; batched multi-item
prompts (position and carry-over effects) and free-text outcomes judged
by a second model are planned for a later release.
