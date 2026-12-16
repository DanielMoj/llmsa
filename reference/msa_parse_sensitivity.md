# Compare parsers on stored responses

Reads each stored response with several parsers, compares their failure
classifications and optionally fits a variance decomposition for each.
This analysis makes no model calls, writes no store and leaves `runs`
unchanged.

## Usage

``` r
msa_parse_sensitivity(
  runs,
  parsers,
  levels = NULL,
  type = NULL,
  by = c("model", "prompt"),
  refusal_patterns = NULL,
  ...
)
```

## Arguments

- runs:

  A data frame accepted by
  [`msa_failures()`](https://danielmoj.github.io/llmsa/reference/msa_failures.md),
  with the additional column `response`. Required columns are `item_id`,
  `prompt_id`, `model_id`, `rep`, `value` and `response`. A missing
  `block` means block one. An attached `design` supplies planned but
  unexecuted calls.

- parsers:

  A list of at least two entries with unique, non-missing, nonempty
  names. Each entry is either a function of one response text or a named
  list of functions covering every `prompt_id` in `runs`. Names within
  such a list must also be unique, non-missing and nonempty; additional
  prompt identifiers are allowed. The first entry is the reference
  parser.

- levels:

  Scale labels passed unchanged to
  [`msa_failures()`](https://danielmoj.github.io/llmsa/reference/msa_failures.md)
  and, with `type`, to
  [`msa_fit()`](https://danielmoj.github.io/llmsa/reference/msa_fit.md).
  `NULL` leaves classification without a scale.

- type:

  `NULL` for no fitting, or exactly one of `"numeric"`, `"ordinal"` and
  `"binary"`. With a type, each parser gets `msa_grr(msa_fit(...))` on
  its version of the run. An error in either function is stored as its
  message and the other parsers are still fitted.

- by:

  Grouping passed to
  [`msa_failures()`](https://danielmoj.github.io/llmsa/reference/msa_failures.md).

- refusal_patterns:

  Refusal patterns passed to
  [`msa_failures()`](https://danielmoj.github.io/llmsa/reference/msa_failures.md).

- ...:

  Additional arguments to
  [`msa_fit()`](https://danielmoj.github.io/llmsa/reference/msa_fit.md),
  used only with a non-NULL `type`. Without `type` these arguments
  remain unused.

## Value

A list of class `msa_parse_sensitivity` with:

- values:

  One row per original row of `runs`, in its original order: `block`,
  `item_id`, `prompt_id`, `model_id`, `rep`, then a character column for
  each parser in list order. Key columns retain their types and values.
  Parser names are kept even when they duplicate a key name; the k-th
  parser's value column is at position `5 + k`.

- failures:

  A list named by parser, containing the complete
  [`msa_failures()`](https://danielmoj.github.io/llmsa/reference/msa_failures.md)
  results, including planned but unexecuted calls.

- counts:

  One row per parser, with `parser`, an integer `n_<code>` column for
  each of the eleven failure-classification codes, and `n_warnings`.
  Counts include unexecuted calls from the design.

- resolved:

  One row per parser other than the reference: `parser`, `format_errors`
  (reference format errors), `resolved` (those now `ok`),
  `prop_resolved` (their ratio, or `NA` without reference format
  errors), `new_failures` (reference `ok` now any other code), and
  `changed_values` (both `ok`, with different stored text). Counts are
  integers and the proportion is a double.

- grr:

  `NULL` without `type`; otherwise a list named by parser of
  [`msa_grr()`](https://danielmoj.github.io/llmsa/reference/msa_grr.md)
  results or single error messages.

Printing shows `counts` and `resolved` and returns the object invisibly.

## Details

Each parser is called once with each readable response, so it need not
accept vectors. A non-missing, nonempty `error`, or a missing
`response`, gives `NA` without calling the parser. Empty or
whitespace-only responses without an error are passed to it. A parser
error or a result of length other than one gives `NA`; each result is
stored with [`as.character()`](https://rdrr.io/r/base/character.html).
Parser warnings are counted individually and muffled, including warnings
before a parser error. Fit warnings and messages pass through unchanged.

Classification uses
[`msa_failures()`](https://danielmoj.github.io/llmsa/reference/msa_failures.md)
with the new `value` column and without decomposition. Other columns and
attributes of the run are kept. In particular, non-missing, nonempty
imported `status` entries retain their codes under every parser; only
their values change. If a parser returns no nonempty value for a row
with imported status `ok`, the call ends with the input error from
[`msa_failures()`](https://danielmoj.github.io/llmsa/reference/msa_failures.md).
To classify these rows again, remove both `status` and `status_detail`
first. This applies, for example, when passing the `calls` table from
[`msa_failures()`](https://danielmoj.github.io/llmsa/reference/msa_failures.md).
Reading nonempty `meta` entries requires the optional package jsonlite.

Format errors are only `out_of_scale`, `ambiguous` and `parse_error`.
Refusals, truncation, content filtering and empty responses are content
failures outside this comparison's format-error denominator. A tolerant
parser that reads more responses can also read incorrect values: examine
both `changed_values` and `new_failures`, not only `resolved`.

## See also

[parsers](https://danielmoj.github.io/llmsa/reference/parsers.md) for
parser factories, including the explicitly selected
[`parse_lenient()`](https://danielmoj.github.io/llmsa/reference/parsers.md).

## Examples

``` r
calls <- data.frame(item_id = c("a", "b", "c"), prompt_id = "p",
                    model_id = "m", rep = 1L, value = NA_character_,
                    response = c("Amber", "BLUE", "unknown"))
strict <- parse_lenient(c("Amber", "Blue"), rules = character())
folded <- parse_lenient(c("Amber", "Blue"), rules = "case")
msa_parse_sensitivity(calls, list(strict = strict, folded = folded),
                      levels = c("Amber", "Blue"))
#> Parser counts:
#>  parser n_not_run n_timeout n_backend_error n_ok n_truncated n_content_filter
#>  strict         0         0               0    1           0                0
#>  folded         0         0               0    2           0                0
#>  n_empty n_refusal n_out_of_scale n_ambiguous n_parse_error n_warnings
#>        0         0              0           0             2          0
#>        0         0              0           0             1          0
#> 
#> Changes relative to the first parser:
#>  parser format_errors resolved prop_resolved new_failures changed_values
#>  folded             2        1           0.5            0              0
```
