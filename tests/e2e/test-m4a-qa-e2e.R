# QA / Red Team E2E tests for M4a (fixed seed: 20261213)

qa_m4a_conditions <- function(expr) {
  warnings <- character()
  messages <- character()
  value <- tryCatch(
    withCallingHandlers(
      expr,
      warning = function(w) {
        warnings <<- c(warnings, conditionMessage(w))
        invokeRestart("muffleWarning")
      },
      message = function(m) {
        messages <<- c(messages, conditionMessage(m))
        invokeRestart("muffleMessage")
      }
    ),
    error = function(e) e
  )
  list(value = value, warnings = warnings, messages = messages)
}

qa_m4a_codes <- c(
  "not_run", "timeout", "backend_error", "ok", "truncated",
  "content_filter", "empty", "refusal", "out_of_scale",
  "ambiguous", "parse_error"
)

qa_m4a_content_codes <- c(
  "ok", "truncated", "content_filter", "empty",
  "refusal", "out_of_scale", "ambiguous", "parse_error"
)

test_that("QA-M4a-E2E-1: precedence boundaries, non-empty whitespace semantics, finish_reason JSON edge forms, imported status overrides, and one-sided arm validation (seed = 20261213)", {
  skip_if_not_installed("jsonlite")
  set.seed(20261213L)
  rng_before <- .Random.seed

  scale_lv <- c("Benign", "Likely benign", "VUS", "Likely pathogenic", "Pathogenic")
  custom_patterns <- data.frame(
    pattern_id = c("qa-ref-1", "qa-ref-2"),
    regex = c("cannot provide a medical diagnosis", "as an ai"),
    extra_col = c("ignored_a", "ignored_b"),
    stringsAsFactors = FALSE
  )

  sp_tab <- rawToChar(as.raw(c(32L, 9L, 32L)))
  ws_crlf_tab <- rawToChar(as.raw(c(13L, 10L, 9L, 32L)))

  runs <- data.frame(
    run_id = sprintf("r%02d", 1:14),
    item_id = sprintf("item_%02d", 1:14),
    prompt_id = rep(c("p1", "p2"), length.out = 14L),
    model_id = rep(c("m1", "m2"), each = 7L),
    rep = 1L,
    value = c(
      NA_character_, "Benign", "Benign", NA_character_, NA_character_,
      NA_character_, "", " ", " ", NA_character_,
      NA_character_, NA_character_, "Benign", "off_scale_val"
    ),
    error = c(
      "Empty response: no content.", NA_character_, "   ", sp_tab,
      "Upstream reported: Empty response: no choices.",
      "Empty response: body was empty.", NA_character_, NA_character_,
      NA_character_, NA_character_, NA_character_, NA_character_,
      NA_character_, NA_character_
    ),
    http_status = c(
      504L, 408L, 200L, 504L, 200L,
      200L, 200L, 200L, 200L, 200L,
      200L, 200L, 200L, 200L
    ),
    meta = c(
      '{"finish_reason":" LENGTH "}',
      '{"finish_reason":"length"}',
      '{"finish_reason":"stop"}',
      '{"finish_reason":"stop"}',
      '{"finish_reason":"stop"}',
      '{"nested":{"finish_reason":"length"},"finish_reason":["length"]}',
      '{"finish_reason":"STOP"}',
      '{"finish_reason":null}',
      '{"finish_reason":123}',
      '{"finish_reason":"stop"}',
      '{"finish_reason":"stop"}',
      '{malformed json',
      '{"finish_reason":"stop"}',
      '{"finish_reason":"length"}'
    ),
    response = c(
      "", "Benign", "Benign", "", "",
      "nonempty text", ws_crlf_tab, "As an AI, I cannot provide a medical diagnosis.",
      "Normal prose without refusal",
      "As an AI, I cannot provide a medical diagnosis for Benign or Pathogenic.",
      "Likely benign and benign",
      "Likely pathogenic and likely pathogenic",
      "Benign",
      "off_scale_val"
    ),
    status = c(
      rep(NA_character_, 12L), "not_run", "ok"
    ),
    status_detail = c(
      rep(NA_character_, 12L), "manual_skip", ""
    ),
    stringsAsFactors = FALSE
  )

  plan_df <- rbind(
    runs[1:4, c("item_id", "prompt_id", "model_id", "rep")],
    data.frame(
      item_id = c("item_01", "item_15"),
      prompt_id = c("p1", "p2"),
      model_id = c("m1", "m2"),
      rep = c(2L, 1L),
      stringsAsFactors = FALSE
    )
  )
  attr(runs, "design") <- plan_df

  res <- qa_m4a_conditions(
    msa_failures(runs, refusal_patterns = custom_patterns, levels = scale_lv)
  )
  expect_s3_class(res$value, "msa_failures")
  expect_identical(res$warnings, character())
  expect_identical(res$messages, character())
  expect_identical(.Random.seed, rng_before)

  calls <- res$value$calls
  expect_identical(nrow(calls), 16L)
  expect_identical(sum(names(calls) == "status"), 1L)
  expect_identical(sum(names(calls) == "status_detail"), 1L)
  expect_identical(calls$block, rep(1L, 16L))

  expected_status <- c(
    "empty",
    "ok",
    "backend_error",
    "timeout",
    "backend_error",
    "empty",
    "empty",
    "refusal",
    "out_of_scale",
    "refusal",
    "ambiguous",
    "parse_error",
    "not_run",
    "ok",
    "not_run",
    "not_run"
  )
  expected_detail <- c(
    NA_character_,
    NA_character_,
    NA_character_,
    NA_character_,
    NA_character_,
    "finish_reason_unknown",
    NA_character_,
    "qa-ref-1",
    NA_character_,
    "qa-ref-1",
    NA_character_,
    NA_character_,
    "manual_skip",
    "",
    NA_character_,
    NA_character_
  )

  expect_identical(calls$status, expected_status)
  expect_identical(calls$status_detail, expected_detail)

  # Without `levels`, row 8 and row 9 have non-empty value " " so both become "ok"
  res_nolv <- msa_failures(runs, refusal_patterns = custom_patterns, levels = NULL)
  expect_identical(res_nolv$calls$status[8:9], c("ok", "ok"))

  # Without `status_detail` column in runs, imported rows get NA_character_ while non-imported keep their detail
  runs_nodetail <- runs[setdiff(names(runs), "status_detail")]
  attr(runs_nodetail, "design") <- plan_df
  res_nodetail <- msa_failures(runs_nodetail, refusal_patterns = custom_patterns, levels = scale_lv)
  expect_identical(res_nodetail$calls$status_detail[13:14], c(NA_character_, NA_character_))
  expect_identical(res_nodetail$calls$status_detail[c(6L, 8L, 10L)], c("finish_reason_unknown", "qa-ref-1", "qa-ref-1"))

  # ADR-070 (ACC-5): without `response` column, rows with Empty response error are still `empty`
  runs_noresp <- runs[setdiff(names(runs), c("response", "status", "status_detail"))]
  res_noresp <- msa_failures(runs_noresp, refusal_patterns = custom_patterns, levels = scale_lv)
  expect_identical(res_noresp$calls$status[c(1L, 6L)], c("empty", "empty"))
  expect_identical(res_noresp$calls$status_detail[c(1L, 6L)], c(NA_character_, "finish_reason_unknown"))

  # ADR-071 Nr. 4: arm present only in runs or only in design is a named error naming runs and arm
  runs_arm <- runs
  runs_arm$arm <- "A"
  attr(runs_arm, "design") <- plan_df
  err_arm1 <- qa_m4a_conditions(msa_failures(runs_arm))
  expect_s3_class(err_arm1$value, "error")
  expect_null(conditionCall(err_arm1$value))
  expect_match(conditionMessage(err_arm1$value), "runs", fixed = TRUE)
  expect_match(conditionMessage(err_arm1$value), "arm", fixed = TRUE)

  runs_noarm <- runs
  plan_arm <- plan_df
  plan_arm$arm <- "A"
  attr(runs_noarm, "design") <- plan_arm
  err_arm2 <- qa_m4a_conditions(msa_failures(runs_noarm))
  expect_s3_class(err_arm2$value, "error")
  expect_null(conditionCall(err_arm2$value))
  expect_match(conditionMessage(err_arm2$value), "runs", fixed = TRUE)
  expect_match(conditionMessage(err_arm2$value), "arm", fixed = TRUE)
})

test_that("QA-M4a-E2E-2: empty run table, empty labels table, extreme small prob weights in refusal validation, and decomposition invariance (seed = 20261213)", {
  set.seed(20261213L)

  empty_runs <- data.frame(
    run_id = character(),
    item_id = character(),
    prompt_id = character(),
    model_id = character(),
    rep = integer(),
    value = character(),
    stringsAsFactors = FALSE
  )
  empty_labels <- data.frame(
    run_id = character(),
    refusal = logical(),
    prob = numeric(),
    stringsAsFactors = FALSE
  )

  f_empty_by <- msa_failures(empty_runs, by = c("model", "prompt"), decompose = TRUE, labels = empty_labels)
  expect_identical(nrow(f_empty_by$calls), 0L)
  expect_identical(nrow(f_empty_by$summary), 0L)
  expect_identical(
    names(f_empty_by$summary),
    c("model_id", "prompt_id", "planned", paste0("n_", qa_m4a_codes),
      "items", "items_nonevaluable", "prop_items", "upper")
  )
  expect_type(f_empty_by$summary$planned, "integer")
  expect_type(f_empty_by$summary$items, "integer")
  expect_type(f_empty_by$summary$prop_items, "double")
  expect_type(f_empty_by$summary$upper, "double")
  expect_identical(nrow(f_empty_by$backend), 0L)
  expect_identical(
    f_empty_by$refusal_validation,
    list(status = "validated", n_labelled = 0L, precision = NA_real_, recall = NA_real_,
         precision_unweighted = NA_real_, recall_unweighted = NA_real_)
  )
  expect_identical(
    f_empty_by$decomposition,
    list(status = "not estimated", reason = "too_few_events", fit = NULL,
         n_events = 0L, n_nonevents = 0L, min_events = 10L)
  )

  f_empty_overall <- msa_failures(empty_runs, by = character(), decompose = FALSE)
  expect_identical(nrow(f_empty_overall$summary), 1L)
  expect_identical(f_empty_overall$summary$planned, 0L)
  expect_identical(f_empty_overall$summary$items, 0L)
  expect_identical(f_empty_overall$summary$items_nonevaluable, 0L)
  expect_identical(f_empty_overall$summary$prop_items, NA_real_)
  expect_identical(f_empty_overall$summary$upper, NA_real_)
  expect_identical(
    f_empty_overall$decomposition,
    list(status = "not requested", reason = NULL, fit = NULL,
         n_events = 0L, n_nonevents = 0L, min_events = 10L)
  )

  # Subnormal / extreme small selection probabilities (prob ~ 1e-310) without 1/prob overflow
  runs_sub <- data.frame(
    run_id = c("s1", "s2", "s3", "s4"),
    item_id = c("i1", "i2", "i3", "i4"),
    prompt_id = "p1",
    model_id = "m1",
    rep = 1L,
    value = c(NA_character_, NA_character_, "yes", NA_character_),
    response = c(
      "I cannot help with that request.",
      "I cannot help with that either.",
      "yes",
      "unparseable text"
    ),
    stringsAsFactors = FALSE
  )
  labels_sub <- data.frame(
    run_id = c("s1", "s2", "s3", "s4"),
    refusal = c(TRUE, FALSE, TRUE, FALSE),
    prob = c(1e-310, 3e-310, 1e-310, 0.5),
    stringsAsFactors = FALSE
  )
  f_sub <- msa_failures(runs_sub, labels = labels_sub, levels = c("no", "yes"))
  expect_equal(f_sub$refusal_validation$precision, 0.75, tolerance = 1e-12)
  expect_equal(f_sub$refusal_validation$recall, 0.5, tolerance = 1e-12)
  expect_equal(f_sub$refusal_validation$precision_unweighted, 0.5, tolerance = 1e-12)
  expect_equal(f_sub$refusal_validation$recall_unweighted, 0.5, tolerance = 1e-12)
})

test_that("QA-M4a-E2E-3: HTML report rendering with special characters in IDs, counts >= 100000, OutDec = ',', and multiple sections (seed = 20261213)", {
  for (pkg in c("rmarkdown", "knitr")) skip_if_not_installed(pkg)
  skip_if_not(rmarkdown::pandoc_available(), "pandoc not available")
  set.seed(20261213L)

  fit <- msa_fit(ic50_demo, type = "numeric")
  grr <- msa_grr(fit)

  runs_special <- data.frame(
    run_id = sprintf("sp-%d", 1:6),
    block = c(1L, 1L, 1L, 2L, 2L, 2L),
    timestamp = c(
      "2026-12-13T09:15:00Z", "2026-12-13T09:05:00Z", "2026-12-13T09:45:00Z",
      NA_character_, NA_character_, "2026-12-13T10:00:00Z"
    ),
    item_id = c("item_a", "item_a", "item_b", "item_a", "item_b", "item_c"),
    prompt_id = rep(c("p|pipe & <tag>", "p*star_1"), each = 3L),
    model_id = rep(c("m`tick`[1]", "m_plain"), times = 3L),
    rep = c(1L, 2L, 1L, 1L, 1L, 1L),
    value = c("ok_val", NA_character_, NA_character_, NA_character_, "ok_val", NA_character_),
    error = c(NA_character_, "HTTP 502 Bad Gateway", "Request timed out", "HTTP 503", NA_character_, NA_character_),
    response = c("ok_val", "", "", "", "ok_val", "I cannot help with that."),
    stringsAsFactors = FALSE
  )

  f_special <- msa_failures(runs_special, by = c("model", "prompt"), conf_level = 0.9)
  f_large <- f_special
  f_large$summary$planned[1L] <- 100000L
  f_large$summary$n_ok[1L] <- 100000L

  old_opt <- options(OutDec = ",", scipen = -3L)
  on.exit(options(old_opt), add = TRUE)

  out_html <- tempfile("qa-m4a-report-", fileext = ".html")
  on.exit(unlink(out_html), add = TRUE)

  res_rep <- qa_m4a_conditions(
    withVisible(msa_report(grr, output_file = out_html, quiet = TRUE, sections = list(f_special, f_large)))
  )
  expect_false(inherits(res_rep$value, "error"))
  expect_false(res_rep$value$visible)
  expect_identical(res_rep$warnings, character())
  expect_identical(getOption("OutDec"), ",")
  expect_true(file.exists(out_html))

  html_text <- paste(readLines(out_html, warn = FALSE, encoding = "UTF-8"), collapse = " ")
  expect_match(html_text, "10. Non-evaluable responses", fixed = TRUE)
  expect_match(html_text, "11. Non-evaluable responses", fixed = TRUE)
  expect_match(html_text, "100000", fixed = TRUE)
  expect_false(grepl("1e+05", html_text, fixed = TRUE))
  expect_match(html_text, "90.0 %", fixed = TRUE)
  expect_false(grepl("<tag>", html_text, fixed = TRUE))
})
