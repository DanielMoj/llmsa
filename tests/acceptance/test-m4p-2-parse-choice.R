# K-M4p-2: parse_choice() keeps its signature. Without whole_word the parser
# returns on every input the value of the substring mode and warns exactly where
# the word mode (whole_word = TRUE) gives another value; with whole_word passed
# the values are those of v0.2.0, without warning. Checked on inputs of the test
# form ADR-053 Nr. 3 generated for both modes (acc_m3d_choice_case() of K-M3d-2,
# number and seed from ANK-TOL.parser_cases, classes and aliases from ANK-69)
# against the parsers of the tag v0.2.0 (ANK-35), and on the fixed cases of
# docs/05 §M4p Nr. 2.2 and 2.4 against the mini-references of K-M2-3
# (acc_m2_parse_v010(), acc_m2_parse_ww()). Also checked: passing whole_word is
# detected by the factory (Nr. 2.1), the wording of the warning (Nr. 2.3) and
# inputs of length other than one (Nr. 2.5).

acc_m4p_2_variants <- c(default = "whole_word not passed", false = "whole_word = FALSE", true = "whole_word = TRUE")

# Fixed cases of Nr. 2.2 and 2.4 (test parameters): a label only inside a longer
# word (pattern "benignity"), two different classes, a class as a whole word, an
# answer without a class, and a negation.
acc_m4p_2_fixed <- c("The benignity of this variant is unclear",
                     "Benign or likely benign",
                     "Pathogenic, not benign",
                     "Classification: Likely pathogenic",
                     "Final answer - Uncertain significance.",
                     "Unable to classify this variant",
                     "not pathogenic")

test_that("K-M4p-2: parse_choice() keeps the signature of v0.2.0 (ankerRef: ANK-35)", {
  v020 <- acc_m4p_v020()
  expect_identical(acc_signature(parse_choice), acc_signature(v020$parse_choice))
})

test_that("K-M4p-2: on inputs of the test form ADR-053 Nr. 3 for both modes the parser without whole_word returns the substring value and warns exactly where the word mode differs; with whole_word passed the values are those of v0.2.0 without warning (ankerRef: ANK-TOL.parser_cases, ANK-69, ANK-35)", {
  ctx <- acc_m3d_choice_context()
  cases <- acc_m3d_cases(acc_m3d_choice_case, acc_m3d_parser_n(), acc_m3d_parser_seed(), ctx)
  expect_identical(length(cases), acc_m3d_parser_n())
  whole <- vapply(cases, `[[`, NA, "whole_word")
  expect_true(all(c(TRUE, FALSE) %in% whole))
  key <- ifelse(whole, "whole", "substring")
  sets <- list(whole = ctx$whole, substring = ctx$substring)
  v020 <- acc_m4p_v020()
  reference <- lapply(sets, function(al) {
    list(substring = v020$parse_choice(ctx$classes, aliases = as.list(al)),
         word = v020$parse_choice(ctx$classes, aliases = as.list(al), whole_word = TRUE))
  })
  substring <- lapply(seq_along(cases), function(i) reference[[key[i]]]$substring(cases[[i]]$text))
  word <- lapply(seq_along(cases), function(i) reference[[key[i]]]$word(cases[[i]]$text))
  differ <- !mapply(identical, substring, word)
  expect_true(any(differ) && any(!differ), label = "generator: inputs where both modes differ and inputs where they agree")
  parsers <- lapply(sets, function(al) acc_m4p_choice_parsers(ctx$classes, al))
  for (s in names(parsers)) {
    for (v in names(acc_m4p_2_variants)) {
      f <- parsers[[s]][[v]]
      expect_true(!acc_m4p_is_error(f$value) && is.function(f$value) && !length(f$notes),
                  label = sprintf("factory with the %s aliases, %s: a parser without condition (%s)", s, acc_m4p_2_variants[[v]],
                                  if (acc_m4p_is_error(f$value)) conditionMessage(f$value) else paste(f$notes, collapse = " | ")))
    }
  }
  for (v in names(acc_m4p_2_variants)) {
    usable <- all(vapply(parsers, function(p) is.function(p[[v]]$value), NA))
    expect_true(usable, label = sprintf("%s: parsers for both alias sets", acc_m4p_2_variants[[v]]))
    if (!usable) next
    got <- lapply(seq_along(cases), function(i) acc_m3a_conditions(parsers[[key[i]]][[v]]$value(cases[[i]]$text)))
    expected <- if (v == "true") word else substring
    warnings <- if (v == "default") as.integer(differ) else rep(0L, length(cases))
    acc_m4p_expect_calls(cases, got, expected, warnings, sprintf("test form ADR-053 Nr. 3, %s", acc_m4p_2_variants[[v]]),
                         acc_m4p_show_choice)
  }
})

test_that("K-M4p-2: on the fixed cases of Nr. 2.2 and 2.4 the values are those of the mini-references of K-M2-3, with a warning exactly where both differ and only without whole_word; a negation gives the negated class in both modes (ankerRef: ANK-69)", {
  classes <- acc_m2_classes()
  for (with_aliases in c(FALSE, TRUE)) {
    aliases <- if (with_aliases) acc_m2_aliases() else NULL
    what <- if (with_aliases) "classes and aliases of ANK-69" else "classes of ANK-69"
    v010 <- lapply(acc_m4p_2_fixed, acc_m2_parse_v010, levels = classes, aliases = if (is.null(aliases)) NULL else as.list(aliases))
    ww <- lapply(acc_m4p_2_fixed, acc_m2_parse_ww, classes = classes, aliases = aliases)
    differ <- !mapply(identical, v010, ww)
    expect_true(any(differ) && any(!differ), label = sprintf("%s: fixed cases with and without a difference of the modes", what))
    expect_identical(c(v010[[7]], ww[[7]]), c("Pathogenic", "Pathogenic"),
                     label = sprintf("%s: mini-references on the negation \"not pathogenic\" (Nr. 2.4)", what))
    parsers <- acc_m4p_choice_parsers(classes, aliases)
    cases <- lapply(acc_m4p_2_fixed, function(t) list(text = t, whole_word = FALSE))
    for (v in names(acc_m4p_2_variants)) {
      f <- parsers[[v]]$value
      expect_true(is.function(f), label = sprintf("%s, %s: parser", what, acc_m4p_2_variants[[v]]))
      if (!is.function(f)) next
      got <- lapply(acc_m4p_2_fixed, function(t) acc_m3a_conditions(f(t)))
      expected <- if (v == "true") ww else v010
      warnings <- if (v == "default") as.integer(differ) else rep(0L, length(cases))
      acc_m4p_expect_calls(cases, got, expected, warnings, sprintf("fixed cases (%s), %s", what, acc_m4p_2_variants[[v]]),
                           function(cs) encodeString(cs$text, quote = "\""))
    }
  }
})

test_that("K-M4p-2: the warning names the argument whole_word and announces the default TRUE for a later version (Nr. 2.3; ankerRef: ANK-69)", {
  parser <- parse_choice(acc_m2_classes())
  for (text in acc_m4p_2_fixed[1:3]) {
    res <- acc_m3a_conditions(parser(text))
    expect_identical(length(res$warnings), 1L, label = sprintf("\"%s\": number of warnings", text))
    expect_true(length(res$warnings) == 1L && acc_m4p_announces(res$warnings, "whole_word", "TRUE"),
                label = sprintf("\"%s\": warning names `whole_word` and the coming default TRUE (%s)", text,
                                paste(res$warnings, collapse = " | ")))
  }
})

test_that("K-M4p-2: whole_word passed by position, by name or through do.call() counts as passed: no warning, values as v0.2.0 (Nr. 2.1; ankerRef: ANK-69, ANK-35)", {
  classes <- acc_m2_classes()
  text <- acc_m4p_2_fixed[1]
  v020 <- acc_m4p_v020()
  for (ww in c(FALSE, TRUE)) {
    expected <- v020$parse_choice(classes, whole_word = ww)(text)
    built <- list(position = function() parse_choice(classes, NULL, ww),
                  name = function() parse_choice(levels = classes, whole_word = ww),
                  do_call = function() do.call(parse_choice, list(classes, whole_word = ww)))
    for (how in names(built)) {
      factory <- acc_m3a_conditions(built[[how]]())
      label <- sprintf("whole_word = %s passed by %s", ww, how)
      expect_true(is.function(factory$value) && !length(factory$notes), label = sprintf("%s: factory", label))
      if (!is.function(factory$value)) next
      res <- acc_m3a_conditions(factory$value(text))
      expect_identical(res$value, expected, label = sprintf("%s: value", label))
      expect_identical(res$notes, character(), label = sprintf("%s: conditions", label))
    }
  }
})

# Adapted in ACCEPTANCE M4b (docs/05 §M4b Nr. 3.4, ADR-069 Nr. 3 and Nr. 11): the
# inputs of length 2 expect the result per element, each element as in the
# other blocks of this file (the value of v0.2.0 in the mode of the variant, one
# warning per element where both modes differ, only without whole_word); a pair
# whose elements differ between the modes is added. NULL, length 0 and missing
# values stay checked against v0.2.0.
test_that("K-M4p-2: NULL, length 0 and missing values behave as in v0.2.0 in each variant, without warning; inputs of length 2 give the result per element (Nr. 2.5; §M4b Nr. 3.4; ankerRef: ANK-69, ANK-35)", {
  classes <- acc_m2_classes()
  aliases <- acc_m2_aliases()
  inputs <- list(NULL, character(), NA_character_, NA)
  pairs <- list(c("Benign", "Pathogenic"), c(NA, "benign"), c("likely benign", "VUS"), acc_m4p_2_fixed[2:3])
  v020 <- acc_m4p_v020()
  reference <- list(substring = v020$parse_choice(classes, as.list(aliases)),
                    word = v020$parse_choice(classes, as.list(aliases), whole_word = TRUE))
  parsers <- acc_m4p_choice_parsers(classes, aliases)
  for (v in names(acc_m4p_2_variants)) {
    f <- parsers[[v]]$value
    expect_true(is.function(f), label = sprintf("%s: parser", acc_m4p_2_variants[[v]]))
    if (!is.function(f)) next
    ref <- reference[[if (v == "true") "word" else "substring"]]
    for (x in inputs) {
      want <- acc_m3a_conditions(ref(x))
      got <- acc_m3a_conditions(f(x))
      label <- sprintf("%s, input %s", acc_m4p_2_variants[[v]], paste(deparse(x), collapse = ""))
      if (acc_m4p_is_error(want$value)) {
        expect_true(acc_m4p_is_error(got$value), label = sprintf("%s: an error as in v0.2.0", label))
      } else {
        expect_identical(got$value, want$value, label = sprintf("%s: value as in v0.2.0", label))
      }
      expect_identical(got$warnings, character(), label = sprintf("%s: warnings", label))
    }
    for (x in pairs) {
      sub <- lapply(x, reference$substring)
      word <- lapply(x, reference$word)
      want <- if (v == "true") word else sub
      warnings <- if (v == "default") sum(!mapply(identical, sub, word)) else 0L
      got <- acc_m3a_conditions(f(x))
      label <- sprintf("%s, input %s", acc_m4p_2_variants[[v]], paste(deparse(x), collapse = ""))
      expect_false(acc_m4p_is_error(got$value),
                   label = sprintf("%s: no error (%s)", label, if (acc_m4p_is_error(got$value)) conditionMessage(got$value) else "ok"))
      expect_identical(got$value, unname(do.call(c, want)), label = sprintf("%s: value per element", label))
      expect_identical(length(got$warnings), as.integer(warnings), label = sprintf("%s: one warning per element where the modes differ", label))
    }
  }
  # the added pair differs between the modes in both elements (test parameter)
  expect_true(all(!mapply(identical, lapply(acc_m4p_2_fixed[2:3], reference$substring), lapply(acc_m4p_2_fixed[2:3], reference$word))))
})
