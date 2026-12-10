# K-M4r-4 (docs/05-ausbau-stufe1-2.md, §M4r Nr. 4): when a regression of
# msa_bias() has exactly two observations with numerically constant targets,
# linearity_note holds, immediately after the existing sentence of that
# regression on the missing residual degrees of freedom, the sentence
# "R-squared is undefined for numerically constant targets.", the messages of
# the call contain it (in the same message, Nr. 4.3), and r_squared of that
# regression is NA. With targets that are not constant, note and messages are
# as after M4q (done/M4q, ANK-37). acc_m4r_constant() in setup-m4r.R is the
# mini-reference of Nr. 4.1; the existing sentence comes from the messages of
# done/M4q (Nr. 4.2: "bleibt wortgleich"); the cases are test parameters.

# msa_bias() of the package under test and of done/M4q for a two-observation
# case, with the targets of both regressions.
acc_m4r_4_case <- function(cs) {
  dat <- acc_m4r_case_data(cs)
  sc <- acc_m4r_scaled(dat, 1, 1)
  c(acc_m4r_bias_pair(dat$runs, dat$reference), list(targets = lapply(sc, `[[`, "y")))
}

test_that("K-M4r-4: the sentence of the tests is the wording of the criterion", {
  spec <- readLines(file.path(acc_repo_root(), "docs", "05-ausbau-stufe1-2.md"), warn = FALSE, encoding = "UTF-8")
  line <- grep("**K-M4r-4:**", spec, fixed = TRUE, value = TRUE)
  expect_length(line, 1L)
  expect_true(grepl(paste0("„", acc_m4r_r2_sentence, "“"), line, fixed = TRUE),
              label = "test construction: docs/05 K-M4r-4 quotes the sentence of acc_m4r_r2_sentence")
})

test_that("K-M4r-4: two observations with numerically constant targets give the R-squared sentence directly after the existing sentence, in linearity_note and in the same message, and r_squared NA", {
  findings <- list()
  for (name in names(acc_m4r_two_obs_cases)) {
    cs <- acc_m4r_two_obs_cases[[name]]
    if (!length(cs$affected)) next
    run <- acc_m4r_4_case(cs)
    if (acc_m4r_is_error(run$ref$value)) stop("acceptance: done/M4q ends with an error for the case ", name, call. = FALSE)
    for (reg in cs$affected) {
      what <- sprintf("%s, %s", name, acc_m4r_labels[[reg]])
      y <- run$targets[[reg]]
      k <- acc_m4r_constant(y)
      expect_true(length(y) == 2L && k$constant && k$ratio < 5,
                  label = sprintf("test construction: %s has two observations with numerically constant targets (SE / (eps |mean|) = %s)",
                                  what, format(k$ratio)))
      old <- acc_m4r_no_df_sentence(run$ref$messages, acc_m4r_labels[[reg]])
      expect_false(is.na(old), label = sprintf("test construction: %s, done/M4q gives the sentence on the missing residual degrees of freedom", what))
      if (acc_m4r_is_error(run$got$value)) {
        findings[[what]] <- paste("msa_bias() ends with an error:", conditionMessage(run$got$value))
        next
      }
      pattern <- paste0(acc_m4r_regex_escape(old), "[[:space:]]+", acc_m4r_regex_escape(acc_m4r_r2_sentence))
      p <- character()
      if (!grepl(pattern, run$got$value$linearity_note)) p <- c(p, "linearity_note lacks the sentence directly after the existing sentence")
      if (!any(grepl(pattern, run$got$messages))) {
        p <- c(p, sprintf("no message holds the sentence directly after the existing sentence (messages: %s)", acc_m4r_show(run$got$messages)))
      }
      r2 <- run$got$value[[acc_m4r_regressions[[reg]]]][["r_squared"]]
      if (!is.na(r2)) p <- c(p, sprintf("r_squared is %s", format(r2)))
      findings[[what]] <- p
    }
  }
  acc_m4r_expect_no_findings(findings, "R-squared sentence with two observations")
})

test_that("K-M4r-4: two observations with targets that are not constant leave note, messages and the other fields as after M4q", {
  findings <- list()
  for (name in names(acc_m4r_two_obs_cases)) {
    cs <- acc_m4r_two_obs_cases[[name]]
    if (length(cs$affected)) next
    run <- acc_m4r_4_case(cs)
    if (acc_m4r_is_error(run$ref$value)) stop("acceptance: done/M4q ends with an error for the case ", name, call. = FALSE)
    two <- names(Filter(function(y) length(y) == 2L, run$targets))
    expect_true(length(two) > 0L && all(vapply(run$targets[two], function(y) acc_m4r_constant(y)$ratio > 100, NA)),
                label = sprintf("test construction: %s has a regression with two observations and clearly different targets", name))
    if (acc_m4r_is_error(run$got$value)) {
      findings[[name]] <- paste("msa_bias() ends with an error:", conditionMessage(run$got$value))
      next
    }
    p <- acc_m4r_bias_findings(run$got$value, run$ref$value)
    if (!identical(run$got$messages, run$ref$messages)) {
      p <- c(p, sprintf("messages [%s], done/M4q [%s]", acc_m4r_show(run$got$messages), acc_m4r_show(run$ref$messages)))
    }
    if (!identical(run$got$warnings, run$ref$warnings)) p <- c(p, "warnings differ from done/M4q")
    findings[[name]] <- p
  }
  acc_m4r_expect_no_findings(findings, "two observations with targets that are not constant")
})
