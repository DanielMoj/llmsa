# K-M4b-2: with two equal parsers the codes, all counts and, with `type`, the
# results of msa_grr() of both parsers are identical, and $resolved gives zero
# resolved format errors, zero new failures and zero changed values. Equal
# parsers: the same function twice, two parsers built alike, two equal lists by
# prompt_id, each with and without levels. Fits are compared in the same
# session (Nr. 1.8) on a small run of backend_mock() (acc_m4b_numeric() in
# setup-m4b.R). Also checked: the fit per parser as msa_grr(msa_fit(...)) with
# `...` passed on, the error text in the place of a fit that fails (Nr. 1.7),
# the arguments of the fit for the types ordinal and binary with recorders in
# place of msa_fit() and msa_grr() (Nr. 1.7, without fitting) and
# prop_resolved NA without format errors of the reference (Nr. 1.6).

test_that("K-M4b-2: two equal parsers give identical values, codes, msa_failures() results and counts, and $resolved gives zero resolved, zero new failures and zero changed values (ankerRef: ANK-69, ANK-TOL.arithmetic)", {
  r <- acc_m4b_runs()
  lv <- acc_m4b_classes()
  cases <- list(
    same_function = list(runs = r$one$runs, parsers = list(a = r$one$parser, b = r$one$parser)),
    built_alike = list(runs = r$one$runs, parsers = list(a = parse_choice(lv), b = parse_choice(lv))),
    lists_by_prompt = list(runs = r$two$runs,
                           parsers = list(a = r$two$parser,
                                          b = list(P1 = parse_choice(lv, whole_word = TRUE), P2 = acc_m4b_quirky, P3 = parse_identity))))
  for (nm in names(cases)) {
    cs <- cases[[nm]]
    for (with_levels in c(FALSE, TRUE)) {
      what <- sprintf("%s, %s", nm, if (with_levels) "levels of ANK-69" else "without levels")
      res <- acc_m4b_run(cs$runs, cs$parsers, levels = if (with_levels) lv else NULL)
      got <- acc_m4b_result(res, what)
      acc_m4a_expect_none(c(got$findings, acc_m4b_quiet_findings(res, what)), what)
      if (is.null(got$value)) next
      x <- got$value
      expect_identical(x$values$b, x$values$a, label = paste(what, "values"))
      expect_identical(x$failures$b, x$failures$a, label = paste(what, "msa_failures() of both parsers"))
      ca <- acc_m4b_counts_row(x$counts, "a")
      cb <- acc_m4b_counts_row(x$counts, "b")
      expect_true(is.numeric(ca) && identical(ca, cb),
                  label = sprintf("%s: $counts of both parsers (%s | %s)", what, paste(format(ca), collapse = " "), paste(format(cb), collapse = " ")))
      status <- x$failures$a$calls$status
      fe <- sum(status %in% acc_m4b_format_codes)
      expect_true(fe > 0L, label = paste(what, "format errors of the reference (test parameter)"))
      want <- list(format_errors = fe, resolved = 0, prop_resolved = 0, new_failures = 0, changed_values = 0)
      acc_m4a_expect_none(acc_m4b_resolved_findings(acc_m4b_resolved_row(x$resolved, "b"), want, paste(what, "$resolved")),
                          paste(what, "$resolved"))
      expect_identical(nrow(x$resolved), 1L, label = paste(what, "rows of $resolved (one per parser but the reference)"))
      expect_null(x$grr)
    }
  }
})

test_that("K-M4b-2: without format errors of the reference prop_resolved is NA and the three counts are zero (Nr. 1.6)", {
  r <- acc_m4b_runs()
  res <- acc_m4b_run(r$one$runs, list(a = parse_identity, b = parse_identity))
  got <- acc_m4b_result(res, "parse_identity() twice")
  acc_m4a_expect_none(got$findings, "parse_identity() twice")
  if (!is.null(got$value)) {
    expect_false(any(got$value$failures$a$calls$status %in% acc_m4b_format_codes), label = "no format errors (test parameter)")
    want <- list(format_errors = 0, resolved = 0, prop_resolved = NA_real_, new_failures = 0, changed_values = 0)
    acc_m4a_expect_none(acc_m4b_resolved_findings(acc_m4b_resolved_row(got$value$resolved, "b"), want, "$resolved"), "$resolved")
  }
})

test_that("K-M4b-2: with type the msa_grr() results of two equal parsers are identical and equal msa_grr(msa_fit(<run with the values>, type = type, levels = levels, ...)) in the same session (Nr. 1.7, Nr. 1.8)", {
  num <- acc_m4b_numeric()
  runs <- num$runs
  parsers <- list(a = num$parser, b = parse_number(ambiguous = "na"))
  res <- acc_m4b_run(runs, parsers, type = "numeric")
  got <- acc_m4b_result(res, "numeric run, type numeric")
  acc_m4a_expect_none(got$findings, "numeric run")
  mine <- acc_m4b_values(runs, num$parser)$values
  direct <- acc_m4b_grr(acc_m4b_with_values(runs, mine), "numeric")
  expect_true(inherits(direct, "msa_grr"), label = sprintf("direct fit of the test run (%s)", if (is.character(direct)) direct else "msa_grr"))
  if (!is.null(got$value)) {
    x <- got$value
    expect_true(inherits(x$grr$a, "msa_grr"), label = "$grr$a is a result of msa_grr()")
    expect_identical(x$grr$b, x$grr$a, label = "msa_grr() of both parsers")
    expect_identical(x$grr$a, direct, label = "$grr$a against msa_grr(msa_fit(<run with the values>, type = \"numeric\", levels = NULL))")
    fe <- sum(x$failures$a$calls$status %in% acc_m4b_format_codes)
    expect_true(fe > 0L, label = "format errors of the reference (test parameter)")
    want <- list(format_errors = fe, resolved = 0, prop_resolved = 0, new_failures = 0, changed_values = 0)
    acc_m4a_expect_none(acc_m4b_resolved_findings(acc_m4b_resolved_row(x$resolved, "b"), want, "$resolved"), "$resolved")
  }
})

test_that("K-M4b-2: `...` goes to msa_fit(), and a parser whose fit ends with an error has the error text in its place while the other parsers are fitted (Nr. 1.7)", {
  num <- acc_m4b_numeric()
  runs <- num$runs
  mine <- acc_m4b_with_values(runs, acc_m4b_values(runs, num$parser)$values)
  default <- acc_m4b_grr(mine, "numeric")
  reduced <- acc_m4b_grr(mine, "numeric", interactions = FALSE)
  expect_true(inherits(reduced, "msa_grr") && !identical(reduced, default),
              label = "interactions = FALSE changes the fit of the test run (test parameter)")
  none <- function(text) NA_character_
  failed <- acc_m4b_grr(acc_m4b_with_values(runs, acc_m4b_values(runs, none)$values), "numeric", interactions = FALSE)
  expect_true(is.character(failed) && length(failed) == 1L, label = "the fit without values ends with an error (test parameter)")
  res <- acc_m4b_run(runs, list(a = num$parser, none = none), type = "numeric", interactions = FALSE)
  got <- acc_m4b_result(res, "interactions = FALSE")
  acc_m4a_expect_none(got$findings, "interactions = FALSE")
  if (!is.null(got$value)) {
    expect_identical(got$value$grr$a, reduced, label = "$grr$a with interactions = FALSE passed through `...`")
    expect_identical(got$value$grr$none, failed, label = "$grr$none: the error text of its fit")
  }
})

test_that("K-M4b-2: with type ordinal or binary every parser gets msa_grr(msa_fit(<run with its values>, type = type, levels = levels, ...)), equal parsers equal fits (Nr. 1.7; ankerRef: ANK-69)", {
  # msa_fit() and msa_grr() are replaced by recorders: the test checks what goes
  # into the fit and where its result goes, without fitting (Nr. 1.8 asks the fit
  # itself only for the comparison in the same session, checked above)
  r <- acc_m4b_runs()
  runs <- r$one$runs
  lv <- acc_m4b_classes()
  parsers <- list(a = r$one$parser, b = r$one$parser, word = r$word)
  keys <- c("block", "item_id", "prompt_id", "model_id", "rep")
  for (type in c("ordinal", "binary")) {
    fits <- list()
    local_mocked_bindings(
      msa_fit = function(runs, type, levels = NULL, ...) {
        fits[[length(fits) + 1L]] <<- list(runs = runs, type = type, levels = levels, dots = list(...))
        structure(list(id = length(fits)), class = "msa_fit")
      },
      msa_grr = function(fit, ...) structure(list(fit = fit$id), class = "msa_grr"),
      .package = acc_pkg)
    what <- sprintf("type %s", type)
    res <- acc_m4b_run(runs, parsers, levels = lv, type = type, interactions = FALSE, link = "logit")
    got <- acc_m4b_result(res, what)
    acc_m4a_expect_none(got$findings, what)
    if (is.null(got$value)) next
    expect_identical(names(got$value$grr), names(parsers), label = paste(what, "names of $grr"))
    expect_identical(length(fits), length(parsers), label = paste(what, "number of fits"))
    p <- character()
    for (nm in names(parsers)) {
      g <- got$value$grr[[nm]]
      k <- if (inherits(g, "msa_grr")) g$fit else NA_integer_
      if (!isTRUE(k >= 1L && k <= length(fits))) {
        p <- c(p, sprintf("%s: $grr$%s is not the result of msa_grr() of one fit", what, nm))
        next
      }
      f <- fits[[k]]
      want <- acc_m4b_values(runs, parsers[[nm]])$values
      if (!identical(f$type, type)) p <- c(p, sprintf("%s, %s: type %s", what, nm, acc_m4b_show(f$type)))
      if (!identical(f$levels, lv)) p <- c(p, sprintf("%s, %s: levels %s", what, nm, acc_m4b_show(f$levels)))
      if (!identical(f$dots, list(interactions = FALSE, link = "logit"))) p <- c(p, sprintf("%s, %s: `...` %s", what, nm, acc_m4b_show(f$dots)))
      if (!is.data.frame(f$runs) || !all(c(keys, "value") %in% names(f$runs))) {
        p <- c(p, sprintf("%s, %s: the run of the fit lacks columns", what, nm))
        next
      }
      for (key in keys) if (!identical(f$runs[[key]], runs[[key]])) p <- c(p, sprintf("%s, %s: column %s of the run of the fit", what, nm, key))
      if (!identical(as.character(f$runs$value), want)) p <- c(p, sprintf("%s, %s: the run of the fit has other values than the parser", what, nm))
    }
    acc_m4a_expect_none(p, what)
    expect_true(!identical(acc_m4b_values(runs, parsers$word)$values, acc_m4b_values(runs, parsers$a)$values),
                label = "the parsers word and a differ on run 1 (test parameter)")
  }
})
