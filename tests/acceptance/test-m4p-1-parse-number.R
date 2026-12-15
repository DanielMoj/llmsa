# K-M4p-1: parse_number() gains a last argument ambiguous = c("warn", "na",
# "first") (docs/05 §M4p, interface rule of docs/01 §4). On the random inputs of
# §M4p Nr. 1.8 (the test form of ADR-053 Nr. 2 plus one class per case of
# Nr. 1.5; number and seed from ANK-TOL.parser_cases) and on the case list
# ANK-95: "first" returns the value of v0.2.0 (the parser of the tag, ANK-35),
# "na" the value of the reviewer's mini-reference acc_m4p_na() (Nr. 1.1 to 1.5,
# setup-m4p.R), "warn" the value of "first" and exactly one warning where the
# two are not identical. Also checked: the default stage, the wording of the
# warning (Nr. 1.6), the inputs of K-M3d-2 in every stage (Nr. 1.7) and inputs
# of length other than one (Nr. 1.10).

# Parsers for both decimal marks; stage "default" calls the factory without
# `ambiguous`. An error of the factory is returned as the error.
acc_m4p_1_parsers <- function(stage) {
  if (identical(stage, "default")) {
    return(tryCatch(list("." = parse_number(), "," = parse_number(",")), error = function(e) e))
  }
  acc_m4p_number_parsers(stage)
}

# Expected values and numbers of warnings of a stage, given the values of
# v0.2.0 (`first`) and of the stage "na" (`na`).
acc_m4p_1_expected <- function(stage, first, na) {
  quiet <- rep(0L, length(first))
  switch(stage,
    first = list(value = first, warnings = quiet),
    na = list(value = na, warnings = quiet),
    list(value = first, warnings = as.integer(!mapply(identical, first, na))))
}

acc_m4p_1_check_stages <- function(cases, first, na, stages, what) {
  for (stage in stages) {
    parsers <- acc_m4p_1_parsers(stage)
    expect_false(acc_m4p_is_error(parsers),
                 label = sprintf("%s: parse_number() with ambiguous = \"%s\" builds a parser (%s)", what, stage,
                                 if (acc_m4p_is_error(parsers)) conditionMessage(parsers) else "ok"))
    if (acc_m4p_is_error(parsers)) next
    exp <- acc_m4p_1_expected(stage, first, na)
    got <- acc_m4p_parse_all(parsers, cases)
    acc_m4p_expect_calls(cases, got, exp$value, exp$warnings, sprintf("%s, stage %s", what, stage), acc_m4p_show_number)
  }
}

test_that("K-M4p-1: parse_number() keeps decimal and gains the last argument ambiguous = c(\"warn\", \"na\", \"first\") (ankerRef: ANK-02)", {
  snapshot <- acc_api_snapshot()$functions$parse_number
  expected <- c(lapply(snapshot, function(a) list(name = a$name, default = a$default)),
                list(list(name = "ambiguous", default = "c(\"warn\", \"na\", \"first\")")))
  expect_identical(acc_signature(parse_number), expected)
})

test_that("K-M4p-1: on the case list ANK-95 \"first\" returns the value of v0.2.0, \"na\" the fixed value, \"warn\" and the default the value of \"first\" with one warning exactly where both differ (ankerRef: ANK-95, ANK-35)", {
  cases <- acc_m4p_anchor_cases()
  # the list holds every case of Nr. 1.5 and a valid case
  expect_true(all(c(acc_m4p_number_classes, "valid") %in% vapply(cases, `[[`, "", "class")))
  first <- lapply(cases, `[[`, "v020")
  na <- lapply(cases, `[[`, "na")
  expect_true(any(!mapply(identical, first, na)) && any(mapply(identical, first, na)))
  # second evidence for the list: the parser of the tag and the mini-reference
  v020 <- acc_m4p_v020()
  expect_identical(lapply(cases, function(cs) v020$parse_number(cs$decimal)(cs$text)), first,
                   label = "values of the parser of v0.2.0 on ANK-95")
  expect_identical(lapply(cases, function(cs) acc_m4p_na(cs$text, cs$decimal)), na,
                   label = "values of the mini-reference of the stage \"na\" on ANK-95")
  acc_m4p_1_check_stages(cases, first, na, c(acc_m4p_stages, "default"), "ANK-95")
})

test_that("K-M4p-1: on the random inputs of Nr. 1.8 \"first\" returns the value of v0.2.0, \"na\" the value of the mini-reference, \"warn\" the value of \"first\" with one warning exactly where both differ (ankerRef: ANK-TOL.parser_cases, ANK-35)", {
  cases <- acc_m4p_number_cases()
  expect_identical(length(cases), acc_m3d_parser_n())
  expect_identical(length(cases), 10000L)
  kind <- vapply(cases, `[[`, "", "class")
  dec <- vapply(cases, `[[`, "", "decimal")
  # the generator covers both forms of ADR-053 Nr. 2 and every class of Nr. 1.5, each with both decimal marks
  covered <- vapply(c("one number", "no number", acc_m4p_number_classes),
                    function(k) all(c(".", ",") %in% dec[kind == k]), NA)
  expect_true(all(covered), label = sprintf("generator: forms and classes with both decimal marks (missing: %s)",
                                            paste(names(covered)[!covered], collapse = ", ")))
  na <- lapply(cases, function(cs) acc_m4p_na(cs$text, cs$decimal))
  # generator check: NA on every class input, the expected value on the test form of ADR-053 Nr. 2
  is_class <- kind %in% acc_m4p_number_classes
  class_na <- vapply(na[is_class], function(v) identical(v, NA_real_), NA)
  expect_true(all(class_na), label = sprintf("generator: mini-reference NA on every class input (exceptions: %s)",
                                             paste(vapply(utils::head(cases[is_class][!class_na], 5L), acc_m4p_show_number, ""),
                                                   collapse = "; ")))
  form_ok <- mapply(function(cs, v) if (cs$valid) isTRUE(v == cs$expected) else identical(v, NA_real_),
                    cases[!is_class], na[!is_class])
  expect_true(all(form_ok), label = "generator: mini-reference equals the expected value of the test form of ADR-053 Nr. 2")
  v020 <- acc_m4p_v020()
  reference <- list("." = v020$parse_number("."), "," = v020$parse_number(","))
  first <- lapply(cases, function(cs) reference[[cs$decimal]](cs$text))
  differ <- !mapply(identical, first, na)
  expect_true(any(differ[is_class]) && any(!differ), label = "generator: inputs where v0.2.0 and the stage \"na\" differ, and inputs where they agree")
  acc_m4p_1_check_stages(cases, first, na, acc_m4p_stages, "random inputs of Nr. 1.8")
})

test_that("K-M4p-1: the warning of \"warn\" names the argument ambiguous and announces the default \"na\" for a later version; building a parser is silent in every stage (Nr. 1.6; ankerRef: ANK-95)", {
  for (stage in c(acc_m4p_stages, "default")) {
    built <- acc_m3a_conditions(acc_m4p_1_parsers(stage))
    expect_false(acc_m4p_is_error(built$value), label = sprintf("parse_number(), stage %s: factory", stage))
    expect_identical(built$notes, character(), label = sprintf("parse_number(), stage %s: conditions of the factory", stage))
  }
  cases <- Filter(function(cs) !identical(cs$v020, cs$na), acc_m4p_anchor_cases())
  expect_true(length(cases) >= 5L)
  for (cs in cases) {
    res <- acc_m3a_conditions(parse_number(cs$decimal, ambiguous = "warn")(cs$text))
    label <- acc_m4p_show_number(cs)
    expect_identical(length(res$warnings), 1L, label = sprintf("%s: number of warnings", label))
    expect_true(length(res$warnings) == 1L && acc_m4p_announces(res$warnings, "ambiguous", "na"),
                label = sprintf("%s: warning names `ambiguous` and the coming default \"na\" (%s)", label,
                                paste(res$warnings, collapse = " | ")))
  }
})

test_that("K-M4p-1: on the inputs of K-M3d-2 every stage returns the expected value without warning (Nr. 1.7; ankerRef: ANK-TOL.parser_cases)", {
  # the default stage is "warn" (signature test above); K-M3d-2 itself runs the default parser on these inputs
  cases <- acc_m3d_cases(acc_m3d_number_case, acc_m3d_parser_n(), acc_m3d_parser_seed())
  expected <- lapply(cases, function(cs) if (cs$valid) cs$expected else NA_real_)
  for (stage in acc_m4p_stages) {
    parsers <- acc_m4p_1_parsers(stage)
    expect_false(acc_m4p_is_error(parsers), label = sprintf("K-M3d-2 inputs: parser of the stage %s", stage))
    if (acc_m4p_is_error(parsers)) next
    got <- acc_m4p_parse_all(parsers, cases)
    acc_m4p_expect_calls(cases, got, expected, rep(0L, length(cases)), sprintf("K-M3d-2 inputs, stage %s", stage),
                         function(cs) sprintf("[%s, decimal %s] %s", cs$form, cs$decimal, encodeString(format(cs$text), quote = "\"")))
  }
})

# Adapted in ACCEPTANCE M4b (docs/05 §M4b Nr. 3.4, ADR-069 Nr. 3 and Nr. 11): the
# inputs of length 2 expect the result per element, each element as in the
# other blocks of this file (stage "first" and the warning stages the value of
# v0.2.0, stage "na" the mini-reference, one warning per element where both
# differ); NULL, length 0 and missing values stay checked against v0.2.0.
test_that("K-M4p-1: NULL, length 0 and missing values behave as in v0.2.0 in every stage, without warning; inputs of length 2 give the result per element (Nr. 1.10; §M4b Nr. 3.4; ankerRef: ANK-35)", {
  inputs <- list(NULL, character(), NA_character_, NA)
  pairs <- list(c("1", "2"), c(NA, "3"), c("12.5 nM", "IC50 = 3"), c("1,5", "2,5"))
  v020 <- acc_m4p_v020()
  for (dec in c(".", ",")) {
    reference <- lapply(inputs, function(x) acc_m3a_conditions(v020$parse_number(dec)(x)))
    for (stage in c(acc_m4p_stages, "default")) {
      parsers <- acc_m4p_1_parsers(stage)
      expect_false(acc_m4p_is_error(parsers), label = sprintf("parser of the stage %s", stage))
      if (acc_m4p_is_error(parsers)) next
      for (k in seq_along(inputs)) {
        got <- acc_m3a_conditions(parsers[[dec]](inputs[[k]]))
        label <- sprintf("stage %s, decimal %s, input %s", stage, dec, paste(deparse(inputs[[k]]), collapse = ""))
        if (acc_m4p_is_error(reference[[k]]$value)) {
          expect_true(acc_m4p_is_error(got$value), label = sprintf("%s: an error as in v0.2.0", label))
        } else {
          expect_identical(got$value, reference[[k]]$value, label = sprintf("%s: value as in v0.2.0", label))
        }
        expect_identical(got$warnings, character(), label = sprintf("%s: warnings", label))
      }
      for (x in pairs) {
        first <- lapply(x, function(e) v020$parse_number(dec)(e))
        na <- lapply(x, function(e) acc_m4p_na(e, dec))
        exp <- acc_m4p_1_expected(stage, first, na)
        got <- acc_m3a_conditions(parsers[[dec]](x))
        label <- sprintf("stage %s, decimal %s, input %s", stage, dec, paste(deparse(x), collapse = ""))
        expect_false(acc_m4p_is_error(got$value),
                     label = sprintf("%s: no error (%s)", label, if (acc_m4p_is_error(got$value)) conditionMessage(got$value) else "ok"))
        expect_identical(got$value, unname(do.call(c, exp$value)), label = sprintf("%s: value per element", label))
        expect_identical(length(got$warnings), sum(exp$warnings), label = sprintf("%s: one warning per element where the stages differ", label))
      }
    }
  }
  # the pairs bring elements with and without a warning (test parameter)
  expect_true(!identical(v020$parse_number(".")("1,5"), acc_m4p_na("1,5", ".")) &&
                identical(v020$parse_number(".")("12.5 nM"), acc_m4p_na("12.5 nM", ".")))
})
