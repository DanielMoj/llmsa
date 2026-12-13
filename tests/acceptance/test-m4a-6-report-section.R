# docs/05-ausbau-stufe1-2.md §M4a, K-M4a-6: with sections = list(f) for a
# result f of msa_failures() the HTML report of msa_report() holds after
# section 9 exactly one more section with the header "10. Non-evaluable
# responses", and every number printed there equals the value in f in the
# formats of §M4a Nr. 6.4; without sections the report ends with section 9.
# Checked in the HTML as for K-M4q-4 (§M4a Nr. 6.6, helpers of setup-m4q.R);
# the grr object is that of K-M3d-4. The test builds no package. Interpretations:
# ACC-18 in orchestrator/handoff/M4a/CRITERIA.json.

test_that("K-M4a-6: msa_report() takes sections = NULL as its last argument, after control_chart (§M4a Nr. 6.1)", {
  f <- formals(get("msa_report", envir = asNamespace(acc_pkg)))
  expect_identical(utils::tail(names(f), 2L), c("control_chart", "sections"), label = "last two arguments of msa_report()")
  expect_true("sections" %in% names(f) && is.null(f$sections), label = "the default of sections is NULL")
})

test_that("K-M4a-6: without sections the report ends with section 9", {
  doc <- acc_m4q_report("none")
  if (acc_m4q_report_ok(doc, "none")) {
    h2 <- acc_m4a_h2(doc)
    expect_identical(length(h2), 9L, label = sprintf("number of level-2 headers without sections (%s)", paste(h2, collapse = " | ")))
    expect_true(startsWith(utils::tail(h2, 1L), "9. "), label = "the last level-2 header is that of section 9")
  }
})

test_that("K-M4a-6: the results shown hold what the section prints (construction of the test)", {
  f1 <- acc_m4a_report_f("f1")
  f2 <- acc_m4a_report_f("f2")
  expect_false(acc_m4a_is_error(f1), label = sprintf("msa_failures() on the runs of the report (%s)",
                                                     if (acc_m4a_is_error(f1)) conditionMessage(f1) else "ok"))
  expect_false(acc_m4a_is_error(f2), label = sprintf("msa_failures() on the small runs (%s)",
                                                     if (acc_m4a_is_error(f2)) conditionMessage(f2) else "ok"))
  runs <- acc_m4a_report_runs()
  ref <- acc_m4a_classify(runs, acc_m4a_classes())
  s <- acc_m4a_summary(ref, c("model", "prompt"), 0.9)
  expect_true(max(s$planned) >= 1000, label = "a count with four digits (no thousands separator)")
  expect_true(any(ref$status %in% c("backend_error", "timeout")), label = "backend errors for the table $backend")
  expect_identical(sum(acc_m4a_report_labels()$refusal), 5L, label = "labels with five refusals by judgement")
  expect_identical(acc_m4a_rule(acc_m4a_classify(acc_m4a_small_runs(), acc_m4a_classes()))$reason, "too_few_events",
                   label = "the small runs are too small for the decomposition")
})

test_that("K-M4a-6: with sections = list(f) the report holds exactly one more section, \"10. Non-evaluable responses\"", {
  doc <- acc_m4a_report("one")
  none <- acc_m4q_report("none")
  expect_false(acc_m4a_is_error(doc), label = sprintf("msa_report() with sections = list(f) renders (%s)",
                                                      if (acc_m4a_is_error(doc)) conditionMessage(doc) else "ok"))
  if (!acc_m4a_is_error(doc) && acc_m4q_report_ok(none, "none")) {
    h2 <- acc_m4a_h2(doc)
    expect_identical(h2, c(acc_m4a_h2(none), "10. Non-evaluable responses"), label = "level-2 headers with sections = list(f)")
    for (k in 1:8) {
      expect_identical(acc_m4q_text(acc_m4q_section(doc, k)), acc_m4q_text(acc_m4q_section(none, k)),
                       label = sprintf("text of section %d with sections = list(f) against the report without sections", k))
    }
  }
})

test_that("K-M4a-6: every number of section 10 equals the value in f in the formats of §M4a Nr. 6.4", {
  doc <- acc_m4a_report("one")
  f1 <- acc_m4a_report_f("f1")
  p <- character()
  if (acc_m4a_is_error(doc) || acc_m4a_is_error(f1)) {
    p <- "the report with sections = list(f) does not render"
  } else {
    nodes <- acc_m4q_section(doc, 10)
    p <- if (is.null(nodes) || !length(nodes)) "no section 10" else acc_m4a_section_findings(doc, nodes, f1, 0.9, "section 10")
  }
  acc_m4a_expect_none(p, "K-M4a-6 section 10")
})

test_that("K-M4a-6: two results give sections 10 and 11 in the order of the list (§M4a Nr. 6.2)", {
  doc <- acc_m4a_report("two")
  none <- acc_m4q_report("none")
  p <- character()
  if (acc_m4a_is_error(doc)) {
    p <- paste("msa_report() with sections = list(f2, f1) ends with an error:", conditionMessage(doc))
  } else if (acc_m4q_report_ok(none, "none")) {
    h2 <- acc_m4a_h2(doc)
    want <- c(acc_m4a_h2(none), "10. Non-evaluable responses", "11. Non-evaluable responses")
    if (!identical(h2, want)) p <- c(p, sprintf("level-2 headers are [%s]", paste(h2, collapse = " | ")))
    s10 <- acc_m4q_section(doc, 10)
    s11 <- acc_m4q_section(doc, 11)
    p <- c(p, if (length(s10)) acc_m4a_section_findings(doc, s10, acc_m4a_report_f("f2"), 0.95, "section 10 of two") else "no section 10",
           if (length(s11)) acc_m4a_section_findings(doc, s11, acc_m4a_report_f("f1"), 0.9, "section 11 of two") else "no section 11")
  }
  acc_m4a_expect_none(p, "K-M4a-6 two sections")
})

test_that("K-M4a-6: an element of sections without a report section is a named error giving its position (§M4a Nr. 6.1)", {
  f1 <- acc_m4a_report_f("f1")
  grr <- acc_m3d_numeric_study()$grr
  out <- tempfile("acc-m4a-invalid-", fileext = ".html")
  on.exit(unlink(out), add = TRUE)
  p <- character()
  if (acc_m4a_is_error(f1)) {
    p <- paste("msa_failures() on the runs of the report ends with an error:", conditionMessage(f1))
  } else {
    cases <- list(list(list(f1, list(a = 1)), 2L, "a list as second element"),
                  list(list(grr), 1L, "a grr object as first element"),
                  list(list(f1, f1, "text"), 3L, "a text as third element"))
    for (k in cases) {
      res <- acc_m3a_conditions(msa_report(grr, output_file = out, quiet = TRUE, sections = k[[1]]))
      p <- c(p, acc_m4a_error_findings(res, "sections", k[[2]], k[[3]], call_null = FALSE))
    }
  }
  acc_m4a_expect_none(p, "K-M4a-6 invalid sections")
})
