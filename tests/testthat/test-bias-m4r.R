# Synthetic boundary cases; closed OLS and stats::lm() are independent oracles.
m4r_bias_conditions <- function(expr) {
  messages <- warnings <- character()
  value <- withCallingHandlers(expr,
    message = function(m) {
      messages <<- c(messages, trimws(conditionMessage(m)))
      invokeRestart("muffleMessage")
    }, warning = function(w) {
      warnings <<- c(warnings, conditionMessage(w))
      invokeRestart("muffleWarning")
    })
  list(value = value, messages = messages, warnings = warnings)
}

m4r_bias_data <- function(reference, deviations) {
  n <- lengths(deviations)
  x <- rep(reference, n)
  data.frame(item_id = rep(paste0("i", seq_along(reference)), n), prompt_id = "p", model_id = "m",
    rep = sequence(n), reference = x, value = x + unlist(deviations), stringsAsFactors = FALSE)
}

m4r_bias_slr <- function(x, y) {
  # Closed simple regression in the bounded units chosen by the test.
  n <- length(x)
  mx <- sum(x) / n
  my <- sum(y) / n
  sxx <- sum((x - mx)^2)
  slope <- sum((x - mx) * (y - my)) / sxx
  intercept <- my - slope * mx
  rss <- sum((y - intercept - slope * x)^2)
  t <- if (n > 2L && rss > 0) intercept / sqrt(rss / (n - 2L) * (1 / n + mx^2 / sxx)) else NA_real_
  c(intercept = intercept, slope = slope, t_intercept = t)
}

test_that("both bias regressions preserve intercepts and t values across slope underflow", {
  skip_in_cran_like_check()
  # Units and data are test parameters from docs/05 M4r Nr. 2, not empirical constants.
  cases <- list(
    list(x = 0:3, dev = list(1, 0, 0, 0), u = 1e200, v = 1e-200, zero = character()),
    list(x = 0:3, dev = list(c(1, 2, 6), c(0, 0), 0, c(0, 0)),
         u = 1e200, v = 1e-200, zero = character()),
    list(x = 0:3, dev = list(1, 0, 0, 0), u = 2^500, v = 2^-564, zero = character()),
    list(x = 0:1, dev = list(c(1, 1), c(0, 0)), u = 1e200, v = 1e-200, zero = character()),
    list(x = c(-1, 0, 1), dev = list(0, 1, 0), u = 1e200, v = 1e-200,
         zero = c("linearity", "linearity_item_means")),
    list(x = c(-1, 0, 1), dev = list(c(0, 0), 1, 0), u = 1e200, v = 1e-200,
         zero = "linearity_item_means"),
    list(x = c(-3, -1, 1, 3), dev = list(1, -1, -1, 1), u = 1e-200, v = 1e200,
         zero = c("linearity", "linearity_item_means")))
  labels <- c(linearity = "Handbook regression", linearity_item_means = "Regression on item means")
  tol <- numeric_tolerance("package_compare", "abs_tol")
  for (cs in cases) for (sign in c(-1, 1)) {
    dev <- lapply(cs$dev, function(y) sign * cs$v * y)
    d <- m4r_bias_data(cs$x * cs$u, dev)
    expect_identical(d$value - d$reference, unlist(dev))
    res <- m4r_bias_conditions(msa_bias(d, "reference"))
    expect_identical(res$warnings, character())
    x <- d$reference / cs$u
    y <- (d$value - d$reference) / cs$v
    groups <- split(seq_len(nrow(d)), d$item_id)
    inputs <- list(linearity = list(x = x, y = y), linearity_item_means = list(
      x = vapply(groups, function(i) x[i[1L]], numeric(1)),
      y = vapply(groups, function(i) mean(y[i]), numeric(1))))
    for (field in names(labels)) {
      xy <- inputs[[field]]
      ref <- m4r_bias_slr(xy$x, xy$y)
      lm <- stats::lm(xy$y ~ xy$x)
      expect_lte(abs(unname(stats::coef(lm)[1L]) - ref[["intercept"]]), tol)
      co <- res$value[[field]]
      expect_lte(abs(co[["intercept"]] / cs$v - ref[["intercept"]]), tol)
      if (is.na(ref[["t_intercept"]])) {
        expect_identical(co[["t_intercept"]], NA_real_)
      } else {
        expect_lte(abs(summary(lm)$coefficients[1L, "t value"] - ref[["t_intercept"]]), tol)
        expect_lte(abs(co[["t_intercept"]] - ref[["t_intercept"]]), tol)
      }
      slope_messages <- res$messages[grepl(labels[[field]], res$messages, fixed = TRUE) &
                                      grepl("slope", res$messages, fixed = TRUE)]
      expected_message <- co[["slope"]] == 0 && !field %in% cs$zero
      expect_length(slope_messages, as.integer(expected_message))
      for (msg in slope_messages) expect_match(res$value$linearity_note, msg, fixed = TRUE)
      if (cs$v == 2^-564) {
        expect_gt(abs(co[["slope"]]), 0)
        expect_lt(abs(co[["slope"]]), .Machine$double.xmin)
      } else {
        expect_identical(co[["slope"]], 0)
      }
      if (field %in% cs$zero) expect_identical(co[["t_slope"]], 0)
    }
    at_zero <- res$value$linearity_band$reference == 0
    if (any(at_zero)) {
      expect_lte(abs(res$value$linearity_band$fit[at_zero] / cs$v -
                       res$value$linearity[["intercept"]] / cs$v), tol)
    }
    if (length(cs$x) == 2L) {
      expect_match(res$value$linearity_note, "numerically zero residual spread", fixed = TRUE)
      expect_match(res$value$linearity_note, "no residual degrees of freedom", fixed = TRUE)
    }
  }
})

test_that("two constant targets explain R-squared in the same regression message", {
  cases <- list(list(dev = list(0.5, 0.5), affected = c("linearity", "linearity_item_means")),
    list(dev = list(1, 1 + 4 * .Machine$double.eps), affected = c("linearity", "linearity_item_means")),
    list(dev = list(c(0.25, 0.75), c(0.375, 0.625)), affected = "linearity_item_means"),
    list(dev = list(0.25, 0.75), affected = character()))
  labels <- c(linearity = "Handbook regression", linearity_item_means = "Regression on item means")
  sentence <- "R-squared is undefined for numerically constant targets."
  for (cs in cases) {
    res <- m4r_bias_conditions(msa_bias(m4r_bias_data(c(1, 2), cs$dev), "reference"))
    expect_identical(res$warnings, character())
    for (field in names(labels)) {
      old <- paste0(labels[[field]], " has no residual degrees of freedom; inference and the confidence band are undefined.")
      expected <- if (field %in% cs$affected) paste(old, sentence) else old
      messages <- res$messages[startsWith(res$messages, labels[[field]])]
      if (field %in% cs$affected || length(unlist(cs$dev)) == 2L || field == "linearity_item_means") {
        expect_identical(messages, expected)
        expect_match(res$value$linearity_note, expected, fixed = TRUE)
      } else {
        expect_false(any(grepl(sentence, messages, fixed = TRUE)))
      }
      if (field %in% cs$affected) expect_identical(res$value[[field]][["r_squared"]], NA_real_)
    }
  }
  # With three targets the established constant-target message remains alone.
  res <- m4r_bias_conditions(msa_bias(m4r_bias_data(1:3, rep(list(0.5), 3)), "reference"))
  expect_false(any(grepl(sentence, res$messages, fixed = TRUE)))
  expect_match(res$value$linearity_note, "numerically constant targets; R-squared, t and p are undefined", fixed = TRUE)
})

m4r_condition_data <- function() {
  # Noncrossed design with an empty condition, missing ids and a singleton in m3.
  data.frame(item_id = paste0("i", 1:13),
    prompt_id = c(rep("p2", 3), rep("p1", 2), rep(NA, 2), "p2", "p1", rep("p3", 2), NA, "p1"),
    model_id = c(rep("m2", 3), rep("m1", 4), NA, "m3", rep("m2", 2), NA, "m2"),
    rep = 1L, reference = (1:13) / 8,
    value = (1:13) / 8 + c(0.125, -0.25, 0.5, 0.25, 0.25, 0.5, 0.5, NA, 0.75, 0, 0.25, 0.125, -0.25),
    stringsAsFactors = FALSE)
}

test_that("bias conditions retain typed keys, counts and values under permutations", {
  skip_in_cran_like_check()
  original <- m4r_condition_data()
  fac <- original
  fac$prompt_id <- factor(fac$prompt_id, levels = c("p3", "p1", "p2", "unused"))
  fac$model_id <- factor(fac$model_id, levels = c("m2", "m3", "m1", "unused"))
  numeric <- original
  numeric$model_id <- unname(c(m1 = 100, m2 = 9, m3 = 10)[numeric$model_id])
  mixed_case <- original
  mixed_case$prompt_id <- c(p1 = "a", p2 = "B", p3 = "b")[mixed_case$prompt_id]
  mixed_case$model_id <- c(m1 = "b", m2 = "A", m3 = "a")[mixed_case$model_id]
  tol <- numeric_tolerance("arithmetic", "abs_tol")
  for (d in list(original, fac, numeric, mixed_case)) {
    # Enumerate observed keys independently; character ranks follow this locale.
    keys <- unique(d[c("prompt_id", "model_id")])
    rank <- function(x) if (is.factor(x)) as.integer(x) else match(x, sort(unique(x)))
    keys <- keys[order(rank(keys$model_id), rank(keys$prompt_id), na.last = TRUE), , drop = FALSE]
    rownames(keys) <- NULL
    base <- m4r_bias_conditions(msa_bias(d, "reference"))
    b <- base$value$by_condition
    expect_identical(b[c("prompt_id", "model_id")], keys)
    expect_identical(b$n + b$n_excluded, as.numeric(vapply(seq_len(nrow(keys)), function(i) {
      sum(vapply(seq_len(nrow(d)), function(j) identical(d$prompt_id[j], keys$prompt_id[i]) &&
                   identical(d$model_id[j], keys$model_id[i]), logical(1)))
    }, integer(1))))
    expect_identical(sum(b$n + b$n_excluded), as.numeric(nrow(d)))
    empty <- is.na(b$model_id) & !is.na(b$prompt_id)
    expect_identical(b$n[empty], 0)
    expect_true(all(is.na(b[empty, c("bias", "sd", "lower", "upper", "p_value")])))
    # Reorder complete groups without changing their internal summation order.
    groups <- lapply(seq_len(nrow(keys)), function(i) which(vapply(seq_len(nrow(d)), function(j) {
      identical(d$prompt_id[j], keys$prompt_id[i]) && identical(d$model_id[j], keys$model_id[i])
    }, logical(1))))
    kept <- unlist(rev(groups), use.names = FALSE)
    exact <- m4r_bias_conditions(msa_bias(d[kept, ], "reference"))
    expect_identical(exact$value$by_condition, b)
    expect_identical(exact$messages, base$messages)
    set.seed(20261214L) # Synthetic permutation seed, recorded for reproduction.
    for (i in 1:3) {
      perm <- m4r_bias_conditions(msa_bias(d[sample.int(nrow(d)), ], "reference"))
      same <- c("prompt_id", "model_id", "n", "n_excluded")
      expect_identical(perm$value$by_condition[same], b[same])
      expect_equal(perm$value$by_condition[setdiff(names(b), same)], b[setdiff(names(b), same)], tolerance = tol)
      expect_identical(perm$messages, base$messages)
    }
    labels <- paste0("Bias (prompt ", encodeString(as.character(keys$prompt_id), quote = '"'),
                     ", model ", encodeString(as.character(keys$model_id), quote = '"'), ")")
    positions <- vapply(base$messages, function(msg) {
      hit <- which(vapply(labels, function(label) startsWith(msg, label), logical(1)))
      if (length(hit)) hit else NA_integer_
    }, integer(1))
    expect_length(positions[!is.na(positions)], 2L)
    expect_false(is.unsorted(positions[!is.na(positions)], strictly = TRUE))
  }
})

test_that("a singleton under a second model keeps its keys, types and printed attribution", {
  d <- m4r_bias_data(c(0, 1, 2), list(c(0.25, -0.25), c(0.5, -0.5), 0.75))
  d$model_id <- c(rep("m1", 4), "m2")
  b <- msa_bias(d, "reference")
  row <- b$by_condition[b$by_condition$model_id == "m2", , drop = FALSE]
  expect_identical(row$prompt_id, "p")
  expect_identical(row$model_id, "m2")
  expect_identical(vapply(row, typeof, ""), c(prompt_id = "character", model_id = "character",
    n = "double", bias = "double", sd = "double", lower = "double", upper = "double",
    p_value = "double", n_excluded = "double"))
  expect_identical(row$n, 1)
  expect_identical(row$n_excluded, 0)
  expect_identical(row$bias, 0.75)
  expect_true(all(is.na(row[c("sd", "lower", "upper", "p_value")])))
  lines <- trimws(capture.output(print(b)))
  printed <- strsplit(lines[grepl("\\bm2\\b", lines)], "[[:space:]]+")
  expect_length(printed, 1L)
  # Own-output contract for the table's columns and four-decimal bias format.
  expect_identical(printed[[1L]], c("p", "m2", "1", "0.7500", "NA", "NA", "NA", "NA", "0"))
})

test_that("the confidence band ignores a positive vertex outside the reference range", {
  # q(z) = 2*z - 3*z^2 has its maximum at 1/3, to the left of [1, 2].
  q <- function(z) (1 + z)^2 - 4 * (1 / 4 + z^2)
  expect_gt(q(1 / 3), 0)
  expect_identical(q(c(1, 2)), c(-1, -8))
  for (sign in c(-1, 1)) {
    expect_true(msa_bias_in_band(sign, 1, 2, 1, 4, sort(sign * c(1, 2))))
  }
})

test_that("the residual-spread boundary includes ten machine epsilons", {
  # Symmetry gives slope one and residual norm sqrt(2)*k*eps exactly.
  eps <- .Machine$double.eps
  for (k in c(9, 10, 11)) {
    x <- c(-1, 0, 1, 0)
    y <- c(-1, k * eps, 1, -k * eps)
    residual <- sqrt(sum((y - x)^2))
    bound <- 10 * eps * sqrt(sum(y^2))
    expect_identical(residual <= bound, k <= 10)
    if (k == 10) expect_identical(residual, bound)
    f <- m4r_bias_conditions(msa_bias_regression(x, y, 0.95, "Boundary regression"))
    expect_identical(is.na(f$value$coefficients[["t_slope"]]), k <= 10)
    expect_identical(is.na(f$value$coefficients[["t_intercept"]]), k <= 10)
    expect_identical(any(grepl("numerically zero residual spread", f$messages, fixed = TRUE)), k <= 10)
    if (k <= 10) {
      expect_identical(f$value$band$lower, f$value$band$fit)
      expect_identical(f$value$band$upper, f$value$band$fit)
    }
  }
})

test_that("bias retains the supplied confidence-level class and full conflicting values", {
  d <- m4r_bias_data(c(0, 1, 2), rep(list(c(-0.25, 0.5)), 3))
  level <- structure(0.95, class = "synthetic_confidence")
  expect_identical(msa_bias(d, "reference", level = level)$level, level)
  d$reference[1:2] <- c(123456789012345, 123456789012346)
  e <- tryCatch(msa_bias(d, "reference"), error = identity)
  expect_s3_class(e, "error")
  for (v in d$reference[1:2]) expect_match(conditionMessage(e), encodeString(format(v, digits = 17, trim = TRUE), quote = '"'), fixed = TRUE)
  expect_null(conditionCall(e))
})
