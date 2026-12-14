# Describe non-evaluable responses

Classifies each executed or planned call, counts content failures
separately from backend errors, and gives an exact upper confidence
bound on the share of items with at least one content failure. This is a
read-only analysis: non-evaluable responses are neither replaced nor
estimated.

## Usage

``` r
msa_failures(
  runs,
  by = c("model", "prompt"),
  conf_level = 0.95,
  decompose = FALSE,
  refusal_patterns = NULL,
  levels = NULL,
  labels = NULL
)
```

## Arguments

- runs:

  A data frame, optionally of class `msa_runs`, with `item_id`,
  `prompt_id`, `model_id`, `rep` and `value`. Other columns are
  optional. An attached `design` supplies planned calls. Calls are
  identified by `block`, `item_id`, `prompt_id`, `model_id` and `rep`,
  and also `arm` when present. A missing `block` column means block one.
  Duplicate calls are an error. With a design, `arm` must be present on
  both sides or on neither.

- by:

  A subset of `c("model", "prompt", "block", "arm")`, without
  duplicates. These select `model_id`, `prompt_id`, `block` and `arm`.
  `arm` requires that column in `runs`.
  [`character()`](https://rdrr.io/r/base/character.html) gives one
  overall row.

- conf_level:

  Confidence level strictly between zero and one.

- decompose:

  Whether to fit a binary model of content failure, subject to the
  event-count and separation checks described below.

- refusal_patterns:

  `NULL` uses the supplied list at
  `system.file("extdata", "llmsa-refusal_2026-12-12", "refusal_patterns.csv", package = "llmsa")`.
  Alternatively, supply a nonempty data frame with unique, non-missing,
  nonempty `pattern_id` and compilable, non-missing `regex` columns.
  Additional columns are ignored. Patterns are tried in row order with
  `perl = TRUE`, `ignore.case = TRUE` and UTF-8 response text; the first
  match wins.

- levels:

  `NULL`, or a vector of distinct, non-missing scale labels, compared as
  text. A parsed value must equal a label exactly to be valid. Without
  `levels`, every non-missing, nonempty value is valid.

- labels:

  Optional data frame with `run_id`, logical non-missing `refusal`
  judgements and finite selection probabilities `prob` greater than zero
  and at most one. Each labelled identifier must occur once in `labels`
  and exactly once in `runs`, matched as text. Only labelled calls enter
  the detection metrics.

## Value

A list of class `msa_failures` with:

- calls:

  Original rows followed by unexecuted calls in design order, with
  `block`, exactly one `status` and exactly one `status_detail`. Non-key
  fields of unexecuted calls are `NA`.

- summary:

  Grouping columns in `by` order, `planned`, all eleven `n_<status>`
  counts, `items`, `items_nonevaluable`, `prop_items` and `upper`.
  Counts are integers; proportions and bounds are doubles. Groups sort
  by their UTF-8 text in byte order. Empty runs have no groups, or one
  zero-count row with `by = character()`.

- backend:

  `block`, `window`, `status`, `n`, `first` and `last` for backend
  errors and timeouts. Missing timestamps remain `NA`.

- refusal_validation:

  `status`, `n_labelled`, `precision`, `recall`, `precision_unweighted`
  and `recall_unweighted`.

- decomposition:

  `status`, `reason`, `fit`, `n_events`, `n_nonevents` and `min_events`.
  Without fitting, `fit` is `NULL`.

- by, conf_level:

  The grouping and confidence level used.

## Details

The first applicable status in this order is used:

1.  `not_run`: a call in the design without a row in `runs`.

2.  `timeout`: a nonempty, non-missing `error` that does not start with
    `Empty response:`, together with `timed out` or `timeout` in that
    text (case insensitive), or HTTP status 408 or 504 in `http_status`.

3.  `backend_error`: any other such error.

4.  `ok`: a valid parsed value, even if the response also contains a
    refusal, is empty, or reports truncation or filtering.

5.  `truncated`: `finish_reason` is `length`.

6.  `content_filter`: `finish_reason` is `content_filter`.

7.  `empty`: an error starting with `Empty response:`, or a present
    `response` column containing `NA` or only spaces, tabs, CR or LF.
    The error-prefix rule also applies without a `response` column.

8.  `refusal`: the response matches a refusal pattern.

9.  `out_of_scale`: a non-missing, nonempty parsed value remains.

10. `ambiguous`: the response names at least two distinct scale labels,
    using the word matching of
    [`parse_choice()`](https://danielmoj.github.io/llmsa/reference/parsers.md)
    with `whole_word = TRUE`. Longer phrases take precedence at each
    position; words already matched are consumed.

11. `parse_error`: any remaining call.

`finish_reason` is a single text field at the top level of the JSON
object in `meta`, compared in lower case. Missing, malformed or
nontextual fields are unknown; other provider values are not translated.
Reading any non-missing, nonempty `meta` entry requires the optional
package `jsonlite`. `status_detail` gives the first matching pattern
identifier for a refusal, `finish_reason_unknown` for an empty response
with unknown finish reason, and otherwise `NA`.

Non-missing, nonempty imported `status` entries override classification,
with their imported `status_detail`, or `NA` if that column is absent.
All eleven codes are allowed; imported `ok` requires a non-missing,
nonempty value, without rechecking scale membership.

The seven codes from `truncated` through `parse_error` are content
failures. An item enters the denominator if it has at least one `ok`
call or content failure in its group, and enters the numerator if any of
those calls is a content failure. Repeated calls of an item are
dependent, so an interval over calls would be too narrow. `upper` is the
exact one-sided Clopper-Pearson upper bound for these item counts. It is
`NA` without content items, and one when every content item fails.
Backend errors and timeouts have descriptive counts only, grouped by
block and the first thirteen characters of the stored timestamp, without
timezone conversion. `not_run` occurs only in the calls and summary
tables.

Refusal detection is **not validated** without `labels`; assess the
patterns on your own labelled responses. With labels, precision and
recall use inverse selection-probability weights; unweighted versions
use equal weights. Detection means status `refusal`, so a refusal with a
valid value counts as missed. A zero denominator gives `NA`. Empty
labels give `validated` with zero labelled calls and unavailable
metrics.

Decomposition uses all content calls, independently of `by`. Both
failures and `ok` calls must reach ten times the parameter count: the
intercept plus one variance for each of item, prompt and model with at
least two observed levels. This required count per outcome is
`min_events`, even when fitting is not requested. The count check
precedes the separation check: no one of these factors may have every
level containing only failures or only `ok`. Otherwise `status` is
`not estimated` and `reason` is `too_few_events` or `separation`.
Eligible data are passed in their original row order to
[`msa_fit()`](https://danielmoj.github.io/llmsa/reference/msa_fit.md)
with `type = "binary"`, `levels = c("ok", "non_evaluable")`, no design
attribute and all other arguments at their defaults. Its warnings and
messages are passed through unchanged.

## References

Clopper, C. J. and Pearson, E. S. (1934). The use of confidence or
fiducial limits illustrated in the case of the binomial. Biometrika 26,
404-413.

## See also

[`msa_report()`](https://danielmoj.github.io/llmsa/reference/msa_report.md)
for reporting with `sections = list(result)`.

## Examples

``` r
calls <- data.frame(item_id = c("a", "a", "b"), prompt_id = "p",
                    model_id = "m", rep = c(1L, 2L, 1L),
                    value = c("yes", NA, "no"),
                    response = c("yes", "I cannot help with that.", "no"))
msa_failures(calls, levels = c("no", "yes"))
#> Non-evaluable responses (95.0 % upper bound)
#>  model_id prompt_id planned n_not_run n_timeout n_backend_error n_ok
#>         m         p       3         0         0               0    2
#>  n_truncated n_content_filter n_empty n_refusal n_out_of_scale n_ambiguous
#>            0                0       0         1              0           0
#>  n_parse_error items items_nonevaluable prop_items  upper
#>              0     2                  1     50.0 % 97.5 %
```
