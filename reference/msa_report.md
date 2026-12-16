# Render a validation report

Writes a self-contained validation report in the structure a reviewer or
auditor expects: context of use and model risk, realised study design,
precision (gauge R&R with intervals), agreement and accuracy against the
reference, bias and linearity, robustness screening, the verdict against
the acceptance criteria, and a traceability section with the data hash,
R and package versions and the session information.

## Usage

``` r
msa_report(
  grr,
  runs = NULL,
  boot = NULL,
  agreement = NULL,
  bias = NULL,
  robustness = NULL,
  cou = "",
  question = "",
  risk = c("medium", "low", "high"),
  acceptance = "",
  title = "Validation report: LLM pipeline as a measurement system",
  author = "",
  output_file = NULL,
  output_format = "html_document",
  quiet = TRUE,
  assessment = NULL,
  control_chart = NULL,
  sections = NULL
)
```

## Arguments

- grr:

  An `msa_grr` object (required).

- runs:

  The `msa_runs` the analysis is based on (for the realised design and
  the data hash).

- boot, agreement, bias, robustness:

  Optional results of
  [`msa_boot()`](https://danielmoj.github.io/llmsa/reference/msa_boot.md),
  [`msa_agreement()`](https://danielmoj.github.io/llmsa/reference/msa_agreement.md),
  [`msa_bias()`](https://danielmoj.github.io/llmsa/reference/msa_bias.md)
  and
  [`msa_robustness()`](https://danielmoj.github.io/llmsa/reference/msa_robustness.md).

- cou:

  Context of use: what the pipeline output is used for and what decision
  it supports.

- question:

  The question of interest the pipeline answers.

- risk:

  Model risk tier (influence of the output on the decision times
  consequence of a wrong decision).

- acceptance:

  Free-text acceptance criteria (e.g. "%GRR \< 20 % of study variation,
  ndc \>= 5, accuracy \>= 90 %").

- title, author:

  Report title and author.

- output_file:

  Path of the rendered file. The default `NULL` chooses a unique target
  under the session's
  [`tempdir()`](https://rdrr.io/r/base/tempfile.html), with an extension
  determined by `output_format`; the returned path is the file actually
  rendered. During the 0.3.x transition, omitting this argument gives a
  warning naming the temporary location. Explicit `NULL` selects an
  automatic target without that warning; an explicit path selects the
  supplied location without that warning.

- output_format:

  Any rmarkdown output format, e.g. `"html_document"` (default) or
  `"pdf_document"` (needs LaTeX).

- quiet:

  Suppress rendering output.

- assessment:

  Optional list with `criteria` (a data.frame containing `criterion` and
  `band`, optionally `value` and `note`), `verdict` (one string), and
  `sections` (a named list of entries with character `text` and optional
  data.frame `table`). Validated before rendering. The supplied verdict
  is used in the conclusion; GRR remains in the precision section.
  `NULL` retains the original report. Application rules belong to the
  caller.

- control_chart:

  Optional result of
  [`msa_control_chart()`](https://danielmoj.github.io/llmsa/reference/msa_control_chart.md).
  The report lists TRUE counts and sorted index positions for each rule
  and `reject`, and identifies the selected R_4s reading on consecutive
  values. Older objects without a reading attribute use the original
  range interpretation; an invalid reading attribute is an error.

- sections:

  Optional list of result objects with a report section, currently
  results of
  [`msa_failures()`](https://danielmoj.github.io/llmsa/reference/msa_failures.md).
  Each element adds one section after the existing nine, starting at
  section ten and in list order. Repeated classes are allowed. `NULL` or
  an empty list adds no sections. An unsupported element is an error
  naming its position before rendering. This argument is separate from
  `assessment$sections`.

## Value

The path of the rendered report, invisibly.

## Details

The sections are filled from the objects supplied; omitted objects give
an explicit "not assessed" entry rather than silence. Rendering needs
the packages `rmarkdown` and `knitr` and a pandoc installation (RStudio
and Positron ship one). A supplied run table also requires `digest` for
its SHA-256 hash. JSON metadata are read with `jsonlite`; missing or
unreadable metadata are identified explicitly. Each model's table lists
all observed snapshot and provider values, and the requested
quantizations recorded in `meta`.

The data hash covers every column and row, without row names or object
attributes. Canonical CSV puts `block`, `item_id`, `prompt_id`,
`model_id`, `rep` first, followed by other column names in UTF-8 byte
order. Rows sort by those five keys (numeric keys by value, other keys
by UTF-8 bytes, missing keys last), with the full serialized row as the
tie breaker. Duplicates remain. The quoted header and every row end in
LF. Text, including factor labels, is UTF-8 and quoted with doubled
internal quotes; embedded newlines remain. Logical values are
TRUE/FALSE, integers decimal, doubles use `sprintf("%.17g")` with a
decimal point. NA, NaN, Inf and -Inf retain their distinct unquoted
forms. Other columns are converted with
[`as.character()`](https://rdrr.io/r/base/character.html). The lowercase
SHA-256 is computed over these bytes without R serialization.

Seeds are read only from the design attached to `runs` and the `seed`
attributes of `boot` and `robustness`. Older objects or unrecorded seeds
are shown as "not reported"; the current RNG state is never used.

## Examples

``` r
# \donttest{
if (requireNamespace("rmarkdown", quietly = TRUE) && rmarkdown::pandoc_available()) {
  fit <- msa_fit(ic50_demo, type = "numeric")
  out <- msa_report(msa_grr(fit), runs = ic50_demo,
                    bias = msa_bias(ic50_demo, "reference"),
                    cou = "Extraction of IC50 values from assay reports for a screening database",
                    question = "Is the extracted IC50 within assay precision?",
                    risk = "medium", acceptance = "%GRR < 30 %, ndc >= 5, |bias| < 0.1 log10 units",
                    output_file = tempfile(fileext = ".html"))
  out
}
#> [1] "/tmp/Rtmpe6NPWe/file1d293936ae5f.html"
# }
```
