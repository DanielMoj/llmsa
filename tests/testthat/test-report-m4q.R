# HTML presentation contracts; numerical bootstrap checks live in the existing
# bootstrap tests. These reports exercise the actual renderer and template.
report_m4q_section <- function(html, number) {
  heading <- regexpr(sprintf("<h2[^>]*>%d\\.", number), html, perl = TRUE)
  stopifnot(heading[[1L]] > 0L)
  section <- substring(html, heading[[1L]] + attr(heading, "match.length"))
  next_heading <- regexpr("<h2", section, fixed = TRUE)[[1L]]
  if (next_heading > 0L) section <- substr(section, 1L, next_heading - 1L)
  section
}

test_that("HTML reports show bootstrap paragraphs and tables and explain only selected R4s rules", {
  skip_in_cran_like_check()
  for (package in c("rmarkdown", "knitr", "digest", "jsonlite")) skip_if_not_installed(package)
  skip_if_not(rmarkdown::pandoc_available(), "pandoc not available")
  fit <- msa_fit(ic50_demo, type = "numeric")
  grr <- msa_grr(fit)
  boot <- msa_boot(fit, nsim = 7L, seed = 20261209L)
  runs <- ic50_demo
  runs$meta <- '{"model_snapshot":"synthetic-snapshot","provider":"SyntheticHost"}'
  runs$meta[1L] <- NA_character_
  sentences <- c(range = "R_4s uses the range of two consecutive standardized values.",
    westgard = paste0("R_4s uses the Westgard reading: one of two consecutive standardized values ",
                      "is above 2 and the other below -2."))
  cases <- list(list(chart = NULL, boot = NULL))
  for (reading in names(sentences)) {
    for (rules in list(c("1_3s", "R_4s"), "1_3s", character())) {
      cases[[length(cases) + 1L]] <- list(
        chart = msa_control_chart(c(0, 2.5, -2.5, 0), center = 0, sd = 1, r4s = reading, rules = rules),
        boot = if ("R_4s" %in% rules) boot else NULL)
    }
  }
  count <- function(text, phrase) {
    hit <- gregexpr(phrase, text, fixed = TRUE)[[1L]]
    if (hit[[1L]] < 0L) 0L else length(hit)
  }
  for (cs in cases) {
    out <- tempfile(fileext = ".html")
    on.exit(unlink(out), add = TRUE)
    msa_report(grr, runs = runs, boot = cs$boot, control_chart = cs$chart, output_file = out)
    html <- gsub("[[:space:]]+", " ", paste(readLines(out, warn = FALSE, encoding = "UTF-8"), collapse = " "))
    precision <- report_m4q_section(html, 3L)
    if (is.null(cs$boot)) {
      expect_match(precision, "<p><em>Not assessed in this validation.</em></p>", fixed = TRUE)
      expect_identical(count(precision, "Not assessed in this validation."), 1L)
      expect_false(grepl("*Not assessed in this validation.*", precision, fixed = TRUE))
      blocks <- regmatches(precision, gregexpr("<pre\\b.*?</pre>|<code\\b.*?</code>", precision, perl = TRUE))[[1L]]
      expect_false(any(grepl("Not assessed in this validation.", blocks, fixed = TRUE)))
    } else {
      caption <- sprintf("Parametric bootstrap, %d replicates, %.0f %% percentile intervals.",
                          nrow(attr(boot, "boot")), 100 * attr(boot, "level"))
      expect_match(precision, paste0("<caption>", caption, "</caption>"), fixed = TRUE)
      expect_false(grepl("Not assessed in this validation.", precision, fixed = TRUE))
      for (column in names(as.data.frame(boot))) expect_match(precision, paste0(">", column, "</th>"), fixed = TRUE)
    }
    control <- report_m4q_section(html, 7L)
    for (reading in names(sentences)) {
      expected <- !is.null(cs$chart) && "R_4s" %in% attr(cs$chart, "rules") &&
        identical(attr(cs$chart, "r4s"), reading)
      expect_identical(count(control, sentences[[reading]]), as.integer(expected))
    }
    if (is.null(cs$chart)) expect_match(control, "<p><em>Not assessed in this validation.</em></p>", fixed = TRUE)
    expect_match(html, "denotes calls without a value and can appear alongside observed values", fixed = TRUE)
    expect_match(html, "SyntheticHost", fixed = TRUE)
    # BL-165: inspect the actual metadata row and cells, not the explanatory prose.
    trace <- report_m4q_section(html, 9L)
    elements <- function(text, tag) {
      regmatches(text, gregexpr(paste0("<", tag, "\\b[^>]*>.*?</", tag, ">"), text, perl = TRUE))[[1L]]
    }
    cell_text <- function(text, tag) trimws(gsub("<[^>]+>", "", elements(text, tag)))
    tables <- elements(trace, "table")
    tables <- Filter(function(tab) identical(cell_text(tab, "th"),
      c("Model ID", "Model", "Provider", "Quantization")), tables)
    expect_length(tables, 1L)
    rows <- lapply(elements(tables[[1L]], "tr"), cell_text, tag = "td")
    rows <- Filter(function(row) length(row) == 4L && identical(row[1L], runs$model_id[1L]), rows)
    expect_length(rows, 1L)
    expect_setequal(trimws(strsplit(rows[[1L]][2L], ";", fixed = TRUE)[[1L]]),
                    c("not reported", "synthetic-snapshot"))
    expect_setequal(trimws(strsplit(rows[[1L]][3L], ";", fixed = TRUE)[[1L]]),
                    c("not reported", "SyntheticHost"))
  }
})
