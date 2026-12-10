# K-M4r-2 (docs/05-ausbau-stufe1-2.md, §M4r Nr. 2): when the slope of a
# regression of msa_bias() in the units of the data is below the smallest
# normalized double in magnitude, also when it becomes 0, intercept and, where
# it is defined, t_intercept agree with the computation on the scaled data
# (Nr. 2.1) within ANK-TOL.package_compare, for the handbook regression and
# the regression on item means. When the returned slope is 0 but the
# coefficient on the scaled data is not, a message names the regression and
# the same sentence stands in linearity_note; in every other case this message
# does not arise. Two pieces of evidence per case (Nr. 2.3): the closed form
# acc_m4r_slr() and stats::lm() on the scaled data. Cases, units u and v and the
# data of the order of 1 are the test parameters of setup-m4r.R; the
# comparison state for Nr. 2.7 and 2.8 is done/M4q (ANK-37).

# msa_bias() of the package under test for a case; the call with its findings.
acc_m4r_2_run <- function(cs, exact = TRUE) {
  dat <- acc_m4r_case_data(cs, exact = exact)
  list(dat = dat, res = acc_m4r_call(acc_m4r_fun("msa_bias"), list(dat$runs, reference = dat$reference)))
}

test_that("K-M4r-2: with a slope below the smallest normalized double, intercept and t_intercept agree with the computation on the scaled data (closed form and stats::lm()) within ANK-TOL.package_compare", {
  tol <- acc_m3a_pkg()
  findings <- list()
  for (name in names(acc_m4r_underflow_cases)) {
    cs <- acc_m4r_underflow_cases[[name]]
    run <- acc_m4r_2_run(cs)
    sc <- acc_m4r_scaled(run$dat, cs$u, cs$v)
    for (reg in names(acc_m4r_regressions)) {
      what <- sprintf("%s, %s", name, acc_m4r_labels[[reg]])
      ref <- acc_m4r_slr(sc[[reg]]$x, sc[[reg]]$y)
      lm_ref <- acc_m4r_lm(sc[[reg]]$x, sc[[reg]]$y, !is.na(ref$t_intercept))
      expect_true(all(acc_m4r_near(c(ref$intercept, ref$t_intercept), c(lm_ref$intercept, lm_ref$t_intercept), tol)),
                  label = sprintf("test construction: %s, closed form and stats::lm() agree", what))
      underflow <- ref$slope == 0 || log2(abs(ref$slope)) + log2(cs$v) - log2(cs$u) < -1022
      expect_true(underflow, label = sprintf("test construction: %s, slope in the units of the data below 2^-1022", what))
      if (acc_m4r_is_error(run$res$value)) {
        findings[[what]] <- paste("msa_bias() ends with an error:", conditionMessage(run$res$value))
        next
      }
      co <- run$res$value[[acc_m4r_regressions[[reg]]]]
      p <- character()
      if (!acc_m4r_near(co[["intercept"]] / cs$v, ref$intercept, tol)) {
        p <- c(p, sprintf("intercept / v = %s, scaled computation %s", format(co[["intercept"]] / cs$v, digits = 17),
                          format(ref$intercept, digits = 17)))
      }
      if (!acc_m4r_near(co[["t_intercept"]], ref$t_intercept, tol)) {
        p <- c(p, sprintf("t_intercept = %s, scaled computation %s", format(co[["t_intercept"]], digits = 17),
                          format(ref$t_intercept, digits = 17)))
      }
      findings[[what]] <- p
    }
  }
  acc_m4r_expect_no_findings(findings, "intercept and t_intercept against the scaled computation")
})

test_that("K-M4r-2: the reference case gives slope 0 and the message for both regressions, the subnormal slope stays and gives no message, and done/M4q misses both intercepts by more than the tolerance (Nr. 2.2, 2.6)", {
  tol <- acc_m3a_pkg()
  for (name in c("reference_case", "subnormal_slope")) {
    cs <- acc_m4r_underflow_cases[[name]]
    run <- acc_m4r_2_run(cs)
    old <- acc_m4r_call(acc_m4r_m4q_fun("msa_bias"), list(run$dat$runs, reference = run$dat$reference))
    sc <- acc_m4r_scaled(run$dat, cs$u, cs$v)
    for (reg in names(acc_m4r_regressions)) {
      what <- sprintf("%s, %s", name, acc_m4r_labels[[reg]])
      ref <- acc_m4r_slr(sc[[reg]]$x, sc[[reg]]$y)
      expect_true(abs(old$value[[acc_m4r_regressions[[reg]]]][["intercept"]] / cs$v - ref$intercept) > tol,
                  label = sprintf("test construction: %s, the intercept of done/M4q misses the scaled computation", what))
      expect_false(acc_m4r_is_error(run$res$value), label = sprintf("%s: msa_bias() returns a result", what))
      if (acc_m4r_is_error(run$res$value)) next
      slope <- run$res$value[[acc_m4r_regressions[[reg]]]][["slope"]]
      n_msg <- length(acc_m4r_slope_messages(run$res$messages, acc_m4r_labels[[reg]]))
      if (name == "reference_case") {
        expect_identical(slope, 0, label = sprintf("%s: slope", what))
        expect_true(n_msg > 0L, label = sprintf("%s: a message names the regression and the slope", what))
      } else {
        expect_true(is.finite(slope) && slope != 0 && abs(slope) < .Machine$double.xmin,
                    label = sprintf("%s: the slope stays subnormal and other than 0 (%s)", what, format(slope)))
        expect_identical(n_msg, 0L, label = sprintf("%s: messages on the slope", what))
      }
    }
  }
})

test_that("K-M4r-2: a message names the regression exactly when the returned slope is 0 and the coefficient on the scaled data is not; the same sentence stands in linearity_note", {
  cases <- c(acc_m4r_underflow_cases, acc_m4r_regular_cases())
  findings <- list()
  for (name in names(cases)) {
    cs <- cases[[name]]
    run <- acc_m4r_2_run(cs, exact = name %in% names(acc_m4r_underflow_cases))
    if (acc_m4r_is_error(run$res$value)) {
      findings[[name]] <- paste("msa_bias() ends with an error:", conditionMessage(run$res$value))
      next
    }
    note <- acc_m4r_ws(run$res$value$linearity_note)
    for (reg in names(acc_m4r_regressions)) {
      slope <- run$res$value[[acc_m4r_regressions[[reg]]]][["slope"]]
      expected <- isTRUE(slope == 0) && !(reg %in% cs$zero)
      msgs <- acc_m4r_slope_messages(run$res$messages, acc_m4r_labels[[reg]])
      p <- character()
      if (expected && !length(msgs)) p <- "no message names the regression and its slope"
      if (!expected && length(msgs)) p <- paste("unexpected message:", acc_m4r_show(msgs))
      if (expected) {
        sentences <- unlist(lapply(msgs, acc_m4r_slope_sentences))
        absent <- sentences[!vapply(sentences, function(s) grepl(s, note, fixed = TRUE), NA)]
        if (length(absent)) p <- c(p, paste("not in linearity_note:", acc_m4r_show(absent)))
      }
      findings[[sprintf("%s, %s", name, acc_m4r_labels[[reg]])]] <- p
    }
  }
  acc_m4r_expect_no_findings(findings, "message on the slope")
})

test_that("K-M4r-2: with the coefficient exactly 0 on the scaled data, the coefficients are as after M4q (Nr. 2.8)", {
  cases <- c(acc_m4r_underflow_cases, acc_m4r_regular_cases())
  findings <- list()
  for (name in names(cases)) {
    cs <- cases[[name]]
    if (!length(cs$zero)) next
    dat <- acc_m4r_case_data(cs, exact = name %in% names(acc_m4r_underflow_cases))
    pair <- acc_m4r_bias_pair(dat$runs, dat$reference)
    for (reg in cs$zero) {
      what <- sprintf("%s, %s", name, acc_m4r_labels[[reg]])
      if (acc_m4r_is_error(pair$got$value) || acc_m4r_is_error(pair$ref$value)) {
        findings[[what]] <- "msa_bias() ends with an error"
        next
      }
      field <- acc_m4r_regressions[[reg]]
      findings[[what]] <- if (identical(pair$got$value[[field]], pair$ref$value[[field]])) character() else
        sprintf("%s [%s], done/M4q [%s]", field, paste(format(pair$got$value[[field]], digits = 17), collapse = ", "),
                paste(format(pair$ref$value[[field]], digits = 17), collapse = ", "))
    }
  }
  acc_m4r_expect_no_findings(findings, "coefficients with the coefficient 0 on the scaled data")
})

test_that("K-M4r-2: where the reference 0 is among the references, intercept agrees with linearity_band$fit there in scaled units (Nr. 2.4)", {
  tol <- acc_m3a_pkg()
  findings <- list()
  for (name in names(acc_m4r_underflow_cases)) {
    cs <- acc_m4r_underflow_cases[[name]]
    if (!any(cs$ref == 0)) next
    run <- acc_m4r_2_run(cs)
    if (acc_m4r_is_error(run$res$value)) {
      findings[[name]] <- paste("msa_bias() ends with an error:", conditionMessage(run$res$value))
      next
    }
    band <- run$res$value$linearity_band
    fit <- band$fit[band$reference == 0]
    intercept <- run$res$value$linearity[["intercept"]]
    findings[[name]] <- if (length(fit) == 1L && acc_m4r_near(intercept / cs$v, fit / cs$v, tol)) character() else
      sprintf("intercept / v = %s, linearity_band$fit / v at the reference 0: %s", format(intercept / cs$v, digits = 17),
              paste(format(fit / cs$v, digits = 17), collapse = ", "))
  }
  acc_m4r_expect_no_findings(findings, "intercept against the band at the reference 0")
})

test_that("K-M4r-2: for all other data intercept and t_intercept stay within ANK-TOL.arithmetic of done/M4q and every other field, warning and message is as after M4q (Nr. 2.7)", {
  findings <- list()
  cases <- acc_m4r_regular_cases()
  for (name in names(cases)) {
    cs <- cases[[name]]
    dat <- acc_m4r_case_data(cs, exact = FALSE)
    pair <- acc_m4r_bias_pair(dat$runs, dat$reference)
    if (acc_m4r_is_error(pair$ref$value)) stop("acceptance: done/M4q ends with an error for the case ", name, call. = FALSE)
    if (acc_m4r_is_error(pair$got$value)) {
      findings[[name]] <- paste("msa_bias() ends with an error:", conditionMessage(pair$got$value))
      next
    }
    p <- acc_m4r_bias_findings(pair$got$value, pair$ref$value, v = cs$v)
    if (!identical(pair$got$messages, pair$ref$messages)) {
      p <- c(p, sprintf("messages [%s], done/M4q [%s]", acc_m4r_show(pair$got$messages), acc_m4r_show(pair$ref$messages)))
    }
    if (!identical(pair$got$warnings, pair$ref$warnings)) p <- c(p, "warnings differ from done/M4q")
    findings[[name]] <- p
  }
  acc_m4r_expect_no_findings(findings, "msa_bias() on other data")
})
