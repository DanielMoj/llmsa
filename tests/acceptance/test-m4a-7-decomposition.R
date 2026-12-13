# docs/05-ausbau-stufe1-2.md §M4a, K-M4a-7: with decompose = TRUE
# $decomposition holds a fit exactly when the conditions of §M4a Nr. 5.2 hold
# (minimum: ANK-TOL.decompose_min_events); then msa_grr() on this fit equals
# msa_grr() on the direct call of msa_fit() after §M4a Nr. 5.3 at the same state
# (identical()), else $decomposition$status is "not estimated" and reason names
# too_few_events or separation. The rule is the mini-reference acc_m4a_rule(),
# the direct call acc_m4a_direct_fit() (tests/acceptance/setup-m4a.R); both
# fits are computed in the same session (§M4a Nr. 5.4). Interpretations: ACC-3
# and ACC-19 in orchestrator/handoff/M4a/CRITERIA.json.

acc_m4a_rule_cases <- c("b40", "b39e", "b39n", "p3", "p3_29", "sep_model", "sep_item", "both")

test_that("K-M4a-7: the cases lie on both sides of the rule of §M4a Nr. 5.2 (construction of the test)", {
  ref <- lapply(stats::setNames(nm = acc_m4a_rule_cases), function(n) acc_m4a_classify(acc_m4a_rule_case(n), acc_m4a_classes()))
  r <- lapply(ref, acc_m4a_rule)
  need <- function(x) acc_m4a_min_events() * x$params
  want <- c(b40 = "estimated", b39e = "too_few_events", b39n = "too_few_events", p3 = "estimated", p3_29 = "too_few_events",
            sep_model = "separation", sep_item = "separation", both = "too_few_events")
  got <- vapply(r, function(x) if (is.na(x$reason)) x$status else x$reason, "")
  expect_identical(got, want, label = "status or reason of the rule per case")
  expect_identical(vapply(r, `[[`, 0L, "params"), c(b40 = 4L, b39e = 4L, b39n = 4L, p3 = 3L, p3_29 = 3L, sep_model = 4L,
                                                     sep_item = 4L, both = 3L), label = "parameters per case")
  at <- function(x) c(x$n_events - need(x), x$n_nonevents - need(x))
  expect_identical(at(r$b40), c(0, 0), label = "b40: events and ok calls exactly at the minimum")
  expect_identical(at(r$p3), c(0, 0), label = "p3: events and ok calls exactly at the minimum")
  expect_identical(at(r$b39e), c(-1, 1), label = "b39e: one event below the minimum")
  expect_identical(at(r$b39n), c(1, -1), label = "b39n: one ok call below the minimum")
  expect_identical(at(r$p3_29), c(-1, 1), label = "p3_29: one event below the minimum")
  y <- ref$both$status != "ok"
  expect_true(all(tapply(y, ref$both$model_id, function(v) all(v) || !any(v))), label = "both: the model separates the failures")
})

test_that("K-M4a-7: decompose = FALSE gives status \"not requested\" (§M4a Nr. 5.1)", {
  p <- character()
  for (name in c("b40", "both")) {
    res <- acc_m4a_result(acc_m4a_run(acc_m4a_rule_case(name), levels = acc_m4a_classes()), paste("case", name))
    p <- c(p, res$findings)
    if (!is.null(res$value)) {
      dec <- res$value$decomposition
      if (!is.list(dec) || !identical(dec$status, "not requested") || !is.null(dec$fit)) {
        p <- c(p, sprintf("case %s: $decomposition is not status \"not requested\" without a fit", name))
      }
    }
  }
  acc_m4a_expect_none(p, "K-M4a-7 decompose = FALSE")
})

test_that("K-M4a-7: $decomposition holds a fit exactly when the conditions of §M4a Nr. 5.2 hold, else status and reason", {
  p <- character()
  for (name in acc_m4a_rule_cases) {
    runs <- acc_m4a_rule_case(name)
    rule <- acc_m4a_rule(acc_m4a_classify(runs, acc_m4a_classes()))
    what <- paste("case", name)
    res <- acc_m4a_result(acc_m4a_memo(paste0("rule_res_", name), acc_m4a_run(runs, decompose = TRUE, levels = acc_m4a_classes())), what)
    p <- c(p, res$findings)
    if (is.null(res$value)) next
    dec <- res$value$decomposition
    if (!is.list(dec)) {
      p <- c(p, paste(what, "$decomposition is not a list"))
      next
    }
    if (!identical(dec$status, rule$status)) p <- c(p, sprintf("%s: status is %s, expected %s", what, format(dec$status), rule$status))
    if (rule$status == "estimated") {
      if (!inherits(dec$fit, "msa_fit")) p <- c(p, paste(what, "has no fit of class msa_fit, the conditions hold"))
    } else {
      if (!is.null(dec$fit)) p <- c(p, paste(what, "has a fit, the conditions do not hold"))
      if (!identical(dec$reason, rule$reason)) p <- c(p, sprintf("%s: reason is %s, expected %s", what, format(dec$reason), rule$reason))
    }
    if (!isTRUE(as.numeric(dec$n_events) == rule$n_events)) p <- c(p, sprintf("%s: n_events is %s, expected %d", what, format(dec$n_events), rule$n_events))
    if (!isTRUE(as.numeric(dec$n_nonevents) == rule$n_nonevents)) {
      p <- c(p, sprintf("%s: n_nonevents is %s, expected %d", what, format(dec$n_nonevents), rule$n_nonevents))
    }
    mins <- c(acc_m4a_min_events(), acc_m4a_min_events() * rule$params)
    if (length(dec$min_events) != 1L || !isTRUE(as.numeric(dec$min_events) %in% mins)) {               # ACC-19
      p <- c(p, sprintf("%s: min_events is %s, expected %s", what, format(dec$min_events), paste(mins, collapse = " or ")))
    }
  }
  acc_m4a_expect_none(p, "K-M4a-7 rule")
})

test_that("K-M4a-7: msa_grr() on the fit is identical() to msa_grr() on the direct call of msa_fit() (§M4a Nr. 5.3)", {
  lv <- acc_m4a_classes()
  cases <- list(study = list(acc_m4a_study_plus(), "study_plus_decompose"), b40 = list(acc_m4a_rule_case("b40"), "rule_res_b40"),
                p3 = list(acc_m4a_rule_case("p3"), "rule_res_p3"))
  p <- character()
  for (name in names(cases)) {
    runs <- cases[[name]][[1]]
    what <- paste("case", name)
    got <- acc_m4a_memo(cases[[name]][[2]], acc_m4a_run(runs, decompose = TRUE, levels = lv))
    direct <- acc_m4a_memo(paste0("direct_", name), acc_m4a_direct_fit(runs, lv))
    res <- acc_m4a_result(got, what)
    p <- c(p, res$findings)
    if (acc_m4a_is_error(direct$value)) {
      p <- c(p, sprintf("%s: the direct call of msa_fit() ends with an error: %s", what, conditionMessage(direct$value)))
      next
    }
    if (is.null(res$value)) next
    fit <- res$value$decomposition$fit
    if (!inherits(fit, "msa_fit")) {
      p <- c(p, paste(what, "has no fit"))
      next
    }
    a <- acc_m3a_conditions(msa_grr(fit))
    b <- acc_m3a_conditions(msa_grr(direct$value))
    if (!identical(a$value, b$value)) p <- c(p, sprintf("%s: msa_grr() on the fit differs from msa_grr() on the direct call", what))
    for (kind in c("warnings", "messages")) {
      lost <- setdiff(direct[[kind]], got[[kind]])
      if (length(lost)) p <- c(p, sprintf("%s: %s of the fit not passed on: %s", what, kind, paste(lost, collapse = " | ")))
    }
  }
  acc_m4a_expect_none(p, "K-M4a-7 identical to the direct call")
})
