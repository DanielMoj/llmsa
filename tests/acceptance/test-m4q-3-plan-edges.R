# K-M4q-3 (docs/05-ausbau-stufe1-2.md, §M4q Nr. 3): the four edge cases of
# msa_plan(). Valid are finite estimates with 0 <= value <= 100; outside, the
# call ends with the existing error of done/M4p (ANK-36); with nsim = 2, empse,
# mcse_bias and mcse_empse are finite and follow Nr. 3.2 (with nsim = 1, empse
# and mcse_empse stay NA); the print of a one-row plan names its true %GRR with
# one decimal; a complex nsim ends with the error on nsim of done/M4p. The
# value 100 comes from a scenario with item variance zero, the other edge values
# from a test double of grr_stats() (acc_m4q_with_estimates(), Nr. 3.1: the
# reviewer decides). Scenarios, seeds and injected values are test parameters.

test_that("K-M4q-3: estimates equal to 0 and to 100 are valid", {
  item0 <- acc_m3a_conditions(acc_m4q_plan(msa_plan, vc = acc_m4q_plan_vc_item0, seed = acc_m4q_plan_seed_item0))
  expect_false(inherits(item0$value, "error"),
               label = sprintf("item variance zero: msa_plan() returns a plan (%s)",
                               if (inherits(item0$value, "error")) conditionMessage(item0$value) else "ok"))
  if (!inherits(item0$value, "error")) {
    est <- attr(item0$value, "replicates")$estimate
    expect_true(any(est == 100), label = sprintf("item variance zero: an estimate equals 100 (estimates %s)",
                                                 paste(format(est, digits = 17), collapse = ", ")))
    expect_identical(item0$value$grr_true, 100, label = "item variance zero: true %GRR")
  }
  values <- c(0, 100, 1e-300, 100 - 1e-12)
  res <- acc_m4q_with_estimates(values, acc_m4q_plan(msa_plan, rows = 2L))
  expect_identical(res$calls, 4L, label = "test double: msa_plan() takes the %GRR estimate of every simulation from grr_stats()")
  expect_false(inherits(res$value, "error"),
               label = sprintf("estimates 0, 100, 1e-300 and 100 - 1e-12: msa_plan() returns a plan (%s)",
                               if (inherits(res$value, "error")) conditionMessage(res$value) else "ok"))
  if (!inherits(res$value, "error")) {
    expect_identical(attr(res$value, "replicates")$estimate, values, label = "the replicates keep the edge estimates")
    expect_equal(res$value$mean, c(50, mean(values[3:4])), tolerance = 0, label = "mean estimate per scenario")
  }
})

test_that("K-M4q-3: estimates outside [0, 100] end with the existing named error of done/M4p", {
  m4p <- acc_m4q_m4p()
  invalid <- list(-.Machine$double.xmin, -1e-9, -0.5, 100 * (1 + .Machine$double.eps), 100 + 1e-9, 100.5, 1e300,
                  NaN, NA_real_, Inf, -Inf)
  for (v in invalid) {
    got <- acc_m4q_with_estimates(list(v), acc_m4q_plan(msa_plan))
    ref <- acc_m4q_with_estimates(list(v), acc_m4q_plan(m4p$msa_plan))
    if (!inherits(ref$value, "error")) stop("acceptance: done/M4p accepts the estimate ", format(v), call. = FALSE)
    expect_true(inherits(got$value, "error") && identical(conditionMessage(got$value), conditionMessage(ref$value)),
                label = sprintf("estimate %s in simulation 1: error \"%s\" (got: %s)", format(v, digits = 17),
                                conditionMessage(ref$value),
                                if (inherits(got$value, "error")) conditionMessage(got$value) else "a plan"))
  }
  for (v in list(-1e-9, 100 + 1e-9, NaN)) {
    got <- acc_m4q_with_estimates(list(40, 41, 42, v), acc_m4q_plan(msa_plan, rows = 2L))
    ref <- acc_m4q_with_estimates(list(40, 41, 42, v), acc_m4q_plan(m4p$msa_plan, rows = 2L))
    expect_true(inherits(got$value, "error") && identical(conditionMessage(got$value), conditionMessage(ref$value)),
                label = sprintf("estimate %s in scenario 2, simulation 2: error \"%s\" (got: %s)", format(v),
                                conditionMessage(ref$value),
                                if (inherits(got$value, "error")) conditionMessage(got$value) else "a plan"))
  }
})

test_that("K-M4q-3: with nsim = 2, empse, mcse_bias and mcse_empse are finite and follow Nr. 3.2", {
  tol <- acc_m3d_arith()
  check <- function(plan, est, nsim, what) {
    m <- sum(est) / nsim
    empse <- sqrt(sum((est - m)^2) / (nsim - 1))
    got <- c(empse = plan$empse, mcse_bias = plan$mcse_bias, mcse_empse = plan$mcse_empse)
    expect_true(all(is.finite(got)), label = sprintf("%s: empse, mcse_bias and mcse_empse finite (%s)", what,
                                                     paste(format(got), collapse = ", ")))
    want <- c(empse = empse, mcse_bias = empse / sqrt(nsim), mcse_empse = empse / sqrt(2 * (nsim - 1)))
    expect_lte(max(abs(got - want)), tol, label = sprintf("%s: largest deviation from Nr. 3.2", what))
  }
  real <- acc_m3a_conditions(acc_m4q_plan(msa_plan, nsim = 2))
  expect_false(inherits(real$value, "error"), label = "nsim = 2: msa_plan() returns a plan")
  if (!inherits(real$value, "error")) {
    check(real$value, attr(real$value, "replicates")$estimate, 2, "nsim = 2, simulated estimates")
  }
  doubled <- acc_m4q_with_estimates(c(12.5, 20.25), acc_m4q_plan(msa_plan, nsim = 2))
  expect_false(inherits(doubled$value, "error"), label = "nsim = 2 with estimates 12.5 and 20.25: a plan")
  if (!inherits(doubled$value, "error")) check(doubled$value, c(12.5, 20.25), 2, "nsim = 2, estimates 12.5 and 20.25")
  three <- acc_m4q_with_estimates(c(12.5, 20.25, 31), acc_m4q_plan(msa_plan, nsim = 3))
  expect_false(inherits(three$value, "error"), label = "nsim = 3 with estimates 12.5, 20.25 and 31: a plan")
  if (!inherits(three$value, "error")) check(three$value, c(12.5, 20.25, 31), 3, "nsim = 3, estimates 12.5, 20.25 and 31")
  one <- acc_m4q_with_estimates(33, acc_m4q_plan(msa_plan, nsim = 1))
  expect_false(inherits(one$value, "error"), label = "nsim = 1: a plan")
  if (!inherits(one$value, "error")) {
    expect_true(is.na(one$value$empse) && is.na(one$value$mcse_empse), label = "nsim = 1: empse and mcse_empse are NA")
  }
})

test_that("K-M4q-3: the print of a plan with exactly one row names its true %GRR with one decimal", {
  plan <- acc_m4q_plan(msa_plan, nsim = 2)
  expect_identical(nrow(plan), 1L, label = "test input: a plan with one row")
  lines <- utils::capture.output(print(plan))
  hit <- lines[grepl("true %GRR (study variation)", lines, fixed = TRUE)]
  expect_length(hit, 1L)
  shown <- sprintf("%.1f", plan$grr_true)
  expect_true(length(hit) == 1L && acc_m3d_has_number(hit, shown),
              label = sprintf("the line names the true %%GRR %s (line: %s)", shown, paste(hit, collapse = " | ")))
})

test_that("K-M4q-3: a complex nsim ends with the named error on nsim of done/M4p", {
  m4p <- acc_m4q_m4p()
  for (z in list(2 + 0i, complex(real = 2, imaginary = 1), 1i, c(1 + 0i, 2 + 0i), complex(real = NA_real_, imaginary = 0))) {
    got <- acc_m3a_conditions(msa_plan(acc_m4q_plan_scenarios(), vc = acc_m4q_plan_vc, nsim = z, verbose = FALSE))
    ref <- acc_m3a_conditions(m4p$msa_plan(acc_m4q_plan_scenarios(), vc = acc_m4q_plan_vc, nsim = z, verbose = FALSE))
    if (!inherits(ref$value, "error")) stop("acceptance: done/M4p accepts nsim = ", format(z), call. = FALSE)
    expect_true(inherits(got$value, "error") && identical(conditionMessage(got$value), conditionMessage(ref$value)),
                label = sprintf("nsim = %s: error \"%s\" (got: %s)", paste(format(z), collapse = ", "), conditionMessage(ref$value),
                                if (inherits(got$value, "error")) conditionMessage(got$value) else "a plan"))
  }
})
