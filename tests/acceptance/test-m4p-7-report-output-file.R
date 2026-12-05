# K-M4p-7: msa_report() has the default output_file = NULL (ANK-02, changed in
# ACCEPTANCE M4p after ADR-061 Nr. 7). Without output_file the rendered file
# lies under tempdir(), the returned path exists, no file appears in the working
# directory, and the call gives exactly one warning that names the argument
# output_file and the location (ACC-10). With output_file the file appears at
# the given place without warning. A call that fails the input check ends with
# its error and without warning (docs/05 §M4p Nr. 7.4); vignettes/llmsa.Rmd
# passes output_file = tempfile(fileext = ".html") (Nr. 7.3).

# Runs `expr` in a new empty working directory below tempdir(); returns the
# result of acc_m1b_catch(), the directory and its listing after the call. The
# old working directory is restored.
acc_m4p_7_norm <- function(path) gsub("\\", "/", normalizePath(path, winslash = "/", mustWork = FALSE), fixed = TRUE)

acc_m4p_7_in_dir <- function(expr) {
  wd <- tempfile("acc-m4p-wd-")
  dir.create(wd)
  old <- setwd(wd)
  on.exit(setwd(old), add = TRUE)
  res <- acc_m1b_catch(expr)
  list(res = res, wd = acc_m4p_7_norm(wd), listing = acc_m4p_listing(wd))
}

# Location named in a message: the path or its directory (as returned or
# normalised), tempdir(), or the words "tempdir" or "temporary directory".
acc_m4p_7_names_location <- function(msg, path) {
  msg <- gsub("\\", "/", msg, fixed = TRUE)
  places <- unique(c(gsub("\\", "/", c(path, dirname(path), tempdir()), fixed = TRUE),
                     acc_m4p_7_norm(path), acc_m4p_7_norm(dirname(path)), acc_m4p_7_norm(tempdir())))
  any(vapply(places, function(p) acc_m4p_contains(msg, p), NA)) ||
    grepl("tempdir|temporary director", msg, ignore.case = TRUE)
}

test_that("K-M4p-7: msa_report() has the default output_file = NULL, as the API snapshot (ankerRef: ANK-02)", {
  snapshot <- acc_api_snapshot()$functions$msa_report
  entry <- Filter(function(a) identical(a$name, "output_file"), snapshot)
  expect_identical(length(entry), 1L)
  expect_identical(entry[[1]]$default, "NULL")
  sig <- Filter(function(a) identical(a$name, "output_file"), acc_signature(msa_report))
  expect_identical(length(sig), 1L)
  expect_identical(sig[[1]]$default, entry[[1]]$default)
})

test_that("K-M4p-7: without output_file the report lies under tempdir(), the returned path exists, the working directory stays empty and exactly one warning names output_file and the location", {
  run <- acc_m4p_7_in_dir(msa_report(acc_m4p_grr()))
  res <- run$res
  expect_false(acc_m4p_is_error(res$value),
               label = sprintf("msa_report() without output_file returns (%s)",
                               if (acc_m4p_is_error(res$value)) conditionMessage(res$value) else "ok"))
  expect_identical(run$listing, character(), label = "files created in the working directory")
  if (!acc_m4p_is_error(res$value)) {
    path <- res$value
    found <- is.character(path) && length(path) == 1L && !is.na(path) && file.exists(path)
    expect_true(found, label = "the returned path exists")
    if (found) {
      inside <- startsWith(acc_m4p_7_norm(path), paste0(acc_m4p_7_norm(tempdir()), "/"))
      expect_true(inside, label = sprintf("returned path %s lies under tempdir() %s", path, tempdir()))
      expect_false(startsWith(acc_m4p_7_norm(path), paste0(run$wd, "/")), label = "returned path outside the working directory")
    }
    expect_identical(length(res$warnings), 1L,
                     label = sprintf("number of warnings (%s)", paste(res$warnings, collapse = " | ")))
    if (length(res$warnings) == 1L && found) {
      expect_true(acc_m4p_contains(res$warnings, "output_file"), label = sprintf("the warning names output_file (%s)", res$warnings))
      expect_true(acc_m4p_7_names_location(res$warnings, path),
                  label = sprintf("the warning names the location (%s)", res$warnings))
    }
    if (found) unlink(path)
  }
  unlink(run$wd, recursive = TRUE)
})

test_that("K-M4p-7: with output_file the report appears at the given place, absolute or relative, without warning", {
  dir <- tempfile("acc-m4p-out-")
  dir.create(dir)
  given <- file.path(dir, "given-report.md")
  run <- acc_m4p_7_in_dir(msa_report(acc_m4p_grr(), output_file = given, output_format = "md_document"))
  expect_false(acc_m4p_is_error(run$res$value), label = "absolute output_file: msa_report() returns")
  expect_true(file.exists(given), label = "absolute output_file: the file exists at the given place")
  if (!acc_m4p_is_error(run$res$value)) {
    expect_identical(acc_m4p_7_norm(run$res$value), acc_m4p_7_norm(given), label = "absolute output_file: returned path")
  }
  expect_identical(run$res$warnings, character(), label = "absolute output_file: warnings")
  expect_identical(run$listing, character(), label = "absolute output_file: files created in the working directory")
  run <- acc_m4p_7_in_dir(msa_report(acc_m4p_grr(), output_file = "given-relative.md", output_format = "md_document"))
  expect_false(acc_m4p_is_error(run$res$value), label = "relative output_file: msa_report() returns")
  expect_true("given-relative.md" %in% run$listing, label = "relative output_file: the file in the working directory")
  if (!acc_m4p_is_error(run$res$value)) {
    expect_identical(acc_m4p_7_norm(run$res$value), acc_m4p_7_norm(file.path(run$wd, "given-relative.md")),
                     label = "relative output_file: returned path")
  }
  expect_identical(run$res$warnings, character(), label = "relative output_file: warnings")
  unlink(c(dir, run$wd), recursive = TRUE)
})

test_that("K-M4p-7: a call without output_file that fails the input check ends with its error and without warning (Nr. 7.4)", {
  grr <- acc_m4p_grr()
  chart <- msa_control_chart(acc_m4p_chart_x)
  attr(chart, "r4s") <- "bogus"
  calls <- list(
    "grr not from msa_grr()" = function() msa_report("x"),
    "control_chart not from msa_control_chart()" = function() msa_report(grr, control_chart = "x"),
    "control_chart with an invalid R_4s reading" = function() msa_report(grr, control_chart = chart),
    "assessment without criteria and sections" = function() msa_report(grr, assessment = list(verdict = "ok")),
    "risk outside its choices" = function() msa_report(grr, risk = "extreme"))
  for (what in names(calls)) {
    run <- acc_m4p_7_in_dir(calls[[what]]())
    expect_true(acc_m4p_is_error(run$res$value), label = sprintf("%s: an error", what))
    expect_identical(run$res$warnings, character(), label = sprintf("%s: warnings", what))
    expect_identical(run$listing, character(), label = sprintf("%s: files created in the working directory", what))
    unlink(run$wd, recursive = TRUE)
  }
})

test_that("K-M4p-7: vignettes/llmsa.Rmd passes output_file = tempfile(fileext = \".html\") to msa_report() (Nr. 7.3)", {
  calls <- acc_m4p_vignette_report_calls()
  expect_true(length(calls) >= 1L, label = "calls of msa_report() in the R chunks of vignettes/llmsa.Rmd")
  for (cl in calls) {
    expect_identical(cl$output_file, quote(tempfile(fileext = ".html")),
                     label = sprintf("output_file of %s", paste(deparse(cl, width.cutoff = 500L), collapse = " ")))
  }
})
