# Synthetic scales and incomplete designs for K-M4r-1 and BL-134.
m4r_agreement_conditions <- function(expr) {
  messages <- warnings <- character()
  value <- withCallingHandlers(tryCatch(expr, error = identity),
    message = function(m) {
      messages <<- c(messages, conditionMessage(m))
      invokeRestart("muffleMessage")
    }, warning = function(w) {
      warnings <<- c(warnings, conditionMessage(w))
      invokeRestart("muffleWarning")
    })
  list(value = value, messages = messages, warnings = warnings)
}

m4r_agreement_runs <- function() {
  data.frame(item_id = rep(c("i1", "i2", "i3"), each = 2L),
    prompt_id = "p", model_id = "m", rep = rep(1:2, 3),
    value = c("a", "b", "b", "b", "a", "a"),
    reference = rep(c("a", "b", "a"), each = 2L), stringsAsFactors = FALSE)
}

test_that("explicit scales reject missing and repeated text entries before any signal", {
  skip_in_cran_like_check()
  d <- m4r_agreement_runs()
  # The second element lists the duplicated labels required by the contract.
  cases <- list(
    list(c("a", "b", "a"), "a"), list(c("a", NA, "b"), character()),
    list(c("a", "b", "a", "b", "b"), c("a", "b")),
    list(c("", "a", "", "b"), ""), list(c('b"x', "a", 'b"x'), 'b"x'),
    list(c("a", "a", NA), "a"), list(c(NA, "a", NA), character()),
    list(factor(c("a", "b", "a")), "a"),
    list(factor(c("a", NA, "b")), character()),
    list(addNA(factor(c("a", NA, "b"))), character()),
    list(c(0.1 + 0.2, 0.3), "0.3"), list(c(1L, 2L, 1L), "1"),
    # ADR-066 Nr. 2.4: length one does not exempt a missing entry.
    list(NA, character()), list(NA_character_, character()),
    list(factor(NA, exclude = NULL), character()))
  refs <- list(NULL, "reference", c(i1 = "a", i2 = "b", i3 = "a"),
               unique(d[c("item_id", "reference")]))
  for (cs in cases) for (ref in refs) {
    for (w in c("unweighted", "linear", "quadratic")) for (fl in c(FALSE, TRUE)) {
      res <- m4r_agreement_conditions(msa_agreement(d, levels = cs[[1L]],
        reference = ref, weights = w, fleiss = fl))
      expect_s3_class(res$value, "error")
      expect_null(conditionCall(res$value))
      expect_match(conditionMessage(res$value), "levels", fixed = TRUE)
      expect_identical(res$messages, character())
      expect_identical(res$warnings, character())
      for (entry in cs[[2L]]) {
        hit <- gregexpr(encodeString(entry, quote = '"'), conditionMessage(res$value), fixed = TRUE)[[1L]]
        expect_identical(if (hit[1L] < 0L) 0L else length(hit), 1L)
      }
    }
  }
})

test_that("scale validation follows argument and column checks but precedes reference resolution", {
  d <- m4r_agreement_runs()
  bad <- c("a", "a")
  before <- list(list(runs = d, weights = "cubic"), list(runs = d, fleiss = NA),
                 list(runs = d[setdiff(names(d), "rep")]))
  for (args in before) {
    plain <- m4r_agreement_conditions(do.call(msa_agreement, args))
    both <- m4r_agreement_conditions(do.call(msa_agreement, c(args, list(levels = bad))))
    expect_s3_class(plain$value, "error")
    expect_identical(conditionMessage(both$value), conditionMessage(plain$value))
    expect_null(conditionCall(both$value))
  }
  for (ref in list("absent", c("a", "b"), c(i1 = "outside"),
                    data.frame(item_id = c("i1", "i1"), reference = c("a", "b")))) {
    res <- m4r_agreement_conditions(msa_agreement(d, levels = bad, reference = ref))
    expect_s3_class(res$value, "error")
    expect_match(conditionMessage(res$value), "levels", fixed = TRUE)
    expect_match(conditionMessage(res$value), '"a"', fixed = TRUE)
    expect_null(conditionCall(res$value))
    expect_identical(res$messages, character())
    expect_identical(res$warnings, character())
  }
})

test_that("valid explicit scales retain their type, order and agreement calculations", {
  skip_in_cran_like_check()
  d <- m4r_agreement_runs()
  scales <- list(c("a", "b"), c("b", "a"), c("a", "unused", "b"), c("", "a", "b"),
    factor(c("a", "b"), levels = c("b", "unused", "a")), addNA(factor(c("a", "b"))),
    c(1, 2), c(2L, 1L), c("1", "1.0", "2"), c(1, NaN, 2))
  for (lv in scales) {
    x <- d
    if (!"a" %in% as.character(lv)) x$value <- ifelse(d$value == "a", "1", "2")
    got <- msa_agreement(x, levels = lv)
    text <- msa_agreement(x, levels = as.character(lv))
    expect_identical(got$levels, lv)
    got$levels <- text$levels
    expect_identical(got, text)
  }
  expect_identical(msa_agreement(d), msa_agreement(d, levels = NULL))
  for (lv in list(character(), "a")) {
    got <- msa_agreement(d, levels = lv)
    expect_identical(got$levels, lv)
    expect_identical(got$alpha$alpha, rep(NA_real_, 4L))
    expect_identical(got$n[["missing"]], as.integer(sum(!d$value %in% lv)))
  }
})

test_that("noncrossed alpha scopes count only observed units and match pair enumeration", {
  # Explicit observed units; singleton and missing responses exercise exclusion.
  d <- data.frame(item_id = c("i1", "i1", "i1", "i2", "i2", "i3"),
    prompt_id = c("p1", "p1", "p2", "p2", "p2", "p3"),
    model_id = c("m1", "m1", "m2", "m2", "m2", "m1"), rep = c(1L, 2L, 1L, 1L, 2L, 1L),
    value = c("a", "b", "a", "b", "b", NA), stringsAsFactors = FALSE)
  groups <- list(list(1:2, 3L, 4:5, 6L), list(1:2, 3L, 4:5, 6L),
                 list(1:2, 3L, 4:5, 6L), list(1:3, 4:5, 6L))
  expected <- vapply(groups, function(scope) {
    units <- lapply(scope, function(i) d$value[i][!is.na(d$value[i])])
    units <- units[lengths(units) >= 2L]
    n <- sum(lengths(units))
    loss <- function(x) {
      pairs <- utils::combn(x, 2L)
      mean(pairs[1L, ] != pairs[2L, ])
    }
    observed <- sum(vapply(units, function(u) length(u) * loss(u), numeric(1))) / n
    1 - observed / loss(unlist(units))
  }, numeric(1))
  got <- msa_agreement(d, levels = c("a", "b"))
  expect_identical(got$alpha$n_units_excluded, c(2, 2, 2, 1))
  expect_equal(got$alpha$alpha, expected, tolerance = numeric_tolerance("arithmetic", "abs_tol"))
  expect_identical(got$repeatability[c("prompt_id", "model_id")],
    data.frame(prompt_id = c("p1", "p3", "p2"), model_id = c("m1", "m1", "m2")))
  expect_identical(vapply(got$alpha, typeof, ""),
                   c(scope = "character", alpha = "double", n_units_excluded = "double"))
})

test_that("exactly two pairable ratings define alpha while singletons contribute no pairs", {
  # One discordant pair has the same observed and expected disagreement.
  for (w in c("unweighted", "linear", "quadratic")) {
    d <- data.frame(item_id = c("pair", "pair", "single"), prompt_id = "p", model_id = "m",
      rep = c(1L, 2L, 1L), value = c("a", "b", "c"))
    got <- msa_agreement(d, levels = c("a", "b", "c"), weights = w)
    expect_identical(got$alpha$alpha, rep(0, 4L))
    expect_identical(got$alpha$n_units_excluded, rep(1, 4L))
  }
})
