parser_transition_conditions <- function(expr) {
  warnings <- messages <- character()
  warning_calls <- list()
  value <- tryCatch(withCallingHandlers(expr,
    warning = function(w) {
      warnings <<- c(warnings, conditionMessage(w))
      warning_calls[length(warning_calls) + 1L] <<- list(conditionCall(w))
      invokeRestart("muffleWarning")
    },
    message = function(m) { messages <<- c(messages, conditionMessage(m)); invokeRestart("muffleMessage") }),
    error = identity)
  list(value = value, warnings = warnings, messages = messages, warning_calls = warning_calls)
}

test_that("number stages distinguish complete expressions, signs and Unicode word boundaries", {
  skip_in_cran_like_check()
  # Synthetic grammar examples, with expectations calculated from the text.
  valid <- c("IC50 = 4.25 mg/m3" = 4.25, "value .5" = 0.5,
             "\u2212.5e\u22122" = -0.005, "a-2.5" = 2.5,
             "\u00e4-2.5" = 2.5, "\u00e4\u22122.5" = 2.5,
             "<=\t2.5" = 2.5, "<=\n2.5" = 2.5,
             "x1 y2 = +3.5e2" = 350, "12." = 12)
  invalid <- c("1,234.5", "1.2.3", "5-10", "5\u221210", "4 \u00b1 1",
               "2 x 10^3", "2 x 10\u00b3", "CYP3A4", "a_7", "1e2 3",
               "< 1", "\u2264= 2.5", "\u2265-2.5", "\u00e42.5", "..5")
  for (decimal in c(".", ",")) {
    strict <- parse_number(decimal, ambiguous = "na")
    for (i in seq_along(valid)) {
      text <- gsub(".", decimal, names(valid)[i], fixed = TRUE)
      expect_identical(expect_no_condition(strict(text)), unname(valid[i]), info = text)
    }
    for (text in invalid) {
      # Swap the two marks together, keeping mixed expressions mixed.
      if (decimal == ",") text <- chartr(".,", ",.", text)
      expect_identical(expect_no_condition(strict(text)), NA_real_, info = text)
    }
    for (text in c("no number", "", " ")) {
      for (stage in c("na", "warn", "first")) {
        expect_identical(expect_no_condition(parse_number(decimal, stage)(text)), NA_real_)
      }
    }
  }
})

test_that("number warnings occur once on every differing call and never in the factory", {
  skip_in_cran_like_check()
  # Own-output contract: the package's transition warning, not a reference value.
  message <- paste0('Ambiguous number response: the `ambiguous` default will change to "na" in version 0.4.0; ',
                    'use ambiguous = "first" to retain the first-number result.')
  for (decimal in c(".", ",")) {
    first <- expect_no_condition(parse_number(decimal, "first"))
    strict <- expect_no_condition(parse_number(decimal, "na"))
    for (make in list(function() parse_number(decimal), function() parse_number(decimal, "warn"))) {
      parser <- expect_no_condition(make())
      for (i in 1:2) {
        for (text in c("< 4", "range 4 to 7", "H2O", "IC50 = 4", "no digits", "about 4", "less than 4")) {
          old <- expect_no_condition(first(text))
          safe <- expect_no_condition(strict(text))
          result <- parser_transition_conditions(parser(text))
          expect_identical(result$value, old)
          expect_identical(result$warnings, if (identical(old, safe)) character() else message)
          expect_identical(result$warning_calls, rep(list(NULL), length(result$warnings)))
          expect_identical(result$messages, character())
        }
      }
    }
    expect_identical(first("H2O"), 2)
    expect_identical(strict("H2O"), NA_real_)
    expect_identical(first("4 to 7"), 4)
  }
  expect_error(parse_number(ambiguous = "unknown"), "warn.*na.*first")
})

test_that("number parsers preserve missing inputs and parse vectors elementwise in every stage", {
  for (stage in c("na", "warn", "first")) {
    parser <- parse_number(ambiguous = stage)
    for (text in list(NULL, character(), NA, NA_character_)) {
      expect_identical(expect_no_condition(parser(text)), NA_real_)
    }
    for (text in list(c("1", "2"), c(NA, "3"))) {
      result <- parser_transition_conditions(parser(text))
      expect_identical(result$value, unname(vapply(text, parser, numeric(1))))
      expect_identical(result$warnings, character())
      expect_identical(result$messages, character())
    }
  }
})

test_that("choice transition detection belongs to the factory and preserves both matching modes", {
  skip_in_cran_like_check()
  labels <- c("Benign", "Likely benign", "Pathogenic")
  aliases <- list(LB = "Likely benign")
  # Own-output contract: the package's transition warning, not a reference value.
  warning <- paste0("Ambiguous category response: the `whole_word` default will change to TRUE in version 0.4.0; ",
                    "pass whole_word explicitly to select a matching mode.")
  texts <- c("benignity", "Benign or likely benign", "not pathogenic", "Likely benign", "[LB]", "unclassified")
  substring <- c("Benign", "Likely benign", "Pathogenic", "Likely benign", "Likely benign", NA_character_)
  words <- c(NA_character_, NA_character_, "Pathogenic", "Likely benign", "Likely benign", NA_character_)
  parser <- expect_no_condition(parse_choice(labels, aliases))
  for (repeat_call in 1:2) {
    for (i in seq_along(texts)) {
      got <- parser_transition_conditions(parser(texts[i]))
      expect_identical(got$value, substring[i])
      expect_identical(got$warnings, if (identical(substring[i], words[i])) character() else warning)
      expect_identical(got$warning_calls, rep(list(NULL), length(got$warnings)))
      expect_identical(got$messages, character())
    }
  }
  for (whole in c(FALSE, TRUE)) {
    factories <- list(function() parse_choice(labels, aliases, whole),
                       function() parse_choice(labels, aliases, whole_word = whole),
                       function() do.call(parse_choice, list(labels, aliases, whole_word = whole)))
    expected <- if (whole) words else substring
    for (factory in factories) {
      parser <- expect_no_condition(factory())
      expect_identical(expect_no_condition(vapply(texts, parser, "", USE.NAMES = FALSE)), expected)
    }
  }
  for (bad in list(1, "FALSE", logical(), c(TRUE, FALSE), NA)) {
    rework_error(parse_choice(labels, whole_word = bad), "`whole_word` must be TRUE or FALSE.")
  }
})

test_that("whole-word choices are invariant to case and separators and preserve missing paths", {
  skip_in_cran_like_check()
  parser <- parse_choice(c("Amber", "Dark amber", "Blue"), whole_word = TRUE)
  for (separator in c(" ", "\n", "-", "_", ";")) {
    for (phrase in c("dark amber", "DARK AMBER", "Dark Amber")) {
      expect_identical(expect_no_condition(parser(gsub(" ", separator, phrase, fixed = TRUE))), "Dark amber")
    }
  }
  for (whole in list(NULL, FALSE, TRUE)) {
    args <- list(c("Amber", "Blue"))
    if (!is.null(whole)) args$whole_word <- whole
    parser <- do.call(parse_choice, args)
    for (text in list(NULL, character(), NA, NA_character_, 5, TRUE)) {
      expect_identical(expect_no_condition(parser(text)), NA_character_)
    }
    got <- parser_transition_conditions(parser(c("Amber", "Blue")))
    expect_identical(got$value, c(parser("Amber"), parser("Blue")))
    expect_identical(got$warnings, character())
    expect_identical(got$messages, character())
  }
})
