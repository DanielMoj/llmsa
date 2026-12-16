#' Parsers for model responses
#'
#' A parser is a function that turns each raw text response of the backend
#' into a value: a number, a category label, or `NA` if the response
#' cannot be interpreted. Parse failures are recorded in the run log and
#' reported as part of the validation (a response that cannot be parsed is a
#' failed measurement).
#'
#' @param field For `parse_json_field()` and the `json` rule of
#'   `parse_lenient()`: the name of the field to extract
#'   from a JSON object in the response (the first `{...}` block is used).
#'   The complete first object must be valid JSON; only its top-level field
#'   is read. Strings are decoded and numbers returned as character values.
#'   Missing fields, malformed input and non-scalar field values return `NA`
#'   in `parse_json_field()` and leave the text unchanged in `parse_lenient()`.
#'   For `parse_lenient()`, `NULL` disables JSON extraction; otherwise `field`
#'   must be a non-missing, nonempty character string. JSON extraction requires
#'   jsonlite. Without it, the diagnostic for `parse_json_field()` is:
#'   "Package `jsonlite` is required for parse_json_field(); install it to use this parser."
#' @param levels The admissible labels, in the order that defines the ordinal
#'   scale. For `parse_lenient()`, a nonempty character vector without missing,
#'   empty or duplicated entries. For `parse_choice()`, matching is case-insensitive; the
#'   longest label occurring in the response wins, so that "likely
#'   pathogenic" is not matched as "pathogenic".
#' @param aliases Optional named list mapping additional strings to labels,
#'   e.g. `list("LP" = "Likely pathogenic")`. `parse_lenient()` also accepts
#'   a named character vector. Its synonym names must be non-missing,
#'   nonempty, distinct and different from every level; comparisons ignore
#'   case when the `case` rule is selected. Each target must be one of `levels`.
#' @param whole_word If `TRUE`, split at non-alphanumeric characters and
#'   match complete word sequences, longest first. Matched words are consumed;
#'   different labels in one response give `NA`. Repeated matches of the same
#'   label are allowed. When omitted, the substring result is returned with a
#'   warning whenever the word result differs. Explicit `FALSE` or `TRUE`
#'   selects that mode without a transition warning. The default will become
#'   `TRUE` in version 0.4.0.
#' @param decimal Decimal mark for `parse_number()`. Both ASCII minus and
#'   the Unicode minus sign U+2212 are accepted.
#' @param ambiguous How `parse_number()` handles ambiguous responses:
#'   `"first"` retains the number extraction of version 0.2.0; `"na"` returns
#'   a number only for exactly one freestanding, valid number expression
#'   without a preceding comparison sign; `"warn"` returns the `"first"`
#'   result and warns whenever it differs from `"na"`. The default is
#'   `"warn"` during 0.3.x and will become `"na"` in version 0.4.0.
#' @param text The raw response text (argument of the returned parser and of
#'   `parse_identity()`).
#' @param rules For `parse_lenient()`, a character vector selecting any subset
#'   of `"fences"`, `"json"`, `"case"` and `"synonyms"`, without missing or
#'   duplicated entries. The order of the names does not matter. Use
#'   `character()` for strict matching after trimming edge whitespace.
#'
#' @details In the `"na"` mode, a number expression is a maximal sequence
#'   of digits, dots and commas ending in a digit, with an optional sign and
#'   exponent. A sign belongs to it only when not preceded by a Unicode
#'   letter, digit or underscore; expressions preceded by those characters
#'   are not freestanding. The complete expression must use only the chosen
#'   decimal mark, at most once. Comparison signs `<`, `>`, U+2264 and
#'   U+2265, optionally followed by `=`, reject the number when separated
#'   from it by ordinary spaces only. Thousands separators, ranges, multiple
#'   numbers and powers of ten written as text do not yield a strict value.
#'
#' Number parsing does not interpret qualifications in words such as
#' "less than" or "about", number words, or unit conversions. Neither mode
#' of `parse_choice()` interprets negation: "not pathogenic" still matches
#' "Pathogenic". These parsers extract text patterns, not semantic meaning.
#'
#' `parse_lenient()` is an explicit choice, never the default parser. Its
#' selected rules always run in this order:
#' \enumerate{
#'   \item `fences` keeps the contents of the first complete code block.
#'     A block opens and closes on lines whose first three characters are
#'     backticks; the rest of those lines is discarded. Indented fences do
#'     not count, and an unclosed block leaves the text unchanged.
#'   \item `json` extracts `field` from the first JSON object, as in
#'     `parse_json_field()`, when `field` is supplied. Only a scalar string
#'     or number replaces the text; invalid or missing fields leave it unchanged.
#'   \item `case` ignores case when matching the entire text to a level.
#'     Exact spelling takes precedence; otherwise the first matching level
#'     in `levels` is used. No substring or pattern matching is performed.
#'   \item `synonyms` also matches the entire text to a name in `aliases`,
#'     when supplied, with the same case rule. Levels are tried first.
#' }
#' After fence and JSON extraction, ASCII edge whitespace (space, tab, CR,
#' LF, form feed and vertical tab) is removed before matching. Line splitting
#' for fences uses LF. Without rules, only an exact level after this trimming
#' is accepted. Results always use the spelling in `levels`; no match gives
#' `NA_character_`. All factory arguments are validated even when unused.
#'
#' All parsers process vectors of length two or more element by element in
#' input order, returning an unnamed vector. Missing elements keep their
#' positions. Transition warnings from `parse_number()` and `parse_choice()`
#' occur once per affected element, in order. `NULL` and length-zero inputs
#' return a single missing value of the parser's return type; length-one
#' inputs retain their scalar behavior.
#'
#' @return `parse_identity()` returns trimmed character text directly. The
#'   other functions return a parser with signature `function(text)`.
#'   `parse_number()` returns numbers; the other parsers return character
#'   values. A scalar input gives one value; a vector of length two or more
#'   gives one value per element.
#' @name parsers
#' @examples
#' parse_number()("The IC50 is approximately 12.5 nM.")
#' parse_choice(c("Benign", "Likely benign", "VUS", "Likely pathogenic", "Pathogenic"))(
#'   "Classification: likely pathogenic (PS1, PM2)")
#' parse_identity(c(" Amber ", NA_character_, " Blue "))
#' parse_lenient("Amber", rules = "fences")("```text\nAmber\n```")
#' parse_lenient("Amber", rules = "case")("AMBER")
#' parse_lenient("Amber", aliases = c(A = "Amber"), rules = "synonyms")("A")
#' if (requireNamespace("jsonlite", quietly = TRUE)) {
#'   print(parse_json_field("class")('Result: {"class": "VUS", "criteria": ["PM2"]}'))
#'   print(parse_lenient("Amber", field = "class", rules = "json")('{"class":"Amber"}'))
#' }
NULL

#' @rdname parsers
#' @export
parse_identity <- function(text) {
  parse_vector(text, function(text) {
    if (is.null(text) || !length(text)) return(NA_character_)
    trimws(as.character(text)[1])
  })
}

#' @rdname parsers
#' @export
parse_number <- function(decimal = ".", ambiguous = c("warn", "na", "first")) {
  force(decimal)
  ambiguous <- match.arg(ambiguous)
  scalar <- function(text) {
    if (is.null(text) || !length(text) || is.na(text)) return(NA_real_)
    x <- as.character(text)[1]
    if (ambiguous == "na") return(parse_number_strict(x, decimal))
    first <- parse_number_first(x, decimal)
    if (ambiguous == "warn" && !identical(first, parse_number_strict(x, decimal))) {
      warning('Ambiguous number response: the `ambiguous` default will change to "na" in version 0.4.0; ',
              'use ambiguous = "first" to retain the first-number result.', call. = FALSE)
    }
    first
  }
  function(text) parse_vector(text, scalar)
}

# The version 0.2.0 extraction, including its fallback for glued digits.
parse_number_first <- function(x, decimal) {
  x <- gsub("\u2212", "-", x, fixed = TRUE)
  if (decimal == ",") x <- gsub(",", ".", x, fixed = TRUE)
  num <- "[-+]?[0-9]*\\.?[0-9]+([eE][-+]?[0-9]+)?"
  m <- regmatches(x, regexpr(paste0("(?<![A-Za-z0-9_])", num), x, perl = TRUE))
  if (!length(m)) m <- regmatches(x, regexpr(num, x))
  if (!length(m)) return(NA_real_)
  suppressWarnings(as.numeric(m))
}

# Tokenize maximal expressions before checking validity, so an invalid mixed
# decimal/thousands expression cannot supply a valid substring.
parse_number_strict <- function(x, decimal) {
  x <- gsub("\u2212", "-", enc2utf8(x), fixed = TRUE)
  expression <- "(?:(?<![\\p{L}0-9_])[-+])?[0-9.,]*[0-9](?:[eE][-+]?[0-9]+)?"
  m <- gregexpr(expression, x, perl = TRUE)[[1L]]
  if (m[1L] == -1L) return(NA_real_)
  before <- substring(x, pmax(1L, m - 1L), m - 1L)
  free <- which(!grepl("[\\p{L}0-9_]", before, perl = TRUE))
  if (length(free) != 1L) return(NA_real_)
  start <- m[free]
  prefix <- substr(x, 1L, start - 1L)
  if (grepl("[<>\u2264\u2265]=? *\\z", prefix, perl = TRUE)) return(NA_real_)
  token <- substr(x, start, start + attr(m, "match.length")[free] - 1L)
  mark <- if (decimal == ",") "," else "\\."
  valid <- paste0("^[-+]?[0-9]*", mark, "?[0-9]+([eE][-+]?[0-9]+)?$")
  if (!grepl(valid, token, perl = TRUE)) return(NA_real_)
  if (decimal == ",") token <- gsub(",", ".", token, fixed = TRUE)
  as.numeric(token)
}

#' @rdname parsers
#' @export
parse_choice <- function(levels, aliases = NULL, whole_word = FALSE) {
  implicit_whole_word <- missing(whole_word)
  levels <- as.character(levels)
  lookup <- stats::setNames(levels, tolower(levels))
  if (!is.null(aliases)) {
    lookup <- c(lookup, stats::setNames(unlist(aliases), tolower(names(aliases))))
  }
  if (!is.logical(whole_word) || length(whole_word) != 1L || is.na(whole_word)) {
    stop("`whole_word` must be TRUE or FALSE.", call. = FALSE)
  }
  if (whole_word || implicit_whole_word) {
    words <- function(x) {
      out <- strsplit(tolower(x), "[^[:alnum:]]+")[[1L]]
      out[nzchar(out)]
    }
    phrases <- lapply(names(lookup), words)
    priority <- order(-lengths(phrases))
    word_parser <- function(text) {
      if (is.null(text) || length(text) != 1L || is.na(text)) return(NA_character_)
      tokens <- words(as.character(text))
      labels <- character()
      position <- 1L
      while (position <= length(tokens)) {
        used <- 1L
        for (i in priority) {
          size <- length(phrases[[i]])
          if (size && position + size - 1L <= length(tokens) &&
              identical(tokens[seq.int(position, length.out = size)], phrases[[i]])) {
            labels <- c(labels, unname(lookup[i]))
            used <- size
            break
          }
        }
        position <- position + used
      }
      labels <- unique(labels)
      if (length(labels) == 1L) labels else NA_character_
    }
  }
  if (whole_word) return(function(text) parse_vector(text, word_parser))
  # longest keys first so "likely pathogenic" beats "pathogenic"
  keys <- names(lookup)[order(-nchar(names(lookup)))]
  substring_parser <- function(text) {
    if (is.null(text) || !length(text) || is.na(text)) return(NA_character_)
    x <- tolower(as.character(text)[1])
    for (k in keys) {
      if (grepl(k, x, fixed = TRUE)) return(unname(lookup[[k]]))
    }
    NA_character_
  }
  if (!implicit_whole_word) return(function(text) parse_vector(text, substring_parser))
  scalar <- function(text) {
    value <- substring_parser(text)
    if (!identical(value, word_parser(text))) {
      warning("Ambiguous category response: the `whole_word` default will change to TRUE in version 0.4.0; ",
              "pass whole_word explicitly to select a matching mode.", call. = FALSE)
    }
    value
  }
  function(text) parse_vector(text, scalar)
}

#' @rdname parsers
#' @export
parse_json_field <- function(field) {
  if (!requireNamespace("jsonlite", quietly = TRUE)) {
    stop("Package `jsonlite` is required for parse_json_field(); install it to use this parser.",
         call. = FALSE)
  }
  force(field)
  scalar <- function(text) {
    tryCatch({
      if (length(text) != 1L || is.na(text)) return(NA_character_)
      x <- as.character(text)
      start <- regexpr("{", x, fixed = TRUE)
      if (start < 0L) return(NA_character_)
      chars <- strsplit(substring(x, start), "", fixed = TRUE)[[1L]]
      depth <- 0L
      quoted <- FALSE
      escaped <- FALSE
      end <- NA_integer_
      for (i in seq_along(chars)) {
        ch <- chars[[i]]
        if (quoted) {
          if (escaped) escaped <- FALSE else if (ch == "\\") escaped <- TRUE else if (ch == '"') quoted <- FALSE
        } else if (ch == '"') {
          quoted <- TRUE
        } else if (ch == "{") {
          depth <- depth + 1L
        } else if (ch == "}") {
          depth <- depth - 1L
          if (depth == 0L) { end <- i; break }
        }
      }
      if (is.na(end)) return(NA_character_)
      json <- paste0(chars[seq_len(end)], collapse = "")
      # parse_json() never interprets malformed text as a file path or URL.
      object <- jsonlite::parse_json(json, simplifyVector = FALSE)
      value <- object[[field, exact = TRUE]]
      if (length(value) != 1L || !(is.character(value) || is.numeric(value))) return(NA_character_)
      as.character(value)
    }, error = function(e) NA_character_, warning = function(w) NA_character_)
  }
  function(text) parse_vector(text, scalar)
}
