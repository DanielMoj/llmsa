# K-M4p-6: msa_control_chart() ends with a named error that names the affected
# entries when `rules` holds an entry that is none of the rules of the help page
# (1_2s, 1_3s, 2_2s, R_4s, 4_1s, 10_x; case counts), and with a named error that
# names n_baseline when `center` or `sd` is not passed and n_baseline breaks the
# condition of docs/05 §M4p Nr. 6.1 (a single finite whole number, at least two
# when sd is estimated, otherwise at least one; input check after the pattern of
# ADR-054 Nr. 18: a value that is not numeric is no number). For every other
# input the return is that of v0.2.0 (msa_control_chart() of the tag, ANK-35,
# compared with identical(); an error where v0.2.0 ends with an error, ACC-8);
# an empty `rules` and repeated entries stay as in v0.2.0 (Nr. 6.2).

acc_m4p_6_call <- function(fun, args) acc_m3a_conditions(do.call(fun, args))

test_that("K-M4p-6: an entry of rules that is none of the six rules (case counts) ends with a named error naming every such entry", {
  x <- acc_m4p_chart_x
  named <- list(list(rules = c("1_2s", "foo"), names = "foo"),
                list(rules = "1_3S", names = "1_3S"),
                list(rules = c("r_4s", "10_X", "1_2s"), names = c("r_4s", "10_X")),
                list(rules = c("2_2s", "41s", "4_1s", "Westgard_1"), names = c("41s", "Westgard_1")))
  for (cs in named) {
    for (given in list(list(), list(center = 0, sd = 1))) {
      res <- acc_m4p_6_call(msa_control_chart, c(list(x = x, rules = cs$rules), given))
      label <- sprintf("rules = %s%s", paste(deparse(cs$rules), collapse = ""), if (length(given)) ", center and sd given" else "")
      expect_true(acc_m4p_is_error(res$value), label = sprintf("%s: an error", label))
      if (acc_m4p_is_error(res$value)) {
        msg <- conditionMessage(res$value)
        for (nm in cs$names) expect_true(acc_m4p_contains(msg, nm), label = sprintf("%s: the error names %s (%s)", label, nm, msg))
      }
    }
  }
  # entries whose name cannot be told apart in a message: an error is enough
  for (rules in list(c("2_2s", "2_2s "), c("R_4s", "westgard"), "", c("1_2s", NA), NA, c("1_3s", "z"), c("x", "1_2s"),
                     c("1_3s", "index"), c("reject", "1_3s"))) {
    res <- acc_m4p_6_call(msa_control_chart, list(x = x, rules = rules))
    expect_true(acc_m4p_is_error(res$value), label = sprintf("rules = %s: an error", paste(deparse(rules), collapse = "")))
  }
})

test_that("K-M4p-6: without center or sd an n_baseline that is no single finite whole number of at least two (sd estimated) or one (only center estimated) ends with a named error naming n_baseline (Nr. 6.1)", {
  x <- acc_m4p_chart_x
  bad <- list(
    list(given = list(), values = list(1, 1L, 0, -2, 2.5, 1.5, NA_real_, NA, NA_integer_, Inf, -Inf, NaN, c(5, 6),
                                       numeric(), NULL, "10", TRUE, 10 + 0i)),
    list(given = list(sd = 1), values = list(0, -1, 0.5, NA, Inf, c(1, 2), "3", NULL)),
    list(given = list(center = 0), values = list(1, 0, 1.5, NA, -Inf, c(2, 3))))
  for (b in bad) {
    for (nb in b$values) {
      args <- c(list(x = x), b$given)
      args["n_baseline"] <- list(nb)
      res <- acc_m4p_6_call(msa_control_chart, args)
      label <- sprintf("n_baseline = %s with %s", paste(deparse(nb), collapse = ""),
                       if (!length(b$given)) "center and sd estimated" else paste(names(b$given), "given"))
      expect_true(acc_m4p_is_error(res$value), label = sprintf("%s: an error", label))
      if (acc_m4p_is_error(res$value)) {
        expect_true(acc_m4p_contains(conditionMessage(res$value), "n_baseline"),
                    label = sprintf("%s: the error names n_baseline (%s)", label, conditionMessage(res$value)))
      }
    }
  }
})

test_that("K-M4p-6: valid n_baseline values at the limits, any n_baseline with center and sd given, empty and repeated rules give the result of v0.2.0 (Nr. 6.1, 6.2; ankerRef: ANK-35)", {
  v020 <- acc_m4p_v020()
  x <- acc_m4p_chart_x
  fixed <- list(
    list(x = x), list(x = x, n_baseline = 2), list(x = x, n_baseline = 2L), list(x = x, n_baseline = 1e6),
    list(x = x, sd = 1, n_baseline = 1), list(x = x, sd = 0.8, n_baseline = 1L), list(x = x, center = 0.5, n_baseline = 2),
    list(x = x[1:3], n_baseline = 10), list(x = x, center = 0, sd = 1, n_baseline = NA),
    list(x = x, center = 0, sd = 1, n_baseline = "x"), list(x = x, center = 0, sd = 1, n_baseline = c(3, 4)),
    list(x = x, center = 0, sd = 1, n_baseline = -1), list(x = x, center = 0, sd = 1, n_baseline = NULL),
    list(x = x, rules = character()), list(x = x, rules = NULL), list(x = x, rules = c("1_3s", "1_3s", "R_4s")),
    list(x = x, rules = rev(acc_m4p_chart_rules), r4s = "westgard"), list(x = x, sd = 0),
    list(x = c(1, NA, 2, 2.5, NA, 3), n_baseline = 4))
  for (args in fixed) {
    want <- acc_m4p_6_call(v020$msa_control_chart, args)
    got <- acc_m4p_6_call(msa_control_chart, args)
    label <- paste(deparse(args[names(args) != "x"]), collapse = "")
    if (acc_m4p_is_error(want$value)) {
      expect_true(acc_m4p_is_error(got$value), label = sprintf("%s: an error as in v0.2.0", label))
    } else {
      expect_false(acc_m4p_is_error(got$value),
                   label = sprintf("%s: a result (%s)", label, if (acc_m4p_is_error(got$value)) conditionMessage(got$value) else "ok"))
      expect_identical(got$value, want$value, label = sprintf("%s: result as in v0.2.0", label))
    }
  }
})

test_that("K-M4p-6: on random other inputs the result is that of v0.2.0, an error where v0.2.0 ends with an error (ankerRef: ANK-TOL.parser_cases, ANK-35)", {
  v020 <- acc_m4p_v020()
  cases <- acc_m3a_with_seed(acc_m3d_parser_seed(), lapply(seq_len(acc_m4p_chart_n), function(i) acc_m4p_chart_case()))
  want <- lapply(cases, function(cs) acc_m4p_6_call(v020$msa_control_chart, acc_m4p_chart_args(cs)))
  err <- vapply(want, function(w) acc_m4p_is_error(w$value), NA)
  expect_true(any(err) && sum(!err) > length(cases) / 2, label = "generator: inputs with and without an error of v0.2.0")
  got <- lapply(cases, function(cs) acc_m4p_6_call(msa_control_chart, acc_m4p_chart_args(cs)))
  wrong <- vapply(seq_along(cases), function(i) {
    if (err[i]) !acc_m4p_is_error(got[[i]]$value) else acc_m4p_is_error(got[[i]]$value) || !identical(got[[i]]$value, want[[i]]$value)
  }, NA)
  expect_identical(sum(wrong), 0L,
                   label = sprintf("random inputs differing from v0.2.0 out of %d (first: %s)", length(cases),
                                   paste(vapply(utils::head(which(wrong), 3L), function(i) {
                                     sprintf("%s -> %s", acc_m4p_show_chart(cases[[i]]),
                                             if (acc_m4p_is_error(got[[i]]$value)) conditionMessage(got[[i]]$value) else "a result")
                                   }, ""), collapse = " || ")))
})
