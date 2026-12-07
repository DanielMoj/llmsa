# Parsers for model responses

A parser is a function that turns the raw text response of the backend
into a single value: a number, a category label, or `NA` if the response
cannot be interpreted. Parse failures are recorded in the run log and
reported as part of the validation (a response that cannot be parsed is
a failed measurement).

## Usage

``` r
parse_identity(text)

parse_number(decimal = ".", ambiguous = c("warn", "na", "first"))

parse_choice(levels, aliases = NULL, whole_word = FALSE)

parse_json_field(field)
```

## Arguments

- text:

  The raw response text (argument of the returned parser and of
  `parse_identity()`).

- decimal:

  Decimal mark for `parse_number()`. Both ASCII minus and the Unicode
  minus sign U+2212 are accepted.

- ambiguous:

  How `parse_number()` handles ambiguous responses: `"first"` retains
  the number extraction of version 0.2.0; `"na"` returns a number only
  for exactly one freestanding, valid number expression without a
  preceding comparison sign; `"warn"` returns the `"first"` result and
  warns whenever it differs from `"na"`. The default is `"warn"` during
  0.3.x and will become `"na"` in version 0.4.0.

- levels:

  For `parse_choice()`: the admissible labels, in the order that defines
  the ordinal scale. Matching is case-insensitive; the longest label
  occurring in the response wins, so that "likely pathogenic" is not
  matched as "pathogenic".

- aliases:

  Optional named list mapping additional strings to labels, e.g.
  `list("LP" = "Likely pathogenic")`.

- whole_word:

  If `TRUE`, split at non-alphanumeric characters and match complete
  word sequences, longest first. Matched words are consumed; different
  labels in one response give `NA`. Repeated matches of the same label
  are allowed. When omitted, the substring result is returned with a
  warning whenever the word result differs. Explicit `FALSE` or `TRUE`
  selects that mode without a transition warning. The default will
  become `TRUE` in version 0.4.0.

- field:

  For `parse_json_field()`: the name of the field to extract from a JSON
  object in the response (the first `{...}` block is used). The complete
  first object must be valid JSON; only its top-level field is read.
  Strings are decoded and numbers returned as character values. Missing
  fields, malformed input and non-scalar field values return `NA`. The
  factory requires jsonlite; without it the diagnostic is: "Package
  `jsonlite` is required for parse_json_field(); install it to use this
  parser."

## Value

A function with signature `function(text)` returning a length-one value.

## Details

In the `"na"` mode, a number expression is a maximal sequence of digits,
dots and commas ending in a digit, with an optional sign and exponent. A
sign belongs to it only when not preceded by a Unicode letter, digit or
underscore; expressions preceded by those characters are not
freestanding. The complete expression must use only the chosen decimal
mark, at most once. Comparison signs `<`, `>`, U+2264 and U+2265,
optionally followed by `=`, reject the number when separated from it by
ordinary spaces only. Thousands separators, ranges, multiple numbers and
powers of ten written as text do not yield a strict value.

Number parsing does not interpret qualifications in words such as "less
than" or "about", number words, or unit conversions. Neither mode of
`parse_choice()` interprets negation: "not pathogenic" still matches
"Pathogenic". These parsers extract text patterns, not semantic meaning.

## Examples

``` r
parse_number()("The IC50 is approximately 12.5 nM.")
#> [1] 12.5
parse_choice(c("Benign", "Likely benign", "VUS", "Likely pathogenic", "Pathogenic"))(
  "Classification: likely pathogenic (PS1, PM2)")
#> [1] "Likely pathogenic"
if (requireNamespace("jsonlite", quietly = TRUE)) {
  parse_json_field("class")('Result: {"class": "VUS", "criteria": ["PM2"]}')
}
#> [1] "VUS"
```
