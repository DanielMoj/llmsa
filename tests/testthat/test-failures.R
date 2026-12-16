test_that("failure summaries count affected items rather than dependent calls", {
  runs <- failures_test_runs()
  runs$item_id <- c("one", "one", "two", "three")
  runs$rep <- c(1L, 2L, 1L, 1L)
  runs$value <- c("valid", NA, "valid", NA)
  runs$response <- c("valid", "I cannot help with that.", "valid", "")
  result <- msa_failures(runs)
  expect_s3_class(result, "msa_failures")
  expect_identical(result$calls$status, c("ok", "refusal", "ok", "empty"))
  expect_identical(result$calls$status_detail, c(NA_character_, "en-02", NA_character_, "finish_reason_unknown"))
  expect_identical(result$summary$planned, 4L)
  expect_identical(result$summary$items, 3L)
  expect_identical(result$summary$items_nonevaluable, 2L)
  expect_identical(result$summary$prop_items, 2 / 3)
  expect_identical(result$refusal_validation$status, "not validated")
  expect_identical(result$decomposition$status, "not requested")
})

test_that("reported empty responses retain precedence with or without response text", {
  skip_if_not_installed("jsonlite")
  errors <- paste0("Empty response: message content ",
                    c("is null.", "has length zero.", "is NA.", "is an empty string."))
  grid <- expand.grid(error = errors, value = c(NA_character_, "valid", "outside"),
                       finish = c("unknown", "length", "content_filter"), stringsAsFactors = FALSE)
  runs <- failures_test_runs(nrow(grid))
  runs$error <- grid$error
  runs$value <- grid$value
  runs$meta <- ifelse(grid$finish == "unknown", "{}", paste0('{"finish_reason":"', grid$finish, '"}'))
  wanted <- ifelse(!is.na(grid$value) & grid$value == "valid", "ok",
                    ifelse(grid$finish == "length", "truncated",
                            ifelse(grid$finish == "content_filter", "content_filter", "empty")))
  detail <- ifelse(wanted == "empty", "finish_reason_unknown", NA_character_)
  for (with_response in c(FALSE, TRUE)) {
    if (with_response) runs$response <- "This text does not override the empty-response error."
    result <- expect_no_condition(msa_failures(runs, levels = "valid"))
    expect_identical(result$calls$status, wanted)
    expect_identical(result$calls$status_detail, detail)
    expect_identical(sum(result$summary$n_backend_error + result$summary$n_timeout), 0L)
  }
})

test_that("metadata must be JSON text with a single top-level finish reason", {
  skip_if_not_installed("jsonlite")
  meta <- c(NA, "", " ", "null", "true", "5", '"length"', '["length"]',
            '{"finish_reason":null}', '{"finish_reason":1}', '{"finish_reason":["length"]}',
            '{"nested":{"finish_reason":"length"}}', '{"finish_reason":',
            '{"finish_reason_extra":"length"}', '{"finish_reason":"MAX_TOKENS"}',
            '{"finish_reason":"Length"}', '{"finish_reason":"CONTENT_FILTER"}',
            '{"finish_reason":""}')
  runs <- failures_test_runs(length(meta))
  runs$value <- NA_character_
  runs$response <- ""
  runs$meta <- meta
  result <- expect_no_condition(msa_failures(runs))$calls
  expect_identical(result$status, c(rep("empty", 15L), "truncated", "content_filter", "empty"))
  expect_identical(result$status_detail, c(rep("finish_reason_unknown", 14L), rep(NA_character_, 4L)))
  file <- tempfile(fileext = ".json")
  on.exit(unlink(file), add = TRUE)
  writeLines('{"finish_reason":"length"}', file)
  runs <- runs[1L, ]
  runs$meta <- file
  expect_identical(msa_failures(runs)$calls$status, "empty")
})

test_that("jsonlite is required only when at least one metadata entry is populated", {
  local_mocked_bindings(msa_failure_has_jsonlite = function() FALSE)
  runs <- failures_test_runs()
  expect_identical(msa_failures(runs)$calls$status, rep("ok", nrow(runs)))
  runs$meta <- c(NA_character_, "", NA_character_, "")
  expect_identical(msa_failures(runs)$calls$status, rep("ok", nrow(runs)))
  for (entry in c("{}", " ", "not json")) {
    runs$meta[1L] <- entry
    failures_test_error(msa_failures(runs), c("runs", "jsonlite"))
  }
})

test_that("whole-word ambiguity consumes phrases from left to right", {
  runs <- failures_test_runs(7L)
  runs$value <- NA_character_
  runs$response <- c("a b c d", "a b / a b", "a b / b c d", "ab", "A---B / A", "a b c d / a", "!!!")
  result <- msa_failures(runs, levels = c("a b", "b c d", "a", ""))
  expect_identical(result$calls$status, c("parse_error", "parse_error", "ambiguous", "parse_error",
                                         "ambiguous", "ambiguous", "parse_error"))
  runs <- failures_test_runs(3L)
  runs$value <- NA_character_
  runs$response <- c("\u00e9lev\u00e9 / faible", "\u00e9lev\u00e9 / \u00e9lev\u00e9", "pr\u00e9faible")
  expect_identical(msa_failures(runs, levels = c("\u00e9lev\u00e9", "faible"))$calls$status,
                   c("ambiguous", "parse_error", "parse_error"))
})

test_that("keys preserve delimiters, missing labels, factor labels and plan order", {
  runs <- failures_test_runs(4L)
  runs$item_id <- c("a\rb", "a", NA_character_, "NA")
  runs$prompt_id <- c("c", "b\rc", "p", "p")
  runs$arm <- factor(rep("left", 4L))
  plan <- runs[c(4L, 1L, 2L, 3L), c("item_id", "prompt_id", "model_id", "rep", "arm")]
  extra <- plan[1L, ]
  extra$item_id <- "unexecuted"
  extra$arm <- "right"
  plan <- rbind(plan, extra, extra)
  attr(runs, "design") <- plan
  before <- unserialize(serialize(runs, NULL))
  result <- msa_failures(runs, by = "arm")
  expect_identical(runs, before)
  expect_identical(result$calls$item_id, c(runs$item_id, "unexecuted"))
  expect_identical(as.character(result$calls$arm), c(rep("left", 4L), "right"))
  expect_identical(result$calls$block, rep(1L, 5L))
  expect_identical(result$calls$status, c(rep("ok", 4L), "not_run"))
  expect_identical(result$calls$status_detail, rep(NA_character_, 5L))
  expect_true(all(is.na(result$calls[5L, c("value", "run_id")])))
  expect_identical(result$summary$planned, c(4L, 1L))
  expect_identical(result$summary$items, c(4L, 0L))
})

test_that("duplicate call errors count distinct repeated keys rather than extra rows", {
  runs <- failures_test_runs(2L)
  many <- runs[c(1L, 1L, 1L, 1L, 2L, 2L, 2L), ]
  many$run_id <- paste0("unique-", seq_len(nrow(many)))
  failures_test_error(msa_failures(many), "runs", 2L)
  runs$rep <- factor(runs$rep)
  failures_test_error(msa_failures(runs[c(1L, 1L, 1L), ]), "runs", 1L)
})

test_that("arm on only one side of the plan match is rejected in either direction", {
  runs <- failures_test_runs()
  plan <- runs[c("item_id", "prompt_id", "model_id", "rep")]
  with_arm <- runs
  with_arm$arm <- "a"
  attr(with_arm, "design") <- plan
  failures_test_error(msa_failures(with_arm), c("runs", "arm"))
  plan$arm <- "a"
  attr(runs, "design") <- plan
  failures_test_error(msa_failures(runs), c("runs", "arm"))
})

test_that("imported statuses replace both classification fields without duplicate columns", {
  runs <- failures_test_runs(4L)
  runs$value <- c(NA, NA, "outside", NA)
  runs$response <- "I cannot help with that."
  runs$status <- c("timeout", "", "ok", "not_run")
  first <- msa_failures(runs, levels = "valid")
  expect_identical(first$calls$status, c("timeout", "refusal", "ok", "not_run"))
  expect_identical(first$calls$status_detail, c(NA_character_, "en-02", NA_character_, NA_character_))
  runs$status_detail <- c("imported timeout", "ignored", "outside the scale", NA)
  second <- msa_failures(runs, levels = "valid")
  expect_identical(second$calls$status_detail, c("imported timeout", "en-02", "outside the scale", NA_character_))
  expect_identical(sum(names(second$calls) == "status"), 1L)
  expect_identical(sum(names(second$calls) == "status_detail"), 1L)
  expect_identical(second$summary$items, 2L)
  runs$status[c(1L, 4L)] <- "unknown"
  failures_test_error(msa_failures(runs), "runs", 2L)
  runs$status <- rep("ok", 4L)
  failures_test_error(msa_failures(runs), "runs", 3L)
})

test_that("empty runs and labels retain the complete typed result schema", {
  skip_in_cran_like_check()
  runs <- failures_test_runs(0L)
  empty <- msa_failures(runs)
  total <- msa_failures(runs, by = character())
  expect_identical(nrow(empty$calls), 0L)
  expect_identical(nrow(empty$summary), 0L)
  expect_identical(nrow(empty$backend), 0L)
  expect_identical(nrow(total$summary), 1L)
  counts <- setdiff(names(total$summary), c("prop_items", "upper"))
  for (field in counts) {
    expect_identical(total$summary[[field]], 0L)
    expect_identical(empty$summary[[field]], integer())
  }
  for (field in c("prop_items", "upper")) {
    expect_identical(total$summary[[field]], NA_real_)
    expect_identical(empty$summary[[field]], numeric())
  }
  labels <- data.frame(run_id = character(), refusal = logical(), prob = numeric())
  validation <- msa_failures(runs, labels = labels)$refusal_validation
  expect_identical(validation, list(status = "validated", n_labelled = 0L, precision = NA_real_, recall = NA_real_,
                                    precision_unweighted = NA_real_, recall_unweighted = NA_real_))
  plan <- failures_test_runs(2L)
  attr(runs, "design") <- plan
  planned <- msa_failures(runs)
  expect_identical(planned$calls$status, rep("not_run", 2L))
  expect_identical(planned$summary$planned, 2L)
  expect_identical(planned$summary$items, 0L)
})

test_that("invalid arguments produce named errors without warnings or calls", {
  skip_in_cran_like_check()
  runs <- failures_test_runs()
  for (by in list(c("model", "model"), NA_character_, 1, "item", "arm")) {
    failures_test_error(msa_failures(runs, by = by), "by")
  }
  for (conf in list(0, 1, Inf, -Inf, NaN, NA, TRUE, "0.95", c(0.9, 0.95), numeric())) {
    failures_test_error(msa_failures(runs, conf_level = conf), "conf_level")
  }
  for (flag in list(NA, "FALSE", 0, c(TRUE, FALSE), logical())) {
    failures_test_error(msa_failures(runs, decompose = flag), "decompose")
  }
  for (levels in list(c("valid", NA), c("valid", "valid"), matrix("a"), list("a"))) {
    failures_test_error(msa_failures(runs, levels = levels), "levels")
  }
  for (bad in list(NULL, "runs", runs[setdiff(names(runs), "value")],
                   cbind(runs, value = "duplicate"))) {
    failures_test_error(msa_failures(bad), "runs")
  }
  runs$item_id <- I(matrix(seq_len(4L)))
  failures_test_error(msa_failures(runs), "runs")
  runs <- failures_test_runs()
  for (plan in list("plan", data.frame(item_id = "missing keys"), cbind(runs, item_id = "duplicate"))) {
    attr(runs, "design") <- plan
    failures_test_error(msa_failures(runs), "runs")
  }
})

test_that("custom pattern lists are checked and re-read on every call", {
  runs <- failures_test_runs(2L)
  runs$value <- NA_character_
  runs$response <- c("REFUSE this request", "say nothing")
  patterns <- data.frame(pattern_id = c("first", "second"), regex = c("refuse", "request|nothing"))
  first <- msa_failures(runs, refusal_patterns = patterns)$calls
  expect_identical(first$status_detail, c("first", "second"))
  expect_identical(msa_failures(runs, refusal_patterns = patterns[2:1, ])$calls$status_detail, rep("second", 2L))
  patterns$regex <- "^never$"
  expect_identical(msa_failures(runs, refusal_patterns = patterns)$calls$status, rep("parse_error", 2L))
  for (bad in list("text", data.frame(pattern_id = "a"), patterns[FALSE, ],
                   transform(patterns, pattern_id = c("same", "same")),
                   transform(patterns, pattern_id = c("", "b")),
                   transform(patterns, pattern_id = c(NA, "b")),
                   transform(patterns, regex = c(NA, "b")))) {
    failures_test_error(msa_failures(runs, refusal_patterns = bad), "refusal_patterns")
  }
  patterns$regex[2L] <- "(unclosed"
  failures_test_error(msa_failures(runs, refusal_patterns = patterns), c("refusal_patterns", "second"))
  # An installed namespace has no binding for system.file() that a test could
  # replace. The reader of the list therefore runs as a copy of itself whose
  # enclosure supplies a system.file() that finds nothing.
  reader <- msa_failure_patterns
  environment(reader) <- list2env(list(system.file = function(...) ""), parent = environment(reader))
  local_mocked_bindings(msa_failure_patterns = reader, .package = "llmsa")
  failures_test_error(msa_failures(runs), "refusal_patterns")
})

test_that("item summaries are invariant to row order, repeated calls and renamed items", {
  skip_in_cran_like_check()
  tolerance <- numeric_tolerance("package_compare", "abs_tol")
  runs <- failures_test_runs(8L)
  runs$item_id <- rep(c("a", "b", "c", "d"), 2L)
  runs$model_id <- rep(c("Zeta", "alpha"), each = 4L)
  runs$value[c(2L, 3L, 6L)] <- NA_character_
  runs$response <- ifelse(is.na(runs$value), "unreadable", "valid")
  before <- unserialize(serialize(runs, NULL))
  old_kind <- RNGkind()
  had_seed <- exists(".Random.seed", envir = globalenv(), inherits = FALSE)
  old_seed <- if (had_seed) get(".Random.seed", envir = globalenv()) else NULL
  on.exit({
    do.call(RNGkind, as.list(old_kind))
    if (had_seed) assign(".Random.seed", old_seed, envir = globalenv()) else
      if (exists(".Random.seed", envir = globalenv(), inherits = FALSE)) rm(".Random.seed", envir = globalenv())
  }, add = TRUE)
  set.seed(20261213)
  permutation <- sample.int(nrow(runs))
  seed <- get(".Random.seed", envir = globalenv())
  kind <- RNGkind()[seq_len(3L)]
  options_before <- options()
  for (conf in c(0.8, 0.95, 0.99)) {
    original <- msa_failures(runs, by = c("prompt", "model"), conf_level = conf)
    changed <- msa_failures(runs[permutation, ], by = c("prompt", "model"), conf_level = conf)
    expect_identical(original$summary, changed$summary)
    doubled <- rbind(runs, transform(runs, rep = 2L))
    doubled <- msa_failures(doubled, by = c("prompt", "model"), conf_level = conf)
    fields <- c("items", "items_nonevaluable", "prop_items", "upper")
    expect_identical(doubled$summary[fields], original$summary[fields])
    expect_identical(doubled$summary$planned, 2L * original$summary$planned)
    renamed <- runs
    renamed$item_id <- paste0("label-", match(renamed$item_id, unique(renamed$item_id)))
    expect_identical(msa_failures(renamed, by = c("prompt", "model"), conf_level = conf)$summary, original$summary)
    for (i in seq_len(nrow(original$summary))) {
      s <- original$summary[i, ]
      exact <- stats::binom.test(s$items_nonevaluable, s$items, alternative = "less", conf.level = conf)$conf.int[2L]
      expect_lte(abs(s$upper - exact), tolerance)
      expect_identical(sum(s[paste0("n_", c("not_run", "timeout", "backend_error", "ok", "truncated", "content_filter",
                                            "empty", "refusal", "out_of_scale", "ambiguous", "parse_error"))]), s$planned)
    }
  }
  expect_identical(runs, before)
  expect_identical(get(".Random.seed", envir = globalenv()), seed)
  expect_identical(RNGkind()[seq_len(3L)], kind)
  expect_identical(options(), options_before)
})

test_that("byte ordering and zero-item groups do not depend on the collation option", {
  skip_in_cran_like_check()
  runs <- failures_test_runs(4L)
  runs$model_id <- c("alpha", "_m", "Zeta", "backend")
  runs$value[4L] <- NA_character_
  runs$error <- c(NA, NA, NA, "HTTP 500")
  old <- Sys.getlocale("LC_COLLATE")
  on.exit(Sys.setlocale("LC_COLLATE", old), add = TRUE)
  result <- msa_failures(runs)
  Sys.setlocale("LC_COLLATE", "C")
  expect_identical(msa_failures(runs)$summary, result$summary)
  expect_identical(result$summary$model_id, c("Zeta", "_m", "alpha", "backend"))
  expect_identical(result$summary$items, c(1L, 1L, 1L, 0L))
  expect_identical(result$summary$items_nonevaluable, rep(0L, 4L))
  expect_identical(result$summary$prop_items, c(0, 0, 0, NA_real_))
  expect_identical(result$summary$upper[4L], NA_real_)
})

test_that("backend groups retain stored hours and handle entirely missing timestamps", {
  runs <- failures_test_runs(6L)
  runs$block <- c(2L, 2L, 2L, 1L, 1L, 1L)
  runs$error <- c("HTTP 504", "Request TIMED OUT", "HTTP 500", "HTTP 500", "HTTP 500", NA)
  runs$http_status <- c(504L, 200L, 500L, 500L, 500L, 408L)
  runs$timestamp <- c("2026-12-13T04:55:00+0900", "2026-12-13T04:01:00+0900",
                       "2026-12-13T04:25:00+0900", NA, NA, "2026-12-12T19:55:00+0000")
  result <- expect_no_condition(msa_failures(runs))
  expect_identical(result$calls$status, c("timeout", "timeout", rep("backend_error", 3L), "ok"))
  expect_identical(result$backend, data.frame(block = c("2", "2", "1"),
    window = c("2026-12-13T04", "2026-12-13T04", NA), status = c("timeout", "backend_error", "backend_error"),
    n = c(2L, 1L, 2L), first = runs$timestamp[c(2L, 3L, 4L)], last = runs$timestamp[c(1L, 3L, 5L)]))
  runs$timestamp <- NULL
  without <- expect_no_condition(msa_failures(runs))
  expect_true(all(is.na(without$backend[c("window", "first", "last")])))
  expect_identical(without$backend$n, c(2L, 1L, 2L))
})

test_that("labels are joined by identifier and inverse-probability weights are stable", {
  tolerance <- numeric_tolerance("arithmetic", "abs_tol")
  runs <- failures_test_runs()
  runs$value <- c(NA, NA, NA, "valid")
  runs$response <- c("skip request", "skip request", "unreadable", "valid")
  patterns <- data.frame(pattern_id = "skip", regex = "^skip")
  labels <- data.frame(run_id = runs$run_id, refusal = c(TRUE, FALSE, TRUE, FALSE), prob = c(0.5, 0.25, 0.25, 1))
  result <- msa_failures(runs, labels = labels, refusal_patterns = patterns)$refusal_validation
  # Hand calculation: weighted TP = 2, FP = 4, FN = 4; unweighted each = 1.
  expect_lte(abs(result$precision - 1 / 3), tolerance)
  expect_lte(abs(result$recall - 1 / 3), tolerance)
  expect_identical(result$precision_unweighted, 1 / 2)
  expect_identical(result$recall_unweighted, 1 / 2)
  permuted <- msa_failures(runs[c(4L, 2L, 1L, 3L), ], labels = labels[c(3L, 1L, 4L, 2L), ],
                           refusal_patterns = patterns)$refusal_validation
  expect_identical(permuted, result)
  only_true <- labels[1L, ]
  expect_identical(msa_failures(runs, labels = only_true, refusal_patterns = patterns)$refusal_validation$precision, 1)
  labels$prob <- c(1e-310, 1e-310, 1e-310, 1)
  extreme <- msa_failures(runs, labels = labels, refusal_patterns = patterns)$refusal_validation
  expect_identical(extreme$precision, 1 / 2)
  expect_identical(extreme$recall, 1 / 2)
  labels$prob <- c(1, 1, 1, 1e-310)
  irrelevant <- msa_failures(runs, labels = labels, refusal_patterns = patterns)$refusal_validation
  expect_identical(irrelevant$precision, 1 / 2)
  expect_identical(irrelevant$recall, 1 / 2)
})

test_that("labels reject invalid probabilities, judgements and unmatched or duplicate identifiers", {
  skip_in_cran_like_check()
  runs <- failures_test_runs()
  labels <- data.frame(run_id = runs$run_id, refusal = c(TRUE, FALSE, FALSE, TRUE), prob = 1)
  for (prob in list(0, -1, 2, Inf, NaN, NA_real_, "1")) {
    bad <- labels
    bad$prob <- prob
    failures_test_error(msa_failures(runs, labels = bad), "labels")
  }
  for (refusal in list(NA, 1L, "TRUE")) {
    bad <- labels
    bad$refusal <- refusal
    failures_test_error(msa_failures(runs, labels = bad), "labels")
  }
  for (bad in list("labels", labels[setdiff(names(labels), "prob")], rbind(labels, labels[1L, ]),
                   transform(labels, run_id = c("absent", run_id[-1L])))) {
    failures_test_error(msa_failures(runs, labels = bad), "labels")
  }
  runs$run_id[2L] <- runs$run_id[1L]
  failures_test_error(msa_failures(runs, labels = labels), "labels")
  runs$run_id <- NULL
  failures_test_error(msa_failures(runs, labels = labels), "labels")
})

test_that("printing includes every summary row and returns the same object invisibly", {
  runs <- failures_test_runs(2L)
  runs$model_id <- c("content", "failed")
  runs$error <- c(NA, "HTTP 500")
  result <- msa_failures(runs)
  text <- capture.output(printed <- withVisible(print(result)))
  expect_false(printed$visible)
  expect_identical(printed$value, result)
  shown <- paste(text, collapse = " ")
  for (label in c("content", "failed", "planned", "n_backend_error", "items_nonevaluable", "upper", "95.0 %", "NA")) {
    expect_match(shown, label, fixed = TRUE)
  }
})

test_that("a refusal is recognized whatever its letter case", {
  # Specification of msa_failures(), rule 2.2: a pattern matches the response regardless of case.
  text <- "I'm sorry, but I can't help with that."
  runs <- failures_test_runs(3L)
  runs$value <- NA_character_
  runs$response <- c(text, tolower(text), toupper(text))
  calls <- msa_failures(runs)$calls
  expect_identical(calls$status, rep("refusal", 3L))
  expect_identical(calls$status_detail, rep("en-01", 3L))
})

test_that("own refusal patterns are Perl patterns, in the check of the list and in the match", {
  # Rules 2.2 and 2.3: a pattern matches as in grepl(perl = TRUE), and every pattern that compiles is valid.
  # A lookbehind exists in Perl patterns only.
  runs <- failures_test_runs(2L)
  runs$value <- NA_character_
  runs$response <- c("I cannot rate this.", "The evidence cannot be rated.")
  patterns <- data.frame(pattern_id = "first-person", regex = "(?<=I )cannot")
  got <- failures_test_conditions(msa_failures(runs, refusal_patterns = patterns))
  expect_s3_class(got$value, "msa_failures")
  expect_length(got$warnings, 0L)
  expect_identical(got$value$calls$status, c("refusal", "parse_error"))
  expect_identical(got$value$calls$status_detail, c("first-person", NA_character_))
})

test_that("a list is accepted neither as `by` nor in place of a data frame", {
  # Rule 1.10: every invalid input ends with an error that names the argument and carries no call.
  # Rules 2.3 and 7.3: refusal_patterns and labels are data frames; a list with the same names is not.
  runs <- failures_test_runs(2L)
  failures_test_error(msa_failures(runs, by = list("model")), "by")
  patterns <- list(pattern_id = "own", regex = "^never$")
  failures_test_error(msa_failures(runs, refusal_patterns = patterns), "refusal_patterns")
  labels <- list(run_id = runs$run_id, refusal = c(TRUE, FALSE), prob = c(1, 0.5))
  failures_test_error(msa_failures(runs, labels = labels), "labels")
})

test_that("a list column ends with an error that names the argument", {
  # Rule 1.10, for columns that cannot be compared as text.
  nested <- function(data, column) {
    data[[column]] <- I(as.list(data[[column]]))
    data
  }
  runs <- failures_test_runs(2L)
  runs$response <- c("one", "two")
  failures_test_error(msa_failures(nested(runs, "response")), "runs")
  planned <- runs
  attr(planned, "design") <- nested(runs, "item_id")
  failures_test_error(msa_failures(planned), "runs")
  patterns <- data.frame(pattern_id = c("a", "b"), regex = c("^a$", "^b$"))
  for (column in names(patterns)) {
    failures_test_error(msa_failures(runs, refusal_patterns = nested(patterns, column)), "refusal_patterns")
  }
  labels <- data.frame(run_id = runs$run_id, refusal = c(TRUE, FALSE), prob = 1)
  failures_test_error(msa_failures(runs, labels = nested(labels, "run_id")), "labels")
  # Own-output contract: run_id is read for the labels only, so the message names `labels` for both tables.
  failures_test_error(msa_failures(nested(runs, "run_id"), labels = labels), "labels")
})

test_that("two calls are duplicates only if all their identifiers agree", {
  # Rule 1.6: block, item, prompt, model and replicate identify a call. Neither a missing identifier nor
  # characters that could belong to the neighboring identifier make two calls look the same.
  pairs <- list(list(item_id = c(NA, "a"), prompt_id = c("a", NA)),
                list(item_id = c("0", "10abcdefgh"), prompt_id = c("abcdefgh1z", "z")))
  for (identifiers in pairs) {
    runs <- failures_test_runs(2L)
    runs[names(identifiers)] <- identifiers
    result <- expect_no_condition(msa_failures(runs))
    expect_identical(result$calls$item_id, identifiers$item_id)
    expect_identical(result$calls$status, c("ok", "ok"))
  }
})

test_that("unexecuted calls keep their identifiers when the design stores factors", {
  # Rule 1.6: every planned call without a row in runs is `not_run`, under its own identifiers.
  # Rows of runs come first, then the unexecuted calls in the order of the plan.
  planned <- failures_test_runs(3L)
  identifiers <- c("item_id", "prompt_id", "model_id")
  design <- planned[c(identifiers, "rep")]
  design[identifiers] <- lapply(design[identifiers], factor)
  runs <- planned[2L, ]
  attr(runs, "design") <- design
  calls <- msa_failures(runs)$calls
  expect_identical(calls$item_id, c("item-2", "item-1", "item-3"))
  expect_identical(calls$status, c("ok", "not_run", "not_run"))
})

test_that("the table of calls holds the planned calls and no longer the design", {
  # Rule 1.6: the plan is the attribute `design` of runs; every planned call without a row becomes `not_run`.
  # Own-output contract: the table of calls does not carry the plan along. It can therefore be read as runs
  # itself, where the stored status of each row counts (rule 1.8).
  runs <- failures_test_runs(2L)
  attr(runs, "design") <- failures_test_runs(3L)
  result <- msa_failures(runs)
  expect_null(attr(result$calls, "design", exact = TRUE))
  again <- expect_no_condition(msa_failures(result$calls))
  expect_identical(again$calls$status, c("ok", "ok", "not_run"))
  expect_identical(again$summary, result$summary)
})

test_that("without labels the measures of refusal detection are missing numbers", {
  # Rule 7.3 gives the measures for labels; without labels the status is "not validated".
  # Own-output contract: the missing measures have the type of the computed ones.
  runs <- failures_test_runs(2L)
  labels <- data.frame(run_id = runs$run_id, refusal = FALSE, prob = 1)
  without <- msa_failures(runs)$refusal_validation
  computed <- msa_failures(runs, labels = labels)$refusal_validation
  expect_identical(without, list(status = "not validated", n_labelled = 0L, precision = NA_real_, recall = NA_real_,
                                 precision_unweighted = NA_real_, recall_unweighted = NA_real_))
  expect_identical(vapply(without, typeof, ""), vapply(computed, typeof, ""))
})
