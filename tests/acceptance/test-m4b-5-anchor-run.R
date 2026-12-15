# K-M4b-5: on the run of the case list (ANK-99) msa_parse_sensitivity() with
# the parsers named there gives per call and parser the value and the code of
# the anchor, and $resolved gives the number of format errors of the first
# parser, the number of those resolved, the number of new failures and the
# number of changed values as in the anchor and the share of the resolved ones
# within ANK-TOL.arithmetic. The run is made by msa_run() with a backend that
# returns the texts of the anchor (acc_m4b_anchor_run() in setup-m4b.R). Also
# checked: $counts per code as in the anchor (Nr. 1.5) and the numbers of the
# anchor against acc_m4b_resolved() (Nr. 1.6) on its own codes and values.

test_that("K-M4b-5: the run of the case list holds every call of the anchor with its response, empty response and backend error (ankerRef: ANK-99)", {
  calls <- acc_m4b_anchor()$run$calls
  runs <- acc_m4b_anchor_run()
  ids <- vapply(calls, `[[`, "", "item_id")
  expect_identical(sort(runs$item_id), sort(ids), label = "calls of the run")
  rows <- match(ids, runs$item_id)
  want_response <- vapply(calls, function(cl) acc_m4b_nv(cl$backend_text), "")
  expect_identical(runs$response[rows], want_response, label = "responses of the run")
  err <- runs$error[rows]
  is_error <- vapply(calls, function(cl) !is.null(cl$backend_error), NA)
  is_empty <- vapply(calls, function(cl) identical(cl$backend_text, ""), NA)
  expect_identical(err[is_error], vapply(calls[is_error], function(cl) cl$backend_error, ""), label = "backend errors of the run")
  expect_true(all(startsWith(err[is_empty], "Empty response:")), label = "empty responses as error rows of msa_run()")
  expect_true(all(is.na(err[!is_error & !is_empty])), label = "no error for the other calls")
})

test_that("K-M4b-5: on the run of the case list msa_parse_sensitivity() gives per call and parser the value and the code of the anchor, and $counts the calls per code of the anchor (ankerRef: ANK-99)", {
  a <- acc_m4b_anchor()$run
  runs <- acc_m4b_anchor_run()
  parsers <- acc_m4b_anchor_parsers()
  expect_identical(names(parsers), c("substring", "lenient"))
  res <- acc_m4b_run(runs, parsers, levels = as.character(unlist(a$levels)))
  got <- acc_m4b_result(res, "run of ANK-99")
  acc_m4a_expect_none(got$findings, "run of ANK-99")
  x <- got$value
  ids <- vapply(a$calls, `[[`, "", "item_id")
  findings <- character()
  for (p in if (is.null(x)) character() else names(parsers)) {
    want_v <- vapply(a$calls, function(cl) acc_m4b_nv(cl$values[[p]]), "")
    want_c <- vapply(a$calls, function(cl) cl$codes[[p]], "")
    got_v <- x$values[[p]][match(ids, x$values$item_id)]
    tab <- x$failures[[p]]$calls
    got_c <- as.character(tab$status[match(ids, tab$item_id)])
    for (i in seq_along(ids)) {
      if (!identical(got_v[i], want_v[i])) findings <- c(findings, sprintf("%s, %s: value %s, anchor %s", p, ids[i], acc_m4b_show(got_v[i]), acc_m4b_show(want_v[i])))
      if (!identical(got_c[i], want_c[i])) findings <- c(findings, sprintf("%s, %s: code %s, anchor %s", p, ids[i], acc_m4b_show(got_c[i]), want_c[i]))
    }
    counts <- acc_m4b_counts_row(x$counts, p)
    want_n <- vapply(acc_m4a_codes(), function(code) as.numeric(a$counts[[p]][[code]]), 0)
    if (!is.numeric(counts)) {
      findings <- c(findings, paste(p, counts))
    } else if (!identical(unname(counts[paste0("n_", acc_m4a_codes())]), unname(want_n))) {
      findings <- c(findings, sprintf("%s: $counts %s, anchor %s", p, paste(counts[paste0("n_", acc_m4a_codes())], collapse = " "),
                                      paste(want_n, collapse = " ")))
    }
  }
  acc_m4a_expect_none(findings, "values, codes and counts on the run of ANK-99")
  # the reference parser is the parser of the run: its values are the stored ones (K-M4b-1)
  expect_identical(x$values$substring, runs$value, label = "values of the reference against runs$value")
})

test_that("K-M4b-5: $resolved gives the four numbers of the anchor and prop_resolved within ANK-TOL.arithmetic (ankerRef: ANK-99, ANK-TOL.arithmetic)", {
  a <- acc_m4b_anchor()$run
  want <- a$resolved[[1]]
  expect_identical(want$parser, "lenient")
  # the numbers of the anchor follow from its codes and values after Nr. 1.6
  codes <- function(p) vapply(a$calls, function(cl) cl$codes[[p]], "")
  values <- function(p) vapply(a$calls, function(cl) acc_m4b_nv(cl$values[[p]]), "")
  own <- acc_m4b_resolved(codes("substring"), codes("lenient"), values("substring"), values("lenient"))
  acc_m4a_expect_none(acc_m4b_resolved_findings(own, want, "Nr. 1.6 on the codes of ANK-99"), "anchor")
  runs <- acc_m4b_anchor_run()
  res <- acc_m4b_run(runs, acc_m4b_anchor_parsers(), levels = as.character(unlist(a$levels)))
  got <- acc_m4b_result(res, "run of ANK-99")
  acc_m4a_expect_none(got$findings, "run of ANK-99")
  acc_m4a_expect_none(acc_m4b_resolved_findings(acc_m4b_resolved_row(got$value$resolved, "lenient"), want, "$resolved"), "$resolved")
  expect_identical(as.character(got$value$resolved$parser), "lenient", label = "rows of $resolved: one per parser but the reference")
})
