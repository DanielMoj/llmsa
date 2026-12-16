test_that("report sections are validated before creating output or issuing target warnings", {
  skip_in_cran_like_check()
  result <- msa_failures(failures_test_runs())
  grr <- structure(list(), class = "msa_grr")
  directory <- tempfile("invalid-section-")
  target <- file.path(directory, "report.html")
  cases <- list(list(list(result, "text"), 2L), list(list(grr), 1L), list(result, 1L), list("text", 1L),
                list(list(structure(0.5, class = "percent")), 1L),
                list(list(structure("literal", class = "text")), 1L))
  for (case in cases) {
    failures_test_error(msa_report(grr, output_file = target, sections = case[[1L]]), "sections", case[[2L]])
    expect_false(dir.exists(directory))
    failures_test_error(msa_report(grr, sections = case[[1L]]), "sections", case[[2L]])
  }
  expect_identical(msa_report_sections(NULL), list())
  expect_identical(msa_report_sections(list()), list())
  subclass <- result
  class(subclass) <- c("unrecognised_subclass", class(result))
  expect_identical(msa_report_sections(list(subclass)), msa_report_sections(list(result)))
  failures_test_error(msa_report(grr, sections = list(structure(list(), class = "msa_failures"))), "sections", 1L)
})

test_that("section dispatch accepts only namespace formatters and preserves list order", {
  first <- msa_failures(failures_test_runs(1L))
  second <- msa_failures(failures_test_runs(2L))
  got <- msa_report_sections(list(second, first, second))
  expect_identical(lapply(got, function(s) s$blocks[[1L]]$data$planned), list("2", "1", "2"))
  name <- "msa_report_section_external_test"
  existed <- exists(name, envir = globalenv(), inherits = FALSE)
  old <- if (existed) get(name, envir = globalenv()) else NULL
  on.exit(if (existed) assign(name, old, envir = globalenv()) else rm(list = name, envir = globalenv()), add = TRUE)
  assign(name, function(x) stop("External formatter must not run"), envir = globalenv())
  failures_test_error(msa_report_sections(list(structure(list(), class = "external_test"))), "sections", 1L)
})

test_that("new section titles cannot collide with existing report sections", {
  skip_in_cran_like_check()
  result <- msa_failures(failures_test_runs())
  title <- NULL
  local_mocked_bindings(msa_report_section_msa_failures = function(x) list(title = title, blocks = list()))
  for (candidate in list(NULL, character(), NA_character_, "", c("one", "two"), 2,
                         "Precision of failures", "agreement", "Bias summary", "Robustness", "Conclusion",
                         "A Westgard result", "A control chart", "A system suitability result")) {
    title <- candidate
    failures_test_error(msa_report_sections(list(result)), "sections", 1L)
  }
})

test_that("section numbers use decimal points and ordinary integer notation", {
  old <- options(OutDec = ",", scipen = -9)
  on.exit(options(old), add = TRUE)
  expect_identical(msa_report_section_count(c(0L, 1L, 100000L, NA_integer_)), c("0", "1", "100000", "NA"))
  expect_identical(msa_report_section_percent(c(0, 0.125, 1, NA_real_)), c("0.0 %", "12.5 %", "100.0 %", "NA"))
  expect_identical(msa_report_section_count(integer()), character())
  expect_identical(msa_report_section_percent(numeric()), character())
  expect_identical(msa_report_section_text(c("a|b", NA, "normal")), c("a&#124;b", "NA", "normal"))
  empty <- msa_report_sections(list(msa_failures(failures_test_runs(0L))))
  expect_identical(nrow(empty[[1L]]$blocks[[1L]]$data), 0L)
  expect_identical(nrow(empty[[1L]]$blocks[[2L]]$data), 0L)
  expect_identical(getOption("OutDec"), ",")
})

test_that("HTML sections preserve their order and numbers with large counts and nondefault formatting", {
  skip_in_cran_like_check()
  for (package in c("rmarkdown", "knitr")) skip_if_not_installed(package)
  skip_if_not(rmarkdown::pandoc_available(), "pandoc not available")
  grr <- msa_grr(msa_fit(ic50_demo, type = "numeric"))
  runs <- failures_test_runs(100000L)
  runs$model_id <- "model|one"
  result <- msa_failures(runs, conf_level = 0.9)
  small <- failures_test_runs(4L)
  small$value <- c(NA, "valid", NA, NA)
  small$response <- c("I cannot help with that.", "valid", "", "unreadable")
  small$error <- c(NA, NA, NA, "HTTP 500")
  small$model_id <- "literal &#124; [model] *raw* <tag> \\|"
  labelled <- msa_failures(small, labels = data.frame(run_id = small$run_id, refusal = c(TRUE, FALSE, FALSE, FALSE), prob = 1))
  old <- options(OutDec = ",")
  on.exit(options(old), add = TRUE)
  docs <- list()
  for (mode in c("null", "empty", "two")) {
    path <- tempfile(fileext = ".html")
    on.exit(unlink(path), add = TRUE)
    sections <- switch(mode, null = NULL, empty = list(), two = list(result, labelled))
    msa_report(grr, output_file = path, sections = sections)
    docs[[mode]] <- paste(readLines(path, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
    expect_identical(getOption("OutDec"), ",")
  }
  headers <- function(doc) {
    headings <- regmatches(doc, gregexpr("<h2[^>]*>.*?</h2>", doc, perl = TRUE))[[1L]]
    gsub("<[^>]*>", "", headings)
  }
  expect_identical(length(headers(docs$null)), 9L)
  expect_identical(headers(docs$empty), headers(docs$null))
  expect_identical(headers(docs$two), c(headers(docs$null), "10. Non-evaluable responses", "11. Non-evaluable responses"))
  section <- function(number) {
    start <- regexpr(sprintf("<h2[^>]*>%d\\.", number), docs$two, perl = TRUE)[[1L]]
    expect_gt(start, 0L)
    if (start < 0L) return("")
    fragment <- substring(docs$two, start)
    following <- regexpr("<h2", substring(fragment, 2L), fixed = TRUE)[[1L]]
    if (following > 0L) fragment <- substr(fragment, 1L, following)
    input <- tempfile(fileext = ".html")
    output <- tempfile(fileext = ".txt")
    on.exit(unlink(c(input, output)), add = TRUE)
    writeLines(fragment, input, useBytes = TRUE)
    rmarkdown::pandoc_convert(input, from = "html", to = "plain", output = output, options = "--wrap=none")
    trimws(gsub("[[:space:]]+", " ", paste(readLines(output, warn = FALSE, encoding = "UTF-8"), collapse = " ")))
  }
  text <- section(10L)
  expect_match(text, "100000", fixed = TRUE)
  expect_false(grepl("1e[+]05|100,000|100.000", text))
  expect_match(text, "90.0 %", fixed = TRUE)
  expect_match(text, "model|one", fixed = TRUE)
  expect_match(text, "not validated", fixed = TRUE)
  expect_match(text, "not requested", fixed = TRUE)
  text <- section(11L)
  expect_match(text, small$model_id[1L], fixed = TRUE)
  # Own-output contract: the words of the sentence on refusal detection; its values follow from the four labels.
  expect_match(text, "weighted precision 100.0 %", fixed = TRUE)
  expect_match(text, "weighted recall 100.0 %", fixed = TRUE)
  expect_match(text, "4 labelled responses", fixed = TRUE)
  expect_match(text, "backend_error", fixed = TRUE)
})

test_that("a formatter outside the package never supplies a report section", {
  # Specification of msa_failures(), rule 6.1: an element whose class has no report section in the package is an
  # error that names `sections` and the position. This formatter returns a valid section, so nothing but the
  # place where it is defined can reject it.
  name <- "msa_report_section_outside_test"
  existed <- exists(name, envir = globalenv(), inherits = FALSE)
  old <- if (existed) get(name, envir = globalenv()) else NULL
  on.exit(if (existed) assign(name, old, envir = globalenv()) else rm(list = name, envir = globalenv()), add = TRUE)
  assign(name, function(x) list(title = "Outside", blocks = list()), envir = globalenv())
  sections <- list(msa_failures(failures_test_runs(1L)), structure(list(), class = "outside_test"))
  failures_test_error(msa_report_sections(sections), "sections", 2L)
})

test_that("a backtick in an identifier reaches the report as a character reference", {
  # Identifiers come from the data: a table shows them literally and never reads them as markup.
  # Own-output contract: the reference has the decimal form.
  runs <- failures_test_runs(1L)
  runs$model_id <- "model`one"
  calls <- msa_report_sections(list(msa_failures(runs)))[[1L]]$blocks[[1L]]$data
  expect_identical(calls$model_id, sprintf("model&#%d;one", utf8ToInt("`")))
})

test_that("the sentence on the decomposition gives its state and the reason", {
  # Specification of msa_failures(), rule 6.4: the section ends with a sentence on the state of the
  # decomposition. Rules 5.1 to 5.3 name the states and the reasons; every number is a field of the result.
  # Own-output contract: the punctuation around the state and the reason.
  eligible <- failures_test_binary(failures_test_min_events())
  separated <- eligible
  separated$value <- ifelse(separated$model_id == "m1", "valid", NA_character_)
  local_mocked_bindings(msa_fit = function(...) structure(list(synthetic = TRUE), class = "msa_fit"))
  results <- list("not requested" = msa_failures(eligible),
                  "not estimated (too_few_events)" = msa_failures(failures_test_runs(), decompose = TRUE),
                  "not estimated (separation)" = msa_failures(separated, decompose = TRUE),
                  "estimated" = msa_failures(eligible, decompose = TRUE))
  sections <- msa_report_sections(unname(results))
  for (i in seq_along(results)) {
    text <- utils::tail(sections[[i]]$blocks, 1L)[[1L]]$text
    expect_match(text, paste0(": ", names(results)[i], "."), fixed = TRUE)
    numbers <- as.integer(regmatches(text, gregexpr("[0-9]+", text))[[1L]])
    expect_setequal(numbers, unlist(results[[i]]$decomposition[c("n_events", "n_nonevents", "min_events")]))
  }
})
