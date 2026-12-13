# docs/05-ausbau-stufe1-2.md §M4a, K-M4a-5: on the constructed set (ANK-98)
# the weighted and unweighted precision and the weighted and unweighted recall
# of the classification refusal that msa_failures(labels = , refusal_patterns
# = ) gives equal the hand-computed values of the anchor within
# ANK-TOL.arithmetic; without labels $refusal_validation$status is
# "not validated". The formula of §M4a Nr. 7.3 is also written as the
# mini-reference acc_m4a_validation() (tests/acceptance/setup-m4a.R), which the
# anchor's fractions check. Interpretations: ACC-2 and ACC-17 in
# orchestrator/handoff/M4a/CRITERIA.json.

test_that("K-M4a-5: the mini-reference gives the statuses and the fractions of ANK-98 (construction of the test)", {
  a <- acc_m4a_ank98()
  runs <- acc_m4a_ank98_runs()
  expect_identical(unlist(a$levels), acc_m4a_classes(), label = "levels of ANK-98 against ANK-69")
  detail <- vapply(a$rows, function(r) if (is.null(r$status_detail)) NA_character_ else as.character(r$status_detail), "")
  for (pass in c(TRUE, FALSE)) {
    ref <- acc_m4a_classify(runs, if (pass) acc_m4a_classes(), acc_m4a_ank98_patterns())
    expect_identical(ref$status, acc_m4a_ank98_status(), label = sprintf("statuses of the reference (levels %s)", pass))
    expect_identical(ref$status_detail, detail, label = sprintf("status_detail of the reference (levels %s)", pass))
  }
  lab <- acc_m4a_ank98_labels()
  got <- acc_m4a_validation(acc_m4a_ank98_status(), lab$refusal, lab$prob)
  want <- acc_m4a_ank98_want()
  for (f in names(want)) {
    expect_true(isTRUE(abs(got[[f]] - want[[f]]) <= acc_m4a_arith()), label = sprintf("mini-reference %s against ANK-98", f))
  }
  expect_false(isTRUE(all.equal(c(want$precision, want$recall), c(want$precision_unweighted, want$recall_unweighted))),
               label = "weighted and unweighted values differ")
})

test_that("K-M4a-5: weighted and unweighted precision and recall of refusal on the constructed set equal ANK-98", {
  a <- acc_m4a_ank98()
  p <- character()
  for (pass in c(TRUE, FALSE)) {
    args <- list(acc_m4a_ank98_runs(), refusal_patterns = acc_m4a_ank98_patterns(), labels = acc_m4a_ank98_labels())
    if (pass) args$levels <- acc_m4a_classes()
    what <- sprintf("constructed set, levels %s", if (pass) "passed" else "not passed")
    res <- acc_m4a_result(do.call(acc_m4a_run, args), what)
    p <- c(p, res$findings)
    if (!is.null(res$value)) {
      calls <- res$value$calls
      if (!is.data.frame(calls) || !"status" %in% names(calls) || nrow(calls) != length(a$rows)) {
        p <- c(p, paste(what, "$calls is not a data.frame with one status per answer"))
      } else {
        st <- as.character(calls$status)[match(sprintf("v%02d", seq_along(a$rows)), as.character(calls$item_id))]
        bad <- which(!acc_m4a_same(st, acc_m4a_ank98_status()))
        if (length(bad)) p <- c(p, sprintf("%s: status of the answers %s differs from ANK-98", what, paste(bad, collapse = ", ")))
      }
      p <- c(p, acc_m4a_validation_findings(res$value$refusal_validation, acc_m4a_ank98_want(), a$n_labelled, what))
    }
  }
  acc_m4a_expect_none(p, "K-M4a-5 constructed set")
})

test_that("K-M4a-5: without labels $refusal_validation$status is \"not validated\"", {
  p <- character()
  cases <- list(
    list(list(acc_m4a_ank98_runs(), refusal_patterns = acc_m4a_ank98_patterns()), "constructed set with its patterns"),
    list(list(acc_m4a_ank98_runs(), levels = acc_m4a_classes()), "constructed set with the default list"),
    list(list(acc_m4a_small_runs(), decompose = TRUE), "small runs with decompose = TRUE"))
  for (k in cases) {
    res <- acc_m4a_result(do.call(acc_m4a_run, k[[1]]), k[[2]])
    p <- c(p, res$findings)
    if (!is.null(res$value)) {
      st <- res$value$refusal_validation$status
      if (!identical(st, "not validated")) p <- c(p, sprintf("%s: $refusal_validation$status is %s", k[[2]], format(st)))
    }
  }
  acc_m4a_expect_none(p, "K-M4a-5 without labels")
})

test_that("K-M4a-5: a zero denominator gives NA, summed over the labelled rows only (§M4a Nr. 7.3)", {
  lab <- acc_m4a_ank98_labels()
  st <- acc_m4a_ank98_status()
  p <- character()
  # Rows 5 to 10: nothing detected; rows 4, 6, 8, 9, 10, 12: no refusal by
  # judgement; rows 6, 8, 9, 10: neither.
  for (rows in list(5:10, c(4L, 6L, 8L, 9L, 10L, 12L), c(6L, 8L, 9L, 10L))) {
    sub <- lab[rows, , drop = FALSE]
    rownames(sub) <- NULL
    want <- acc_m4a_validation(st[rows], sub$refusal, sub$prob)
    what <- sprintf("labels of the rows %s", paste(rows, collapse = ", "))
    expect_true(anyNA(unlist(want)), label = paste(what, "give a zero denominator (construction of the test)"))
    res <- acc_m4a_result(acc_m4a_run(acc_m4a_ank98_runs(), refusal_patterns = acc_m4a_ank98_patterns(), labels = sub), what)
    p <- c(p, res$findings)
    if (!is.null(res$value)) p <- c(p, acc_m4a_validation_findings(res$value$refusal_validation, want, length(rows), what))
  }
  acc_m4a_expect_none(p, "K-M4a-5 zero denominators")
})

test_that("K-M4a-5: invalid labels end with a named error naming labels (§M4a Nr. 7.3; ACC-17)", {
  runs <- acc_m4a_ank98_runs()
  pt <- acc_m4a_ank98_patterns()
  lab <- acc_m4a_ank98_labels()
  set <- function(col, i, v) {
    x <- lab
    x[[col]][i] <- v
    x
  }
  twice <- as.data.frame(runs, stringsAsFactors = FALSE)
  twice$run_id[2] <- twice$run_id[1]
  twice <- as_msa_runs(twice)
  cases <- list(
    list(runs, set("prob", 3L, 0), "prob 0"),
    list(runs, set("prob", 3L, 1.5), "prob 1.5"),
    list(runs, set("prob", 3L, NA_real_), "prob NA"),
    list(runs, set("refusal", 2L, NA), "refusal NA"),
    list(runs, rbind(lab, lab[1, ]), "a run_id twice in labels"),
    list(runs, set("run_id", 4L, "9-9"), "a run_id that is not in runs"),
    list(twice, lab, "a run_id twice in runs"),
    list(runs, lab[c("run_id", "refusal")], "labels without prob"),
    list(runs, lab[c("run_id", "prob")], "labels without refusal"),
    list(runs, "1-1", "labels as text"))
  p <- unlist(lapply(cases, function(k) {
    acc_m4a_error_findings(acc_m4a_run(k[[1]], refusal_patterns = pt, labels = k[[2]]), "labels", what = k[[3]])
  }))
  acc_m4a_expect_none(p, "K-M4a-5 invalid labels")
})
