design_placeholder_conditions <- function(expr) {
  warnings <- messages <- character()
  value <- tryCatch(withCallingHandlers(expr,
    warning = function(w) { warnings <<- c(warnings, conditionMessage(w)); invokeRestart("muffleWarning") },
    message = function(m) { messages <<- c(messages, conditionMessage(m)); invokeRestart("muffleMessage") }),
    error = identity)
  list(value = value, warnings = warnings, messages = messages)
}

test_that("unknown Unicode placeholders are diagnosed once with their prompt ids", {
  items <- c(a = "{only_in_item}", b = "second")
  prompts <- c(alpha = "{Gr\u00f6\u00dfe} {Gr\u00f6\u00dfe}: {text}",
               beta = "{Gewebe.\u00e4} {\u00b5g} {Text} {text}", good = "{item_id}")
  diagnostic <- paste0("Unknown placeholders (alpha: Gr\u00f6\u00dfe; beta: Gewebe.\u00e4, \u00b5g, Text). ",
                        'Use placeholders = "keep" to retain them without a diagnostic.')
  warning <- paste0(diagnostic, ' The `placeholders` default will change to "error" in version 0.4.0.')
  kept <- msa_design(items, prompts, c(m1 = "a", m2 = "b"), reps = 2, blocks = 2,
                     order = "fixed", placeholders = "keep")
  for (stage in list(NULL, "warn", "error", "keep")) {
    args <- list(items, prompts, c(m1 = "a", m2 = "b"), reps = 2, blocks = 2, order = "fixed")
    if (!is.null(stage)) args$placeholders <- stage
    got <- design_placeholder_conditions(do.call(msa_design, args))
    expect_identical(got$messages, character())
    if (identical(stage, "error")) {
      expect_s3_class(got$value, "error")
      expect_identical(conditionMessage(got$value), diagnostic)
      expect_null(conditionCall(got$value))
      expect_identical(got$warnings, character())
    } else {
      expect_identical(got$value, kept)
      expect_identical(got$warnings, if (identical(stage, "keep")) character() else warning)
    }
  }
  # Automatic ids are assigned before validation, including character items.
  got <- design_placeholder_conditions(msa_design("x", c("{absent}", "{missing}"), "m"))
  expect_identical(length(got$warnings), 1L)
  expect_match(got$warnings, "P1: absent; P2: missing", fixed = TRUE)
  expect_error(msa_design("x", "{text}", "m", placeholders = "unknown"), "warn.*error.*keep")
})

test_that("all literal column names render independently of the diagnostic grammar", {
  # Synthetic inputs include spaces, punctuation, leading digits and Unicode.
  items <- data.frame(item_id = "a", text = "t\\1 $1\n\u00fcber", check.names = FALSE)
  items[["gene symbol"]] <- "G"
  items[["1st"]] <- 2L
  items[["a-b"]] <- "dash"
  items[["_x"]] <- TRUE
  items[["Gr\u00f6\u00dfe"]] <- "12 mm"
  items[["Gewebe.\u00e4"]] <- factor("liver")
  items[["\u00b5g"]] <- 0.5
  items[["x$"]] <- "dollar"
  template <- c(p = paste0("\u00e4\u00f6\u00fc:{gene symbol}|{1st}|{a-b}|{_x}|{Gr\u00f6\u00dfe}|",
                           "{Gewebe.\u00e4}|{\u00b5g}|{x$}|{text}|{gene symbol}"))
  expected <- "\u00e4\u00f6\u00fc:G|2|dash|TRUE|12 mm|liver|0.5|dollar|t\\1 $1\n\u00fcber|G"
  for (columns in list(names(items), rev(names(items)))) {
    for (stage in list("warn", "error", "keep", NULL)) {
      args <- list(items[, columns, drop = FALSE], template, "m", reps = 1, order = "fixed")
      if (!is.null(stage)) args$placeholders <- stage
      d <- expect_no_condition(do.call(msa_design, args))
      expect_identical(charToRaw(enc2utf8(d$prompt)), charToRaw(enc2utf8(expected)))
    }
  }
  # Latin-1 text must use character positions consistently after conversion.
  latin <- iconv(template, from = "UTF-8", to = "latin1")
  if (!anyNA(latin)) {
    d <- expect_no_condition(msa_design(items, latin, "m", reps = 1, order = "fixed"))
    expect_identical(charToRaw(enc2utf8(d$prompt)), charToRaw(enc2utf8(expected)))
  }
})

test_that("inserted values and sites in surrounding braces are never scanned again", {
  items <- data.frame(item_id = "a{text}", text = "reference", gene = "x",
                      reference = "must stay unused", x = "must stay unused", axb = "must stay unused")
  items[["a-b"]] <- "{gene symbol}"
  items[["gene symbol"]] <- "{a-b}"
  prompts <- c(nested = "Classify {{text}}: {{gene}} {a{gene}b}.",
               inserted = "{item_id} / {a-b} / {gene symbol}")
  expected <- c("Classify {reference}: {x} {axb}.", "a{text} / {gene symbol} / {a-b}")
  for (columns in list(names(items), rev(names(items)))) {
    for (stage in c("warn", "error", "keep")) {
      d <- expect_no_condition(msa_design(items[, columns], prompts, "m", reps = 1,
                                           order = "fixed", placeholders = stage))
      expect_identical(lapply(enc2utf8(d$prompt), charToRaw), lapply(expected, charToRaw))
    }
  }
})

test_that("literal braces, JSON and placeholders only in item values cause no diagnostic", {
  prompts <- c(p = '{} {1abc} {_x} {a-b} { text} {text } {.x} {"classification": "<tier>"}: {text}',
               q = "no placeholders", empty = "")
  items <- c(a = "{unknown} {{text}} {item_id}")
  expected <- c('{} {1abc} {_x} {a-b} { text} {text } {.x} {"classification": "<tier>"}: {unknown} {{text}} {item_id}',
                "no placeholders", "")
  for (stage in c("warn", "error", "keep")) {
    d <- expect_no_condition(msa_design(items, prompts, "m", reps = 1, order = "fixed", placeholders = stage))
    expect_identical(d$prompt, expected)
  }
})

test_that("missing used fields and missing templates remain NA without new conditions", {
  for (value in list(NA_character_, NA_real_, NA_integer_, NA, factor(NA_character_))) {
    items <- data.frame(item_id = "a", text = "x")
    items$field <- value
    prompts <- c(missing = NA_character_, used = "{text} {field}", unused = "{item_id}: {text}")
    for (stage in c("warn", "error", "keep")) {
      d <- expect_no_condition(msa_design(items, prompts, "m", reps = 1, order = "fixed", placeholders = stage))
      expect_identical(d$prompt, c(NA_character_, NA_character_, "a: x"))
    }
  }
  got <- design_placeholder_conditions(msa_design("x", c(missing = NA_character_, bad = "{unknown}"),
                                                    "m", reps = 1, order = "fixed"))
  expect_identical(length(got$warnings), 1L)
  expect_match(got$warnings, "bad: unknown", fixed = TRUE)
  expect_false(grepl("missing:", got$warnings, fixed = TRUE))
  expect_identical(got$value$prompt, c(NA_character_, "{unknown}"))
})
