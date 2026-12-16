test_that("lenient parsing is explicit and the empty rule set is strict", {
  # Synthetic labels and synonyms, with results derived from their spelling.
  levels <- c("Amber", "Deep blue")
  parser <- parse_lenient(levels, aliases = c(DB = "Deep blue"))
  expect_identical(parser(c("amber", "DB", "```text\nDeep blue\n```", "possibly Amber")),
                   c("Amber", "Deep blue", "Deep blue", NA_character_))
  strict <- parse_lenient(levels, aliases = c(DB = "Deep blue"), rules = character())
  expect_identical(strict(c(" Amber ", "amber", "DB", "Deep blue!")),
                   c("Amber", NA_character_, NA_character_, NA_character_))
  expect_identical(formals(msa_run)$parse, quote(parse_identity))
})

test_that("lenient factories reject malformed levels and rules before parsing", {
  skip_in_cran_like_check()
  bad_levels <- list(NULL, character(), c("A", NA), c("A", ""), c("A", "A"),
                      1:2, factor("A"), matrix("A"))
  for (levels in bad_levels) expect_error(parse_lenient(levels), "levels", fixed = TRUE)
  bad_rules <- list(NULL, NA_character_, c("case", NA), c("case", "case"),
                     "CASE", c("json", "other"), 1, list("case"), matrix("case"))
  for (rules in bad_rules) expect_error(parse_lenient("A", rules = rules), "rules", fixed = TRUE)
  expect_identical(parse_lenient("A", rules = character())("a"), NA_character_)
  expect_identical(parse_lenient("A", rules = "case")("a"), "A")
})

test_that("lenient factories validate fields and aliases even when their rules are unused", {
  skip_in_cran_like_check()
  for (field in list(character(), "", NA_character_, c("a", "b"), 1, FALSE, matrix("a"))) {
    expect_error(parse_lenient("A", field = field, rules = character()), "field", fixed = TRUE)
  }
  bad_aliases <- list("A", list("A"), c(x = "outside"), c(x = NA_character_),
                       list(x = character()), list(x = c("A", "B")), list(x = 1),
                       list(x = factor("A")), list(x = list("A")),
                       stats::setNames("A", ""), stats::setNames("A", NA_character_),
                       list(x = "A", x = "B"), c(A = "B"), c(x = TRUE), matrix("A"))
  for (aliases in bad_aliases) {
    expect_error(parse_lenient(c("A", "B"), aliases = aliases, rules = character()), "aliases", fixed = TRUE)
  }
  for (aliases in list(c(a = "A"), c(x = "A", X = "B"))) {
    expect_error(parse_lenient(c("A", "B"), aliases = aliases, rules = "case"), "aliases", fixed = TRUE)
    expect_type(parse_lenient(c("A", "B"), aliases = aliases, rules = "synonyms"), "closure")
  }
  parser <- parse_lenient(c("A", "B"), aliases = list(x = "A", X = "B"), rules = "synonyms")
  expect_identical(parser(c("x", "X", "a")), c("A", "B", NA_character_))
  expect_identical(parse_lenient("A", rules = "synonyms")("x"), NA_character_)
})

test_that("case folding preserves exact labels before using level order", {
  parser <- parse_lenient(c("Blue", "BLUE"), rules = "case")
  expect_identical(parser(c("Blue", "BLUE", "blue", "bLuE")), c("Blue", "BLUE", "Blue", "Blue"))
  reverse <- parse_lenient(c("BLUE", "Blue"), rules = "case")
  expect_identical(reverse(c("Blue", "blue")), c("Blue", "BLUE"))
  parser <- parse_lenient(c("A+B", "(Blue)"), aliases = c("x.y" = "(Blue)"))
  expect_identical(parser(c("a+b", "(BLUE)", "X.Y", "AB", "xay", "Blue")),
                   c("A+B", "(Blue)", "(Blue)", NA_character_, NA_character_, NA_character_))
})

test_that("lenient parsing trims all ASCII edge whitespace but no Unicode spaces", {
  parser <- parse_lenient("A", rules = character())
  for (space in c(" ", "\t", "\r", "\n", "\f", "\v")) {
    expect_identical(parser(paste0(space, "A", space)), "A")
  }
  expect_identical(parser(c("\u00a0A", "A\u00a0", "\u2003A\u2003")), rep(NA_character_, 3L))
  for (text in list(NULL, character(), numeric(), logical(), NA, NA_character_, NA_real_)) {
    expect_identical(parser(text), NA_character_)
  }
  expect_identical(parser(c("", " ", NA_character_)), rep(NA_character_, 3L))
})

test_that("fences use the first pair of lines starting with backticks before trimming", {
  parser <- parse_lenient(c("A", "B"), rules = "fences")
  texts <- c("intro\n```anything\nA\n```tail\nafter\n```\nB\n```",
              "```\n\rA\r\n```", "```\n\nA\n\n```",
              "```A\n```", "```\n```", "```\nA", "text ```\nA\n```",
              " ```\nA\n```", "```\nA\n ```", "```\nA\nB\n```")
  expect_identical(parser(texts), c("A", "A", "A", rep(NA_character_, 7L)))
  expect_identical(parse_lenient("A", rules = character())(texts[1L]), NA_character_)
})

test_that("JSON reading respects the first object's exact top-level scalar field", {
  skip_if_not_installed("jsonlite")
  unchanged <- c('{"value":true}', '{"value":["A"]}', '{"value":"A",}')
  parser <- parse_lenient(c("A", "B", "4", unchanged), field = "value", rules = "json")
  texts <- c('before {"note":"} { \\\"","value":" A "} after',
              '{"value":4}', '{"value":"B"} {"value":"A"}',
              '{"Value":"A"}', '{"nested":{"value":"A"}}',
              '{} {"value":"A"}', '{"value":null}', '{"value":false}',
              '{"value":{"inner":"A"}}', unchanged)
  expect_identical(parser(texts), c("A", "4", "B", rep(NA_character_, 6L), unchanged))
})

test_that("lenient rules have fixed order and compose only when selected", {
  skip_if_not_installed("jsonlite")
  rules <- c("fences", "json", "case", "synonyms")
  text <- "```{r}\n{\"value\":\"  db  \"}\n```"
  for (order in list(rules, rev(rules), rules[c(3L, 1L, 4L, 2L)])) {
    for (aliases in list(c(DB = "Deep blue"), list(DB = "Deep blue"))) {
      parser <- parse_lenient("Deep blue", field = "value", aliases = aliases, rules = order)
      expect_identical(parser(text), "Deep blue")
    }
  }
  for (rule in rules) {
    parser <- parse_lenient("Deep blue", field = "value", aliases = c(DB = "Deep blue"),
                             rules = setdiff(rules, rule))
    expect_identical(parser(text), NA_character_)
  }
  expect_identical(parse_lenient("A", rules = "json")('{"value":"A"}'), NA_character_)
})

test_that("jsonlite is needed by lenient parsing only with both json and a field", {
  # Keep the public factory intact; make only its dependency lookup unavailable.
  factory <- parse_lenient
  dependencies <- new.env(parent = environment(factory))
  dependencies$requireNamespace <- function(package, quietly = FALSE) FALSE
  environment(factory) <- dependencies
  got <- tryCatch(factory("A", field = "value"), error = identity)
  expect_s3_class(got, "error")
  expect_match(conditionMessage(got), "jsonlite", fixed = TRUE)
  expect_match(conditionMessage(got), "parse_lenient", fixed = TRUE)
  expect_null(conditionCall(got))
  expect_identical(factory("A")("a"), "A")
  expect_identical(factory("A", field = "value", rules = character())("A"), "A")
})

test_that("a code block replaces the text together with its line breaks", {
  # Specification of parse_lenient(), rule 2.2 (a): the content of the block takes the place of the text.
  # Two lines that spell a level only when joined are therefore no level.
  parser <- parse_lenient(c("Benign", "two\nlines"), rules = "fences")
  expect_identical(parser("```\nBen\nign\n```"), NA_character_)
  expect_identical(parser("```\ntwo\nlines\n```"), "two\nlines")
})

test_that("aliases that are neither a vector nor a list are rejected even with names", {
  # Rule 2.3: aliases is a named character vector or a named list. Own-output contract: the error carries no call.
  for (aliases in list(array("A", dim = 1L, dimnames = list("x")), list2env(list(x = "A")))) {
    expect_identical(names(aliases), "x")
    failures_test_error(parse_lenient("A", aliases = aliases, rules = "synonyms"), "aliases")
  }
})

test_that("errors of the lenient factory name the argument and carry no call", {
  # Rules 2.1 and 2.3: an invalid argument ends with an error that names it.
  # Own-output contract: the error carries no call.
  failures_test_error(parse_lenient(character()), "levels")
  failures_test_error(parse_lenient("A", rules = "other"), "rules")
  failures_test_error(parse_lenient("A", field = ""), "field")
  failures_test_error(parse_lenient("A", aliases = "A"), "aliases")
  failures_test_error(parse_lenient("A", aliases = c(A = "A")), "aliases")
})
