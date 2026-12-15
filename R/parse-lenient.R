# Apply the scalar path without changing its input type or its conditions.
parse_vector <- function(text, scalar) {
  if (length(text) < 2L) return(scalar(text))
  unname(do.call(c, lapply(seq_along(text), function(i) scalar(text[i]))))
}

#' @rdname parsers
#' @name parsers
#' @aliases parse_lenient
#' @export
parse_lenient <- function(levels, field = NULL, aliases = NULL,
                          rules = c("fences", "json", "case", "synonyms")) {
  if (!is.character(levels) || !is.null(dim(levels)) || !length(levels) ||
      anyNA(levels) || any(!nzchar(levels)) || anyDuplicated(levels)) {
    stop("`levels` must be a nonempty character vector with distinct, non-missing, nonempty labels.", call. = FALSE)
  }
  if (!is.character(rules) || !is.null(dim(rules)) || anyNA(rules) || anyDuplicated(rules) ||
      any(!rules %in% c("fences", "json", "case", "synonyms"))) {
    stop("`rules` must be a character vector of distinct names from fences, json, case and synonyms; use character() for no rules.",
         call. = FALSE)
  }
  if (!is.null(field) && (!is.character(field) || !is.null(dim(field)) ||
      length(field) != 1L || is.na(field) || !nzchar(field))) {
    stop("`field` must be NULL or one non-missing, nonempty character string.", call. = FALSE)
  }
  levels <- unname(levels)
  fold_case <- "case" %in% rules
  level_keys <- if (fold_case) tolower(levels) else levels
  alias_keys <- names(aliases)
  if (!is.null(aliases)) {
    if (!(is.character(aliases) || is.list(aliases)) || !is.null(dim(aliases)) ||
        is.null(alias_keys) || anyNA(alias_keys) || any(!nzchar(alias_keys)) ||
        !all(vapply(aliases, function(x) {
          is.character(x) && is.null(dim(x)) && length(x) == 1L && !is.na(x) && x %in% levels
        }, logical(1)))) {
      stop("`aliases` must be a named character vector or list of single labels from levels, with non-missing, nonempty names.",
           call. = FALSE)
    }
    if (fold_case) alias_keys <- tolower(alias_keys)
    if (anyDuplicated(alias_keys) || any(alias_keys %in% level_keys)) {
      stop("`aliases` must have distinct names that do not match a level, ignoring case when the case rule is selected.",
           call. = FALSE)
    }
  }
  alias_values <- as.character(unlist(aliases, use.names = FALSE))
  json_parser <- NULL
  if ("json" %in% rules && !is.null(field)) {
    if (!requireNamespace("jsonlite", quietly = TRUE)) {
      stop("Package `jsonlite` is required for parse_lenient() with the json rule and a field; install it to use this rule.",
           call. = FALSE)
    }
    json_parser <- parse_json_field(field)
  }
  scalar <- function(text) {
    if (is.null(text) || !length(text) || is.na(text)) return(NA_character_)
    x <- enc2utf8(as.character(text))
    if ("fences" %in% rules) {
      lines <- strsplit(x, "\n", fixed = TRUE)[[1L]]
      fences <- which(startsWith(lines, "```"))
      if (length(fences) >= 2L) {
        inner <- seq.int(fences[1L] + 1L, length.out = fences[2L] - fences[1L] - 1L)
        x <- paste(lines[inner], collapse = "\n")
      }
    }
    if (!is.null(json_parser)) {
      value <- json_parser(x)
      if (!is.na(value)) x <- value
    }
    x <- trimws(x, whitespace = "[ \t\r\n\f\v]")
    hit <- match(x, levels)
    key <- if (fold_case) tolower(x) else x
    if (is.na(hit)) hit <- match(key, level_keys)
    if (!is.na(hit)) return(levels[hit])
    if ("synonyms" %in% rules) {
      hit <- match(key, alias_keys)
      if (!is.na(hit)) return(alias_values[hit])
    }
    NA_character_
  }
  function(text) parse_vector(text, scalar)
}
