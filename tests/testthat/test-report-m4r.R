# Rendered HTML contracts for K-M4r-5; no package build or vignette render here.
m4r_report_section <- function(html, number) {
  start <- regexpr(sprintf("<h2[^>]*>%d\\.", number), html, perl = TRUE)
  stopifnot(start[[1L]] > 0L)
  section <- substring(html, start[[1L]] + attr(start, "match.length"))
  end <- regexpr("<h2", section, fixed = TRUE)[[1L]]
  if (end > 0L) section <- substr(section, 1L, end - 1L)
  section
}

m4r_report_elements <- function(html, tag) {
  regmatches(html, gregexpr(paste0("<", tag, "\\b[^>]*>.*?</", tag, ">"), html, perl = TRUE))[[1L]]
}

test_that("section two renders one italic missing-result paragraph or the complete counts table", {
  skip_in_cran_like_check()
  for (package in c("rmarkdown", "knitr", "digest", "jsonlite")) skip_if_not_installed(package)
  skip_if_not(rmarkdown::pandoc_available(), "pandoc not available")
  grr <- msa_grr(msa_fit(ic50_demo, type = "numeric"))
  sentence <- "Not assessed in this validation."
  # Own-output markup contract, checked on actual HTML within section boundaries.
  paragraph <- paste0("<p><em>", sentence, "</em></p>")
  for (chart in list(NULL, msa_control_chart(c(0, 2.5, -2.5, 0), center = 0, sd = 1,
                                            r4s = "westgard", rules = "R_4s"))) {
    path <- tempfile(fileext = ".html")
    on.exit(unlink(path), add = TRUE)
    msa_report(grr, control_chart = chart, output_file = path)
    html <- gsub("[[:space:]]+", " ", paste(readLines(path, warn = FALSE, encoding = "UTF-8"), collapse = " "))
    sec <- m4r_report_section(html, 2L)
    expect_match(sec, paragraph, fixed = TRUE)
    expect_length(gregexpr(sentence, sec, fixed = TRUE)[[1L]], 1L)
    blocks <- c(m4r_report_elements(sec, "pre"), m4r_report_elements(sec, "code"))
    expect_false(any(grepl(sentence, blocks, fixed = TRUE)))
    expect_false(grepl(paste0("*", sentence, "*"), sec, fixed = TRUE))
    expect_match(m4r_report_section(html, 4L), paragraph, fixed = TRUE)
  }
  runs <- ic50_demo
  runs$value[1L] <- NA_real_
  path <- tempfile(fileext = ".html")
  on.exit(unlink(path), add = TRUE)
  msa_report(grr, runs = runs, output_file = path)
  html <- gsub("[[:space:]]+", " ", paste(readLines(path, warn = FALSE, encoding = "UTF-8"), collapse = " "))
  sec <- m4r_report_section(html, 2L)
  counts <- msa_counts(runs)
  caption <- "Planned and valid responses per prompt variant and model."
  tables <- m4r_report_elements(sec, "table")
  tables <- tables[grepl(paste0("<caption>", caption, "</caption>"), tables, fixed = TRUE)]
  expect_length(tables, 1L)
  cells <- function(html, tag) trimws(gsub("<[^>]+>", "", m4r_report_elements(html, tag)))
  expect_identical(cells(tables[[1L]], "th"), names(counts))
  rows <- m4r_report_elements(tables[[1L]], "tr")
  rows <- rows[grepl("<td", rows, fixed = TRUE)]
  got <- lapply(rows, cells, tag = "td")
  want <- lapply(seq_len(nrow(counts)), function(i) trimws(vapply(counts[i, , drop = FALSE], format, "")))
  expect_identical(lapply(got, unname), lapply(want, unname))
  expect_false(grepl(sentence, sec, fixed = TRUE))
  blocks <- c(m4r_report_elements(sec, "pre"), m4r_report_elements(sec, "code"))
  expect_false(any(grepl(caption, blocks, fixed = TRUE)))
  note <- sprintf("Backend errors: %d. Unparseable responses: %d. Cells with fewer than two valid replicates: %d.",
    if ("error" %in% names(runs)) sum(!is.na(runs$error)) else 0L,
    sum(is.na(runs$value)), attr(counts, "cells_under_two"))
  expect_match(sec, note, fixed = TRUE)
})
