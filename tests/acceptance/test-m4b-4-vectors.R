# K-M4b-4: parse_identity() and the parsers that parse_number(),
# parse_choice() in both search modes, parse_json_field() and parse_lenient()
# return give for a vector of length n >= 2 a result of length n equal to the
# concatenation of the calls per element (identical()), with the same warnings
# in the same order; for NULL, length 0 and length 1 the existing parsers
# return as in 0.3.0 (the file of ANK-38, loaded by acc_m4b_v030()). Variants:
# parse_number() in every stage with both decimal marks and without
# `ambiguous`, parse_choice() without whole_word, with FALSE and with TRUE
# (classes and aliases of ANK-69), parse_json_field(), parse_lenient() with
# three rule sets (configuration main of ANK-99). Inputs are test parameters:
# the texts of the case list and texts with numbers and classes. "The same
# warnings" compares class, message and call of each warning (ACC-12).

# The parsers of the variants built with the functions found in `env` (the
# namespace under test or the environment of 0.3.0).
acc_m4b_4_parsers <- function(env) {
  f <- function(name) get(name, envir = env, mode = "function", inherits = FALSE)
  lv <- acc_m4b_classes()
  al <- as.list(acc_m2_aliases())
  out <- list(identity = f("parse_identity"))
  for (dec in c(".", ",")) {
    out[[sprintf("parse_number(\"%s\")", dec)]] <- f("parse_number")(dec)
    for (stage in acc_m4p_stages) {
      out[[sprintf("parse_number(\"%s\", ambiguous = \"%s\")", dec, stage)]] <- f("parse_number")(dec, ambiguous = stage)
    }
  }
  out[["parse_choice() without whole_word"]] <- f("parse_choice")(lv, aliases = al)
  out[["parse_choice(whole_word = FALSE)"]] <- f("parse_choice")(lv, aliases = al, whole_word = FALSE)
  out[["parse_choice(whole_word = TRUE)"]] <- f("parse_choice")(lv, aliases = al, whole_word = TRUE)
  out[["parse_json_field(\"classification\")"]] <- f("parse_json_field")("classification")
  out
}

acc_m4b_4_lenient <- function() {
  cf <- acc_m4b_config("main")
  list("parse_lenient(), all rules" = parse_lenient(cf$levels, field = cf$field, aliases = cf$aliases),
       "parse_lenient(), no rules" = parse_lenient(cf$levels, field = cf$field, aliases = cf$aliases, rules = character()),
       "parse_lenient(), json and case" = parse_lenient(cf$levels, field = cf$field, aliases = cf$aliases, rules = c("json", "case")))
}

acc_m4b_4_texts <- function() {
  main <- vapply(Filter(function(cs) identical(cs$config, "main"), acc_m4b_cases()), function(cs) cs$text, "")
  c(main, "12.5 nM", "IC50 = 3", "1,5", "2,5", "about 3 or 4", "−2.5e3", " 7 ", "1.234,5",
    "Pathogenic, not benign", "Benign or likely benign", "likely benign", "VUS", "LB", "   ")
}

acc_m4b_4_vectors <- function() {
  list("all texts" = acc_m4b_4_texts(),
       "two numbers" = c("1", "2"),
       "NA and a number" = c(NA, "3"),
       "texts with numbers" = c("12.5 nM", "IC50 = 3"),
       "decimal commas" = c("1,5", "2,5"),
       "two classes" = c("Benign", "Pathogenic"),
       "NA and a class" = c(NA, "benign"),
       "class and alias" = c("likely benign", "VUS"),
       "named elements" = c(a = " Benign ", b = "{\"classification\": \"LP\"}", c = "1,5"),
       "missing text only" = c(NA_character_, NA_character_),
       "logical NA" = c(NA, NA),
       "one text three times" = rep("Pathogenic, not benign", 3L),
       "empty and blank" = c("", "   ", "Benign"))
}

# Findings: the call with the vector against the concatenation of the calls per
# element (values without names, warnings in the order of the elements).
acc_m4b_4_findings <- function(parser, x, what) {
  per <- lapply(seq_along(x), function(i) acc_m4b_capture(parser(x[i])))
  if (any(vapply(per, function(r) acc_m4b_is_error(r$value), NA))) {
    return(sprintf("%s: a call per element ends with an error (%s)", what,
                   acc_m4b_error_text(Find(function(r) acc_m4b_is_error(r$value), per)$value)))
  }
  want <- unname(do.call(c, lapply(per, `[[`, "value")))
  want_warn <- do.call(c, lapply(per, function(r) acc_m4b_conditions(r$warnings)))
  if (is.null(want_warn)) want_warn <- list()
  got <- acc_m4b_capture(parser(x))
  if (acc_m4b_is_error(got$value)) return(sprintf("%s: the call with the vector ends with an error: %s", what, conditionMessage(got$value)))
  p <- character()
  if (!identical(got$value, want)) p <- c(p, sprintf("%s: %s, expected %s", what, acc_m4b_show(got$value), acc_m4b_show(want)))
  got_warn <- acc_m4b_conditions(got$warnings)
  if (!identical(got_warn, want_warn)) {
    p <- c(p, sprintf("%s: warnings [%s], expected [%s]", what,
                      paste(vapply(got_warn, `[[`, "", "message"), collapse = " | "),
                      paste(vapply(want_warn, `[[`, "", "message"), collapse = " | ")))
  }
  p
}

test_that("K-M4b-4: the four existing parsers keep the signatures of 0.3.0 (Nr. 3.5; ankerRef: ANK-38)", {
  v030 <- acc_m4b_v030()
  for (fn in c("parse_identity", "parse_number", "parse_choice", "parse_json_field")) {
    expect_identical(acc_signature(get(fn, envir = asNamespace(acc_pkg))), acc_signature(get(fn, envir = v030)),
                     label = sprintf("signature of %s()", fn))
  }
})

test_that("K-M4b-4: for vectors of length n >= 2 every existing parser returns the concatenation of the calls per element, without names, with the same warnings in the same order (Nr. 3.1, Nr. 3.2; ankerRef: ANK-69, ANK-99)", {
  parsers <- acc_m4b_4_parsers(asNamespace(acc_pkg))
  vectors <- acc_m4b_4_vectors()
  findings <- character()
  for (p in names(parsers)) {
    for (v in names(vectors)) findings <- c(findings, acc_m4b_4_findings(parsers[[p]], vectors[[v]], sprintf("%s on %s", p, v)))
  }
  acc_m4a_expect_none(findings, "vectors of the existing parsers")
  # the inputs bring warnings of both transition stages (test parameter)
  warns <- function(p, x) length(acc_m4b_capture(parsers[[p]](x))$warnings)
  expect_true(warns("parse_number(\".\")", "1,5") == 1L && warns("parse_choice() without whole_word", "Pathogenic, not benign") == 1L,
              label = "elements with a transition warning")
})

test_that("K-M4b-4: for vectors of length n >= 2 the parsers of parse_lenient() return the concatenation of the calls per element and, with all rules, the values of the case list (Nr. 2.5; ankerRef: ANK-99)", {
  parsers <- acc_m4b_4_lenient()
  vectors <- acc_m4b_4_vectors()
  findings <- character()
  for (p in names(parsers)) {
    for (v in names(vectors)) findings <- c(findings, acc_m4b_4_findings(parsers[[p]], vectors[[v]], sprintf("%s on %s", p, v)))
  }
  acc_m4a_expect_none(findings, "vectors of parse_lenient()")
  main <- Filter(function(cs) identical(cs$config, "main"), acc_m4b_cases())
  all4 <- paste(acc_m4b_rules, collapse = "+")
  got <- acc_m4b_capture(parsers[["parse_lenient(), all rules"]](vapply(main, `[[`, "", "text")))
  expect_identical(got$value, unname(vapply(main, function(cs) cs$expected[[all4]], "")),
                   label = "parse_lenient() with all rules on the texts of the case list as one vector")
})

test_that("K-M4b-4: for NULL, length 0 and length 1 the existing parsers return the value of 0.3.0 with the same warnings and messages (Nr. 3.3; ankerRef: ANK-38)", {
  now <- acc_m4b_4_parsers(asNamespace(acc_pkg))
  old <- acc_m4b_4_parsers(acc_m4b_v030())
  inputs <- c(list(NULL, character(), logical(), numeric(), NA, NA_character_, NA_real_, 12.5, TRUE, factor("Benign"),
                   c(a = " Benign "), c(x = "1,5")),
              as.list(acc_m4b_4_texts()))
  findings <- character()
  for (p in names(now)) {
    for (x in inputs) {
      a <- acc_m4b_capture(now[[p]](x))
      b <- acc_m4b_capture(old[[p]](x))
      what <- sprintf("%s on %s", p, acc_m4b_show(x))
      if (acc_m4b_is_error(b$value)) {
        if (!acc_m4b_is_error(a$value)) findings <- c(findings, sprintf("%s: a value, 0.3.0 ends with an error", what))
        next
      }
      if (acc_m4b_is_error(a$value)) {
        findings <- c(findings, sprintf("%s: error %s, 0.3.0 returns %s", what, conditionMessage(a$value), acc_m4b_show(b$value)))
        next
      }
      if (!identical(a$value, b$value)) findings <- c(findings, sprintf("%s: %s, 0.3.0 returns %s", what, acc_m4b_show(a$value), acc_m4b_show(b$value)))
      if (!identical(acc_m4b_conditions(a$warnings), acc_m4b_conditions(b$warnings))) {
        findings <- c(findings, sprintf("%s: warnings differ from 0.3.0", what))
      }
      if (!identical(acc_m4b_conditions(a$messages), acc_m4b_conditions(b$messages))) {
        findings <- c(findings, sprintf("%s: messages differ from 0.3.0", what))
      }
    }
  }
  acc_m4a_expect_none(findings, "NULL, length 0 and length 1 against 0.3.0")
})

test_that("K-M4b-4: the parsers of parse_lenient() return NA_character_ for NULL, length 0 and NA (Nr. 2.5; ACC-11)", {
  for (p in names(acc_m4b_4_lenient())) {
    f <- acc_m4b_4_lenient()[[p]]
    got <- lapply(list(NULL, character(), logical(), NA, NA_character_), function(x) acc_m4b_capture(f(x))$value)
    expect_identical(got, rep(list(NA_character_), 5L), label = sprintf("%s on NULL, character(), logical(), NA, NA_character_", p))
  }
})
