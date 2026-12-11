# Synthetic result tables test decisions independently of the full studies.
m1d_findings_helpers <- function() {
  skip_if_not_installed("jsonlite")
  skip_if_not_installed("digest")
  e <- new.env(parent = globalenv())
  sys.source(system.file("validation", "m1d", "findings.R", package = "llmsa", mustWork = TRUE), envir = e)
  e
}

test_that("recovery findings use both anchored bounds and keep component identities", {
  e <- m1d_findings_helpers(); anchors <- e$m1d_resources()
  rule <- anchors[["ANK-TOL"]]$value$bias_report
  step <- rule$rel_bias
  results <- data.frame(scenario = "synthetic", estimand = c("item", "prompt", "model", "item:model", "Residual", "icc_items"),
    measure = "rel_bias", value = c(step, -2 * step, 2 * step, 2 * step, 1, 1),
    mcse = c(0, 0, 3 * step, 0, 0, 0), stringsAsFactors = FALSE)
  found <- e$m1d_findings("ordinal_recovery", results, anchors)
  expect_identical(found$estimand, c("prompt", "item:model"))
  expect_identical(found$direction, c("underestimation", "overestimation"))
  expect_equal(found$value, c(-2 * step, 2 * step))
  adjusted <- results; adjusted$value[3L] <- rule$mcse_multiple * adjusted$mcse[3L]
  expect_false("model" %in% e$m1d_findings("binary_recovery", adjusted, anchors)$estimand)
  adjusted$value[3L] <- 2 * adjusted$value[3L]
  expect_true("model" %in% e$m1d_findings("binary_recovery", adjusted, anchors)$estimand)
  bad <- results; bad$mcse[1L] <- -step
  expect_error(e$m1d_findings("ordinal_recovery", bad, anchors), "Invalid M1d findings")
  expect_error(e$m1d_findings("ordinal_recovery", rbind(results, results[1L, ]), anchors), "Invalid M1d findings")
})

test_that("zero MCSE cannot hide coverage findings and equality is below the report trigger", {
  e <- m1d_findings_helpers(); anchors <- e$m1d_resources()
  # A synthetic nominal level makes the equality boundary exactly representable.
  nominal <- 1 / 2; multiple <- anchors[["ANK-TOL"]]$value$mc_factor$report
  results <- data.frame(scenario = paste0("synthetic-", 1:4), estimand = "ndc", measure = "coverage",
    value = c(1, 0, nominal, nominal + multiple / 16), mcse = c(0, 0, 0, 1 / 16))
  found <- e$m1d_findings("boot_coverage", results, anchors, nominal = nominal)
  expect_identical(found$scenario, c("synthetic-1", "synthetic-2"))
  expect_identical(found$direction, c("overcoverage", "undercoverage"))
  expect_error(e$m1d_findings("boot_coverage", results, anchors, nominal = NA_real_), "Invalid nominal")
  expect_error(e$m1d_findings("unknown", results, anchors), "Unknown M1d study")
})

test_that("two-level bias is always reported without inventing a resolved direction", {
  e <- m1d_findings_helpers(); anchors <- e$m1d_resources()
  multiple <- anchors[["ANK-TOL"]]$value$mc_factor$report
  results <- data.frame(scenario = paste0("synthetic-", 1:3), estimand = "model", measure = "bias",
    value = c(0, 2 * multiple, -2 * multiple), mcse = 1)
  found <- e$m1d_findings("two_level", results, anchors)
  expect_equal(nrow(found), 3L)
  expect_identical(found$direction, c("no direction resolved at the report threshold", "overestimation", "underestimation"))
  results$estimand[1L] <- "item"
  expect_error(e$m1d_findings("two_level", results, anchors), "Missing two-level")
})

test_that("sensitivity MCSE follows the independent finite-sample calculation", {
  e <- m1d_findings_helpers()
  tol <- numeric_tolerance("arithmetic", "abs_tol")
  # Hand calculation: sum of squared deviations of 1,2,3,4 is 5, df is 3.
  got <- e$m1d_performance(c(1, 2, 3, 4, NA_real_, Inf), truth = 2)
  expect_identical(got$n, 4L)
  expect_equal(got$bias, 1 / 2, tolerance = tol)
  expect_equal(got$bias_mcse, sqrt(5 / 12), tolerance = tol)
  expect_equal(got$rel_bias, 1 / 4, tolerance = tol)
  expect_equal(got$rel_bias_mcse, sqrt(5 / 48), tolerance = tol)
  expect_equal(got$empse, sqrt(5 / 3), tolerance = tol)
  expect_equal(got$empse_mcse, sqrt(5 / 18), tolerance = tol)
  scaled <- e$m1d_performance(7 * 1:4, truth = 14)
  expect_equal(scaled$rel_bias, got$rel_bias, tolerance = tol)
  expect_equal(scaled$rel_bias_mcse, got$rel_bias_mcse, tolerance = tol)
  expect_equal(scaled$empse, 7 * got$empse, tolerance = tol)
  expect_true(is.na(e$m1d_performance(3, 2)$bias_mcse))
  expect_identical(e$m1d_performance(numeric(), 2)$status, "fewer than two finite estimates")
  expect_error(e$m1d_performance(1:3, 0), "nonzero truth")
})

test_that("convergence sensitivity uses its own rows and retains finite singular fits", {
  e <- m1d_findings_helpers()
  tol <- numeric_tolerance("arithmetic", "abs_tol")
  path <- tempfile(fileext = ".csv")
  on.exit(unlink(path), add = TRUE)
  d <- data.frame(scenario = "synthetic", rep = 1:5, estimand = "item", estimate = c(1, 2, 3, 4, Inf),
    true = 2, converged = c(TRUE, FALSE, TRUE, TRUE, NA), singular = c(TRUE, FALSE, TRUE, FALSE, NA))
  other <- d; other$estimand <- "prompt"; other$estimate <- 2 * other$estimate; other$true <- 4
  d <- rbind(d, other)
  utils::write.csv(d, path, row.names = FALSE)
  result <- e$m1d_convergence_sensitivity(path)
  expect_true(result$available)
  item <- result$tables[result$tables$estimand == "item", ]
  expect_identical(item$n, c(4L, 3L))
  expect_equal(item$bias, c(1 / 2, 2 / 3), tolerance = tol)
  expect_equal(item$empse, c(sqrt(5 / 3), sqrt(7 / 3)), tolerance = tol)
  expect_equal(item$bias_mcse, c(sqrt(5 / 12), sqrt(7 / 9)), tolerance = tol)
  expect_equal(result$diagnostics$n, 5)
  expect_equal(result$diagnostics$nonconverged, 1)
  expect_equal(result$diagnostics$convergence_unknown, 1)
  expect_equal(result$diagnostics$singular_share, 2 / 5, tolerance = tol)
  expect_equal(result$diagnostics$singular_mcse, sqrt(6 / 125), tolerance = tol)
  utils::write.csv(d[nrow(d):1, ], path, row.names = FALSE)
  expect_equal(e$m1d_convergence_sensitivity(path)$tables, result$tables, tolerance = tol)
  utils::write.csv(rbind(d, d[1L, ]), path, row.names = FALSE)
  expect_error(e$m1d_convergence_sensitivity(path), "Invalid ordinal")
  unlink(path)
  missing <- e$m1d_convergence_sensitivity(path)
  expect_false(missing$available)
  expect_match(missing$reason, "replicates.csv is missing", fixed = TRUE)
})

test_that("installed anchors retain provenance and display keeps small MCSE values", {
  e <- m1d_findings_helpers()
  resources <- system.file("validation", "m1d", package = "llmsa", mustWork = TRUE)
  work <- tempfile("synthetic-m1d-resources-"); dir.create(work)
  on.exit(unlink(work, recursive = TRUE), add = TRUE)
  stopifnot(all(file.copy(file.path(resources, c("SOURCES.json", "anchors")), work, recursive = TRUE)))
  expect_setequal(names(e$m1d_resources(work)), e$m1d_resource_ids)
  path <- file.path(work, "anchors", "ANK-47.json")
  cat("\n", file = path, append = TRUE)
  expect_error(e$m1d_resources(work), "SHA-256/provenance mismatch", fixed = TRUE)
  unlink(path)
  expect_error(e$m1d_resources(work), "directory differs")
  tiny <- data.frame(value = c(1 / 10^8, -2 / 10^9), mcse = c(3 / 10^10, 0))
  shown <- e$m1d_display(tiny)
  expect_equal(as.numeric(shown$value), tiny$value)
  expect_equal(as.numeric(shown$mcse), tiny$mcse)
  # Numeric leaves are independent of prose, including lower-bound quantities.
  a <- list(value = list(n = 7L, variants_in_alpha = 5L, ignored = "prose",
    group = list(alpha = 1 / 2, min_pct = 60)))
  table <- e$m1d_literature_table(a)
  expect_equal(table$value, c(7, 5, 1 / 2, 60))
  expect_identical(table$unit, c("count", "count", "dimensionless alpha", "percent, minimum rule"))
})

m1d_convergence_helpers <- function() {
  e <- new.env(parent = globalenv())
  sys.source(system.file("validation", "m1d", "findings.R", package = "llmsa", mustWork = TRUE), envir = e)
  e
}

# Small synthetic replicates include zero, one and several finite selections,
# unknown flags, singular fits, whole-number results and values below 1e-4.
m1d_convergence_fixture <- function(directory) {
  d <- data.frame(scenario = rep(c("z", "A", "a"), each = 3L), rep = rep(1:3, 3L),
    estimand = "item", estimate = c(1e-8, 2e-8, 4e-8, NA, 1, Inf, 2, 3, 4),
    true = rep(c(1e-8, 2, 2), each = 3L),
    converged = c(TRUE, FALSE, NA, TRUE, FALSE, TRUE, TRUE, TRUE, FALSE),
    singular = c(TRUE, FALSE, NA, TRUE, FALSE, TRUE, FALSE, TRUE, FALSE))
  path <- file.path(directory, "ordinal_recovery_replicates.csv")
  utils::write.csv(d, path, row.names = FALSE)
  path
}

m1d_sorted_tables <- function(result) {
  out <- result[c("tables", "diagnostics")]
  out$tables <- out$tables[order(out$tables$scenario, out$tables$estimand, out$tables$selection, method = "radix"), ]
  out$diagnostics <- out$diagnostics[order(out$diagnostics$scenario, method = "radix"), ]
  lapply(out, function(d) { rownames(d) <- NULL; d })
}

test_that("convergence files reproduce numeric cells and bytes independently of display and collation options", {
  skip_in_cran_like_check()
  skip_if_not_installed("digest")
  e <- m1d_convergence_helpers()
  work <- tempfile("synthetic-convergence-"); dir.create(work)
  on.exit(unlink(work, recursive = TRUE), add = TRUE)
  path <- m1d_convergence_fixture(work)
  hash <- digest::digest(file = path, algo = "sha256", serialize = FALSE)
  expected <- m1d_sorted_tables(e$m1d_convergence_sensitivity(path))
  dirs <- file.path(work, c("first", "second"))
  for (d in dirs) dir.create(d)
  old <- options(scipen = 100L, OutDec = ",", digits = 3)
  on.exit(options(old), add = TRUE)
  locale <- Sys.getlocale("LC_COLLATE")
  on.exit(Sys.setlocale("LC_COLLATE", locale), add = TRUE)
  first <- withVisible(e$m1d_write_convergence_sensitivity(path, dirs[1]))
  expect_false(first$visible)
  expect_identical(getOption("scipen"), 100L)
  options(scipen = -5L, OutDec = ".", digits = 7)
  Sys.setlocale("LC_COLLATE", "C")
  second <- e$m1d_write_convergence_sensitivity(path, dirs[2])
  expect_identical(getOption("scipen"), -5L)
  bytes <- function(p) readBin(p, "raw", file.info(p)$size)
  for (part in names(first$value)) {
    expect_identical(bytes(first$value[[part]]), bytes(second[[part]]))
    d <- utils::read.csv(first$value[[part]], check.names = FALSE)
    expect_identical(names(d), c(names(expected[[part]]), "replicates_sha256"))
    expect_identical(unique(d$replicates_sha256), hash)
  }
  text <- paste(readLines(first$value[["tables"]]), collapse = "\n")
  expect_match(text, ",NA,", fixed = TRUE)
  expect_false(grepl('"NA"', text, fixed = TRUE))
  expect_match(text, ",[0-9.e+-]+,NA,")
  read <- e$m1d_convergence_sensitivity(file.path(dirs[1], "absent.csv"))
  expect_identical(read$source, "results")
  # On Windows dirname() returns forward slashes; compare names and normalized paths (as in BL-149).
  expect_identical(names(read$source_files), names(first$value))
  expect_identical(unname(normalizePath(read$source_files, winslash = "/")),
                   unname(normalizePath(first$value, winslash = "/")))
  expect_identical(read$replicates_sha256, hash)
  for (part in names(expected)) {
    expect_identical(names(read[[part]]), names(expected[[part]]))
    expect_identical(lapply(read[[part]], class), lapply(expected[[part]], class))
    expect_equal(read[[part]], expected[[part]], tolerance = numeric_tolerance("arithmetic", "abs_tol"))
  }
  expect_identical(read$diagnostics$scenario, c("A", "a", "z"))
  expect_identical(digest::digest(file = path, algo = "sha256", serialize = FALSE), hash)
})

test_that("convergence reading prioritizes existing replicates and falls back only to a complete local pair", {
  skip_if_not_installed("digest")
  e <- m1d_convergence_helpers()
  work <- tempfile("synthetic-convergence-"); dir.create(work)
  on.exit(unlink(work, recursive = TRUE), add = TRUE)
  path <- m1d_convergence_fixture(work)
  files <- e$m1d_write_convergence_sensitivity(path, work)
  original <- e$m1d_convergence_sensitivity(path)
  expect_identical(original$source, "replicates")
  expect_identical(original$source_files, path)
  d <- utils::read.csv(path)
  d$estimate <- d$estimate * 2
  utils::write.csv(d, path, row.names = FALSE)
  changed <- e$m1d_convergence_sensitivity(path)
  expect_identical(changed$source, "replicates")
  expect_false(identical(changed$tables, original$tables))
  utils::write.csv(d[, setdiff(names(d), "estimate")], path, row.names = FALSE)
  expect_error(e$m1d_convergence_sensitivity(path), "Invalid ordinal convergence-sensitivity replicates", fixed = TRUE)
  unlink(path)
  fallback <- e$m1d_convergence_sensitivity(path)
  expect_identical(fallback$source, "results")
  expect_equal(m1d_sorted_tables(fallback), m1d_sorted_tables(original), tolerance = numeric_tolerance("arithmetic", "abs_tol"))
  for (part in c("diagnostics", "tables")) {
    bytes <- readBin(files[[part]], "raw", file.info(files[[part]])$size)
    unlink(files[[part]])
    missing <- e$m1d_convergence_sensitivity(path)
    expect_false(missing$available)
    expect_true(startsWith(missing$reason, "not available: ordinal_recovery_replicates.csv is missing"))
    expect_match(missing$reason, basename(files[[part]]), fixed = TRUE)
    expect_match(missing$reason, "repository", fixed = TRUE)
    expect_match(missing$reason, "Zenodo", fixed = TRUE)
    expect_match(missing$reason, "10.5281/zenodo.24143758", fixed = TRUE)
    writeBin(bytes, files[[part]])
  }
})

test_that("convergence result errors name malformed schemas, duplicate keys, bad numbers and mismatched provenance", {
  skip_if_not_installed("digest")
  e <- m1d_convergence_helpers()
  work <- tempfile("synthetic-convergence-"); dir.create(work)
  on.exit(unlink(work, recursive = TRUE), add = TRUE)
  path <- m1d_convergence_fixture(work)
  files <- e$m1d_write_convergence_sensitivity(path, work)
  missing_path <- file.path(work, "no-replicates.csv")
  for (part in names(files)) {
    d <- utils::read.csv(files[[part]], check.names = FALSE)
    variants <- list(d[, setdiff(names(d), "n")], rbind(d, d[1L, ]))
    bad <- d; bad$n[1] <- "not a count"; variants <- c(variants, list(bad))
    bad <- d; bad$scenario[1] <- NA_character_; variants <- c(variants, list(bad))
    for (bad in variants) {
      utils::write.csv(bad, files[[part]], row.names = FALSE)
      expect_error(e$m1d_convergence_sensitivity(missing_path), basename(files[[part]]), fixed = TRUE)
    }
    utils::write.csv(d, files[[part]], row.names = FALSE)
  }
  d <- utils::read.csv(files[["diagnostics"]], check.names = FALSE)
  # A digest of another synthetic input makes a well-formed but wrong pairing.
  d$replicates_sha256 <- digest::digest("different synthetic source", algo = "sha256", serialize = FALSE)
  utils::write.csv(d, files[["diagnostics"]], row.names = FALSE)
  error <- tryCatch(e$m1d_convergence_sensitivity(missing_path), error = identity)
  expect_s3_class(error, "error")
  for (file in files) expect_match(conditionMessage(error), basename(file), fixed = TRUE)
  expect_match(conditionMessage(error), "replicates_sha256", fixed = TRUE)
  expect_null(conditionCall(error))
  unlink(files[["tables"]])
  dir.create(files[["tables"]])
  expect_error(e$m1d_convergence_sensitivity(missing_path), "Cannot read ordinal convergence-sensitivity results", fixed = TRUE)
})

test_that("convergence writer requires its source and output directory and restores options on error", {
  skip_if_not_installed("digest")
  e <- m1d_convergence_helpers()
  work <- tempfile("synthetic-convergence-"); dir.create(work)
  on.exit(unlink(work, recursive = TRUE), add = TRUE)
  path <- m1d_convergence_fixture(work)
  expect_error(e$m1d_write_convergence_sensitivity(file.path(work, "missing.csv"), work), "replicate file is missing")
  expect_error(e$m1d_write_convergence_sensitivity(path, file.path(work, "missing-dir")), "output directory does not exist")
  old <- options(scipen = 99L)
  on.exit(options(old), add = TRUE)
  dir.create(file.path(work, "ordinal_recovery_convergence.csv"))
  expect_error(suppressWarnings(e$m1d_write_convergence_sensitivity(path, work)))
  expect_identical(getOption("scipen"), 99L)
  e$requireNamespace <- function(...) FALSE
  expect_error(e$m1d_write_convergence_sensitivity(path, work), "requires package `digest`", fixed = TRUE)
})

test_that("packaged convergence files reproduce from the recorded full-run source when available", {
  skip_if_not_installed("digest")
  path <- system.file("validation", "sim", "ordinal_recovery_replicates.csv", package = "llmsa")
  if (!nzchar(path)) skip("Full-run replicates are not included in the installed package (ADR-064 Nr. 13).")
  e <- m1d_convergence_helpers()
  work <- tempfile("convergence-reproduction-"); dir.create(work)
  on.exit(unlink(work, recursive = TRUE), add = TRUE)
  files <- e$m1d_write_convergence_sensitivity(path, work)
  for (file in files) {
    committed <- system.file("validation", "sim", basename(file), package = "llmsa", mustWork = TRUE)
    expect_identical(readBin(file, "raw", file.info(file)$size), readBin(committed, "raw", file.info(committed)$size))
  }
})
