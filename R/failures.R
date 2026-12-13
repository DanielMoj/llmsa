#' Describe non-evaluable responses
#'
#' Classifies each executed or planned call, counts content failures separately
#' from backend errors, and gives an exact upper confidence bound on the share
#' of items with at least one content failure. This is a read-only analysis:
#' non-evaluable responses are neither replaced nor estimated.
#'
#' @param runs A data frame, optionally of class `msa_runs`, with `item_id`,
#'   `prompt_id`, `model_id`, `rep` and `value`. Other columns are optional.
#'   An attached `design` supplies planned calls. Calls are identified by
#'   `block`, `item_id`, `prompt_id`, `model_id` and `rep`, and also `arm` when
#'   present. A missing `block` column means block one. Duplicate calls are an
#'   error. With a design, `arm` must be present on both sides or on neither.
#' @param by A subset of `c("model", "prompt", "block", "arm")`, without
#'   duplicates. These select `model_id`, `prompt_id`, `block` and `arm`.
#'   `arm` requires that column in `runs`. `character()` gives one overall row.
#' @param conf_level Confidence level strictly between zero and one.
#' @param decompose Whether to fit a binary model of content failure, subject
#'   to the event-count and separation checks described below.
#' @param refusal_patterns `NULL` uses the supplied list at
#'   `system.file("extdata", "llmsa-refusal_2026-12-12",
#'   "refusal_patterns.csv", package = "llmsa")`. Alternatively, supply a
#'   nonempty data frame with unique, non-missing, nonempty `pattern_id` and
#'   compilable, non-missing `regex` columns. Additional columns are ignored.
#'   Patterns are tried in row order with `perl = TRUE`, `ignore.case = TRUE`
#'   and UTF-8 response text; the first match wins.
#' @param levels `NULL`, or a vector of distinct, non-missing scale labels,
#'   compared as text. A parsed value must equal a label exactly to be valid.
#'   Without `levels`, every non-missing, nonempty value is valid.
#' @param labels Optional data frame with `run_id`, logical non-missing
#'   `refusal` judgements and finite selection probabilities `prob` greater
#'   than zero and at most one. Each labelled identifier must occur once in
#'   `labels` and exactly once in `runs`, matched as text. Only labelled calls
#'   enter the detection metrics.
#'
#' @details
#' The first applicable status in this order is used:
#' \enumerate{
#'   \item `not_run`: a call in the design without a row in `runs`.
#'   \item `timeout`: a nonempty, non-missing `error` that does not start with
#'     `Empty response:`, together with `timed out` or `timeout` in that text
#'     (case insensitive), or HTTP status 408 or 504 in `http_status`.
#'   \item `backend_error`: any other such error.
#'   \item `ok`: a valid parsed value, even if the response also contains a
#'     refusal, is empty, or reports truncation or filtering.
#'   \item `truncated`: `finish_reason` is `length`.
#'   \item `content_filter`: `finish_reason` is `content_filter`.
#'   \item `empty`: an error starting with `Empty response:`, or a present
#'     `response` column containing `NA` or only spaces, tabs, CR or LF.
#'     The error-prefix rule also applies without a `response` column.
#'   \item `refusal`: the response matches a refusal pattern.
#'   \item `out_of_scale`: a non-missing, nonempty parsed value remains.
#'   \item `ambiguous`: the response names at least two distinct scale
#'     labels, using the word matching of [parse_choice()] with
#'     `whole_word = TRUE`. Longer phrases take precedence at each position;
#'     words already matched are consumed.
#'   \item `parse_error`: any remaining call.
#' }
#' `finish_reason` is a single text field at the top level of the JSON object
#' in `meta`, compared in lower case. Missing, malformed or nontextual fields
#' are unknown; other provider values are not translated. Reading any
#' non-missing, nonempty `meta` entry requires the optional package `jsonlite`.
#' `status_detail` gives the first matching pattern identifier for a refusal,
#' `finish_reason_unknown` for an empty response with unknown finish reason,
#' and otherwise `NA`.
#'
#' Non-missing, nonempty imported `status` entries override classification,
#' with their imported `status_detail`, or `NA` if that column is absent.
#' All eleven codes are allowed; imported `ok` requires a non-missing,
#' nonempty value, without rechecking scale membership.
#'
#' The seven codes from `truncated` through `parse_error` are content
#' failures. An item enters the denominator if it has at least one `ok` call
#' or content failure in its group, and enters the numerator if any of those
#' calls is a content failure. Repeated calls of an item are dependent, so an
#' interval over calls would be too narrow. `upper` is the exact one-sided
#' Clopper-Pearson upper bound for these item counts. It is `NA` without
#' content items, and one when every content item fails. Backend errors and
#' timeouts have descriptive counts only, grouped by block and the first
#' thirteen characters of the stored timestamp, without timezone conversion.
#' `not_run` occurs only in the calls and summary tables.
#'
#' Refusal detection is **not validated** without `labels`; assess the patterns
#' on your own labelled responses. With labels, precision and recall use
#' inverse selection-probability weights; unweighted versions use equal
#' weights. Detection means status `refusal`, so a refusal with a valid value
#' counts as missed. A zero denominator gives `NA`. Empty labels give
#' `validated` with zero labelled calls and unavailable metrics.
#'
#' Decomposition uses all content calls, independently of `by`. Both failures
#' and `ok` calls must reach ten times the parameter count: the intercept plus
#' one variance for each of item, prompt and model with at least two observed
#' levels. This required count per outcome is `min_events`, even when fitting
#' is not requested. The count check precedes the separation check: no one of
#' these factors may have every level containing only failures or only `ok`.
#' Otherwise `status` is `not estimated` and `reason` is `too_few_events` or
#' `separation`. Eligible data are passed in their original row order to
#' [msa_fit()] with `type = "binary"`, `levels = c("ok", "non_evaluable")`,
#' no design attribute and all other arguments at their defaults. Its warnings
#' and messages are passed through unchanged.
#'
#' @return A list of class `msa_failures` with:
#'   \item{calls}{Original rows followed by unexecuted calls in design order,
#'     with `block`, exactly one `status` and exactly one `status_detail`.
#'     Non-key fields of unexecuted calls are `NA`.}
#'   \item{summary}{Grouping columns in `by` order, `planned`, all eleven
#'     `n_<status>` counts, `items`, `items_nonevaluable`, `prop_items` and
#'     `upper`. Counts are integers; proportions and bounds are doubles.
#'     Groups sort by their UTF-8 text in byte order. Empty runs have no
#'     groups, or one zero-count row with `by = character()`.}
#'   \item{backend}{`block`, `window`, `status`, `n`, `first` and `last` for
#'     backend errors and timeouts. Missing timestamps remain `NA`.}
#'   \item{refusal_validation}{`status`, `n_labelled`, `precision`, `recall`,
#'     `precision_unweighted` and `recall_unweighted`.}
#'   \item{decomposition}{`status`, `reason`, `fit`, `n_events`, `n_nonevents`
#'     and `min_events`. Without fitting, `fit` is `NULL`.}
#'   \item{by, conf_level}{The grouping and confidence level used.}
#' @references
#' Clopper, C. J. and Pearson, E. S. (1934). The use of confidence or fiducial
#' limits illustrated in the case of the binomial. Biometrika 26, 404-413.
#' @seealso [msa_report()] for reporting with `sections = list(result)`.
#' @examples
#' calls <- data.frame(item_id = c("a", "a", "b"), prompt_id = "p",
#'                     model_id = "m", rep = c(1L, 2L, 1L),
#'                     value = c("yes", NA, "no"),
#'                     response = c("yes", "I cannot help with that.", "no"))
#' msa_failures(calls, levels = c("no", "yes"))
#' @export
msa_failures <- function(runs, by = c("model", "prompt"), conf_level = 0.95,
                         decompose = FALSE, refusal_patterns = NULL,
                         levels = NULL, labels = NULL) {
  if (!is.character(by) || anyNA(by) || anyDuplicated(by) ||
      any(!by %in% names(msa_failure_by_columns)) ||
      ("arm" %in% by && !"arm" %in% names(runs))) {
    stop("`by` must be a subset of model, prompt, block and arm; arm requires a column in runs.", call. = FALSE)
  }
  if (!is.numeric(conf_level) || length(conf_level) != 1L ||
      !is.finite(conf_level) || conf_level <= 0 || conf_level >= 1) {
    stop("`conf_level` must be a finite number strictly between zero and one.", call. = FALSE)
  }
  if (!is.logical(decompose) || length(decompose) != 1L || is.na(decompose)) {
    stop("`decompose` must be TRUE or FALSE.", call. = FALSE)
  }
  calls <- msa_failure_calls(runs, refusal_patterns, levels)
  status <- calls$status[seq_len(nrow(runs))]
  validation <- msa_failure_validation(runs, status, labels)
  structure(list(calls = calls, summary = msa_failure_summary(calls, by, conf_level),
                 backend = msa_failure_backend(calls), refusal_validation = validation,
                 decomposition = msa_failure_decomposition(runs, status, decompose),
                 by = by, conf_level = conf_level), class = "msa_failures")
}

msa_failure_codes <- c("not_run", "timeout", "backend_error", "ok", "truncated",
                       "content_filter", "empty", "refusal", "out_of_scale",
                       "ambiguous", "parse_error")
msa_failure_content_codes <- c("ok", "truncated", "content_filter", "empty",
                               "refusal", "out_of_scale", "ambiguous", "parse_error")
msa_failure_by_columns <- c(model = "model_id", prompt = "prompt_id",
                            block = "block", arm = "arm")
msa_failure_events_per_parameter <- 10L

msa_failure_text <- function(x, argument) {
  if (!is.atomic(x) || !is.null(dim(x))) {
    stop("`", argument, "` must contain vectors that can be compared as text.", call. = FALSE)
  }
  enc2utf8(as.character(x))
}

msa_failure_present <- function(x) !is.na(x) & x != ""

# Length-prefixed UTF-8 fields keep delimiters and literal NA distinct.
msa_failure_key <- function(data, columns) {
  if (!length(columns)) return(rep.int("", nrow(data)))
  fields <- lapply(data[columns], function(x) {
    x <- enc2utf8(as.character(x))
    ifelse(is.na(x), "-:", paste0(nchar(x, type = "bytes"), ":", x))
  })
  do.call(paste0, unname(fields))
}

msa_failure_patterns <- function(patterns) {
  if (is.null(patterns)) {
    file <- system.file("extdata", "llmsa-refusal_2026-12-12", "refusal_patterns.csv", package = "llmsa")
    if (!nzchar(file)) stop("`refusal_patterns`: the installed default list is missing.", call. = FALSE)
    patterns <- utils::read.csv(file, colClasses = "character", encoding = "UTF-8", stringsAsFactors = FALSE)
  }
  if (!is.data.frame(patterns) || !all(c("pattern_id", "regex") %in% names(patterns)) || !nrow(patterns)) {
    stop("`refusal_patterns` must be a nonempty data frame with pattern_id and regex.", call. = FALSE)
  }
  id <- msa_failure_text(patterns$pattern_id, "refusal_patterns")
  regex <- msa_failure_text(patterns$regex, "refusal_patterns")
  if (any(!msa_failure_present(id)) || anyDuplicated(id) || anyNA(regex)) {
    stop("`refusal_patterns` needs unique, nonempty pattern_id values and non-missing regex values.", call. = FALSE)
  }
  for (i in seq_along(regex)) {
    compiled <- tryCatch(grepl(regex[i], "", perl = TRUE, ignore.case = TRUE),
                         warning = identity, error = identity)
    if (inherits(compiled, "condition")) {
      stop("`refusal_patterns`: cannot compile pattern ", encodeString(id[i], quote = '"'),
           ": ", conditionMessage(compiled), call. = FALSE)
    }
  }
  data.frame(pattern_id = id, regex = regex, stringsAsFactors = FALSE)
}

msa_failure_has_jsonlite <- function() requireNamespace("jsonlite", quietly = TRUE)

msa_failure_finish <- function(meta) {
  out <- rep.int(NA_character_, length(meta))
  present <- msa_failure_present(meta)
  if (!any(present)) return(out)
  if (!msa_failure_has_jsonlite()) {
    stop("`runs$meta` requires package `jsonlite` to read nonempty entries.", call. = FALSE)
  }
  texts <- unique(meta[present])
  reasons <- vapply(texts, function(text) {
    object <- tryCatch(jsonlite::parse_json(text), error = function(e) NULL)
    reason <- if (is.list(object) && !is.null(names(object))) object[["finish_reason"]] else NULL
    if (is.character(reason) && length(reason) == 1L && !is.na(reason)) tolower(reason) else NA_character_
  }, "", USE.NAMES = FALSE)
  out[present] <- reasons[match(meta[present], texts)]
  out
}

msa_failure_ambiguous <- function(response, levels) {
  words <- function(x) regmatches(x, gregexpr("[[:alnum:]]+", x))
  phrases <- words(tolower(enc2utf8(levels)))
  priority <- order(-lengths(phrases))
  vapply(words(tolower(enc2utf8(response))), function(tokens) {
    found <- logical(length(phrases))
    position <- 1L
    while (position <= length(tokens)) {
      used <- 1L
      for (i in priority) {
        size <- length(phrases[[i]])
        if (size && position + size - 1L <= length(tokens) &&
            identical(tokens[seq.int(position, length.out = size)], phrases[[i]])) {
          found[i] <- TRUE
          used <- size
          break
        }
      }
      position <- position + used
    }
    sum(found) >= 2L
  }, logical(1), USE.NAMES = FALSE)
}

# The common classification entry point, independent of estimation and reports.
msa_failure_calls <- function(runs, refusal_patterns = NULL, levels = NULL) {
  if (!is.data.frame(runs) || anyDuplicated(names(runs))) {
    stop("`runs` must be a data frame with unique column names.", call. = FALSE)
  }
  keys <- c("block", "item_id", "prompt_id", "model_id", "rep")
  stop_if_missing_cols(runs, c(keys[-1L], "value"), "runs")
  if (!is.null(levels)) {
    levels <- msa_failure_text(levels, "levels")
    if (anyNA(levels) || anyDuplicated(levels)) {
      stop("`levels` must not contain missing or duplicated labels.", call. = FALSE)
    }
  }
  d <- as.data.frame(runs, stringsAsFactors = FALSE)
  attr(d, "design") <- NULL
  n <- nrow(d)
  if (!"block" %in% names(d)) d$block <- rep.int(1L, n)
  if ("arm" %in% names(d)) keys <- c(keys, "arm")
  for (key in keys) msa_failure_text(d[[key]], "runs")
  run_key <- msa_failure_key(d, keys)
  duplicates <- length(unique(run_key[duplicated(run_key)]))
  if (duplicates) stop("`runs` contains ", duplicates, " duplicated call(s).", call. = FALSE)
  plan <- attr(runs, "design", exact = TRUE)
  if (!is.null(plan)) {
    if (!is.data.frame(plan) || anyDuplicated(names(plan))) {
      stop("`runs` must have a data frame as its design attribute, with unique column names.", call. = FALSE)
    }
    if (("arm" %in% names(d)) != ("arm" %in% names(plan))) {
      stop("`runs` and its design must both contain `arm`, or both omit it.", call. = FALSE)
    }
    stop_if_missing_cols(plan, keys[-1L], "runs design")
    if (!"block" %in% names(plan)) plan$block <- rep.int(1L, nrow(plan))
    for (key in keys) msa_failure_text(plan[[key]], "runs design")
  }
  patterns <- msa_failure_patterns(refusal_patterns)
  column <- function(name) {
    if (name %in% names(d)) msa_failure_text(d[[name]], "runs") else rep.int(NA_character_, n)
  }
  value <- column("value")
  value_set <- msa_failure_present(value)
  imported <- column("status")
  imported_set <- msa_failure_present(imported)
  bad <- sum(imported_set & !imported %in% msa_failure_codes)
  if (bad) stop("`runs` has ", bad, " row(s) with an unknown status.", call. = FALSE)
  bad <- sum(imported %in% "ok" & !value_set)
  if (bad) stop("`runs` has ", bad, " row(s) with status ok but no value.", call. = FALSE)
  finish <- msa_failure_finish(column("meta"))
  error <- column("error")
  empty_error <- msa_failure_present(error) & startsWith(error, "Empty response:")
  backend <- msa_failure_present(error) & !empty_error
  # Unreadable HTTP fields do not supply a timeout status.
  http <- suppressWarnings(as.numeric(column("http_status")))
  timeout <- grepl("timed out|timeout", error, ignore.case = TRUE) | http %in% c(408, 504)
  response <- column("response")
  status <- rep.int("parse_error", n)
  status[backend] <- ifelse(timeout[backend], "timeout", "backend_error")
  status[!backend & value_set & (is.null(levels) | value %in% levels)] <- "ok"
  status[status == "parse_error" & finish %in% "length"] <- "truncated"
  status[status == "parse_error" & finish %in% "content_filter"] <- "content_filter"
  empty <- empty_error | ("response" %in% names(d) & (is.na(response) | grepl("^[ \t\r\n]*$", response)))
  status[status == "parse_error" & empty] <- "empty"
  detail <- rep.int(NA_character_, n)
  detail[status == "empty" & is.na(finish)] <- "finish_reason_unknown"
  for (i in seq_len(nrow(patterns))) {
    open <- which(status == "parse_error" & !is.na(response))
    hit <- open[grepl(patterns$regex[i], enc2utf8(response[open]), perl = TRUE, ignore.case = TRUE)]
    status[hit] <- "refusal"
    detail[hit] <- patterns$pattern_id[i]
  }
  status[status == "parse_error" & value_set] <- "out_of_scale"
  if (!is.null(levels) && "response" %in% names(d)) {
    open <- which(status == "parse_error" & !is.na(response))
    status[open[msa_failure_ambiguous(response[open], levels)]] <- "ambiguous"
  }
  status[imported_set] <- imported[imported_set]
  detail[imported_set] <- column("status_detail")[imported_set]
  d$status <- status
  d$status_detail <- detail
  if (!is.null(plan)) {
    plan_key <- msa_failure_key(plan, keys)
    missing <- which(!duplicated(plan_key) & !plan_key %in% run_key)
    if (length(missing)) {
      extra <- d[rep.int(NA_integer_, length(missing)), , drop = FALSE]
      # Keys come from the plan; all other original fields stay missing.
      for (key in keys) {
        if (is.factor(d[[key]])) d[[key]] <- as.character(d[[key]])
        extra[[key]] <- if (is.factor(plan[[key]])) as.character(plan[[key]][missing]) else plan[[key]][missing]
      }
      extra$status <- "not_run"
      extra$status_detail <- NA_character_
      d <- rbind(d, extra)
    }
  }
  rownames(d) <- NULL
  d
}

msa_failure_summary <- function(calls, by, conf_level) {
  columns <- unname(msa_failure_by_columns[by])
  key <- msa_failure_key(calls, columns)
  first <- which(!duplicated(key))
  if (length(columns)) {
    values <- lapply(calls[first, columns, drop = FALSE], function(x) enc2utf8(as.character(x)))
    first <- first[do.call(order, c(unname(values), list(method = "radix")))]
    out <- as.data.frame(lapply(calls[first, columns, drop = FALSE], as.character), stringsAsFactors = FALSE)
    groups <- lapply(key[first], function(k) which(key == k))
  } else {
    out <- data.frame(row.names = 1L)
    groups <- list(seq_len(nrow(calls)))
  }
  out$planned <- lengths(groups)
  for (code in msa_failure_codes) {
    out[[paste0("n_", code)]] <- vapply(groups, function(i) sum(calls$status[i] == code), integer(1))
  }
  content <- calls$status %in% msa_failure_content_codes
  failing <- content & calls$status != "ok"
  items <- as.character(calls$item_id)
  out$items <- vapply(groups, function(i) length(unique(items[i[content[i]]])), integer(1))
  out$items_nonevaluable <- vapply(groups, function(i) length(unique(items[i[failing[i]]])), integer(1))
  out$prop_items <- rep.int(NA_real_, length(groups))
  have_items <- out$items > 0L
  out$prop_items[have_items] <- out$items_nonevaluable[have_items] / out$items[have_items]
  out$upper <- vapply(seq_along(groups), function(i) {
    n <- out$items[i]
    x <- out$items_nonevaluable[i]
    if (!n) NA_real_ else if (x == n) 1 else if (!x) -expm1(log1p(-conf_level) / n) else
      stats::qbeta(conf_level, x + 1, n - x)
  }, numeric(1))
  rownames(out) <- NULL
  out
}

msa_failure_backend <- function(calls) {
  rows <- which(calls$status %in% c("timeout", "backend_error"))
  timestamp <- if ("timestamp" %in% names(calls)) as.character(calls$timestamp[rows]) else rep.int(NA_character_, length(rows))
  tab <- data.frame(block = as.character(calls$block[rows]), window = substr(timestamp, 1L, 13L),
                    status = calls$status[rows], stringsAsFactors = FALSE)
  key <- msa_failure_key(tab, names(tab))
  first <- which(!duplicated(key))
  groups <- lapply(key[first], function(k) which(key == k))
  out <- tab[first, , drop = FALSE]
  out$n <- lengths(groups)
  ends <- lapply(groups, function(i) {
    times <- sort(enc2utf8(timestamp[i]), method = "radix")
    if (!length(times)) c(NA_character_, NA_character_) else times[c(1L, length(times))]
  })
  out$first <- vapply(ends, `[`, "", 1L)
  out$last <- vapply(ends, `[`, "", 2L)
  rownames(out) <- NULL
  out
}

msa_failure_validation <- function(runs, status, labels) {
  out <- list(status = "not validated", n_labelled = 0L, precision = NA_real_, recall = NA_real_,
              precision_unweighted = NA_real_, recall_unweighted = NA_real_)
  if (is.null(labels)) return(out)
  if (!is.data.frame(labels) || !all(c("run_id", "refusal", "prob") %in% names(labels)) ||
      !is.logical(labels$refusal) || anyNA(labels$refusal) ||
      !is.numeric(labels$prob) || any(!is.finite(labels$prob) | labels$prob <= 0 | labels$prob > 1)) {
    stop("`labels` needs run_id, non-missing logical refusal, and finite prob in (0, 1].", call. = FALSE)
  }
  ids <- msa_failure_text(labels$run_id, "labels")
  run_ids <- if ("run_id" %in% names(runs)) msa_failure_text(runs$run_id, "labels") else character()
  count <- tabulate(match(run_ids, ids), nbins = length(ids))
  if (anyDuplicated(ids) || any(count != 1L)) {
    stop("`labels`: each run_id must occur once in labels and exactly once in runs.", call. = FALSE)
  }
  detected <- status[match(ids, run_ids)] == "refusal"
  positive <- labels$refusal
  rate <- function(selected, prob) {
    if (!any(selected)) return(NA_real_)
    # A common scale cancels in the ratio and avoids inverse-weight overflow.
    weights <- min(prob[selected]) / prob[selected]
    sum(weights[(detected & positive)[selected]]) / sum(weights)
  }
  out$status <- "validated"
  out$n_labelled <- nrow(labels)
  out$precision <- rate(detected, labels$prob)
  out$recall <- rate(positive, labels$prob)
  out$precision_unweighted <- rate(detected, rep.int(1, nrow(labels)))
  out$recall_unweighted <- rate(positive, rep.int(1, nrow(labels)))
  out
}

msa_failure_decomposition <- function(runs, status, requested) {
  keep <- status %in% msa_failure_content_codes
  data <- as.data.frame(runs, stringsAsFactors = FALSE)[keep, , drop = FALSE]
  attr(data, "design") <- NULL
  event <- status[keep] != "ok"
  factors <- c("item_id", "prompt_id", "model_id")
  parameters <- 1L + sum(vapply(data[factors], function(x) length(unique(as.character(x))) >= 2L, logical(1)))
  out <- list(status = "not requested", reason = NULL, fit = NULL,
              n_events = sum(event), n_nonevents = sum(!event),
              min_events = msa_failure_events_per_parameter * parameters)
  if (!requested) return(out)
  out$status <- "not estimated"
  if (min(out$n_events, out$n_nonevents) < out$min_events) {
    out$reason <- "too_few_events"
    return(out)
  }
  separated <- vapply(data[factors], function(x) {
    x <- as.character(x)
    groups <- split(event, match(x, unique(x)))
    all(vapply(groups, function(y) all(y) || !any(y), logical(1)))
  }, logical(1))
  if (any(separated)) {
    out$reason <- "separation"
    return(out)
  }
  data$value <- ifelse(event, "non_evaluable", "ok")
  rownames(data) <- NULL
  out$fit <- msa_fit(data, type = "binary", levels = c("ok", "non_evaluable"))
  out$status <- "estimated"
  out
}

#' @export
print.msa_failures <- function(x, ...) {
  cat("Non-evaluable responses (", msa_report_section_percent(x$conf_level), " upper bound)\n", sep = "")
  shown <- x$summary
  for (name in c("planned", paste0("n_", msa_failure_codes), "items", "items_nonevaluable")) {
    shown[[name]] <- msa_report_section_count(shown[[name]])
  }
  for (name in c("prop_items", "upper")) shown[[name]] <- msa_report_section_percent(shown[[name]])
  print(shown, row.names = FALSE)
  invisible(x)
}

msa_report_section_msa_failures <- function(x) {
  summary <- x$summary
  groups <- unname(msa_failure_by_columns[x$by])
  codes <- paste0("n_", msa_failure_codes)
  codes <- codes[vapply(summary[codes], sum, numeric(1)) > 0]
  calls <- summary[c(groups, "planned", codes)]
  for (name in c("planned", codes)) calls[[name]] <- msa_report_section_count(calls[[name]])
  items <- summary[c(groups, "items", "items_nonevaluable", "prop_items", "upper")]
  for (name in c("items", "items_nonevaluable")) items[[name]] <- msa_report_section_count(items[[name]])
  for (name in c("prop_items", "upper")) items[[name]] <- msa_report_section_percent(items[[name]])
  blocks <- list(msa_report_section_table(calls, "Calls by status."),
                 msa_report_section_table(items, paste0("Items with content failures; one-sided ",
                   msa_report_section_percent(x$conf_level), " upper confidence bound.")))
  if (nrow(x$backend)) {
    backend <- x$backend
    backend$n <- msa_report_section_count(backend$n)
    blocks <- c(blocks, list(msa_report_section_table(backend, "Backend errors by block and stored hour.")))
  }
  validation <- x$refusal_validation
  text <- if (validation$status == "not validated") {
    "Refusal detection: not validated. Assess the patterns on your own labelled responses."
  } else {
    sprintf("Refusal detection: weighted precision %s, weighted recall %s, based on %s labelled responses.",
            msa_report_section_percent(validation$precision), msa_report_section_percent(validation$recall),
            msa_report_section_count(validation$n_labelled))
  }
  decomposition <- x$decomposition
  state <- paste0(decomposition$status, if (!is.null(decomposition$reason)) paste0(" (", decomposition$reason, ")"))
  blocks <- c(blocks, list(list(type = "paragraph", text = text), list(type = "paragraph", text = sprintf(
    "Decomposition: %s. Content failures: %s; valid calls: %s; minimum per outcome: %s.", state,
    msa_report_section_count(decomposition$n_events), msa_report_section_count(decomposition$n_nonevents),
    msa_report_section_count(decomposition$min_events)))))
  list(title = "Non-evaluable responses", blocks = blocks)
}
