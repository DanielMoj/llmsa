report_output_capture <- function(expr) {
  warnings <- messages <- character()
  warning_conditions <- list()
  value <- tryCatch(withCallingHandlers(expr,
    warning = function(w) {
      warnings <<- c(warnings, conditionMessage(w))
      warning_conditions[[length(warning_conditions) + 1L]] <<- w
      invokeRestart("muffleWarning")
    },
    message = function(m) { messages <<- c(messages, conditionMessage(m)); invokeRestart("muffleMessage") }),
    error = identity)
  list(value = value, warnings = warnings, messages = messages, warning_conditions = warning_conditions)
}

report_output_wd <- function() {
  directory <- tempfile("report-output-test-")
  dir.create(directory)
  directory
}

test_that("automatic report targets are unique temporary files with the format's extension", {
  skip_in_cran_like_check()
  for (package in c("rmarkdown", "knitr")) skip_if_not_installed(package)
  skip_if_not(rmarkdown::pandoc_available(), "pandoc not available")
  grr <- msa_grr(msa_fit(ic50_demo, type = "numeric"))
  wd <- report_output_wd()
  old <- setwd(wd)
  on.exit({ setwd(old); unlink(wd, recursive = TRUE) }, add = TRUE)
  old_options <- options(OutDec = ",")
  on.exit(options(old_options), add = TRUE)
  paths <- character()
  for (mode in c("omitted", "null-html", "null-md")) {
    args <- list(grr = grr)
    if (mode != "omitted") args["output_file"] <- list(NULL)
    if (mode == "null-md") args$output_format <- "md_document"
    got <- report_output_capture(withVisible(do.call(msa_report, args)))
    expect_type(got$value, "list")
    expect_false(inherits(got$value, "error"))
    if (inherits(got$value, "error")) next
    path <- got$value$value
    expect_false(got$value$visible)
    expect_true(file.exists(path))
    expect_identical(tools::file_ext(path), if (mode == "null-md") "md" else "html")
    expect_true(startsWith(normalizePath(path, winslash = "/"), paste0(normalizePath(tempdir(), winslash = "/"), "/")))
    expect_false(startsWith(normalizePath(path, winslash = "/"), paste0(normalizePath(wd, winslash = "/"), "/")))
    expect_identical(list.files(wd, all.files = TRUE, no.. = TRUE), character())
    expect_identical(getOption("OutDec"), ",")
    expect_identical(length(got$warnings), if (mode == "omitted") 1L else 0L)
    expect_identical(got$messages, character())
    if (mode == "omitted") {
      expect_null(conditionCall(got$warning_conditions[[1L]]))
      # Own-output contract: the stable start of the transition warning.
      expect_true(startsWith(got$warnings, "No `output_file` supplied; writing the report to the temporary directory '"))
      expect_match(got$warnings, "output_file", fixed = TRUE)
      expect_match(got$warnings, dirname(path), fixed = TRUE)
      expect_match(got$warnings, "0.3.x", fixed = TRUE)
    }
    expect_true(any(grepl("Context of use and model risk", readLines(path, warn = FALSE), fixed = TRUE)))
    paths <- c(paths, path)
  }
  expect_identical(length(unique(paths)), 3L)
  unlink(dirname(paths), recursive = TRUE)
})

test_that("explicit absolute and relative report targets have no transition warning", {
  skip_in_cran_like_check()
  for (package in c("rmarkdown", "knitr")) skip_if_not_installed(package)
  skip_if_not(rmarkdown::pandoc_available(), "pandoc not available")
  grr <- msa_grr(msa_fit(ic50_demo, type = "numeric"))
  wd <- report_output_wd()
  other <- report_output_wd()
  old <- setwd(wd)
  on.exit({ setwd(old); unlink(c(wd, other), recursive = TRUE) }, add = TRUE)
  for (path in c(file.path(other, "absolute.md"), "relative.md")) {
    got <- expect_no_condition(withVisible(msa_report(grr, output_file = path, output_format = "md_document")))
    expect_true(file.exists(path))
    expect_identical(normalizePath(got$value, winslash = "/"), normalizePath(path, winslash = "/"))
    expect_false(got$visible)
  }
  expect_identical(list.files(wd, all.files = TRUE, no.. = TRUE), "relative.md")
})

test_that("invalid report inputs fail before automatic target warnings or working files", {
  grr <- structure(list(), class = "msa_grr")
  chart <- msa_control_chart(1:12)
  attr(chart, "r4s") <- "bogus"
  invalid <- list(grr = list(grr = "bad"), chart = list(grr = grr, control_chart = "bad"),
                   reading = list(grr = grr, control_chart = chart),
                   assessment = list(grr = grr, assessment = list(verdict = "ok")),
                   risk = list(grr = grr, risk = "extreme"))
  wd <- report_output_wd()
  old <- setwd(wd)
  on.exit({ setwd(old); unlink(wd, recursive = TRUE) }, add = TRUE)
  for (args in invalid) {
    got <- report_output_capture(do.call(msa_report, args))
    expect_s3_class(got$value, "error")
    expect_identical(got$warnings, character())
    expect_identical(got$messages, character())
    expect_identical(list.files(wd, all.files = TRUE, no.. = TRUE), character())
  }
})
