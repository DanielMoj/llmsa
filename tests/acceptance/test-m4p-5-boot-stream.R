# K-M4p-5: msa_boot() with `seed` leaves the caller's random stream unchanged:
# .Random.seed of the global environment is identical before and after the
# call, and if none existed before, none exists afterwards. The replicates in
# attribute `boot`, the point estimates and the interval limits are, for the
# same fit and seed, those of v0.2.0 (msa_boot() of the tag, ANK-35, compared
# with identical()) and those of a direct call of lme4::bootMer() with the
# mini-reference FUN of K-M1c-1 (K-M1c-1 still holds: relative tolerance
# ANK-TOL.engine_boot, ndc equal; ACC-9). Checked for a numeric and a binary fit
# (the designs of K-M1c-1, a few replicates as test parameter). Also checked:
# the stream is restored when the call ends with an error (docs/05 §M4p
# Nr. 5.1), seed = NULL moves the stream as in v0.2.0 (Nr. 5.2), and
# msa_design() restores its stream the same way (Nr. 5.3, BL-155).

acc_m4p_5_check_fit <- function(type, state) {
  r <- acc_m4p_boot_runs[[type]]
  fit <- acc_m1c_fit(r$design)
  v020 <- acc_m4p_v020()
  ref <- acc_m4p_reference_boot(type)
  label <- sprintf("%s fit, seed %d", type, r$seed)
  present <- acc_m4p_stream(state, msa_boot(fit, nsim = r$nsim, seed = r$seed))
  absent <- acc_m4p_stream(NULL, msa_boot(fit, nsim = r$nsim, seed = r$seed))
  old <- acc_m4p_stream(state, v020$msa_boot(fit, nsim = r$nsim, seed = r$seed))
  expect_false(acc_m4p_is_error(old$value), label = sprintf("%s: msa_boot() of v0.2.0", label))
  for (run in list(list(res = present, what = "stream present"), list(res = absent, what = "stream absent"))) {
    expect_false(acc_m4p_is_error(run$res$value),
                 label = sprintf("%s, %s: msa_boot() returns (%s)", label, run$what,
                                 if (acc_m4p_is_error(run$res$value)) conditionMessage(run$res$value) else "ok"))
  }
  expect_false(is.null(present$before), label = sprintf("%s: a stream before the call", label))
  expect_identical(present$after, present$before, label = sprintf("%s: .Random.seed after the call equals the one before", label))
  expect_null(absent$after, label = sprintf("%s: no .Random.seed after the call when none existed before", label))
  if (acc_m4p_is_error(present$value) || acc_m4p_is_error(old$value)) return(invisible())
  expect_identical(acc_m4p_boot_core(present$value), acc_m4p_boot_core(old$value),
                   label = sprintf("%s: replicates, point estimates and interval limits as in v0.2.0", label))
  if (!acc_m4p_is_error(absent$value)) {
    expect_identical(acc_m4p_boot_core(absent$value), acc_m4p_boot_core(present$value),
                     label = sprintf("%s: same result without a prior stream", label))
  }
  acc_m1c_expect_ndc_away_from_integers(ref, label)
  acc_m4p_expect_replicates(present$value, ref, label)
  acc_m1c_expect_quantiles(present$value, ref, 0.95, label)
}

test_that("K-M4p-5: msa_boot() with seed on a numeric fit leaves .Random.seed unchanged (also its absence) and returns the values of v0.2.0 and of lme4::bootMer() (ankerRef: ANK-35, ANK-TOL.engine_boot)", {
  acc_m4p_5_check_fit("numeric", 4501L)
})

test_that("K-M4p-5: msa_boot() with seed on a binary fit leaves .Random.seed unchanged (also its absence) and returns the values of v0.2.0 and of lme4::bootMer() (ankerRef: ANK-35, ANK-TOL.engine_boot)", {
  acc_m4p_5_check_fit("binary", 4502L)
})

test_that("K-M4p-5: the caller's stream is kept with another random number generator: .Random.seed unchanged, values as v0.2.0 (ankerRef: ANK-35)", {
  r <- acc_m4p_boot_runs$numeric
  fit <- acc_m1c_fit(r$design)
  kind <- c("L'Ecuyer-CMRG", "Inversion", "Rejection")
  v020 <- acc_m4p_v020()
  res <- acc_m4p_stream(4503L, msa_boot(fit, nsim = r$nsim, seed = r$seed), kind = kind)
  old <- acc_m4p_stream(4503L, v020$msa_boot(fit, nsim = r$nsim, seed = r$seed), kind = kind)
  expect_false(acc_m4p_is_error(res$value), label = "L'Ecuyer-CMRG: msa_boot() returns")
  expect_identical(res$after, res$before, label = "L'Ecuyer-CMRG: .Random.seed after the call equals the one before")
  expect_identical(res$kind, kind, label = "L'Ecuyer-CMRG: RNG kind after the call")
  if (!acc_m4p_is_error(res$value) && !acc_m4p_is_error(old$value)) {
    expect_identical(acc_m4p_boot_core(res$value), acc_m4p_boot_core(old$value), label = "L'Ecuyer-CMRG: values as in v0.2.0")
  }
})

test_that("K-M4p-5: when lme4::bootMer() fails, msa_boot() ends with an error and has restored the stream, or its absence (Nr. 5.1)", {
  r <- acc_m4p_boot_runs$numeric
  fit <- acc_m1c_fit(r$design)
  for (seed in list(r$seed, NULL)) {
    what <- if (is.null(seed)) "seed = NULL" else sprintf("seed = %d", seed)
    present <- acc_m4p_stream(4504L, acc_m4p_with_failing_bootmer(msa_boot(fit, nsim = r$nsim, seed = seed)))
    expect_true(acc_m4p_is_error(present$value), label = sprintf("%s, stream present: the call ends with an error", what))
    if (!is.null(seed)) {
      expect_identical(present$after, present$before, label = sprintf("%s: .Random.seed restored after the error", what))
      absent <- acc_m4p_stream(NULL, acc_m4p_with_failing_bootmer(msa_boot(fit, nsim = r$nsim, seed = seed)))
      expect_true(acc_m4p_is_error(absent$value), label = sprintf("%s, stream absent: the call ends with an error", what))
      expect_null(absent$after, label = sprintf("%s: no .Random.seed after the error when none existed before", what))
    }
  }
})

test_that("K-M4p-5: with seed = NULL msa_boot() moves the caller's stream as v0.2.0 does (Nr. 5.2; ankerRef: ANK-35)", {
  r <- acc_m4p_boot_runs$numeric
  fit <- acc_m1c_fit(r$design)
  v020 <- acc_m4p_v020()
  res <- acc_m4p_stream(4505L, msa_boot(fit, nsim = r$nsim))
  old <- acc_m4p_stream(4505L, v020$msa_boot(fit, nsim = r$nsim))
  expect_false(acc_m4p_is_error(old$value))
  expect_false(identical(old$after, old$before), label = "v0.2.0 moves the stream with seed = NULL")
  expect_false(acc_m4p_is_error(res$value), label = "seed = NULL: msa_boot() returns")
  expect_identical(res$after, old$after, label = "seed = NULL: .Random.seed after the call as in v0.2.0")
  if (!acc_m4p_is_error(res$value) && !acc_m4p_is_error(old$value)) {
    expect_identical(acc_m4p_boot_core(res$value), acc_m4p_boot_core(old$value), label = "seed = NULL: values as in v0.2.0")
  }
  # without a prior stream v0.2.0 leaves one behind
  old_absent <- acc_m4p_stream(NULL, v020$msa_boot(fit, nsim = r$nsim))
  absent <- acc_m4p_stream(NULL, msa_boot(fit, nsim = r$nsim))
  expect_false(is.null(old_absent$after), label = "v0.2.0 leaves a stream behind with seed = NULL")
  expect_false(acc_m4p_is_error(absent$value), label = "seed = NULL, stream absent: msa_boot() returns")
  expect_false(is.null(absent$after), label = "seed = NULL, stream absent: a stream exists afterwards as in v0.2.0")
})

test_that("K-M4p-5: msa_design() with seed restores the caller's stream, also its absence, and plans as v0.2.0 (Nr. 5.3, BL-155; ankerRef: ANK-35)", {
  items <- c(v1 = "BRCA2 c.68_69del", v2 = "TP53 c.743G>A", v3 = "PAH c.1A>G")
  prompts <- c(a = "Classify {text}.", b = "Rate {text} ({item_id}).")
  models <- c(ma = "model-a", mb = "model-b")
  call <- function(fun) fun(items, prompts, models = models, reps = 2, blocks = 2, order = "random", seed = 77)
  v020 <- acc_m4p_v020()
  present <- acc_m4p_stream(4506L, call(msa_design))
  absent <- acc_m4p_stream(NULL, call(msa_design))
  old <- acc_m4p_stream(4506L, call(v020$msa_design))
  old_absent <- acc_m4p_stream(NULL, call(v020$msa_design))
  expect_false(is.null(old_absent$after), label = "v0.2.0 leaves a stream behind (BL-155)")
  expect_false(acc_m4p_is_error(present$value), label = "msa_design(): a plan")
  expect_identical(present$warnings, character(), label = "msa_design(): warnings")
  expect_identical(present$after, present$before, label = "msa_design(): .Random.seed after the call equals the one before")
  expect_null(absent$after, label = "msa_design(): no .Random.seed after the call when none existed before")
  if (!acc_m4p_is_error(present$value)) {
    cols <- c(acc_m4p_design_keys, "prompt")
    expect_identical(acc_m4p_columns_of(present$value, cols), acc_m4p_columns_of(old$value, cols),
                     label = "msa_design(): plan as in v0.2.0 for the same seed")
    if (!acc_m4p_is_error(absent$value)) {
      expect_identical(acc_m4p_columns_of(absent$value, cols), acc_m4p_columns_of(old$value, cols),
                       label = "msa_design(): same plan without a prior stream")
    }
  }
})
