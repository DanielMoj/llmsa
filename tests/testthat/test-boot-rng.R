rng_test_state <- function() {
  if (exists(".Random.seed", globalenv(), inherits = FALSE)) get(".Random.seed", globalenv()) else NULL
}

rng_test_stream <- function(expr, present = TRUE, kind = "Mersenne-Twister") {
  old_kind <- RNGkind()
  old_seed <- rng_test_state()
  on.exit({
    do.call(RNGkind, as.list(old_kind))
    if (is.null(old_seed)) {
      if (exists(".Random.seed", globalenv(), inherits = FALSE)) rm(".Random.seed", envir = globalenv())
    } else assign(".Random.seed", old_seed, globalenv())
  }, add = TRUE)
  RNGkind(kind, "Inversion", "Rejection")
  # The kinds as R reports them right after setting: RNGkind() returns one
  # element per kind argument, and R can add an argument (binom.kind did).
  kind_as_set <- RNGkind()
  # Synthetic caller stream: seed 4501 followed by three draws.
  if (present) {
    set.seed(4501)
    stats::runif(3)
  } else if (exists(".Random.seed", globalenv(), inherits = FALSE)) rm(".Random.seed", envir = globalenv())
  before <- rng_test_state()
  value <- tryCatch(expr, error = identity)
  list(value = value, before = before, after = rng_test_state(), kind = RNGkind(), kind_as_set = kind_as_set)
}

test_that("explicit bootstrap seeds preserve present and absent caller streams for both fit types", {
  skip_in_cran_like_check()
  fits <- list(numeric = suppressMessages(msa_fit(numeric_test_runs())),
               binary = suppressMessages(msa_fit(latent_test_runs("binary"), type = "binary", interactions = FALSE)))
  for (fit in fits) {
    for (kind in c("Mersenne-Twister", "L'Ecuyer-CMRG")) {
      a <- rng_test_stream(msa_boot(fit, nsim = 3, seed = 101), kind = kind)
      b <- rng_test_stream(msa_boot(fit, nsim = 3, seed = 101), present = FALSE, kind = kind)
      expect_s3_class(a$value, "msa_boot")
      expect_identical(a$after, a$before)
      expect_null(b$after)
      expect_identical(b$value, a$value)
      expect_identical(a$kind_as_set[1:3], c(kind, "Inversion", "Rejection"))
      expect_identical(a$kind, a$kind_as_set)
      expect_identical(b$kind, a$kind)
    }
  }
})

test_that("bootstrap errors restore seeded streams and leave unseeded draws observable", {
  fit <- suppressMessages(msa_fit(numeric_test_runs()))
  local_mocked_bindings(bootMer = function(x, FUN, nsim, seed, ...) {
    if (!is.null(seed)) set.seed(seed)
    stats::runif(1)
    stop("Synthetic bootstrap failure after drawing.", call. = FALSE)
  }, .package = "lme4")
  for (present in c(TRUE, FALSE)) {
    for (seed in list(101, NULL)) {
      got <- rng_test_stream(msa_boot(fit, nsim = 3, seed = seed), present = present)
      expect_s3_class(got$value, "error")
      expect_identical(conditionMessage(got$value), "Synthetic bootstrap failure after drawing.")
      expect_null(conditionCall(got$value))
      if (is.null(seed)) expect_false(identical(got$after, got$before)) else expect_identical(got$after, got$before)
    }
  }
})

test_that("seeded numeric bootstrap retains direct bootMer statistics and percentile intervals", {
  skip_in_cran_like_check()
  constants <- numeric_anchor("ANK-16")$ndc
  tolerance <- numeric_tolerance("engine_boot", "tol")
  fit <- suppressMessages(msa_fit(numeric_test_runs()))
  # Independent calculation from lme4 components, without product GRR helpers.
  reference <- function(model) {
    components <- as.data.frame(lme4::VarCorr(model))
    item <- components$vcov[components$grp == "item"]
    residual <- stats::sigma(model)^2
    repro <- sum(components$vcov[!components$grp %in% c("item", "Residual")])
    gauge <- residual + repro
    total <- gauge + item
    c(grr_pct_study_var = 100 * sqrt(gauge / total), grr_pct_contribution = 100 * gauge / total,
      repeatability_pct_study_var = 100 * sqrt(residual / total),
      reproducibility_pct_study_var = 100 * sqrt(repro / total),
      ndc = max(constants$minimum, floor(constants$constant * sqrt(item / gauge))), icc_items = item / total)
  }
  direct <- rng_test_stream(lme4::bootMer(fit$model, reference, nsim = 3, seed = 101, type = "parametric"))$value
  got <- rng_test_stream(msa_boot(fit, nsim = 3, seed = 101))$value
  expect_s3_class(got, "msa_boot")
  expect_identical(colnames(attr(got, "boot")), names(direct$t0))
  for (j in seq_along(direct$t0)) {
    actual <- c(got$estimate[j], attr(got, "boot")[, j])
    expected <- c(direct$t0[j], direct$t[, j])
    if (names(direct$t0)[j] == "ndc") {
      expect_identical(unname(actual), unname(expected))
    } else expect_true(all(abs(actual - expected) <= tolerance * abs(expected)))
    limits <- stats::quantile(direct$t[, j], c(0.025, 0.975), names = FALSE)
    expect_true(all(abs(c(got$lower[j], got$upper[j]) - limits) <= tolerance * abs(limits)))
  }
  implicit <- rng_test_stream(msa_boot(fit, nsim = 3))
  expect_s3_class(implicit$value, "msa_boot")
  expect_false(identical(implicit$after, implicit$before))
  expect_null(attr(implicit$value, "seed"))
})

test_that("design restores random state and its absence on success and after rendering errors", {
  call <- function(fun, seed) fun(c(a = "x", b = "y"), c(p = "{text}", q = "{item_id}"),
                                  c(m1 = "one", m2 = "two"), reps = 2, blocks = 2, seed = seed)
  for (present in c(TRUE, FALSE)) {
    got <- rng_test_stream(call(msa_design, 77), present = present)
    expect_s3_class(got$value, "msa_design")
    expect_identical(got$after, got$before)
    failing <- msa_design
    environment(failing) <- new.env(parent = environment(msa_design))
    at_render <- NULL
    environment(failing)$render_prompt <- function(...) {
      at_render <<- rng_test_state()
      stop("Synthetic render failure after randomization.", call. = FALSE)
    }
    for (seed in list(77, NULL)) {
      got <- rng_test_stream(call(failing, seed), present = present)
      expect_s3_class(got$value, "error")
      expect_identical(conditionMessage(got$value), "Synthetic render failure after randomization.")
      expect_false(identical(at_render, got$before))
      if (is.null(seed)) expect_identical(got$after, at_render) else expect_identical(got$after, got$before)
    }
  }
})
