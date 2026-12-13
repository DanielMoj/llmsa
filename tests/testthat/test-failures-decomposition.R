test_that("decomposition thresholds and types depend only on content calls", {
  skip_in_cran_like_check()
  multiplier <- failures_test_min_events()
  runs <- failures_test_binary(multiplier)
  local_mocked_bindings(msa_fit = function(...) stop("An unrequested fit was attempted."))
  base <- msa_failures(runs)$decomposition
  expect_identical(names(base), c("status", "reason", "fit", "n_events", "n_nonevents", "min_events"))
  expect_identical(base, list(status = "not requested", reason = NULL, fit = NULL,
                             n_events = 4L * multiplier, n_nonevents = 4L * multiplier,
                             min_events = 4L * multiplier))
  extra <- runs[1:3, ]
  extra$item_id <- c("backend-only", "timeout-only", "imported-unexecuted")
  extra$status <- c("backend_error", "timeout", "not_run")
  with_errors <- runs
  with_errors$status <- NA_character_
  with_errors <- rbind(with_errors, extra)
  for (by in list(character(), "block", c("prompt", "model"))) {
    expect_identical(msa_failures(with_errors, by = by, conf_level = 0.8)$decomposition, base)
  }
  for (n in 0:3) {
    collapsed <- runs
    for (factor in head(c("model_id", "prompt_id", "item_id"), n)) collapsed[[factor]] <- "one"
    collapsed$rep <- seq_len(nrow(collapsed))
    expected <- as.integer((4L - n) * multiplier)
    expect_identical(msa_failures(collapsed)$decomposition$min_events, expected)
  }
  empty <- msa_failures(runs[FALSE, ], decompose = TRUE)$decomposition
  expect_identical(empty, list(status = "not estimated", reason = "too_few_events", fit = NULL,
                              n_events = 0L, n_nonevents = 0L, min_events = multiplier))
})

test_that("both event counts are checked before complete factor separation", {
  skip_in_cran_like_check()
  multiplier <- failures_test_min_events()
  runs <- failures_test_binary(multiplier)
  local_mocked_bindings(msa_fit = function(...) stop("An ineligible fit was attempted."))
  for (remove_event in c(TRUE, FALSE)) {
    too_small <- runs
    target <- which(is.na(runs$value) == remove_event)[1L]
    too_small$value[target] <- if (remove_event) "valid" else NA_character_
    result <- msa_failures(too_small, decompose = TRUE)$decomposition
    expect_identical(result$status, "not estimated")
    expect_identical(result$reason, "too_few_events")
    expect_null(result$fit)
    expect_identical(min(result$n_events, result$n_nonevents), 4L * multiplier - 1L)
  }
  for (factor in c("item_id", "prompt_id", "model_id")) {
    separated <- runs
    values <- unique(separated[[factor]])
    event <- separated[[factor]] %in% head(values, length(values) / 2L)
    separated$value <- ifelse(event, NA_character_, "valid")
    result <- msa_failures(separated, decompose = TRUE)$decomposition
    expect_identical(result$status, "not estimated")
    expect_identical(result$reason, "separation")
    expect_null(result$fit)
    too_few <- separated[seq_len(2L * multiplier), ]
    expect_identical(msa_failures(too_few, decompose = TRUE)$decomposition$reason, "too_few_events")
  }
})

test_that("eligible decomposition passes original content rows and all fit conditions through", {
  skip_in_cran_like_check()
  multiplier <- failures_test_min_events()
  runs <- failures_test_binary(multiplier)
  # Two pure item levels coexist with mixed levels, so there is no complete separation.
  runs <- runs[rev(seq_len(nrow(runs))), ]
  extra <- runs[1:2, ]
  extra$item_id <- c("backend-only", "timeout-only")
  runs$error <- NA_character_
  extra$error <- c("HTTP 500", "Timed out")
  all_runs <- rbind(runs, extra)
  attr(all_runs, "design") <- transform(all_runs, rep = rep + 1L)
  expected <- runs
  expected$value <- ifelse(is.na(runs$value), "non_evaluable", "ok")
  rownames(expected) <- NULL
  marker <- structure(list(synthetic = TRUE), class = "msa_fit")
  seen <- 0L
  local_mocked_bindings(msa_fit = function(runs, type, levels, ...) {
    seen <<- seen + 1L
    expect_identical(runs, expected)
    expect_identical(type, "binary")
    expect_identical(levels, c("ok", "non_evaluable"))
    expect_length(list(...), 0L)
    warning("Synthetic fit warning", call. = FALSE)
    message("Synthetic fit message")
    marker
  })
  got <- failures_test_conditions(msa_failures(all_runs, by = character(), decompose = TRUE))
  expect_identical(seen, 1L)
  expect_identical(got$value$decomposition$status, "estimated")
  expect_null(got$value$decomposition$reason)
  expect_identical(got$value$decomposition$fit, marker)
  expect_identical(vapply(got$warnings, conditionMessage, ""), "Synthetic fit warning")
  expect_identical(vapply(got$messages, conditionMessage, ""), "Synthetic fit message\n")
})

test_that("binary decomposition agrees with a direct fit in the same session", {
  skip_in_cran_like_check()
  multiplier <- failures_test_min_events()
  runs <- failures_test_binary(multiplier)
  expected <- runs
  expected$value <- ifelse(is.na(runs$value), "non_evaluable", "ok")
  direct <- failures_test_conditions(msa_fit(expected, type = "binary", levels = c("ok", "non_evaluable")))
  got <- failures_test_conditions(msa_failures(runs, decompose = TRUE))
  expect_s3_class(direct$value, "msa_fit")
  expect_s3_class(got$value$decomposition$fit, "msa_fit")
  expect_identical(msa_grr(got$value$decomposition$fit), msa_grr(direct$value))
  for (kind in c("warnings", "messages")) {
    expect_identical(vapply(got[[kind]], conditionMessage, ""), vapply(direct[[kind]], conditionMessage, ""))
  }
})
