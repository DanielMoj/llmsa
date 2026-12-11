test_that("unknown control rules report every name without normalizing spelling", {
  cases <- list(c("1_2s", "foo"), c("r_4s", "10_X", "1_3s"),
                c("2_2s ", ""), c("index", "x", "z", "reject"), c(NA_character_, "other"))
  for (rules in cases) {
    unknown <- rules[!rules %in% c("1_2s", "1_3s", "2_2s", "R_4s", "4_1s", "10_x")]
    message <- paste0("Unknown `rules`: ", paste(unknown, collapse = ", "), ".")
    rework_error(msa_control_chart(1:12, rules = rules), message)
    rework_error(msa_control_chart(1:12, center = 0, sd = 1, rules = rules), message)
  }
})

test_that("baseline validation covers each type length finiteness and whole-number condition", {
  skip_in_cran_like_check()
  invalid <- list(NULL, numeric(), c(3, 4), "3", TRUE, factor("3"), list(3), 3 + 0i,
                  NA, NA_real_, NA_integer_, NaN, Inf, -Inf, 0, -1, 0.5, 2.5)
  for (given in list(list(), list(center = 0), list(sd = 1))) {
    minimum <- if ("sd" %in% names(given)) 1 else 2
    values <- if (minimum == 2) c(invalid, list(1, 1L, 1.5)) else invalid
    for (value in values) {
      args <- c(list(x = 1:12, n_baseline = value), given)
      rework_error(do.call(msa_control_chart, args),
                   paste0("`n_baseline` must be a single finite whole number >= ", minimum, "."))
    }
  }
  expected <- msa_control_chart(1:12, center = 0, sd = 1)
  for (value in invalid) {
    expect_identical(expect_no_condition(msa_control_chart(1:12, center = 0, sd = 1, n_baseline = value)), expected)
  }
})

test_that("valid baseline boundaries estimate only missing parameters from available data", {
  x <- c(1, 3, 5, 9)
  for (n in list(2, 2L)) {
    both <- expect_no_condition(msa_control_chart(x, n_baseline = n))
    expect_identical(attr(both, "center"), 2)
    expect_identical(attr(both, "sd"), stats::sd(c(1, 3)))
    expect_identical(both$z, (x - 2) / stats::sd(c(1, 3)))
    only_sd <- msa_control_chart(x, center = 8, n_baseline = n)
    expect_identical(attr(only_sd, "center"), 8)
    expect_identical(attr(only_sd, "sd"), stats::sd(c(1, 3)))
  }
  for (n in list(1, 1L)) {
    only_center <- expect_no_condition(msa_control_chart(x, sd = 4, n_baseline = n))
    expect_identical(attr(only_center, "center"), 1)
    expect_identical(attr(only_center, "sd"), 4)
    expect_identical(only_center$z, (x - 1) / 4)
  }
  large <- expect_no_condition(msa_control_chart(x, n_baseline = 2^40))
  expect_identical(attr(large, "center"), mean(x))
  expect_identical(attr(large, "sd"), stats::sd(x))
})

test_that("empty repeated and reordered rules preserve their attributes and computed columns", {
  all_rules <- c("1_2s", "1_3s", "2_2s", "R_4s", "4_1s", "10_x")
  x <- c(0, 2.5, -3, NA, rep(1.5, 11))
  full <- msa_control_chart(x, 0, 1, r4s = "westgard")
  for (rules in list(character(), NULL, rev(all_rules), c("R_4s", "1_2s", "R_4s"))) {
    got <- expect_no_condition(msa_control_chart(x, 0, 1, rules = rules, r4s = "westgard"))
    expect_identical(attr(got, "rules", exact = TRUE), rules)
    expect_identical(got$x, x)
    for (rule in unique(rules)) expect_identical(got[[rule]], full[[rule]])
    rejection <- setdiff(unique(rules), "1_2s")
    expected <- rep(FALSE, length(x))
    for (rule in rejection) expected <- expected | full[[rule]] %in% TRUE
    expect_identical(got$reject, expected)
  }
})
