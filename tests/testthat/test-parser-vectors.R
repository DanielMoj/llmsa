# Synthetic inputs; expected relations follow from scalar parsing, without RNG.
parser_vector_conditions <- function(expr) {
  got <- failures_test_conditions(expr)
  describe <- function(x) lapply(x, function(cnd) {
    list(class = class(cnd), message = conditionMessage(cnd), call = conditionCall(cnd))
  })
  list(value = got$value, warnings = describe(got$warnings), messages = describe(got$messages))
}

expect_parser_vector <- function(parser, text) {
  each <- lapply(seq_along(text), function(i) parser_vector_conditions(parser(text[i])))
  expected <- list(value = unname(do.call(c, lapply(each, `[[`, "value"))),
                   warnings = Reduce(c, lapply(each, `[[`, "warnings"), init = list()),
                   messages = Reduce(c, lapply(each, `[[`, "messages"), init = list()))
  got <- parser_vector_conditions(parser(text))
  expect_identical(got, expected)
  expect_length(got$value, length(text))
  expect_null(names(got$value))
}

test_that("text and number vectors preserve scalar types, order, missingness and conditions", {
  skip_in_cran_like_check()
  parsers <- list(parse_identity)
  for (decimal in c(".", ",")) {
    parsers <- c(parsers, list(parse_number(decimal)))
    for (stage in c("warn", "na", "first")) {
      parsers <- c(parsers, list(parse_number(decimal, stage)))
    }
  }
  for (whole in list(NULL, FALSE, TRUE)) {
    args <- list(levels = c("Amber", "Deep blue", "Blue"), aliases = list(DB = "Deep blue"))
    if (!is.null(whole)) args$whole_word <- whole
    parsers <- c(parsers, list(do.call(parse_choice, args)))
  }
  inputs <- list(c(a = " 1,25 ", b = "2 to 3", c = NA, d = "-7", e = "IC50 = 4"),
                 c("Deep blue", "DB", "Amber or Blue", "blueish", "", "  "),
                 c(first = -1.25, zero = 0, missing = NA_real_, last = 3),
                 factor(c("Deep blue", NA, "2 or 3", "Amber")),
                 c(NA_character_, NA_character_), c(NA, NA),
                 rep("Amber or Blue", 3L))
  for (parser in parsers) for (text in inputs) expect_parser_vector(parser, text)
  expect_identical(parse_identity(c(a = " A ", b = NA, c = "")), c("A", NA_character_, ""))
  expect_identical(parse_number(ambiguous = "na")(c("2", "2 or 3", NA)), c(2, NA_real_, NA_real_))
  expect_identical(parse_choice(c("A", "B"), whole_word = TRUE)(c("A", "B", "A or B")),
                   c("A", "B", NA_character_))
})

test_that("JSON and lenient vectors agree with scalar calls for numeric and factor inputs", {
  skip_in_cran_like_check()
  skip_if_not_installed("jsonlite")
  parsers <- list(parse_json_field("value"),
                  parse_lenient(c("Amber", "Blue", "4"), field = "value"),
                  parse_lenient(c("Amber", "Blue", "4"), rules = character()))
  inputs <- list(c(a = '{"value":"Blue"}', b = '{"value":4}', c = NA, d = '{"value":true}'),
                 factor(c('{"value":"Amber"}', "Blue", NA, "4")),
                 c(one = 1, four = 4, missing = NA_real_), c(NA, NA),
                 rep('{"value":"Blue"}', 3L))
  for (parser in parsers) for (text in inputs) {
    expect_parser_vector(parser, text)
    forward <- parser(text)
    expect_identical(parser(rev(text)), rev(forward))
    expect_identical(parser(rep(text, 2L)), rep(forward, 2L))
  }
  expect_identical(parsers[[1L]](c('{"value":"Blue"}', '{"value":4}')), c("Blue", "4"))
})

test_that("vector warnings retain the conditions of every affected element", {
  number <- parse_number()
  text <- c("3 or 4", "8", "1,25", NA, "2 or 3")
  got <- parser_vector_conditions(number(text))
  expect_identical(got$value, c(3, 8, 1, NA_real_, 2))
  expect_length(got$warnings, 3L)
  expect_identical(lapply(got$warnings, `[[`, "call"), rep(list(NULL), 3L))
  expect_parser_vector(number, text)
  choice <- parse_choice(c("A", "B"))
  text <- c("A or B", "B", "Aardvark", NA, "A or B")
  got <- parser_vector_conditions(choice(text))
  expect_identical(got$value, c("A", "B", "A", NA_character_, "A"))
  expect_length(got$warnings, 3L)
  expect_identical(lapply(got$warnings, `[[`, "call"), rep(list(NULL), 3L))
  expect_parser_vector(choice, text)
})
