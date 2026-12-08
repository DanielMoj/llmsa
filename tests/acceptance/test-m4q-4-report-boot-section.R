# K-M4q-4 (docs/05-ausbau-stufe1-2.md, §M4q Nr. 4): in the HTML report of
# msa_report(), section 3 without a result of msa_boot() shows the sentence
# "Not assessed in this validation." in italics as running text, as the other
# sections do, and in no code or output block; with a result it shows the
# bootstrap table with its caption. The sentence, the caption and the rounding
# come from the template of done/M4p (ANK-36) and ANK-93; the reports are the
# test parameters of acc_m4q_report_cases (setup-m4q.R).

test_that("K-M4q-4: without a bootstrap result, section 3 shows the sentence in italics as running text and in no code or output block", {
  sentence <- acc_m4q_na_sentence()
  no_boot <- names(Filter(function(cs) !cs$boot, acc_m4q_report_cases))
  for (key in no_boot) {
    doc <- acc_m4q_report(key)
    if (!acc_m4q_report_ok(doc, key)) next
    sec <- acc_m4q_section_or_fail(doc, 3L, key)
    if (is.null(sec)) next
    paragraphs <- acc_m4q_emphasis_paragraphs(sec, sentence)
    expect_length(paragraphs, 1L)
    blocks <- acc_m4q_find(sec, "*[self::pre or self::code]")
    in_block <- vapply(blocks, function(b) grepl(sentence, acc_m4q_norm(xml2::xml_text(b)), fixed = TRUE), NA)
    expect_identical(sum(in_block), 0L, label = sprintf("report %s: code or output blocks in section 3 holding the sentence", key))
    text <- acc_m4q_text(sec)
    expect_identical(acc_m4q_count(text, sentence), 1L, label = sprintf("report %s: occurrences of the sentence in section 3", key))
    expect_false(grepl(acc_m4q_na_text(), text, fixed = TRUE),
                 label = sprintf("report %s: section 3 shows the Markdown source of the sentence", key))
    sec4 <- acc_m4q_section(doc, 4L)
    reference <- if (is.null(sec4)) list() else acc_m4q_emphasis_paragraphs(sec4, sentence)
    expect_length(reference, 1L)
    if (length(paragraphs) == 1L && length(reference) == 1L) {
      expect_identical(acc_m4q_markup(paragraphs[[1]]), acc_m4q_markup(reference[[1]]),
                       label = sprintf("report %s: markup of the sentence in section 3 as in section 4", key))
    }
  }
})

test_that("K-M4q-4: with a bootstrap result, section 3 shows the bootstrap table with its caption as after M4p", {
  key <- "boot_range"
  doc <- acc_m4q_report(key)
  if (!acc_m4q_report_ok(doc, key)) return(invisible())
  sec <- acc_m4q_section_or_fail(doc, 3L, key)
  if (is.null(sec)) return(invisible())
  boot <- acc_m3d_boot()
  caption <- acc_m4q_norm(acc_m4q_boot_caption(boot))
  tables <- Filter(function(t) identical(acc_m4q_caption(t), caption), acc_m4q_find(sec, "table"))
  expect_length(tables, 1L)
  expect_false(grepl(acc_m4q_na_sentence(), acc_m4q_text(sec), fixed = TRUE),
               label = "section 3 with a bootstrap result shows the sentence for a missing result")
  blocks <- acc_m4q_find(sec, "*[self::pre or self::code]")
  in_block <- vapply(blocks, function(b) grepl(caption, acc_m4q_norm(xml2::xml_text(b)), fixed = TRUE), NA)
  expect_identical(sum(in_block), 0L, label = "code or output blocks in section 3 holding the caption")
  if (length(tables) != 1L) return(invisible())
  tab <- acc_m4q_html_table(tables[[1]])
  b <- as.data.frame(boot)
  expect_identical(tab$header, names(b), label = "columns of the bootstrap table")
  digits <- c(estimate = acc_m3d_digits("boot_estimate"), lower = acc_m3d_digits("boot_lower"),
              upper = acc_m3d_digits("boot_upper"))
  first <- vapply(tab$rows, function(r) r[1], "")
  for (i in seq_len(nrow(b))) {
    row <- tab$rows[first == as.character(b$statistic[i])]
    expect_length(row, 1L)
    if (length(row) != 1L) next
    for (col in names(digits)) {
      acc_m3d_expect_rounded(row[[1]][match(col, tab$header)], b[[col]][i], digits[[col]],
                             sprintf("bootstrap table, %s, %s", b$statistic[i], col))
    }
  }
})
