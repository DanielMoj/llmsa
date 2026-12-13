# docs/05-ausbau-stufe1-2.md §M4a, K-M4a-2: in msa_failures()$summary, upper is
# per row the exact one-sided upper Clopper-Pearson bound for
# items_nonevaluable of items at conf_level; it equals
# stats::binom.test(x, n, alternative = "less", conf.level = conf_level)$conf.int[2]
# and the closed form of §M4a Nr. 3.3, each within ANK-TOL.package_compare,
# also at x = 0 and x = n. The rows, their order and the counts of §M4a
# Nr. 3.1 and 3.2 are compared with the mini-reference acc_m4a_summary()
# (tests/acceptance/setup-m4a.R). Interpretations: ACC-13 in
# orchestrator/handoff/M4a/CRITERIA.json.

test_that("K-M4a-2: the runs hold groups with x = 0, x = n, 0 < x < n and n = 0 (construction of the test)", {
  runs <- acc_m4a_bound_runs()
  ref <- acc_m4a_classify(runs, acc_m4a_classes())
  s <- acc_m4a_summary(ref)
  expect_false(identical(unique(paste(runs$model_id, runs$prompt_id, sep = "|")),
                         paste(s$model_id, s$prompt_id, sep = "|")[s$planned > s$n_not_run]),
               label = "the groups appear in runs in another order than in $summary")
  x <- s$items_nonevaluable
  n <- s$items
  expect_true(any(n > 0 & x == 0), label = "a group with x = 0 < n")
  expect_true(any(n > 0 & x == n), label = "a group with x = n > 0")
  expect_true(any(x > 0 & x < n), label = "a group with 0 < x < n")
  expect_true(any(n == 0), label = "a group with n = 0")
  expect_true(any(n == 1 & x == 0) && any(n == 1 & x == 1), label = "groups with n = 1")
})

test_that("K-M4a-2: upper equals binom.test() and the closed form in every row, for every level and grouping", {
  runs <- acc_m4a_bound_runs()
  ref <- acc_m4a_classify(runs, acc_m4a_classes())
  p <- character()
  for (conf in list(NULL, 0.9, 0.99, 0.8)) {
    for (by in list(NULL, c("prompt", "model"), "block", character(), c("model", "prompt", "block"))) {
      args <- list(runs, levels = acc_m4a_classes())
      if (!is.null(conf)) args$conf_level <- conf
      if (!is.null(by)) args$by <- by
      what <- sprintf("by = %s, conf_level = %s", if (is.null(by)) "default" else deparse(by),
                      if (is.null(conf)) "default" else conf)
      res <- do.call(acc_m4a_run, args)
      if (acc_m4a_is_error(res$value)) {
        p <- c(p, paste(what, "ends with an error:", conditionMessage(res$value)))
        next
      }
      by_used <- if (is.null(by)) c("model", "prompt") else by
      conf_used <- if (is.null(conf)) 0.95 else conf
      p <- c(p, acc_m4a_summary_findings(res$value$summary, acc_m4a_summary(ref, by_used, conf_used), by_used, conf_used, what))
    }
  }
  acc_m4a_expect_none(p, "K-M4a-2 summary and bound")
})

test_that("K-M4a-2: $summary of the generator data set without http_status in every row (levels passed and not passed)", {
  p <- character()
  for (pass in c(TRUE, FALSE)) {
    g <- acc_m4a_generator_call(FALSE, pass)
    r <- acc_m4a_result(g$res, g$what)
    p <- c(p, r$findings)
    if (!is.null(r$value)) p <- c(p, acc_m4a_summary_findings(r$value$summary, acc_m4a_summary(g$ref), c("model", "prompt"), 0.95, g$what))
  }
  acc_m4a_expect_none(p, "K-M4a-2 generator without http_status")
})

test_that("K-M4a-2: upper of the generator data set with http_status against the items and items_nonevaluable of its row", {
  # The counts of this data set depend on the reading ACC-4 (checked under
  # K-M4a-1); the bound is checked against the counts the row gives.
  p <- character()
  for (pass in c(TRUE, FALSE)) {
    g <- acc_m4a_generator_call(TRUE, pass)
    r <- acc_m4a_result(g$res, g$what)
    p <- c(p, r$findings)
    if (!is.null(r$value)) p <- c(p, acc_m4a_bound_findings(r$value$summary, 0.95, g$what))
  }
  acc_m4a_expect_none(p, "K-M4a-2 generator with http_status")
})
