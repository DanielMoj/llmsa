# K-M4r-5 (docs/05-ausbau-stufe1-2.md, §M4r Nr. 5): in the HTML report of
# msa_report(), section 2 without runs shows the sentence "Not assessed in
# this validation." in italics as running text, as the other sections do, and
# in no code or output block; with runs it shows the table of planned and
# valid responses with its caption. The sentence, the caption and the
# sentences of the chunk counts-note come from the template of done/M4q
# (ANK-37). The reports without runs are those of setup-m4q.R
# (acc_m4q_report(), Nr. 5.3); the report with runs uses the study of K-M3d-4
# (acc_m3d_numeric_study()). The test neither builds the package nor renders
# a vignette (Nr. 5.3).

acc_m4r_5_no_runs <- c("none", "westgard_r4s")

test_that("K-M4r-5: the sentence and the caption of the tests are those of the criterion and of §M4r Nr. 5.1", {
  spec <- readLines(file.path(acc_repo_root(), "docs", "05-ausbau-stufe1-2.md"), warn = FALSE, encoding = "UTF-8")
  line <- grep("**K-M4r-5:**", spec, fixed = TRUE, value = TRUE)
  expect_length(line, 1L)
  expect_true(grepl(paste0("„", acc_m4r_na_sentence(), "“"), line, fixed = TRUE),
              label = "test construction: docs/05 K-M4r-5 quotes the sentence of the template of done/M4q")
  caption <- acc_m4r_counts_m4q(acc_m3d_numeric_study()$runs)$caption
  expect_true(any(grepl(paste0("(„", caption, "“)"), spec, fixed = TRUE)),
              label = "test construction: docs/05 §M4r Nr. 5.1 quotes the caption of the template of done/M4q")
})

test_that("K-M4r-5: without runs, section 2 shows the sentence in italics as running text, as section 4 does, and in no code or output block", {
  sentence <- acc_m4r_na_sentence()
  for (key in acc_m4r_5_no_runs) {
    doc <- acc_m4q_report(key)
    if (!acc_m4q_report_ok(doc, key)) next
    sec <- acc_m4q_section_or_fail(doc, 2L, key)
    if (is.null(sec)) next
    paragraphs <- acc_m4q_emphasis_paragraphs(sec, sentence)
    expect_length(paragraphs, 1L)
    blocks <- acc_m4q_find(sec, "*[self::pre or self::code]")
    in_block <- vapply(blocks, function(b) grepl(sentence, acc_m4q_norm(xml2::xml_text(b)), fixed = TRUE), NA)
    expect_identical(sum(in_block), 0L, label = sprintf("report %s: code or output blocks in section 2 holding the sentence", key))
    text <- acc_m4q_text(sec)
    expect_identical(acc_m4q_count(text, sentence), 1L, label = sprintf("report %s: occurrences of the sentence in section 2", key))
    expect_false(grepl(acc_m4r_na_text(), text, fixed = TRUE),
                 label = sprintf("report %s: section 2 shows the Markdown source of the sentence", key))
    sec4 <- acc_m4q_section(doc, 4L)
    reference <- if (is.null(sec4)) list() else acc_m4q_emphasis_paragraphs(sec4, sentence)
    expect_length(reference, 1L)
    if (length(paragraphs) == 1L && length(reference) == 1L) {
      expect_identical(acc_m4q_markup(paragraphs[[1]]), acc_m4q_markup(reference[[1]]),
                       label = sprintf("report %s: markup of the sentence in section 2 as in section 4", key))
    }
  }
})

test_that("K-M4r-5: with runs, section 2 shows the table of planned and valid responses with its caption and the sentences of counts-note as after M4q", {
  doc <- acc_m4r_report_runs()
  if (!acc_m4q_report_ok(doc, "with runs")) return(invisible())
  sec <- acc_m4q_section_or_fail(doc, 2L, "with runs")
  if (is.null(sec)) return(invisible())
  m4q <- acc_m4r_counts_m4q(acc_m3d_numeric_study()$runs)
  caption <- acc_m4q_norm(m4q$caption)
  tables <- Filter(function(t) identical(acc_m4q_caption(t), caption), acc_m4q_find(sec, "table"))
  expect_length(tables, 1L)
  blocks <- acc_m4q_find(sec, "*[self::pre or self::code]")
  in_block <- vapply(blocks, function(b) grepl(caption, acc_m4q_norm(xml2::xml_text(b)), fixed = TRUE), NA)
  expect_identical(sum(in_block), 0L, label = "code or output blocks in section 2 holding the caption")
  text <- acc_m4q_text(sec)
  expect_false(grepl(acc_m4r_na_sentence(), text, fixed = TRUE),
               label = "section 2 with runs shows the sentence for a missing result")
  expect_true(length(m4q$note) > 0L, label = "test construction: counts-note of done/M4q prints its sentences")
  for (s in m4q$note) expect_true(grepl(s, text, fixed = TRUE), label = sprintf("section 2 shows the sentences of counts-note: %s", s))
  if (length(tables) != 1L) return(invisible())
  tab <- acc_m4q_html_table(tables[[1]])
  cnt <- as.data.frame(m4q$table)
  expect_identical(tab$header, names(cnt), label = "columns of the table in section 2")
  want <- lapply(seq_len(nrow(cnt)), function(i) acc_m4q_norm(vapply(cnt[i, , drop = FALSE], function(v) format(v), "")))
  expect_identical(sort(vapply(tab$rows, paste, "", collapse = "|")), sort(vapply(want, paste, "", collapse = "|")),
                   label = "rows of the table in section 2")
})
