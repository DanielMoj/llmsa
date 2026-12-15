test_that("fit and GRR failures are texts and do not prevent later parser fits", {
  skip_in_cran_like_check()
  runs <- failures_test_runs(2L)
  runs$response <- c("1", "2")
  parsers <- list(first = parse_identity, middle = parse_identity, last = parse_identity)
  for (stage in c("fit", "grr")) for (failed_at in c(1L, 2L)) {
    fits <- 0L
    grrs <- integer()
    local_mocked_bindings(
      msa_fit = function(runs, type, levels, ...) {
        fits <<- fits + 1L
        if (stage == "fit" && fits == failed_at) stop("synthetic fit failure", call. = FALSE)
        list(index = fits)
      },
      msa_grr = function(fit) {
        grrs <<- c(grrs, fit$index)
        if (stage == "grr" && fit$index == failed_at) stop("synthetic GRR failure", call. = FALSE)
        structure(list(index = fit$index), class = "msa_grr")
      }, .package = "llmsa")
    result <- msa_parse_sensitivity(runs, parsers, type = "numeric")
    expect_identical(fits, 3L)
    expect_identical(grrs, if (stage == "fit") setdiff(1:3, failed_at) else 1:3)
    expect_identical(names(result$grr), names(parsers))
    expect_identical(result$grr[[failed_at]], paste("synthetic", if (stage == "fit") "fit" else "GRR", "failure"))
    expect_s3_class(result$grr$last, "msa_grr")
    expect_identical(result$grr$last$index, 3L)
  }
})

test_that("every supported fit type receives the new run and dots while fit conditions pass through", {
  skip_in_cran_like_check()
  runs <- failures_test_runs(2L)
  runs$response <- c("a", "b")
  attr(runs, "note") <- "preserved for fits"
  for (type in c("numeric", "ordinal", "binary")) {
    seen <- list()
    local_mocked_bindings(
      msa_fit = function(runs, type, levels, ...) {
        seen[[length(seen) + 1L]] <<- list(runs = runs, type = type, levels = levels, dots = list(...))
        warning("synthetic fit warning", call. = FALSE)
        message("synthetic fit message")
        seen[[length(seen)]]
      },
      msa_grr = function(fit) structure(fit, class = "msa_grr"), .package = "llmsa")
    warn_parser <- function(x) { warning("synthetic parser warning"); toupper(x) }
    parsers <- list(upper = warn_parser, lower = parse_identity, same = warn_parser)
    got <- failures_test_conditions(msa_parse_sensitivity(runs, parsers, levels = c("A", "B"), type = type,
                                                           interactions = FALSE, link = "logit"))
    expect_length(seen, 3L)
    expect_identical(vapply(got$warnings, conditionMessage, ""), rep("synthetic fit warning", 3L))
    expect_identical(vapply(got$messages, conditionMessage, ""), rep("synthetic fit message\n", 3L))
    expect_identical(got$value$counts$n_warnings, c(2L, 0L, 2L))
    for (i in seq_along(seen)) {
      expected <- runs
      expected$value <- got$value$values[[5L + i]]
      expect_identical(seen[[i]], list(runs = expected, type = type, levels = c("A", "B"),
                                     dots = list(interactions = FALSE, link = "logit")))
      expect_identical(got$value$grr[[i]], structure(seen[[i]], class = "msa_grr"))
    }
    expect_identical(got$value$grr$upper, got$value$grr$same)
  }
})

test_that("numeric sensitivity agrees with direct fits in the same session", {
  skip_in_cran_like_check()
  skip_if_not_installed("jsonlite")
  # Synthetic study; the seed and parameters describe inputs, not stored fits.
  design <- msa_design(c(a = "a", b = "b", c = "c", d = "d"), c(p = "{text}", q = "rate {text}"),
                        c("m1", "m2"), reps = 2, order = "fixed")
  backend <- backend_mock(c(a = -1, b = 0, c = 1, d = 2), seed = 20261215L)
  parser <- parse_number(ambiguous = "na")
  runs <- msa_run(design, backend, parse = parser, verbose = FALSE)
  none <- function(x) NA_character_
  parsers <- list(first = parser, missing = none, last = parse_number(ambiguous = "na"))
  got <- failures_test_conditions(msa_parse_sensitivity(runs, parsers, type = "numeric", interactions = FALSE))$value
  for (p in names(parsers)) {
    direct_runs <- runs
    direct_runs$value <- got$values[[p]]
    direct <- failures_test_conditions(msa_grr(msa_fit(direct_runs, type = "numeric", levels = NULL, interactions = FALSE)))$value
    if (inherits(direct, "error")) direct <- conditionMessage(direct)
    expect_identical(got$grr[[p]], direct)
  }
  expect_s3_class(got$grr$first, "msa_grr")
  expect_type(got$grr$missing, "character")
  expect_identical(got$grr$last, got$grr$first)
})
