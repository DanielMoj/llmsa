# K-M4q-5 (docs/05-ausbau-stufe1-2.md, §M4q Nr. 5): the report of msa_report()
# holds the sentence on the reading of R_4s exactly when R_4s is among the rules
# of the control chart passed, for both readings; the wording of both sentences
# is that of the template of done/M4p (ANK-36), and without a control chart
# section 7 stays as after M4p (only the sentence for a missing result). The
# reports are the test parameters of acc_m4q_report_cases (setup-m4q.R).

test_that("K-M4q-5: the sentence on the R_4s reading appears exactly when R_4s is among the rules, for both readings", {
  readings <- c("range", "westgard")
  sentences <- vapply(readings, acc_m4q_r4s_sentence, "")
  charts <- Filter(function(cs) !is.null(cs$chart), acc_m4q_report_cases)
  expect_setequal(vapply(charts, function(cs) cs$chart$r4s, ""), readings)
  expect_setequal(vapply(charts, function(cs) "R_4s" %in% cs$chart$rules, NA), c(TRUE, FALSE))
  for (key in names(charts)) {
    spec <- charts[[key]]$chart
    doc <- acc_m4q_report(key)
    if (!acc_m4q_report_ok(doc, key)) next
    sec <- acc_m4q_section_or_fail(doc, 7L, key)
    if (is.null(sec)) next
    text <- acc_m4q_text(sec)
    has_rule <- "R_4s" %in% spec$rules
    own <- acc_m4q_norm(sentences[[spec$r4s]])
    other <- acc_m4q_norm(sentences[[setdiff(readings, spec$r4s)]])
    expect_identical(acc_m4q_count(text, own), as.integer(has_rule),
                     label = sprintf("report %s (reading %s, rules %s): occurrences of the sentence on R_4s", key, spec$r4s,
                                     if (length(spec$rules)) paste(spec$rules, collapse = ", ") else "none"))
    expect_identical(acc_m4q_count(text, other), 0L,
                     label = sprintf("report %s: occurrences of the sentence of the other reading", key))
    rule_tables <- Filter(function(t) identical(acc_m4q_html_table(t)$header[1], "Rule"), acc_m4q_find(sec, "table"))
    expect_length(rule_tables, 1L)
    if (length(rule_tables) == 1L) {
      shown <- vapply(acc_m4q_html_table(rule_tables[[1]])$rows, function(r) r[1], "")
      expect_identical("R_4s" %in% shown, has_rule, label = sprintf("report %s: R_4s in the column Rule", key))
    }
  }
})

test_that("K-M4q-5: without a control chart, section 7 holds only the sentence for a missing result, as after M4p", {
  key <- "none"
  doc <- acc_m4q_report(key)
  if (!acc_m4q_report_ok(doc, key)) return(invisible())
  sec <- acc_m4q_section_or_fail(doc, 7L, key)
  if (is.null(sec)) return(invisible())
  sentence <- acc_m4q_na_sentence()
  expect_identical(vapply(sec, xml2::xml_name, ""), "p", label = "elements of section 7 without a control chart")
  expect_length(acc_m4q_emphasis_paragraphs(sec, sentence), 1L)
  text <- acc_m4q_text(sec)
  for (reading in c("range", "westgard")) {
    expect_identical(acc_m4q_count(text, acc_m4q_norm(acc_m4q_r4s_sentence(reading))), 0L,
                     label = sprintf("section 7 without a control chart: sentence of the reading %s", reading))
  }
})
