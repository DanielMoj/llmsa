# K-M4r-1 (docs/05-ausbau-stufe1-2.md, §M4r Nr. 1): msa_agreement() ends with
# a named error that names `levels` and returns no result when a passed
# `levels` holds a missing entry or an entry more than once, the entries
# compared as text; the message names each duplicated entry. This holds with
# and without `reference`, for every stage of `weights` and both values of
# `fleiss`. For every other `levels` and without `levels` the return is as
# after M4q (done/M4q, ANK-37). acc_m4r_levels_flaws() in setup-m4r.R is the
# mini-reference of Nr. 1.1; runs, scales and reference forms are test
# parameters.

# Flawed scales (test parameters).
acc_m4r_1_flawed <- function() {
  cat_runs <- acc_m4r_cat_runs(FALSE)
  num_runs <- acc_m4r_num_runs()
  list(
    "duplicated entry (Nr. 1.6)" = list(runs = cat_runs, levels = c("A", "B", "A", "C", "D")),
    "missing entry" = list(runs = cat_runs, levels = c("A", NA, "B", "C", "D")),
    "two duplicated entries" = list(runs = cat_runs, levels = c("B", "A", "C", "B", "D", "A")),
    "entry three times" = list(runs = cat_runs, levels = c("A", "B", "C", "D", "D", "D")),
    "duplicated empty string" = list(runs = cat_runs, levels = c("", "A", "B", "", "C", "D")),
    "duplicated entry with a double quote" = list(runs = cat_runs, levels = c("A", "B\"x", "C", "B\"x", "D")),
    "missing and duplicated entry" = list(runs = cat_runs, levels = c("A", "B", "A", NA, "C", "D")),
    "two missing entries" = list(runs = cat_runs, levels = c("A", NA, "B", NA, "C", "D")),
    "factor with a duplicated label" = list(runs = cat_runs, levels = factor(c("A", "B", "C", "B", "D"))),
    "factor with a missing value" = list(runs = cat_runs, levels = factor(c("A", NA, "B", "C", "D"))),
    "factor with a missing level (addNA)" = list(runs = cat_runs, levels = addNA(factor(c("A", NA, "B", "C", "D")))),
    "numbers equal as text" = list(runs = num_runs, levels = c(1, 2, 3, 4, 0.1 + 0.2, 0.3)),
    "duplicated integer" = list(runs = num_runs, levels = c(1L, 2L, 3L, 2L, 4L)))
}

test_that("K-M4r-1: a levels with a missing or duplicated entry ends with a named error that names levels and each duplicated entry, with and without reference, for every weights and both fleiss", {
  f <- acc_m4r_fun("msa_agreement")
  cases <- acc_m4r_1_flawed()
  findings <- list()
  for (name in names(cases)) {
    cs <- cases[[name]]
    expect_true(acc_m4r_levels_flaws(cs$levels)$error,
                label = sprintf("test construction: levels \"%s\" has a missing or duplicated entry (Nr. 1.1)", name))
    grid <- acc_m4r_agreement_grid(cs$runs, cs$levels)
    for (g in names(grid)) {
      findings[[sprintf("levels %s; %s", name, g)]] <- acc_m4r_levels_error_findings(acc_m4r_call(f, grid[[g]]), cs$levels)
    }
  }
  acc_m4r_expect_no_findings(findings, "msa_agreement() with a flawed levels")
  m4q <- acc_m4r_call(acc_m4r_m4q_fun("msa_agreement"), list(cases[[1]]$runs, levels = cases[[1]]$levels))
  expect_false(acc_m4r_is_error(m4q$value),
               label = "test construction: done/M4q returns a result for the scale of Nr. 1.6, so the case discriminates")
})

test_that("K-M4r-1: the check of levels comes after the checks of weights, fleiss and the columns of runs and before the reference is read (Nr. 1.2)", {
  f <- acc_m4r_fun("msa_agreement")
  runs <- acc_m4r_cat_runs(FALSE)
  bad <- c("A", "B", "A", "C", "D")
  no_rep <- as.data.frame(runs)[setdiff(names(runs), "rep")]
  earlier <- list("weights = \"cubic\"" = list(runs, weights = "cubic"),
                  "fleiss = NA" = list(runs, fleiss = NA),
                  "runs without the column rep" = list(no_rep))
  for (name in names(earlier)) {
    plain <- acc_m4r_call(f, earlier[[name]])
    both <- acc_m4r_call(f, c(earlier[[name]], list(levels = bad)))
    expect_true(acc_m4r_is_error(plain$value), label = sprintf("%s ends with an error", name))
    expect_true(acc_m4r_is_error(both$value), label = sprintf("%s and a flawed levels end with an error", name))
    if (acc_m4r_is_error(plain$value) && acc_m4r_is_error(both$value)) {
      expect_identical(conditionMessage(both$value), conditionMessage(plain$value),
                       label = sprintf("%s and a flawed levels: message of the error", name))
    }
  }
  later <- list("unnamed reference vector" = c("A", "B"),
                "conflicting reference values" = data.frame(item_id = c("i01", "i01"), reference = c("A", "B"),
                                                            stringsAsFactors = FALSE),
                "reference value outside levels" = c(i01 = "Q", i02 = "B"),
                "unknown reference column" = "no_such_column")
  m4q <- acc_m4r_m4q_fun("msa_agreement")
  findings <- list()
  for (name in names(later)) {
    pre <- acc_m4r_call(m4q, list(runs, levels = acc_m4r_categories, reference = later[[name]]))
    expect_true(acc_m4r_is_error(pre$value),
                label = sprintf("test construction: done/M4q ends with an error for the %s", name))
    res <- acc_m4r_call(f, list(runs, levels = bad, reference = later[[name]]))
    findings[[name]] <- acc_m4r_levels_error_findings(res, bad)
  }
  acc_m4r_expect_no_findings(findings, "flawed levels with a reference that ends with an error")
})

test_that("K-M4r-1: without levels and for every levels without a missing or duplicated entry, the result, the warnings and the messages are as after M4q", {
  cat_runs <- acc_m4r_cat_runs(FALSE)
  full <- acc_m4r_cat_runs(TRUE)
  num_runs <- acc_m4r_num_runs()
  findings <- list()
  for (key in c("complete", "incomplete")) {
    grid <- acc_m4r_agreement_grid(if (key == "complete") full else cat_runs, NULL, pass = FALSE)
    for (g in names(grid)) {
      findings[[sprintf("%s runs, levels not passed; %s", key, g)]] <- acc_m4r_as_m4q_problems("msa_agreement", grid[[g]])
    }
  }
  valid <- list(
    "NULL" = list(runs = cat_runs, levels = NULL),
    "scale order" = list(runs = full, levels = acc_m4r_categories),
    "reverse order" = list(runs = cat_runs, levels = rev(acc_m4r_categories)),
    "unobserved category" = list(runs = cat_runs, levels = c(acc_m4r_categories, "E")),
    "empty string as an entry" = list(runs = cat_runs, levels = c("", acc_m4r_categories)),
    "upper and lower case" = list(runs = cat_runs, levels = c("a", acc_m4r_categories)),
    "empty scale (Nr. 1.4)" = list(runs = cat_runs, levels = character()),
    "one-element scale (Nr. 1.4)" = list(runs = cat_runs, levels = "A"),
    "factor" = list(runs = full, levels = factor(acc_m4r_categories)),
    "factor with an unused level in another order" = list(runs = cat_runs,
                                                         levels = factor(acc_m4r_categories, levels = c("D", "E", "C", "B", "A"))),
    "factor with an unused missing level" = list(runs = cat_runs, levels = addNA(factor(acc_m4r_categories))),
    "numbers" = list(runs = num_runs, levels = c(1, 2, 3, 4)),
    "integers in reverse order" = list(runs = num_runs, levels = c(4L, 3L, 2L, 1L)),
    "numbers distinct as text" = list(runs = num_runs, levels = c("1", "1.0", "2", "3", "4")))
  combos <- c("reference none, weights \"unweighted\", fleiss FALSE", "reference column, weights \"linear\", fleiss TRUE",
              "reference vector, weights \"quadratic\", fleiss FALSE", "reference data_frame, weights \"unweighted\", fleiss TRUE")
  for (name in names(valid)) {
    cs <- valid[[name]]
    expect_false(acc_m4r_levels_flaws(cs$levels)$error,
                 label = sprintf("test construction: levels \"%s\" has no missing or duplicated entry (Nr. 1.1)", name))
    grid <- acc_m4r_agreement_grid(cs$runs, cs$levels)
    for (g in combos) findings[[sprintf("levels %s; %s", name, g)]] <- acc_m4r_as_m4q_problems("msa_agreement", grid[[g]])
  }
  acc_m4r_expect_no_findings(findings, "msa_agreement() as after M4q")
})
