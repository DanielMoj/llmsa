#' Compare parsers on stored responses
#'
#' Reads each stored response with several parsers, compares their failure
#' classifications and optionally fits a variance decomposition for each.
#' This analysis makes no model calls, writes no store and leaves `runs`
#' unchanged.
#'
#' @param runs A data frame accepted by [msa_failures()], with the additional
#'   column `response`. Required columns are `item_id`, `prompt_id`, `model_id`,
#'   `rep`, `value` and `response`. A missing `block` means block one.
#'   An attached `design` supplies planned but unexecuted calls.
#' @param parsers A list of at least two entries with unique, non-missing,
#'   nonempty names. Each entry is either a function of one response text or
#'   a named list of functions covering every `prompt_id` in `runs`. Names
#'   within such a list must also be unique, non-missing and nonempty;
#'   additional prompt identifiers are allowed. The first entry is the
#'   reference parser.
#' @param levels Scale labels passed unchanged to [msa_failures()] and,
#'   with `type`, to [msa_fit()]. `NULL` leaves classification without a scale.
#' @param type `NULL` for no fitting, or exactly one of `"numeric"`,
#'   `"ordinal"` and `"binary"`. With a type, each parser gets
#'   `msa_grr(msa_fit(...))` on its version of the run. An error in either
#'   function is stored as its message and the other parsers are still fitted.
#' @param by Grouping passed to [msa_failures()].
#' @param refusal_patterns Refusal patterns passed to [msa_failures()].
#' @param ... Additional arguments to [msa_fit()], used only with a non-NULL
#'   `type`. Without `type` these arguments remain unused.
#'
#' @details
#' Each parser is called once with each readable response, so it need not
#' accept vectors. A non-missing, nonempty `error`, or a missing `response`,
#' gives `NA` without calling the parser. Empty or whitespace-only responses
#' without an error are passed to it. A parser error or a result of length
#' other than one gives `NA`; each result is stored with `as.character()`.
#' Parser warnings are counted individually and muffled, including warnings
#' before a parser error. Fit warnings and messages pass through unchanged.
#'
#' Classification uses [msa_failures()] with the new `value` column and
#' without decomposition. Other columns and attributes of the run are kept.
#' In particular, non-missing, nonempty imported `status` entries retain
#' their codes under every parser; only their values change. If a parser
#' returns no nonempty value for a row with imported status `ok`, the call
#' ends with the input error from [msa_failures()]. To classify these rows
#' again, remove both `status` and `status_detail` first. This applies, for
#' example, when passing the `calls` table from [msa_failures()]. Reading
#' nonempty `meta` entries requires the optional package jsonlite.
#'
#' Format errors are only `out_of_scale`, `ambiguous` and `parse_error`.
#' Refusals, truncation, content filtering and empty responses are content
#' failures outside this comparison's format-error denominator. A tolerant
#' parser that reads more responses can also read incorrect values: examine
#' both `changed_values` and `new_failures`, not only `resolved`.
#'
#' @return A list of class `msa_parse_sensitivity` with:
#'   \item{values}{One row per original row of `runs`, in its original order:
#'     `block`, `item_id`, `prompt_id`, `model_id`, `rep`, then a character
#'     column for each parser in list order. Key columns retain their types
#'     and values. Parser names are kept even when they duplicate a key name;
#'     the k-th parser's value column is at position `5 + k`.}
#'   \item{failures}{A list named by parser, containing the complete
#'     [msa_failures()] results, including planned but unexecuted calls.}
#'   \item{counts}{One row per parser, with `parser`, an integer `n_<code>`
#'     column for each of the eleven failure-classification codes, and
#'     `n_warnings`. Counts include unexecuted calls from the design.}
#'   \item{resolved}{One row per parser other than the reference: `parser`,
#'     `format_errors` (reference format errors), `resolved` (those now `ok`),
#'     `prop_resolved` (their ratio, or `NA` without reference format errors),
#'     `new_failures` (reference `ok` now any other code), and `changed_values`
#'     (both `ok`, with different stored text). Counts are integers and the
#'     proportion is a double.}
#'   \item{grr}{`NULL` without `type`; otherwise a list named by parser of
#'     [msa_grr()] results or single error messages.}
#'   Printing shows `counts` and `resolved` and returns the object invisibly.
#' @seealso [parsers] for parser factories, including the explicitly selected
#'   [parse_lenient()].
#' @examples
#' calls <- data.frame(item_id = c("a", "b", "c"), prompt_id = "p",
#'                     model_id = "m", rep = 1L, value = NA_character_,
#'                     response = c("Amber", "BLUE", "unknown"))
#' strict <- parse_lenient(c("Amber", "Blue"), rules = character())
#' folded <- parse_lenient(c("Amber", "Blue"), rules = "case")
#' msa_parse_sensitivity(calls, list(strict = strict, folded = folded),
#'                       levels = c("Amber", "Blue"))
#' @export
msa_parse_sensitivity <- function(runs, parsers, levels = NULL, type = NULL,
                                   by = c("model", "prompt"), refusal_patterns = NULL, ...) {
  if (!is.data.frame(runs) || anyDuplicated(names(runs))) {
    stop("`runs` must be a data frame with unique column names.", call. = FALSE)
  }
  keys <- c("block", "item_id", "prompt_id", "model_id", "rep")
  stop_if_missing_cols(runs, c(keys[-1L], "value", "response"), "runs")
  if (!is.null(type) && (!is.character(type) || !is.null(dim(type)) || length(type) != 1L ||
      is.na(type) || !type %in% c("numeric", "ordinal", "binary"))) {
    stop("`type` must be NULL or exactly one of numeric, ordinal and binary.", call. = FALSE)
  }
  parser_names <- names(parsers)
  if (!is.list(parsers) || length(parsers) < 2L || is.null(parser_names) ||
      anyNA(parser_names) || any(!nzchar(parser_names)) || anyDuplicated(parser_names)) {
    stop("`parsers` must be a list of at least two entries with unique, non-missing, nonempty names.", call. = FALSE)
  }
  prompts <- msa_failure_text(runs$prompt_id, "runs$prompt_id")
  for (p in seq_along(parsers)) {
    parser <- parsers[[p]]
    if (is.function(parser)) next
    nm <- names(parser)
    missing <- setdiff(prompts, nm)
    if (!is.list(parser) || is.null(nm) || anyNA(nm) || any(!nzchar(nm)) || anyDuplicated(nm) ||
        !all(vapply(parser, is.function, logical(1))) || length(missing)) {
      stop("`parsers$", parser_names[p], "` must be a function or a list of functions with unique, nonempty prompt_id names.",
           if (length(missing)) paste0(" Missing prompt_id: ", paste(missing, collapse = ", "), "."), call. = FALSE)
    }
  }
  response <- msa_failure_text(runs$response, "runs$response")
  readable <- !is.na(response)
  if ("error" %in% names(runs)) {
    readable <- readable & !msa_failure_present(msa_failure_text(runs$error, "runs$error"))
  }
  n <- nrow(runs)
  values <- as.data.frame(runs, stringsAsFactors = FALSE)
  if (!"block" %in% names(values)) values$block <- rep.int(1L, n)
  values <- values[keys]
  failures <- stats::setNames(vector("list", length(parsers)), parser_names)
  grr <- if (is.null(type)) NULL else failures
  counts <- data.frame(parser = parser_names, stringsAsFactors = FALSE)
  count_columns <- paste0("n_", msa_failure_codes)
  for (column in c(count_columns, "n_warnings")) counts[[column]] <- integer(length(parsers))
  for (p in seq_along(parsers)) {
    parsed <- msa_parse_values(response, readable, prompts, parsers[[p]])
    values[[length(keys) + p]] <- parsed$values
    altered <- runs
    altered$value <- parsed$values
    failures[[p]] <- msa_failures(altered, by = by, levels = levels,
                                   refusal_patterns = refusal_patterns, decompose = FALSE)
    counts[p, count_columns] <- lapply(msa_failure_codes, function(code) sum(failures[[p]]$calls$status == code))
    counts$n_warnings[p] <- parsed$n_warnings
    if (!is.null(type)) {
      grr[[p]] <- tryCatch(msa_grr(msa_fit(altered, type = type, levels = levels, ...)),
                           error = conditionMessage)
    }
  }
  names(values) <- c(keys, parser_names)
  resolved <- msa_parse_resolved(failures, values, parser_names, n)
  structure(list(values = values, failures = failures, counts = counts,
                 resolved = resolved, grr = grr), class = "msa_parse_sensitivity")
}

msa_parse_values <- function(response, readable, prompts, parser) {
  values <- rep.int(NA_character_, length(response))
  n_warnings <- 0L
  for (i in which(readable)) {
    f <- if (is.function(parser)) parser else parser[[prompts[i]]]
    value <- withCallingHandlers(tryCatch(f(response[i]), error = function(e) NA),
      warning = function(w) {
        n_warnings <<- n_warnings + 1L
        invokeRestart("muffleWarning")
      })
    if (length(value) != 1L) value <- NA
    values[i] <- as.character(value)
  }
  list(values = values, n_warnings = n_warnings)
}

msa_parse_resolved <- function(failures, values, parser_names, n) {
  reference <- failures[[1L]]$calls$status[seq_len(n)]
  format_error <- reference %in% c("out_of_scale", "ambiguous", "parse_error")
  format_errors <- sum(format_error)
  out <- data.frame(parser = parser_names[-1L], format_errors = format_errors,
                    resolved = 0L, prop_resolved = NA_real_, new_failures = 0L,
                    changed_values = 0L, stringsAsFactors = FALSE)
  for (p in seq_len(nrow(out))) {
    status <- failures[[p + 1L]]$calls$status[seq_len(n)]
    out$resolved[p] <- sum(format_error & status == "ok")
    if (format_errors) out$prop_resolved[p] <- out$resolved[p] / format_errors
    out$new_failures[p] <- sum(reference == "ok" & status != "ok")
    both_ok <- reference == "ok" & status == "ok"
    out$changed_values[p] <- sum(values[[6L]][both_ok] != values[[6L + p]][both_ok])
  }
  out
}

#' @export
print.msa_parse_sensitivity <- function(x, ...) {
  cat("Parser counts:\n")
  print(x$counts, row.names = FALSE)
  cat("\nChanges relative to the first parser:\n")
  print(x$resolved, row.names = FALSE)
  invisible(x)
}
