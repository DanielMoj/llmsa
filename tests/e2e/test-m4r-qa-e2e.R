# QA / Red Team E2E tests for M4r (fixed seed: 20261211)

qa_m4r_conditions <- function(expr) {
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

qa_m4r_report_section <- function(html, number) {
  heading <- regexpr(sprintf("<h2[^>]*>%d[.]", number), html, perl = TRUE)
  stopifnot(heading[[1L]] > 0L)
  section <- substring(html, heading[[1L]] + attr(heading, "match.length"))
  next_heading <- regexpr("<h2", section, fixed = TRUE)[[1L]]
  if (next_heading > 0L) section <- substr(section, 1L, next_heading - 1L)
  section
}

qa_m4r_elements <- function(html, tag) {
  regmatches(html, gregexpr(paste0("<", tag, "[[:space:]>].*?</", tag, ">"), html, perl = TRUE))[[1L]]
}

qa_m4r_slr_oracle <- function(x, y) {
  n <- length(x)
  mx <- sum(x) / n
  my <- sum(y) / n
  sxx <- sum((x - mx)^2)
  sxy <- sum((x - mx) * (y - my))
  slope <- sxy / sxx
  intercept <- my - slope * mx
  rss <- sum((y - intercept - slope * x)^2)
  df <- n - 2L
  t_int <- if (df >= 1L && rss > 0) intercept / sqrt(rss / df * (1 / n + mx^2 / sxx)) else NA_real_
  list(intercept = intercept, slope = slope, t_intercept = t_int, rss = rss, df = df)
}

test_that("QA-M4r-E2E-1: msa_agreement scale validation priority, edge types, single-NA scales, and end-to-end report pipeline (seed = 20261211)", {
  set.seed(20261211L)

  runs <- data.frame(
    item_id = rep(c("item_1", "item_2", "item_3", "item_4"), each = 4L),
    prompt_id = rep(c("p_alpha", "p_beta"), each = 2L, times = 4L),
    model_id = rep(c("m_1", "m_2"), times = 8L),
    rep = rep(c(1L, 2L), each = 2L, times = 4L),
    value = c("B", "B", "LB", "B", "VUS", "VUS", "LP", "VUS",
              "P", "P", "P", "LP", "B", "LB", NA_character_, "Out"),
    reference = rep(c("B", "VUS", "P", "B"), each = 4L),
    stringsAsFactors = FALSE
  )

  # 1. Flawed scales across diverse types: single NA variants (ADR-066 Nr. 2), quotes, unicode, factor with addNA, numeric
  flawed_scales <- list(
    list(levels = NA, dup = character()),
    list(levels = NA_character_, dup = character()),
    list(levels = NA_integer_, dup = character()),
    list(levels = NA_real_, dup = character()),
    list(levels = factor(NA, exclude = NULL), dup = character()),
    list(levels = c("B", "LB", "B", "VUS", "LB", "B"), dup = c("B", "LB")),
    list(levels = c('q"1', "normal", 'q"1', NA_character_), dup = 'q"1'),
    list(levels = c("", "A", ""), dup = ""),
    list(levels = addNA(factor(c("B", NA, "VUS"))), dup = character()),
    list(levels = factor(c("B", "VUS", "B"), levels = c("VUS", "B")), dup = "B"),
    list(levels = c(1, 2, 0.1 + 0.2, 0.3), dup = "0.3")
  )

  ref_forms <- list(
    none = NULL,
    column = "reference",
    vector = c(item_1 = "B", item_2 = "VUS", item_3 = "P", item_4 = "B"),
    df = data.frame(item_id = c("item_1", "item_2", "item_3", "item_4"),
                    reference = c("B", "VUS", "P", "B"), stringsAsFactors = FALSE),
    invalid_ref = "nonexistent_col"
  )

  for (sc in flawed_scales) {
    for (rf in names(ref_forms)) {
      for (w in c("unweighted", "linear", "quadratic")) {
        for (fl in c(FALSE, TRUE)) {
          res <- qa_m4r_conditions(
            msa_agreement(runs, levels = sc$levels, reference = ref_forms[[rf]], weights = w, fleiss = fl)
          )
          expect_s3_class(res$value, "error")
          expect_null(conditionCall(res$value))
          expect_identical(res$warnings, character())
          expect_identical(res$messages, character())
          msg <- conditionMessage(res$value)
          expect_match(msg, "levels", fixed = TRUE)
          for (d_entry in sc$dup) {
            quoted <- encodeString(d_entry, quote = '"')
            hits <- gregexpr(quoted, msg, fixed = TRUE)[[1L]]
            n_hits <- if (hits[1L] < 0L) 0L else length(hits)
            expect_identical(n_hits, 1L)
          }
        }
      }
    }
  }

  # 2. Priority check: weights, fleiss, and runs columns precede levels check
  bad_lv <- c("B", "B")
  res_w <- qa_m4r_conditions(msa_agreement(runs, levels = bad_lv, weights = "invalid_w"))
  expect_s3_class(res_w$value, "error")
  expect_false(grepl("levels", conditionMessage(res_w$value), fixed = TRUE))

  res_fl <- qa_m4r_conditions(msa_agreement(runs, levels = bad_lv, fleiss = c(TRUE, FALSE)))
  expect_s3_class(res_fl$value, "error")
  expect_match(conditionMessage(res_fl$value), "fleiss", fixed = TRUE)

  res_col <- qa_m4r_conditions(msa_agreement(runs[setdiff(names(runs), "value")], levels = bad_lv))
  expect_s3_class(res_col$value, "error")
  expect_match(conditionMessage(res_col$value), "value", fixed = TRUE)

  # 3. Valid edge scales: unused NA factor level, numeric with NaN ("NaN"), empty scale, 1-element non-NA scale
  valid_factor_unused_na <- factor(c("B", "LB", "VUS", "LP", "P"), levels = c("B", "LB", "VUS", "LP", "P", NA), exclude = NULL)
  res_ok <- qa_m4r_conditions(
    msa_agreement(runs, levels = valid_factor_unused_na, reference = "reference", weights = "quadratic", fleiss = TRUE)
  )
  expect_s3_class(res_ok$value, "msa_agreement")
  expect_identical(res_ok$value$levels, valid_factor_unused_na)
  expect_identical(res_ok$warnings, character())
  expect_length(res_ok$messages, 1L)
  expect_match(res_ok$messages, "Fleiss' kappa requires equal valid rating counts", fixed = TRUE)

  # Empty scale and single valid element scale without reference
  res_empty <- qa_m4r_conditions(msa_agreement(runs, levels = character(0)))
  expect_s3_class(res_empty$value, "msa_agreement")
  expect_identical(res_empty$value$levels, character(0))
  expect_true(all(is.na(res_empty$value$alpha$alpha)))

  res_single <- qa_m4r_conditions(msa_agreement(runs, levels = "B"))
  expect_s3_class(res_single$value, "msa_agreement")
  expect_identical(res_single$value$levels, "B")
})

test_that("QA-M4r-E2E-2: msa_bias combined slope underflow, two-observation constant R-squared message, and typed condition ordering (seed = 20261211)", {
  set.seed(20261211L)
  tol_pkg <- 1e-6
  tol_arith <- 1e-10

  # 1. Combined extreme case:
  # - 2 items at references 0 and 1e200
  # - Item 1 has replicates c(1e-200, 1e-200) -> deviation 1e-200
  # - Item 2 has replicates c(1e200, 1e200) -> deviation 0
  # Handbook regression (N = 4): slope rounds to 0, b != 0, zero residual spread (df = 2)
  # Item-means regression (g = 2): slope rounds to 0, b != 0, no residual df (df = 0), targets NOT constant
  d_under_2items <- data.frame(
    item_id = c("u1", "u1", "u2", "u2"),
    prompt_id = c("p2", "p1", "p2", "p1"),
    model_id = c("m2", "m1", "m2", "m1"),
    rep = c(1L, 1L, 1L, 1L),
    reference = c(0, 0, 1e200, 1e200),
    value = c(1e-200, 1e-200, 1e200, 1e200),
    stringsAsFactors = FALSE
  )

  res_u2 <- qa_m4r_conditions(msa_bias(d_under_2items, reference = "reference"))
  expect_s3_class(res_u2$value, "msa_bias")
  expect_identical(res_u2$warnings, character())

  # Condition order: (m1, p1) then (m2, p2) despite input starting with (m2, p2)
  expect_identical(res_u2$value$by_condition$model_id, c("m1", "m2"))
  expect_identical(res_u2$value$by_condition$prompt_id, c("p1", "p2"))

  # Intercept in both regressions must be 1e-200 (not 0.5e-200 as before M4r)
  expect_lte(abs(res_u2$value$linearity[["intercept"]] / 1e-200 - 1), tol_pkg)
  expect_lte(abs(res_u2$value$linearity_item_means[["intercept"]] / 1e-200 - 1), tol_pkg)
  expect_identical(res_u2$value$linearity[["slope"]], 0)
  expect_identical(res_u2$value$linearity_item_means[["slope"]], 0)

  # Both slope-underflow messages AND residual messages must be present in messages and linearity_note
  msg_hb_slope <- "Handbook regression slope rounds to zero in the original units; its scaled coefficient is nonzero."
  msg_im_slope <- "Regression on item means slope rounds to zero in the original units; its scaled coefficient is nonzero."
  msg_hb_zero <- "Handbook regression has numerically zero residual spread; t and p are undefined; the confidence band collapses onto the fitted line."
  msg_im_nodf <- "Regression on item means has no residual degrees of freedom; inference and the confidence band are undefined."

  for (m_exp in c(msg_hb_slope, msg_im_slope, msg_hb_zero, msg_im_nodf)) {
    expect_true(any(trimws(res_u2$messages) == m_exp))
    expect_match(res_u2$value$linearity_note, m_exp, fixed = TRUE)
  }
  expect_false(grepl("R-squared is undefined for numerically constant targets.", res_u2$value$linearity_note, fixed = TRUE))

  # 2. Combined case: Handbook has 3 observations (non-constant), Item means has 2 observations with constant item means
  # Item 1 (ref = 10): deviations 0.2 and 0.8 -> mean 0.5
  # Item 2 (ref = 20): deviation 0.5 -> mean 0.5
  d_im_const <- data.frame(
    item_id = c("i1", "i1", "i2"),
    prompt_id = c("p_b", "p_a", "p_a"),
    model_id = c("m_2", "m_1", "m_1"),
    rep = c(1L, 1L, 1L),
    reference = c(10, 10, 20),
    value = c(10.2, 10.8, 20.5),
    stringsAsFactors = FALSE
  )
  res_imc <- qa_m4r_conditions(msa_bias(d_im_const, reference = "reference"))
  expect_s3_class(res_imc$value, "msa_bias")
  r2_sentence <- "R-squared is undefined for numerically constant targets."
  expected_im_combined <- paste(msg_im_nodf, r2_sentence)
  expect_true(any(trimws(res_imc$messages) == expected_im_combined))
  expect_match(res_imc$value$linearity_note, expected_im_combined, fixed = TRUE)
  expect_true(is.na(res_imc$value$linearity_item_means[["r_squared"]]))
  expect_false(is.na(res_imc$value$linearity[["r_squared"]]))

  # 3. Both handbook and item means have N = 2 observations with near-constant targets (SE / (eps * |mean|) < 10)
  d_both_const2 <- data.frame(
    item_id = c("i1", "i2"),
    prompt_id = c("p1", "p1"),
    model_id = c("m1", "m1"),
    rep = c(1L, 1L),
    reference = c(1, 2),
    value = c(1 + 1, 2 + 1 + 4 * .Machine$double.eps),
    stringsAsFactors = FALSE
  )
  res_bc2 <- qa_m4r_conditions(msa_bias(d_both_const2, reference = "reference"))
  expect_s3_class(res_bc2$value, "msa_bias")
  msg_hb_nodf <- "Handbook regression has no residual degrees of freedom; inference and the confidence band are undefined."
  expect_true(any(trimws(res_bc2$messages) == paste(msg_hb_nodf, r2_sentence)))
  expect_true(any(trimws(res_bc2$messages) == paste(msg_im_nodf, r2_sentence)))
  expect_true(is.na(res_bc2$value$linearity[["r_squared"]]))
  expect_true(is.na(res_bc2$value$linearity_item_means[["r_squared"]]))

  # Above threshold (difference 50 * eps around 1 -> SE / (eps * |mean|) = 25 > 10): not constant
  d_both_nonconst2 <- data.frame(
    item_id = c("i1", "i2"),
    prompt_id = c("p1", "p1"),
    model_id = c("m1", "m1"),
    rep = c(1L, 1L),
    reference = c(1, 2),
    value = c(1 + 1, 2 + 1 + 100 * .Machine$double.eps),
    stringsAsFactors = FALSE
  )
  res_bnc2 <- qa_m4r_conditions(msa_bias(d_both_nonconst2, reference = "reference"))
  expect_s3_class(res_bnc2$value, "msa_bias")
  expect_true(any(trimws(res_bnc2$messages) == msg_hb_nodf))
  expect_true(any(trimws(res_bnc2$messages) == msg_im_nodf))
  expect_false(any(grepl(r2_sentence, res_bnc2$messages, fixed = TRUE)))
  expect_false(grepl(r2_sentence, res_bnc2$value$linearity_note, fixed = TRUE))
  expect_equal(res_bnc2$value$linearity[["r_squared"]], 1, tolerance = tol_arith)
})

test_that("QA-M4r-E2E-3: msa_report HTML rendering for section 2 (with and without runs) and section 5 (ordered by_condition and new linearity_note sentences) (seed = 20261211)", {
  set.seed(20261211L)
  for (pkg in c("rmarkdown", "knitr", "digest", "jsonlite")) skip_if_not_installed(pkg)
  skip_if_not(rmarkdown::pandoc_available(), "pandoc not available")

  fit <- msa_fit(ic50_demo, type = "numeric")
  grr <- msa_grr(fit)

  # Construct runs where first-appearance order differs from sorted (model_id, prompt_id) order
  runs_shuffled <- ic50_demo
  ord_rev <- order(runs_shuffled$model_id, runs_shuffled$prompt_id, decreasing = TRUE)
  runs_shuffled <- runs_shuffled[ord_rev, , drop = FALSE]
  rownames(runs_shuffled) <- NULL
  runs_shuffled$value[c(1L, 5L)] <- NA_real_

  # Construct a bias object with slope underflow and ordered conditions
  bias_underflow_runs <- data.frame(
    item_id = rep(c("u1", "u2", "u3", "u4"), each = 2L),
    prompt_id = rep(c("p_z", "p_a"), times = 4L),
    model_id = rep(c("m_2", "m_1"), each = 2L, times = 2L),
    rep = 1L,
    reference = rep(c(0, 1e200, 2e200, 3e200), each = 2L),
    value = c(1e-200, 1e-200, 1e200, 1e200, 2e200, 2e200, 3e200, 3e200),
    stringsAsFactors = FALSE
  )
  bias_obj <- suppressMessages(msa_bias(bias_underflow_runs, reference = "reference"))

  # 1. HTML report WITHOUT runs (Section 2 must show italic paragraph, not code/pre block)
  out_no_runs <- tempfile("qa-m4r-rep-noruns-", fileext = ".html")
  on.exit(unlink(out_no_runs), add = TRUE)
  msa_report(grr, runs = NULL, bias = bias_obj, output_file = out_no_runs, quiet = TRUE)
  html_no_runs <- gsub("[[:space:]]+", " ", paste(readLines(out_no_runs, warn = FALSE, encoding = "UTF-8"), collapse = " "))

  sec2_no <- qa_m4r_report_section(html_no_runs, 2L)
  sec4_no <- qa_m4r_report_section(html_no_runs, 4L)
  sec5_no <- qa_m4r_report_section(html_no_runs, 5L)

  na_sentence <- "Not assessed in this validation."
  expect_match(sec2_no, paste0("<p><em>", na_sentence, "</em></p>"), fixed = TRUE)
  expect_match(sec4_no, paste0("<p><em>", na_sentence, "</em></p>"), fixed = TRUE)
  expect_length(gregexpr(na_sentence, sec2_no, fixed = TRUE)[[1L]], 1L)
  blocks2_no <- c(qa_m4r_elements(sec2_no, "pre"), qa_m4r_elements(sec2_no, "code"))
  expect_false(any(grepl(na_sentence, blocks2_no, fixed = TRUE)))
  expect_false(grepl(paste0("*", na_sentence, "*"), sec2_no, fixed = TRUE))

  # Section 5 must show by_condition in sorted (model_id, prompt_id) order and include the slope-underflow note
  expect_match(sec5_no, "Handbook regression slope rounds to zero in the original units; its scaled coefficient is nonzero.", fixed = TRUE)
  pos_m1_pa <- regexpr("p_a</td>[[:space:]]*<td[^>]*>[[:space:]]*m_1", sec5_no, perl = TRUE)[[1L]]
  pos_m1_pz <- regexpr("p_z</td>[[:space:]]*<td[^>]*>[[:space:]]*m_1", sec5_no, perl = TRUE)[[1L]]
  pos_m2_pa <- regexpr("p_a</td>[[:space:]]*<td[^>]*>[[:space:]]*m_2", sec5_no, perl = TRUE)[[1L]]
  pos_m2_pz <- regexpr("p_z</td>[[:space:]]*<td[^>]*>[[:space:]]*m_2", sec5_no, perl = TRUE)[[1L]]
  expect_true(pos_m1_pa > 0L && pos_m1_pz > pos_m1_pa && pos_m2_pa > pos_m1_pz && pos_m2_pz > pos_m2_pa)

  # 2. HTML report WITH runs (Section 2 must show kable table and counts-note)
  out_with_runs <- tempfile("qa-m4r-rep-runs-", fileext = ".html")
  on.exit(unlink(out_with_runs), add = TRUE)
  msa_report(grr, runs = runs_shuffled, bias = bias_obj, output_file = out_with_runs, quiet = TRUE)
  html_with_runs <- gsub("[[:space:]]+", " ", paste(readLines(out_with_runs, warn = FALSE, encoding = "UTF-8"), collapse = " "))

  sec2_with <- qa_m4r_report_section(html_with_runs, 2L)
  expect_false(grepl(na_sentence, sec2_with, fixed = TRUE))
  caption <- "Planned and valid responses per prompt variant and model."
  tables2 <- qa_m4r_elements(sec2_with, "table")
  tables2 <- tables2[grepl(paste0("<caption>", caption, "</caption>"), tables2, fixed = TRUE)]
  expect_length(tables2, 1L)
  blocks2_with <- c(qa_m4r_elements(sec2_with, "pre"), qa_m4r_elements(sec2_with, "code"))
  expect_false(any(grepl(caption, blocks2_with, fixed = TRUE)))

  cnt_expected <- msa_counts(runs_shuffled)
  note_expected <- sprintf(
    "Backend errors: %d. Unparseable responses: %d. Cells with fewer than two valid replicates: %d.",
    if ("error" %in% names(runs_shuffled)) sum(!is.na(runs_shuffled$error)) else 0L,
    sum(is.na(runs_shuffled$value)),
    attr(cnt_expected, "cells_under_two")
  )
  expect_match(sec2_with, note_expected, fixed = TRUE)
})
