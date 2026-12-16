test_that("parser sensitivity reports resolved errors, new failures and changed values separately", {
  # Synthetic responses and parsers; one example of each kind of change.
  runs <- failures_test_runs(3L)
  runs$response <- c("A", "B", "unknown")
  strict <- function(x) if (x %in% c("A", "B")) x else NA_character_
  alternative <- function(x) switch(x, A = "B", B = NA_character_, "A")
  before <- runs
  result <- msa_parse_sensitivity(runs, list(strict = strict, alternative = alternative), levels = c("A", "B"))
  expect_s3_class(result, "msa_parse_sensitivity")
  expect_identical(result$values$strict, c("A", "B", NA_character_))
  expect_identical(result$values$alternative, c("B", NA_character_, "A"))
  expect_identical(result$resolved, data.frame(parser = "alternative", format_errors = 1L,
                   resolved = 1L, prop_resolved = 1, new_failures = 1L, changed_values = 1L))
  expect_null(result$grr)
  expect_identical(runs, before)
})

test_that("sensitivity calls scalar parsers exactly once and counts warnings even before errors", {
  texts <- c("two", "error", "null", "many", "number", "logical", "factor", "fraction", "", "  ", NA, "ignored", "also ignored")
  runs <- failures_test_runs(length(texts))
  runs$response <- texts
  runs$error <- c("", rep(NA_character_, 10L), "backend failure", " ")
  attr(runs, "note") <- list(unchanged = TRUE)
  before <- serialize(runs, NULL)
  seen <- character()
  quirky <- function(text) {
    stopifnot(is.character(text), length(text) == 1L)
    seen <<- c(seen, text)
    switch(text,
      two = { warning("first", call. = FALSE); warning("second"); "A" },
      error = { warning("before error"); stop("synthetic parse failure") },
      null = NULL, many = c("A", "B"), number = 12.5, logical = TRUE,
      factor = factor("A"), fraction = 1 / 3, "blank")
  }
  got <- failures_test_conditions(msa_parse_sensitivity(runs, list(quirky = quirky, identity = parse_identity)))
  expect_length(got$warnings, 0L)
  expect_length(got$messages, 0L)
  result <- got$value
  expect_identical(seen, texts[seq_len(10L)])
  expect_identical(result$values$quirky,
                   c("A", NA, NA, NA, "12.5", "TRUE", "A", as.character(1 / 3), "blank", "blank", NA, NA, NA))
  expect_identical(result$counts$n_warnings, c(3L, 0L))
  expect_identical(result$values$identity, c(texts[1:8], "", "", NA, NA, NA))
  expect_identical(serialize(runs, NULL), before)
})

test_that("prompt dispatch accepts unused functions and handles runs without an error column", {
  runs <- failures_test_runs(4L)
  runs$prompt_id <- c("p3", "p1", "p2", "p1")
  runs$response <- c(" a ", "a", "b", "")
  dispatch <- list(p1 = toupper, p2 = function(x) "B", p3 = parse_identity,
                     unused = function(x) stop("unused prompt called"))
  parsers <- list(by_prompt = dispatch, same = dispatch, plain = parse_identity)
  result <- msa_parse_sensitivity(runs, parsers)
  expect_identical(result$values$by_prompt, c("a", "A", "B", ""))
  expect_identical(result$values$same, result$values$by_prompt)
  expect_identical(result$failures$same, result$failures$by_prompt)
  expect_identical(names(result$failures), names(parsers))
  expect_identical(result$resolved$parser, c("same", "plain"))
  expect_identical(result$resolved$format_errors, c(0L, 0L))
  expect_identical(result$resolved$prop_resolved, c(NA_real_, NA_real_))
  expect_identical(result$resolved$changed_values, c(0L, 2L))
})

test_that("sensitivity validates required columns, parser lists and exact fit types", {
  skip_in_cran_like_check()
  runs <- failures_test_runs(2L)
  runs$response <- c("A", "B")
  calls <- 0L
  record <- function(x) { calls <<- calls + 1L; x }
  parsers <- list(a = record, b = record)
  expect_error(msa_parse_sensitivity(as.list(runs), parsers), "runs", fixed = TRUE)
  duplicate <- runs
  names(duplicate)[1L] <- "value"
  expect_error(msa_parse_sensitivity(duplicate, parsers), "runs", fixed = TRUE)
  for (column in c("response", "value", "item_id", "prompt_id", "model_id", "rep")) {
    missing <- runs
    missing[[column]] <- NULL
    expect_error(msa_parse_sensitivity(missing, parsers), column, fixed = TRUE)
  }
  for (type in list("num", c("numeric", "ordinal", "binary"), NA, "unknown", character(), 1, matrix("numeric"))) {
    expect_error(msa_parse_sensitivity(runs, parsers, type = type), "type", fixed = TRUE)
  }
  for (bad in list(record, list(a = record), list(record, record), list(a = record, a = record),
                   stats::setNames(parsers, c("", "b")), stats::setNames(parsers, c("a", NA)))) {
    expect_error(msa_parse_sensitivity(runs, bad), "parsers", fixed = TRUE)
  }
  runs$prompt_id <- c("p1", "p3")
  bad_entries <- list("identity", list(), list(p1 = record), list(p1 = "x", p3 = record),
                       list(p1 = record, p1 = record, p3 = record),
                       stats::setNames(list(record, record), c("p1", "")),
                       stats::setNames(list(record, record), c("p1", NA_character_)))
  for (bad in bad_entries) {
    err <- tryCatch(msa_parse_sensitivity(runs, list(reference = record, problematic = bad)), error = identity)
    expect_s3_class(err, "error")
    expect_match(conditionMessage(err), "problematic", fixed = TRUE)
  }
  err <- tryCatch(msa_parse_sensitivity(runs, list(reference = list(p2 = record), other = record)), error = identity)
  for (name in c("reference", "p1", "p3")) expect_match(conditionMessage(err), name, fixed = TRUE)
  expect_identical(calls, 0L)
})

test_that("values preserve key types, row order and parser names that collide with keys", {
  runs <- failures_test_runs(2L)
  runs$block <- factor(c("second", "first"))
  runs$item_id <- factor(c("z", "a"))
  runs$rep <- c(2, 1)
  runs$response <- c(" B ", " A ")
  parsers <- list(rep = parse_identity, "parser with spaces" = toupper)
  result <- msa_parse_sensitivity(runs, parsers)
  keys <- c("block", "item_id", "prompt_id", "model_id", "rep")
  expect_identical(names(result$values), c(keys, names(parsers)))
  for (key in keys) expect_identical(result$values[[key]], runs[[key]])
  expect_identical(result$values[[6L]], c("B", "A"))
  expect_identical(result$values[[7L]], c(" B ", " A "))
})

test_that("sensitivity uses failure classification and includes planned calls only in its counts", {
  skip_in_cran_like_check()
  design <- msa_design(c(a = "a", b = "b", c = "c"), c(p = "{text}"), "m", reps = 1, order = "fixed")
  full <- msa_run(design, function(prompt, model, row) "A", verbose = FALSE)
  runs <- full[c(3L, 1L), ]
  attr(runs, "design") <- design
  parsers <- list(identity = parse_identity, missing = function(x) NA_character_)
  before <- runs
  patterns <- data.frame(pattern_id = "own", regex = "^A$")
  result <- msa_parse_sensitivity(runs, parsers, levels = "A", by = c("prompt", "block"), refusal_patterns = patterns)
  expect_identical(nrow(result$values), 2L)
  expect_identical(result$values$item_id, runs$item_id)
  expect_identical(result$counts$n_not_run, c(1L, 1L))
  expect_identical(result$counts$n_refusal, c(0L, 2L))
  for (p in names(parsers)) {
    altered <- runs
    altered$value <- result$values[[p]]
    direct <- msa_failures(altered, by = c("prompt", "block"), levels = "A", refusal_patterns = patterns, decompose = FALSE)
    expect_identical(result$failures[[p]], direct)
    expect_identical(tail(direct$calls$status, 1L), "not_run")
  }
  expect_identical(result$resolved$new_failures, 2L)
  expect_identical(result$resolved$format_errors, 0L)
  expect_identical(result$resolved$prop_resolved, NA_real_)
  expect_identical(runs, before)
})

test_that("empty runs keep typed result tables with or without a pending design", {
  runs <- failures_test_runs(0L)
  runs$response <- character()
  calls <- 0L
  parser <- function(x) { calls <<- calls + 1L; x }
  parsers <- list(a = parser, b = parser, c = parser)
  codes <- c("not_run", "timeout", "backend_error", "ok", "truncated", "content_filter", "empty",
              "refusal", "out_of_scale", "ambiguous", "parse_error")
  for (pending in c(FALSE, TRUE)) {
    if (pending) attr(runs, "design") <- msa_design(c(a = "a", b = "b"), c(p = "{text}"), "m", reps = 1, order = "fixed")
    result <- msa_parse_sensitivity(runs, parsers, by = character())
    expect_identical(nrow(result$values), 0L)
    expect_identical(result$values$block, integer())
    for (p in names(parsers)) expect_identical(result$values[[p]], character())
    expect_identical(names(result$counts), c("parser", paste0("n_", codes), "n_warnings"))
    expect_true(all(vapply(result$counts[-1L], is.integer, logical(1))))
    expect_identical(result$counts$n_not_run, rep(if (pending) 2L else 0L, 3L))
    expect_true(all(as.matrix(result$counts[, -c(1L, 2L)]) == 0L))
    expect_identical(result$resolved, data.frame(parser = c("b", "c"), format_errors = 0L,
                     resolved = 0L, prop_resolved = NA_real_, new_failures = 0L, changed_values = 0L))
  }
  expect_identical(calls, 0L)
})

test_that("resolved counts exclude content failures and count every transition away from ok", {
  skip_if_not_installed("jsonlite")
  # A constructed transition table, with three reference format errors and
  # seven different content failures newly exposed by the alternative parser.
  text <- c("outside", "A or B", "unknown", "A", "unreadable", "REFUSE first", "",
              "cut off", "filtered", "B or A", "outside again", "REFUSE second", " ")
  reference <- c("X", NA, NA, "A", rep("A", 5L), "B", "B", NA, NA)
  alternative <- c("A", "B", NA, "B", rep(NA_character_, 6L), "X", "A", "B")
  runs <- failures_test_runs(length(text))
  runs$response <- text
  runs$meta <- NA_character_
  runs$meta[8:9] <- c('{"finish_reason":"length"}', '{"finish_reason":"content_filter"}')
  parsers <- list(reference = function(x) reference[match(x, text)],
                   alternative = function(x) alternative[match(x, text)])
  patterns <- data.frame(pattern_id = "synthetic", regex = "^REFUSE")
  result <- msa_parse_sensitivity(runs, parsers, levels = c("A", "B"), refusal_patterns = patterns)
  expect_identical(result$failures$reference$calls$status,
                   c("out_of_scale", "ambiguous", "parse_error", rep("ok", 8L), "refusal", "empty"))
  expect_identical(result$failures$alternative$calls$status,
                   c("ok", "ok", "parse_error", "ok", "parse_error", "refusal", "empty", "truncated",
                     "content_filter", "ambiguous", "out_of_scale", "ok", "ok"))
  expect_identical(result$resolved, data.frame(parser = "alternative", format_errors = 3L,
                   resolved = 2L, prop_resolved = 2 / 3, new_failures = 7L, changed_values = 1L))
  reversed <- msa_parse_sensitivity(runs[rev(seq_len(nrow(runs))), ], parsers,
                                    levels = c("A", "B"), refusal_patterns = patterns)
  expect_identical(reversed$values$reference, rev(result$values$reference))
  expect_identical(reversed$values$alternative, rev(result$values$alternative))
  expect_identical(reversed$counts, result$counts)
  expect_identical(reversed$resolved, result$resolved)
})

test_that("imported statuses retain their precedence under every parser", {
  runs <- failures_test_runs(2L)
  runs$response <- c("A", "B")
  runs$status <- c("parse_error", "ok")
  runs$status_detail <- c("imported failure", "imported success")
  parsers <- list(original = parse_identity, lower = tolower)
  result <- msa_parse_sensitivity(runs, parsers, levels = c("A", "B"))
  for (p in names(parsers)) {
    expect_identical(result$failures[[p]]$calls$status, runs$status)
    expect_identical(result$failures[[p]]$calls$status_detail, runs$status_detail)
  }
  expect_identical(result$values$lower, c("a", "b"))
  expect_identical(result$resolved$changed_values, 1L)
  expect_identical(result$resolved$resolved, 0L)
  expect_error(msa_parse_sensitivity(runs, list(a = parse_identity, b = function(x) NA_character_)),
               "status ok but no value", fixed = TRUE)
  runs$status <- runs$status_detail <- NULL
  result <- msa_parse_sensitivity(runs, parsers, levels = c("A", "B"))
  expect_identical(result$failures$lower$calls$status, rep("out_of_scale", 2L))
})

test_that("without a type no fit is called and fit arguments stay unevaluated", {
  fits <- 0L
  local_mocked_bindings(msa_fit = function(...) { fits <<- fits + 1L; stop("unexpected fit") }, .package = "llmsa")
  runs <- failures_test_runs(2L)
  runs$response <- c("A", "B")
  result <- msa_parse_sensitivity(runs, list(a = parse_identity, b = parse_identity),
                                  unused = stop("fit arguments must stay lazy"))
  expect_identical(fits, 0L)
  expect_null(result$grr)
  for (bad in list(c("model", "model"), "unknown", NULL)) {
    expect_error(msa_parse_sensitivity(runs, list(a = parse_identity, b = parse_identity), by = bad), "by", fixed = TRUE)
  }
  expect_error(msa_parse_sensitivity(runs, list(a = parse_identity, b = parse_identity), levels = c("A", "A")),
               "levels", fixed = TRUE)
  expect_error(msa_parse_sensitivity(runs, list(a = parse_identity, b = parse_identity), refusal_patterns = data.frame()),
               "refusal_patterns", fixed = TRUE)
})

test_that("printing sensitivity displays the stored tables and returns the object invisibly", {
  for (response in list(c("a", "B"), character())) {
    runs <- failures_test_runs(length(response))
    runs$response <- response
    calls <- 0L
    parser <- function(x) { calls <<- calls + 1L; x }
    result <- msa_parse_sensitivity(runs, list(a = parser, b = toupper))
    before <- calls
    printed <- capture.output(value <- withVisible(print(result)))
    expect_identical(value$value, result)
    expect_false(value$visible)
    for (tab in list(result$counts, result$resolved)) {
      expected <- capture.output(print(tab, row.names = FALSE))
      expect_true(all(expected %in% printed))
    }
    expect_identical(calls, before)
  }
})

test_that("parsers by prompt must be a list with complete names even when every prompt is covered", {
  # Specification of msa_parse_sensitivity(), rule 1.2: an entry is a function or a named list of functions that
  # covers every prompt of the run; otherwise the error names the entry. Own-output contract: it carries no call.
  runs <- failures_test_runs(2L)
  runs$response <- c("A", "B")
  covering <- list(parse_identity, parse_identity)
  entries <- list(stats::setNames(covering, c("p", NA_character_)), stats::setNames(covering, c("p", "")),
                  list2env(list(p = parse_identity)))
  for (entry in entries) {
    failures_test_error(msa_parse_sensitivity(runs, list(reference = parse_identity, by_prompt = entry)), "by_prompt")
  }
  # A run without rows has no prompt to cover; the list still needs its names.
  parsers <- list(reference = parse_identity, by_prompt = covering)
  failures_test_error(msa_parse_sensitivity(runs[FALSE, ], parsers), "by_prompt")
})

test_that("errors of the parser comparison name the argument and carry no call", {
  # Rule 1.2: the error for a run without responses names `response`, the one for the parsers the entry.
  # Own-output contract: the errors also name the argument and carry no call.
  runs <- failures_test_runs(2L)
  runs$response <- c("A", "B")
  runs$error <- NA_character_
  parsers <- list(reference = parse_identity, other = parse_identity)
  failures_test_error(msa_parse_sensitivity(as.list(runs), parsers), "runs")
  failures_test_error(msa_parse_sensitivity(runs[names(runs) != "response"], parsers), c("runs", "response"))
  failures_test_error(msa_parse_sensitivity(runs, parsers, type = "num"), "type")
  failures_test_error(msa_parse_sensitivity(runs, parsers[1L]), "parsers")
  failures_test_error(msa_parse_sensitivity(runs, list(reference = parse_identity, other = "A")), c("parsers", "other"))
  for (column in c("prompt_id", "response", "error")) {
    nested <- runs
    nested[[column]] <- I(as.list(nested[[column]]))
    failures_test_error(msa_parse_sensitivity(nested, parsers), c("runs", column))
  }
})

test_that("the error for uncovered prompts keeps the missing identifiers apart", {
  # Rule 1.2: the error names the entry and every missing identifier. Own-output contract: the identifiers stand
  # apart from each other and from the words next to them, and the error carries no call.
  runs <- failures_test_runs(3L)
  runs$prompt_id <- c("p1", "p2", "p3")
  runs$response <- "A"
  parsers <- list(reference = parse_identity, by_prompt = list(p2 = parse_identity))
  got <- failures_test_error(msa_parse_sensitivity(runs, parsers), "by_prompt")
  text <- conditionMessage(got$value)
  for (id in c("p1", "p3")) expect_match(text, sprintf("(^|[[:space:]])%s([[:space:][:punct:]]|$)", id))
  expect_false(grepl("p2", text, fixed = TRUE))
})
