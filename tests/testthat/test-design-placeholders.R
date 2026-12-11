design_placeholder_conditions <- function(expr) {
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

test_that("unknown Unicode placeholders are diagnosed once with their prompt ids", {
  items <- c(a = "{only_in_item}", b = "second")
  prompts <- c(alpha = "{Gr\u00f6\u00dfe} {Gr\u00f6\u00dfe}: {text}",
               beta = "{Gewebe.\u00e4} {\u00b5g} {Text} {text}", good = "{item_id}")
  # Own diagnostic contracts, not empirical reference values (BL-158).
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
      expect_identical(got$warning_calls, if (identical(stage, "keep")) list() else list(NULL))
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

test_that("missing templates and typed used fields fail before placeholder diagnostics and RNG use", {
  skip_in_cran_like_check()
  old <- llmsa:::.Random.seed_get()
  on.exit(llmsa:::.Random.seed_set(old), add = TRUE)
  set.seed(20261209L)
  before <- .Random.seed
  values <- list(c("ok", NA_character_), c(1, NA_real_), c(1, NaN), c(1L, NA_integer_),
                 c(TRUE, NA), factor(c("ok", NA)), addNA(factor(c("ok", NA))))
  for (value in values) {
    items <- data.frame(item_id = c("row_ok", "row_bad"), text = c("x", "y"))
    items$field <- value
    prompts <- c(gone = NA_character_, used = "{text} {field}", plain = "{item_id}: {text}",
                 typo = "{unrecognized}")
    for (stage in list(NULL, "warn", "error", "keep")) {
      args <- list(items, prompts, "m", seed = 42L)
      if (!is.null(stage)) args$placeholders <- stage
      got <- design_placeholder_conditions(do.call(msa_design, args))
      expect_s3_class(got$value, "error")
      expect_null(conditionCall(got$value))
      expect_identical(got$warnings, character())
      expect_identical(got$messages, character())
      msg <- conditionMessage(got$value)
      for (name in c("gone", "used", "field", "row_bad")) expect_match(msg, name, fixed = TRUE)
      for (name in c("row_ok", "plain", "typo", "unrecognized")) expect_false(grepl(name, msg, fixed = TRUE))
      expect_identical(.Random.seed, before)
    }
    unused <- expect_no_condition(msa_design(items, c(p = "{item_id}: {text}"), "m", reps = 1, order = "fixed"))
    expect_identical(unused$prompt, c("row_ok: x", "row_bad: y"))
  }
  rm(".Random.seed", envir = .GlobalEnv)
  got <- design_placeholder_conditions(msa_design("x", NA_character_, "m", seed = 42L))
  expect_s3_class(got$value, "error")
  expect_false(exists(".Random.seed", envir = .GlobalEnv, inherits = FALSE))
})

test_that("missing input errors retain automatic ids and all missing template names", {
  cases <- list(
    list(items = c("x", NA_character_), prompts = "{text}", names = c("P1", "text", "I002")),
    list(items = c(first = "x", absent = NA_character_), prompts = c(p = "{text}"), names = c("p", "text", "absent")),
    list(items = "x", prompts = c("ok", NA_character_, NA_character_), names = c("P2", "P3")),
    list(items = "x", prompts = stats::setNames(rep(NA_character_, 12L), paste0("template_", 1:12)),
         names = paste0("template_", 1:12)))
  for (cs in cases) {
    got <- design_placeholder_conditions(msa_design(cs$items, cs$prompts, "m"))
    expect_s3_class(got$value, "error")
    for (name in cs$names) expect_match(conditionMessage(got$value), name, fixed = TRUE)
    expect_identical(got$warnings, character())
  }
})

test_that("missing item lists are bounded separately for each prompt and preserve row order", {
  ids <- sprintf("item_%02d", c(15:1))
  items <- data.frame(item_id = ids, text = "text", alpha = NA_character_, beta = "ok", unused = NA)
  items$alpha[c(2, 8)] <- "ok"
  items$beta[2:3] <- NA
  templates <- c(first = "{alpha}{alpha}", second = "{beta}", third = "constant")
  got <- design_placeholder_conditions(msa_design(items, templates, "m"))
  msg <- conditionMessage(got$value)
  affected <- ids[is.na(items$alpha)]
  # Own formatting contract: the count is the total, not the omitted count.
  expect_match(msg, paste(utils::head(affected, 10L), collapse = ", "), fixed = TRUE)
  expect_match(msg, "13 affected items in total", fixed = TRUE)
  expect_match(msg, paste0("second: missing values in beta; items: ", paste(ids[2:3], collapse = ", ")), fixed = TRUE)
  for (name in c(affected[11:13], "third", "unused")) expect_false(grepl(name, msg, fixed = TRUE))
  ten <- items[is.na(items$alpha), ][1:10, ]
  msg <- conditionMessage(design_placeholder_conditions(msa_design(ten, "{alpha}", "m"))$value)
  expect_match(msg, paste(ten$item_id, collapse = ", "), fixed = TRUE)
  expect_false(grepl("in total", msg, fixed = TRUE))
})

test_that("missing-field validation follows literal sites and does not rescan inserted text", {
  items <- data.frame(item_id = c("bad_row", "ok_row"), text = c("{unused}", "NA"), unused = NA)
  for (column in c("gene symbol", "1st", "_x", "a-b", "Gr\u00f6\u00dfe")) {
    items[[column]] <- c(NA_character_, "")
    for (template in c(paste0("{{", column, "}}"), paste0('{"tier":"{', column, '}"}'))) {
      got <- design_placeholder_conditions(msa_design(items, c(test_prompt = template), "m", placeholders = "keep"))
      expect_s3_class(got$value, "error")
      for (name in c("test_prompt", column, "bad_row")) expect_match(conditionMessage(got$value), name, fixed = TRUE)
      expect_false(grepl("ok_row", conditionMessage(got$value), fixed = TRUE))
    }
  }
  prompts <- c(p = "{text}", q = '{ 1st} {a-b } {GENE SYMBOL} {"classification":"tier"}')
  got <- expect_no_condition(msa_design(items, prompts, "m", reps = 1, order = "fixed", placeholders = "keep"))
  expect_identical(got$prompt, c("{unused}", prompts[["q"]], "NA", prompts[["q"]]))
  items$text <- c("", "NA")
  got <- expect_no_condition(msa_design(items, "{text}", "m", reps = 1, order = "fixed"))
  expect_identical(got$prompt, c("", "NA"))
})

test_that("random original sites agree with the renderer about which missing columns matter", {
  skip_in_cran_like_check()
  # Synthetic property cases; the seed is a test parameter.
  old <- llmsa:::.Random.seed_get()
  on.exit(llmsa:::.Random.seed_set(old), add = TRUE)
  set.seed(20261209L)
  columns <- c("text", "gene symbol", "1st", "_x", "a-b", "Gr\u00f6\u00dfe")
  markers <- sprintf("VALUE%02dEND", seq_along(columns))
  fields <- stats::setNames(as.list(markers), columns)
  parts <- c(paste0("{", columns, "}"), paste0("{{", columns, "}}"), "{other}",
             '{"tier":"{gene symbol}"}', "{ 1st }", "}", "{", "literal")
  mismatches <- character()
  for (i in seq_len(100L)) {
    template <- paste(sample(parts, sample.int(12L, 1L), replace = TRUE), collapse = " ")
    rendered <- llmsa:::render_prompt(template, fields)
    for (j in seq_along(columns)) {
      items <- as.data.frame(fields, check.names = FALSE)
      items[[columns[j]]] <- NA_character_
      got <- design_placeholder_conditions(msa_design(items, template, "m", reps = 1,
                                                       order = "fixed", placeholders = "keep"))
      used <- grepl(markers[j], rendered, fixed = TRUE)
      same <- if (used) inherits(got$value, "error") &&
        all(vapply(c("P1", "I001", columns[j]), grepl, logical(1), x = conditionMessage(got$value), fixed = TRUE)) else
        !inherits(got$value, "error") && identical(got$value$prompt, rendered)
      if (!same || length(got$warnings) || length(got$messages)) mismatches <- c(mismatches, paste(i, columns[j]))
    }
  }
  expect_identical(mismatches, character())
})
