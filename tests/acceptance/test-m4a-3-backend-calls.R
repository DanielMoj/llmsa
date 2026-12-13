# docs/05-ausbau-stufe1-2.md §M4a, K-M4a-3: calls with backend_error, timeout
# or not_run enter no item count and no decomposition: items,
# items_nonevaluable, prop_items and upper of every row of $summary and the
# field $decomposition equal those of the call on the same data without these
# calls (§M4a Nr. 4.3), and $backend names them per block, hour and code with
# number, first and last time stamp (§M4a Nr. 4.1, mini-reference
# acc_m4a_backend() in tests/acceptance/setup-m4a.R). Interpretations: ACC-14
# and ACC-15 in orchestrator/handoff/M4a/CRITERIA.json.

test_that("K-M4a-3: the study holds backend errors, timeouts and not_run calls (construction of the test)", {
  runs <- acc_m4a_study_plus()
  ref <- acc_m4a_classify(runs, acc_m4a_classes())
  for (code in c("not_run", "backend_error", "timeout")) {
    expect_true(sum(ref$status == code) >= 5L, label = sprintf("the study has at least five calls with %s", code))
  }
  i24 <- ref$item_id == "i24" & ref$model_id == "m2" & ref$prompt_id == "p2"
  expect_true(sum(i24) == 4L && all(ref$status[i24] == "backend_error"), label = "item i24 of m2 and p2 has only backend errors")
  m0 <- ref$model_id == "m0"
  expect_true(any(m0) && !any(ref$status[m0] %in% acc_m4a_content_codes()), label = "the calls of model m0 have no content status")
  b <- acc_m4a_backend(runs, ref)
  expect_true(all(c("1", "2") %in% b$block), label = "backend errors in both blocks")
  expect_true(length(unique(b$window)) >= 4L, label = "backend errors in at least four hours")
  expect_true(length(unique(substr(b$window[b$block == "2"], 1L, 10L))) == 2L, label = "the date changes within block 2")
  expect_identical(acc_m4a_rule(ref)$status, "estimated", label = "the rule of §M4a Nr. 5.2 on the study")
})

test_that("K-M4a-3: items, items_nonevaluable, prop_items and upper equal those of the call without these calls", {
  runs <- acc_m4a_study_plus()
  red <- acc_m4a_reduced(runs)
  p <- character()
  for (by in list(NULL, "block", c("model", "prompt", "block"), character(), "prompt")) {
    for (conf in list(NULL, 0.8)) {
      for (pass in c(TRUE, FALSE)) {
        args <- list()
        if (pass) args$levels <- acc_m4a_classes()
        if (!is.null(by)) args$by <- by
        if (!is.null(conf)) args$conf_level <- conf
        what <- sprintf("by = %s, conf_level = %s, levels %s", if (is.null(by)) "default" else deparse(by),
                        if (is.null(conf)) "default" else conf, if (pass) "passed" else "not passed")
        full <- acc_m4a_result(do.call(acc_m4a_run, c(list(runs), args)), paste(what, "on the study"))
        reduced <- acc_m4a_result(do.call(acc_m4a_run, c(list(red), args)), paste(what, "without these calls"))
        p <- c(p, full$findings, reduced$findings)
        if (!is.null(full$value) && !is.null(reduced$value)) {
          p <- c(p, acc_m4a_reduced_findings(full$value$summary, reduced$value$summary, if (is.null(by)) c("model", "prompt") else by, what))
        }
      }
    }
  }
  acc_m4a_expect_none(p, "K-M4a-3 item counts")
})

test_that("K-M4a-3: $decomposition equals that of the call without these calls", {
  runs <- acc_m4a_study_plus()
  lv <- acc_m4a_classes()
  p <- character()
  full <- acc_m4a_result(acc_m4a_memo("study_plus_decompose", acc_m4a_run(runs, decompose = TRUE, levels = lv)),
                         "the study with decompose = TRUE")
  reduced <- acc_m4a_result(acc_m4a_run(acc_m4a_reduced(runs), decompose = TRUE, levels = lv),
                            "the study without these calls, decompose = TRUE")
  p <- c(p, full$findings, reduced$findings)
  if (!is.null(full$value) && !is.null(reduced$value)) {
    p <- c(p, acc_m4a_decomposition_findings(full$value$decomposition, reduced$value$decomposition, "decompose = TRUE, estimated"))
  }
  full <- acc_m4a_result(acc_m4a_run(runs, levels = lv), "the study")
  reduced <- acc_m4a_result(acc_m4a_run(acc_m4a_reduced(runs), levels = lv), "the study without these calls")
  p <- c(p, full$findings, reduced$findings)
  if (!is.null(full$value) && !is.null(reduced$value)) {
    p <- c(p, acc_m4a_decomposition_findings(full$value$decomposition, reduced$value$decomposition, "decompose = FALSE"))
  }
  # Too few events: the small runs with four backend errors and timeouts.
  small <- as.data.frame(acc_m4a_small_runs(), stringsAsFactors = FALSE)
  extra <- data.frame(run_id = paste0("u-", 1:4), block = c(1L, 1L, 2L, 2L), item_id = c("t1", "t5", "t2", "t5"),
                      prompt_id = "p1", model_id = "m1", rep = 3L,
                      acc_m4a_realise(c("backend_error", "timeout", "timeout", "backend_error")), stringsAsFactors = FALSE)
  with_errors <- as_msa_runs(rbind(small, extra[names(small)]))
  full <- acc_m4a_result(acc_m4a_run(with_errors, decompose = TRUE, levels = lv), "the small runs with backend errors")
  reduced <- acc_m4a_result(acc_m4a_run(acc_m4a_reduced(with_errors), decompose = TRUE, levels = lv),
                            "the small runs without them")
  p <- c(p, full$findings, reduced$findings)
  if (!is.null(full$value) && !is.null(reduced$value)) {
    p <- c(p, acc_m4a_decomposition_findings(full$value$decomposition, reduced$value$decomposition, "decompose = TRUE, too few events"))
  }
  acc_m4a_expect_none(p, "K-M4a-3 decomposition")
})

test_that("K-M4a-3: $backend names backend errors and timeouts per block, hour and code with number, first and last time stamp", {
  runs <- acc_m4a_study_plus()
  lv <- acc_m4a_classes()
  ref <- acc_m4a_classify(runs, lv)
  p <- character()
  res <- acc_m4a_result(acc_m4a_run(runs, levels = lv), "the study")
  p <- c(p, res$findings)
  if (!is.null(res$value)) p <- c(p, acc_m4a_backend_findings(res$value$backend, acc_m4a_backend(runs, ref), "the study"))
  d <- as.data.frame(runs, stringsAsFactors = FALSE)
  attr(d, "design") <- NULL
  no_ts <- structure(d[setdiff(names(d), "timestamp")], class = class(runs), design = attr(runs, "design"))
  res <- acc_m4a_result(acc_m4a_run(no_ts, levels = lv), "the study without a column timestamp")
  p <- c(p, res$findings)
  if (!is.null(res$value)) {
    p <- c(p, acc_m4a_backend_findings(res$value$backend, acc_m4a_backend(no_ts, acc_m4a_classify(no_ts, lv)),
                                       "the study without a column timestamp"))
  }
  res <- acc_m4a_result(acc_m4a_run(acc_m4a_reduced(runs), levels = lv), "the study without these calls")
  p <- c(p, res$findings)
  if (!is.null(res$value)) {
    b <- res$value$backend
    if (!is.data.frame(b) || nrow(b) != 0L || length(setdiff(acc_m4a_backend_cols, names(b)))) {
      p <- c(p, sprintf("without backend errors and timeouts $backend is not a data.frame with zero rows and the columns %s",
                        paste(acc_m4a_backend_cols, collapse = ", ")))
    }
  }
  acc_m4a_expect_none(p, "K-M4a-3 $backend")
})
