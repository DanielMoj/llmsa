# Helpers for the M4r acceptance tests (docs/05-ausbau-stufe1-2.md, K-M4r-1 to
# K-M4r-5); a setup file for the reason given in setup-acceptance.R.
#
# The comparison state is the tag done/M4q (docs/05 §M4r, line 221: "wie nach
# M4q" means the same return value under identical() and the same warnings and
# messages, where the section says nothing else (Nr. 2.7, Nr. 3.4); if the call
# ends with an error after M4q, an error suffices and the message is not
# compared). ANK-37 names the tag, its commit and the two files
# R/agreement.R and inst/templates/validation_report.Rmd, each with SHA-256,
# size and blob id. acc_m4r_m4q() reads R/agreement.R with git cat-file into a
# temporary file (never into the working tree), checks it against ANK-37 and
# sources it into an environment whose parent is the namespace under test (as
# acc_m4q_m4p() does for done/M4p). M4r changes no other file under R/ (docs/05
# §M4r, Dateien), so the helpers from other files are those of done/M4q. The
# report template of done/M4q gives the sentence for a missing result, the
# caption of the table in section 2 and the sentences of the chunk counts-note.
# Reference values come from reference/anchors/: ANK-37,
# ANK-TOL.package_compare (K-M4r-2) and ANK-TOL.arithmetic (K-M4r-2 Nr. 2.7,
# K-M4r-3 Nr. 3.2). The mini-references are written independently of R/:
# acc_m4r_levels_flaws() follows docs/05 §M4r Nr. 1.1, acc_m4r_slr() is the
# closed simple linear regression of Nr. 2.1 and 2.3, acc_m4r_condition_order()
# follows Nr. 3.1 and 3.3, acc_m4r_constant() follows Nr. 4.1. Runs, cases,
# permutations and seeds below are test parameters, not reference values.
# Interpretations of points on which the spec is silent are listed in
# orchestrator/handoff/M4r/CRITERIA.json under "open" (ACC-n).
#
# No M4r test builds the package or renders a vignette (docs/05 §M4r Nr. 5.3,
# ADR-065 Nr. 12): every M4r test file runs once per mutant in the mutation run.

acc_m4r <- new.env(parent = emptyenv())   # cache for one test run

# Comparison state done/M4q (ANK-37) ------------------------------------------------------

# A file of done/M4q in a temporary file, checked against the SHA-256 of ANK-37.
acc_m4r_m4q_file <- function(path) {
  value <- acc_anchor("ANK-37")$value
  entry <- value$files[[path]]
  if (is.null(entry)) stop("acceptance: ANK-37 lists no ", path, call. = FALSE)
  file <- acc_m1c_baseline_text(value$ref, path)
  if (!identical(acc_sha256(file), entry$sha256)) {
    unlink(file)
    stop("acceptance: ", value$ref, ":", path, " does not carry the SHA-256 of ANK-37", call. = FALSE)
  }
  file
}

acc_m4r_m4q <- function() {
  if (!is.null(acc_m4r$m4q)) return(acc_m4r$m4q)
  env <- new.env(parent = asNamespace(acc_pkg))
  file <- acc_m4r_m4q_file("R/agreement.R")
  sys.source(file, envir = env, keep.source = FALSE)
  unlink(file)
  acc_m4r$m4q <- env
  env
}

acc_m4r_m4q_template <- function() {
  if (!is.null(acc_m4r$template)) return(acc_m4r$template)
  file <- acc_m4r_m4q_file("inst/templates/validation_report.Rmd")
  lines <- readLines(file, warn = FALSE, encoding = "UTF-8")
  unlink(file)
  acc_m4r$template <- lines
  lines
}

# Calls and findings ----------------------------------------------------------------------

acc_m4r_is_error <- function(x) inherits(x, "error")

acc_m4r_show <- function(x) if (length(x)) paste(x, collapse = " | ") else "none"

# A call of `fun` with `args` through acc_m3a_conditions(): the value or the
# error, the messages and the warnings, in the order signalled.
acc_m4r_call <- function(fun, args) acc_m3a_conditions(do.call(fun, args))

# Function `name` of the package under test and of done/M4q.
acc_m4r_fun <- function(name) get(name, envir = asNamespace(acc_pkg), inherits = FALSE)
acc_m4r_m4q_fun <- function(name) get(name, envir = acc_m4r_m4q(), inherits = FALSE)

# "Wie nach M4q" for one call: findings as text (none: character()).
acc_m4r_as_m4q_problems <- function(name, args) {
  got <- acc_m4r_call(acc_m4r_fun(name), args)
  ref <- acc_m4r_call(acc_m4r_m4q_fun(name), args)
  if (acc_m4r_is_error(ref$value)) {
    return(if (acc_m4r_is_error(got$value)) character() else "returns a value where done/M4q ends with an error")
  }
  if (acc_m4r_is_error(got$value)) return(paste("ends with an error:", conditionMessage(got$value)))
  p <- character()
  if (!identical(got$value, ref$value)) p <- c(p, "value not identical to done/M4q")
  if (!identical(got$warnings, ref$warnings)) {
    p <- c(p, sprintf("warnings [%s], done/M4q [%s]", acc_m4r_show(got$warnings), acc_m4r_show(ref$warnings)))
  }
  if (!identical(got$messages, ref$messages)) {
    p <- c(p, sprintf("messages [%s], done/M4q [%s]", acc_m4r_show(got$messages), acc_m4r_show(ref$messages)))
  }
  p
}

# One expectation for a named list of findings per call (character() = none).
acc_m4r_expect_no_findings <- function(findings, what) {
  bad <- Filter(length, findings)
  examples <- utils::head(sprintf("%s: %s", names(bad), vapply(bad, paste, "", collapse = "; ")), 3L)
  expect_identical(length(bad), 0L,
                   label = sprintf("%s: calls with a finding (%d of %d; e.g. %s)", what, length(bad), length(findings),
                                   paste(examples, collapse = " || ")))
}

# K-M4r-1: levels of msa_agreement() -----------------------------------------------------

# Mini-reference of docs/05 §M4r Nr. 1.1: the entries of `levels` after
# as.character(). `missing`: an entry is NA (for a factor also an entry whose
# level is missing, addNA()); `duplicated`: every entry that stands more than
# once, each once, in the order of its first repetition.
acc_m4r_levels_flaws <- function(levels) {
  x <- as.character(levels)
  dup <- unique(x[duplicated(x) & !is.na(x)])
  list(missing = anyNA(x), duplicated = dup, error = anyNA(x) || length(dup) > 0L)
}

acc_m4r_categories <- c("A", "B", "C", "D")

# Categorical runs (test parameters): 6 items x 2 prompts x 2 models x 2
# replicates with a reference column. complete = FALSE adds five missing
# answers and two answers outside the scale, so that the items have unequal
# numbers of valid answers (Fleiss' kappa is then NA with a message).
acc_m4r_cat_runs <- function(complete = FALSE) {
  key <- paste0("cat_runs_", complete)
  if (!is.null(acc_m4r[[key]])) return(acc_m4r[[key]])
  g <- expand.grid(rep = 1:2, model = c("m01", "m02"), prompt = c("p01", "p02"), item = sprintf("i%02d", 1:6),
                   stringsAsFactors = FALSE)
  ref <- c(i01 = "A", i02 = "B", i03 = "C", i04 = "D", i05 = "B", i06 = "C")
  value <- acc_m3a_with_seed(20261210L, {
    v <- unname(ref[g$item])
    flip <- stats::runif(nrow(g)) < 0.35
    v[flip] <- sample(acc_m4r_categories, sum(flip), replace = TRUE)
    if (!complete) {
      v[sample.int(nrow(g), 5L)] <- NA
      v[sample(which(!is.na(v)), 2L)] <- "Z"
    }
    v
  })
  runs <- as_msa_runs(data.frame(block = 1L, item_id = g$item, prompt_id = g$prompt, model_id = g$model, rep = g$rep,
                                 value = value, reference = unname(ref[g$item]), stringsAsFactors = FALSE))
  acc_m4r[[key]] <- runs
  runs
}

# Numeric labels as answers (test parameter): the runs above with A to D
# written as 1 to 4, for levels given as numbers.
acc_m4r_num_runs <- function() {
  runs <- acc_m4r_cat_runs(FALSE)
  code <- c(A = "1", B = "2", C = "3", D = "4", Z = "9")
  runs$value <- unname(code[runs$value])
  runs$reference <- unname(code[runs$reference])
  runs
}

# The forms of `reference` of docs/05 K-M4r-1 ("mit und ohne reference"): not
# passed, a column name, a named vector and a data.frame.
acc_m4r_reference_forms <- function(runs) {
  r <- unique(as.data.frame(runs)[c("item_id", "reference")])
  list(none = NULL, column = "reference", vector = stats::setNames(r$reference, r$item_id),
       data_frame = data.frame(item_id = r$item_id, reference = r$reference, stringsAsFactors = FALSE))
}

acc_m4r_weights <- c("unweighted", "linear", "quadratic")

# Argument lists for every reference form in `forms`, every stage of weights and
# both values of fleiss; `levels` is passed unless pass = FALSE.
acc_m4r_agreement_grid <- function(runs, levels, pass = TRUE, forms = c("none", "column", "vector", "data_frame")) {
  refs <- acc_m4r_reference_forms(runs)
  out <- list()
  for (form in forms) {
    for (w in acc_m4r_weights) {
      for (fl in c(FALSE, TRUE)) {
        args <- list(runs)
        if (pass) args["levels"] <- list(levels)
        if (!is.null(refs[[form]])) args$reference <- refs[[form]]
        args$weights <- w
        args$fleiss <- fl
        out[[sprintf("reference %s, weights \"%s\", fleiss %s", form, w, fl)]] <- args
      }
    }
  }
  out
}

# docs/05 K-M4r-1 and §M4r Nr. 1.2 and 1.3 for one call with a flawed `levels`:
# a named error (ADR-062 Nr. 1.1) whose message names `levels` and each
# duplicated entry exactly once as encodeString(quote = '"'), conditionCall()
# NULL, and no warning or message before it. Findings as text.
acc_m4r_levels_error_findings <- function(res, levels) {
  flaws <- acc_m4r_levels_flaws(levels)
  if (!flaws$error) stop("acceptance: test levels without a missing or duplicated entry", call. = FALSE)
  p <- character()
  if (length(res$warnings)) p <- c(p, paste("warnings:", acc_m4r_show(res$warnings)))
  if (length(res$messages)) p <- c(p, paste("messages:", acc_m4r_show(res$messages)))
  if (!acc_m4r_is_error(res$value)) return(c("returns a result instead of an error", p))
  msg <- conditionMessage(res$value)
  shown <- encodeString(msg, quote = "\"")
  if (!grepl("levels", msg, fixed = TRUE)) p <- c(p, paste("the message does not name `levels`:", shown))
  for (e in flaws$duplicated) {
    q <- encodeString(e, quote = "\"")
    k <- acc_m4q_count(msg, q)
    if (k != 1L) p <- c(p, sprintf("the duplicated entry %s stands %d times in the message %s", q, k, shown))
  }
  if (!is.null(conditionCall(res$value))) p <- c(p, paste("conditionCall() is", deparse(conditionCall(res$value))[1]))
  p
}

# K-M4r-2: underflow of the slope in msa_bias() ----------------------------------------------

acc_m4r_regressions <- c(handbook = "linearity", item_means = "linearity_item_means")
acc_m4r_labels <- c(handbook = "Handbook regression", item_means = "Regression on item means")

# Mini-reference of docs/05 §M4r Nr. 2.1 and 2.3: simple linear regression of y
# on x by the closed formulas (sums around the means). Intercept and slope; the
# t value of the intercept with at least one residual degree of freedom and a
# positive residual sum of squares, else NA.
acc_m4r_slr <- function(x, y) {
  n <- length(x)
  xbar <- sum(x) / n
  ybar <- sum(y) / n
  sxx <- sum((x - xbar)^2)
  sxy <- sum((x - xbar) * (y - ybar))
  slope <- sxy / sxx
  intercept <- ybar - slope * xbar
  rss <- sum((y - intercept - slope * x)^2)
  df <- n - 2
  t <- if (df >= 1 && rss > 0) intercept / sqrt(rss / df * (1 / n + xbar^2 / sxx)) else NA_real_
  list(intercept = intercept, slope = slope, t_intercept = t, sxy = sxy, rss = rss, df = df)
}

# Second evidence (Nr. 2.3): stats::lm() on the same scaled data; the t value
# only where the mini-reference defines it.
acc_m4r_lm <- function(x, y, t_defined) {
  f <- stats::lm(y ~ x)
  t <- if (t_defined) suppressWarnings(summary(f))$coefficients[1L, "t value"] else NA_real_
  list(intercept = unname(stats::coef(f)[1L]), t_intercept = unname(t))
}

# Both NA, or both numbers within tol.
acc_m4r_near <- function(a, b, tol) {
  (is.na(a) & is.na(b)) | (!is.na(a) & !is.na(b) & abs(a - b) <= tol)
}

# Data of a case: per item its reference and its deviations (values =
# reference + deviation), one prompt and one model. exact = TRUE stops when a
# deviation is not representable beside its reference (Nr. 2.6).
acc_m4r_case_data <- function(cs, exact = TRUE) {
  n <- lengths(cs$dev)
  item <- rep(sprintf("u%02d", seq_along(cs$ref)), n)
  x <- rep(cs$ref, n)
  value <- x + unlist(cs$dev)
  d <- value - x
  if (exact && !identical(d, unlist(cs$dev))) stop("acceptance: a deviation of the case is not representable", call. = FALSE)
  list(runs = acc_m3a_runs(item, "p01", "m01", sequence(n), value),
       reference = data.frame(item_id = unique(item), reference = cs$ref, stringsAsFactors = FALSE),
       item = item, x = x, d = d)
}

# The regressions of a case on the scaled data x' = x / u and y' = y / v
# (Nr. 2.1): all single deviations, and the unweighted item means of the
# deviations at the reference of the item.
acc_m4r_scaled <- function(dat, u, v) {
  ok <- !is.na(dat$d)
  xs <- dat$x[ok] / u
  ys <- dat$d[ok] / v
  f <- factor(dat$item[ok], levels = unique(dat$item[ok]))
  list(handbook = list(x = xs, y = ys),
       item_means = list(x = as.numeric(tapply(xs, f, function(z) z[1L])), y = as.numeric(tapply(ys, f, mean))))
}

# Messages that name the regression `label` and contain the word slope
# (Nr. 2.8); no message of msa_bias() after M4q contains that word.
acc_m4r_slope_messages <- function(messages, label) {
  messages[grepl(label, messages, fixed = TRUE) & grepl("(?i)\\bslope", messages, perl = TRUE)]
}

# The sentences of a message that contain the word slope ("derselbe Satz steht
# ... in linearity_note", Nr. 2.8), whitespace normalized.
acc_m4r_slope_sentences <- function(message) {
  s <- unlist(strsplit(acc_m4r_ws(message), "(?<=[.!?])\\s+", perl = TRUE))
  s[grepl("(?i)\\bslope", s, perl = TRUE)]
}

# Underflow cases (test parameters): references, deviations per item, the units
# u and v of Nr. 2.1, and the regressions whose coefficient on the centered and
# scaled data is exactly 0 by construction (Nr. 2.8; symmetric references
# around 0 with deviations only at the reference 0).
acc_m4r_underflow_cases <- list(
  # Nr. 2.2: the reference case of QA-M3a-001.
  reference_case = list(ref = c(0, 1e200, 2e200, 3e200), dev = list(1e-200, 0, 0, 0), u = 1e200, v = 1e-200,
                        zero = character()),
  # Nr. 2.6: several different values at the item with the reference 0, so that
  # the two regressions differ.
  item_means_differ = list(ref = c(0, 1e200, 2e200, 3e200), dev = list(c(1, 2, 6) * 1e-200, c(0, 0), 0, c(0, 0)),
                           u = 1e200, v = 1e-200, zero = character()),
  # Nr. 2.6: a subnormal slope that does not become 0, v / u = 2^-1064.
  subnormal_slope = list(ref = c(0, 1, 2, 3) * 2^500, dev = list(2^-564, 0, 0, 0), u = 2^500, v = 2^-564,
                         zero = character()),
  # Nr. 2.5: two references 0 and R, two equal values per item: no residual
  # degrees of freedom on item means, zero residual spread in the handbook
  # regression; the intercept is a.
  no_residual_df = list(ref = c(0, 1e200), dev = list(c(1e-200, 1e-200), c(0, 0)), u = 1e200, v = 1e-200,
                        zero = character()),
  # Nr. 2.8: the coefficient on the scaled data is exactly 0 in both regressions.
  exact_zero = list(ref = c(-1e200, 0, 1e200), dev = list(0, 1e-200, 0), u = 1e200, v = 1e-200,
                    zero = c("handbook", "item_means")),
  # Only the handbook regression has a coefficient other than 0.
  handbook_only = list(ref = c(-1e200, 0, 1e200), dev = list(c(0, 0), 1e-200, 0), u = 1e200, v = 1e-200,
                       zero = "item_means"),
  # Tiny references and large deviations; the coefficient is exactly 0 in both
  # regressions (the data of tests/testthat/test-bias-linearity.R:224-230).
  tiny_references = list(ref = c(-3, -1, 1, 3) * 1e-200, dev = list(1e200, -1e200, -1e200, 1e200), u = 1e-200,
                         v = 1e200, zero = c("handbook", "item_means")))

# Data of the order of 1 (v = 1) and one large case with a normal slope
# (v = 1e190) for "in jedem anderen Fall" (K-M4r-2) and Nr. 2.7 (test
# parameters); `zero` as above (constant targets give the coefficient 0).
acc_m4r_regular_cases <- function() {
  if (!is.null(acc_m4r$regular)) return(acc_m4r$regular)
  cases <- acc_m3a_with_seed(20261212L, list(
    with_zero = local({
      x <- seq(0, 3, by = 0.5)
      list(ref = x, dev = lapply(x, function(r) 0.1 - 0.04 * r + stats::rnorm(3L, 0, 0.05)), v = 1, zero = character())
    }),
    unequal = local({
      x <- c(1, 2, 3.5, 4, 6)
      m <- c(1L, 3L, 2L, 4L, 2L)
      dev <- lapply(seq_along(x), function(i) 0.2 + 0.01 * x[i] + stats::rnorm(m[i], 0, 0.1))
      dev[[4L]][2L] <- NA
      list(ref = x, dev = dev, v = 1, zero = character())
    }),
    two_items = list(ref = c(1, 2), dev = list(0.25, 0.75), v = 1, zero = character()),
    constant_three = list(ref = c(1, 2, 3), dev = list(0.5, 0.5, 0.5), v = 1, zero = c("handbook", "item_means")),
    large_normal_slope = list(ref = c(0, 1, 2, 3) * 1e200, dev = list(2e190, 1e190, 3e190, 5e190), v = 1e190,
                              zero = character())))
  acc_m4r$regular <- cases
  cases
}

# msa_bias() of the package under test and of done/M4q on the same data.
acc_m4r_bias_pair <- function(runs, reference) {
  list(got = acc_m4r_call(acc_m4r_fun("msa_bias"), list(runs, reference = reference)),
       ref = acc_m4r_call(acc_m4r_m4q_fun("msa_bias"), list(runs, reference = reference)))
}

# Fields of msa_bias() as after M4q (docs/05 §M4r Nr. 2.7 and 3.4): names and
# class identical; intercept (in units of v, Nr. 2.1) and t_intercept of both
# regressions within ANK-TOL.arithmetic of done/M4q, every other element
# identical; by_condition row by row after matching prompt_id and model_id
# (acc_m4r_row_findings()); linearity_note identical unless note = FALSE;
# every other field identical.
acc_m4r_bias_findings <- function(got, ref, note = TRUE, v = 1) {
  p <- character()
  if (!identical(class(got), class(ref))) p <- c(p, sprintf("class %s", paste(class(got), collapse = "/")))
  if (!identical(names(got), names(ref))) p <- c(p, sprintf("fields %s", paste(names(got), collapse = ", ")))
  tol <- acc_m3a_arith()
  for (field in names(ref)) {
    a <- got[[field]]
    b <- ref[[field]]
    if (field %in% acc_m4r_regressions) {
      loose <- c("intercept", "t_intercept")
      if (!identical(names(a), names(b))) {
        p <- c(p, sprintf("%s: elements %s", field, paste(names(a), collapse = ", ")))
        next
      }
      if (!identical(a[setdiff(names(b), loose)], b[setdiff(names(b), loose)])) {
        p <- c(p, sprintf("%s: elements other than intercept and t_intercept differ", field))
      }
      unit <- c(v, 1)
      near <- acc_m4r_near(a[loose] / unit, b[loose] / unit, tol)
      if (!all(near)) {
        p <- c(p, sprintf("%s: %s beyond ANK-TOL.arithmetic of done/M4q (%s vs %s)", field,
                          paste(loose[!near], collapse = ", "), paste(format(a[loose], digits = 17), collapse = ", "),
                          paste(format(b[loose], digits = 17), collapse = ", ")))
      }
    } else if (field == "by_condition") {
      p <- c(p, acc_m4r_row_findings(a, b))
    } else if (field == "linearity_note") {
      if (note && !identical(a, b)) p <- c(p, sprintf("linearity_note %s, done/M4q %s", encodeString(a, quote = "\""),
                                                     encodeString(b, quote = "\"")))
    } else if (!identical(a, b)) {
      p <- c(p, sprintf("%s not identical to done/M4q", field))
    }
  }
  p
}

# K-M4r-3: order of the conditions -------------------------------------------------------------

# Key of a condition; a missing id is a value of its own.
acc_m4r_key <- function(prompt, model) {
  k <- function(x) ifelse(is.na(x), "\001NA", paste0("=", as.character(x)))
  paste(k(prompt), k(model), sep = "\r")
}

# Rank of each value of an id column in the order of docs/05 §M4r Nr. 3.1 and
# 3.3: the values in the order of sort(), for a factor in the order of its
# levels; a missing id after all values.
acc_m4r_rank <- function(x) {
  r <- if (is.factor(x)) match(as.character(x), levels(x)) else match(x, sort(unique(x[!is.na(x)])))
  r[is.na(x)] <- .Machine$integer.max
  r
}

# Mini-reference of Nr. 3.1 and 3.3: the observed conditions (missing ids
# included, no unobserved combination), ascending by model_id and within a
# model ascending by prompt_id; with the number of input rows per condition.
acc_m4r_condition_order <- function(d) {
  rp <- acc_m4r_rank(d$prompt_id)
  rm <- acc_m4r_rank(d$model_id)
  key <- acc_m4r_key(d$prompt_id, d$model_id)
  first <- !duplicated(key)
  o <- order(rm[first], rp[first], method = "radix")
  keys <- key[first][o]
  list(prompt_id = d$prompt_id[first][o], model_id = d$model_id[first][o], key = keys,
       rows = as.vector(table(factor(key, levels = keys))))
}

# The label of a condition in the messages of done/M4q (R/agreement.R of
# done/M4q, msa_bias(): prompt and model as encodeString(quote = '"')).
acc_m4r_condition_label <- function(prompt, model) {
  paste0("prompt ", encodeString(as.character(prompt), quote = "\""), ", model ",
         encodeString(as.character(model), quote = "\""))
}

# Rows of by_condition (package under test) against the rows of done/M4q after
# matching prompt_id and model_id: the same conditions, each row identical in
# every column (Nr. 3, K-M4r-3: "Jede Zeile ist nach Abgleich über prompt_id
# und model_id wie nach M4q").
acc_m4r_row_findings <- function(got, ref) {
  if (!is.data.frame(got)) return("by_condition is no data.frame")
  p <- character()
  if (!identical(names(got), names(ref))) return(sprintf("by_condition columns %s", paste(names(got), collapse = ", ")))
  kg <- acc_m4r_key(got$prompt_id, got$model_id)
  kr <- acc_m4r_key(ref$prompt_id, ref$model_id)
  if (anyDuplicated(kg) || length(kg) != length(kr) || !setequal(kg, kr)) {
    return(sprintf("by_condition has %d conditions, done/M4q %d (missing: %s; extra: %s)", length(kg), length(kr),
                   paste(gsub("\r", "/", setdiff(kr, kg)), collapse = ", "), paste(gsub("\r", "/", setdiff(kg, kr)), collapse = ", ")))
  }
  m <- match(kr, kg)
  for (i in seq_along(kr)) {
    for (col in names(ref)) {
      if (!identical(got[[col]][m[i]], ref[[col]][i])) {
        p <- c(p, sprintf("by_condition %s, column %s differs from done/M4q", gsub("\r", "/", kr[i]), col))
      }
    }
  }
  p
}

# Second evidence of Nr. 3.1 for the conditions without a missing id: the order
# of split() over prompt_id and model_id (v0.1.0) and of stats::aggregate() by
# prompt_id and model_id (tables repeatability and accuracy of msa_agreement()).
acc_m4r_oracle_orders <- function(d) {
  ok <- !is.na(d$prompt_id) & !is.na(d$model_id)
  p <- d$prompt_id[ok]
  m <- d$model_id[ok]
  s <- split(seq_along(p), list(p, m), drop = TRUE)
  first <- vapply(s, function(i) i[1L], 0L)
  a <- stats::aggregate(rep(1, length(p)), by = list(prompt_id = p, model_id = m), FUN = length)
  list(split = unname(acc_m4r_key(p[first], m[first])), aggregate = acc_m4r_key(a$prompt_id, a$model_id))
}

# Position in by_condition (rows `prompt`, `model`) of the condition a message
# names as "(prompt ..., model ...)"; NA for a message that names no condition.
acc_m4r_message_conditions <- function(messages, prompt, model) {
  labels <- paste0("(", acc_m4r_condition_label(prompt, model), ")")
  vapply(messages, function(msg) {
    hit <- which(vapply(labels, function(l) grepl(l, msg, fixed = TRUE), NA))
    if (length(hit) == 1L) hit else NA_integer_
  }, 0L, USE.NAMES = FALSE)
}

# docs/05 §M4r Nr. 3.4 for one call: the messages are those of done/M4q; the
# messages of the conditions stand in the order of by_condition (of the
# package under test) and are those of done/M4q in that order; the other
# messages keep their order of done/M4q.
acc_m4r_message_findings <- function(got, ref, by) {
  pg <- acc_m4r_message_conditions(got, by$prompt_id, by$model_id)
  pr <- acc_m4r_message_conditions(ref, by$prompt_id, by$model_id)
  p <- character()
  if (!identical(sort(got), sort(ref))) {
    p <- c(p, sprintf("messages [%s], done/M4q [%s]", acc_m4r_show(got), acc_m4r_show(ref)))
  }
  if (is.unsorted(pg[!is.na(pg)])) p <- c(p, "the messages of the conditions are not in the order of by_condition")
  expected <- ref[!is.na(pr)][order(pr[!is.na(pr)], method = "radix")]
  if (!identical(got[!is.na(pg)], expected)) {
    p <- c(p, sprintf("messages of the conditions [%s], expected [%s]", acc_m4r_show(got[!is.na(pg)]), acc_m4r_show(expected)))
  }
  if (!identical(got[is.na(pg)], ref[is.na(pr)])) p <- c(p, "the other messages differ from done/M4q")
  p
}

# Runs of K-M4r-3 (test parameters): eleven observed conditions of three
# prompts and three models with missing prompt and model ids, unobserved
# combinations, a condition without a valid pair (p02, m03), four conditions
# with numerically constant deviations (p03/m03, p01/m03, NA/m02 and p02/NA;
# one message each) and scattered missing answers. Values of the order of 1.
# The rows come in blocks whose first occurrences differ from the order of
# Nr. 3.1, so that done/M4q gives another order of the rows and of the
# messages.
acc_m4r_condition_runs <- function() {
  if (!is.null(acc_m4r$condition_runs)) return(acc_m4r$condition_runs)
  ref <- c(i01 = 0.5, i02 = 1, i03 = 1.5, i04 = 2, i05 = 2.5, i06 = 3)
  d <- acc_m3a_with_seed(20261211L, {
    block <- function(p, m, items, reps, shift) {
      g <- expand.grid(rep = seq_len(reps), item = items, stringsAsFactors = FALSE)
      data.frame(item_id = g$item, prompt_id = p, model_id = m, rep = g$rep, reference = unname(ref[g$item]),
                 value = unname(ref[g$item]) + shift + stats::rnorm(nrow(g), 0, 0.05), stringsAsFactors = FALSE)
    }
    d <- rbind(block("p02", "m02", names(ref), 2L, 0.10),
               block("p03", "m03", c("i02", "i03", "i04"), 1L, 0.15),
               block("p03", "m01", names(ref), 2L, -0.05),
               block(NA_character_, "m02", c("i03", "i04"), 1L, 0.02),
               block("p01", "m01", names(ref), 2L, 0.05),
               block("p02", "m03", c("i05", "i06"), 2L, 0.20),
               block("p02", NA_character_, c("i01", "i02", "i03"), 1L, 0.10),
               block("p01", "m02", names(ref), 1L, 0),
               block(NA_character_, NA_character_, c("i04", "i05"), 1L, 0.03),
               block("p01", "m03", c("i01", "i02"), 1L, 0),
               block(NA_character_, "m01", c("i01", "i06"), 2L, -0.02))
    key <- acc_m4r_key(d$prompt_id, d$model_id)
    constant <- key %in% acc_m4r_key(c("p03", "p01", NA, "p02"), c("m03", "m03", "m02", NA))
    empty <- key == acc_m4r_key("p02", "m03")
    d$value[constant] <- d$reference[constant] + 0.25
    d$value[empty] <- NA
    d$value[sample(which(!constant & !empty), 4L)] <- NA
    d
  })
  acc_m4r$condition_runs <- d
  d
}

# Variants of the ids (test parameters): character ids through as_msa_runs();
# factor ids whose levels are not in alphabetical order (and an unused level);
# numeric model ids whose numeric order differs from their text order.
acc_m4r_condition_variants <- function() {
  if (!is.null(acc_m4r$condition_variants)) return(acc_m4r$condition_variants)
  d <- acc_m4r_condition_runs()
  fac <- d
  fac$prompt_id <- factor(d$prompt_id, levels = c("p03", "p01", "p02"))
  fac$model_id <- factor(d$model_id, levels = c("m02", "m03", "m01", "m09"))
  num <- d
  num$model_id <- unname(c(m01 = 100, m02 = 9, m03 = 10)[d$model_id])
  v <- list(character = as_msa_runs(d), factor = fac, numeric = num)
  acc_m4r$condition_variants <- v
  v
}

# A permutation of the rows that keeps the order of the rows within each
# condition: the conditions take the positions they have in `perm`, each filled
# with its own rows in their original order (Nr. 3.2).
acc_m4r_keep_within <- function(d, perm) {
  key <- acc_m4r_key(d$prompt_id, d$model_id)
  out <- perm
  for (k in unique(key)) out[key[perm] == k] <- which(key == k)
  out
}

# Rows of a printed table that show the ids of each condition of `ids` (in that
# order): the first line after the header line that holds both ids as tokens
# (a missing id prints as <NA>; for two missing ids two such tokens). NA if no
# line shows them.
acc_m4r_print_lines <- function(out, ids) {
  tokens <- strsplit(trimws(out), "[[:space:]]+")
  header <- which(vapply(tokens, function(t) all(c("prompt_id", "model_id") %in% t), NA))
  if (!length(header)) return(rep(NA_integer_, length(ids$prompt_id)))
  shows <- function(t, p, m) {
    if (is.na(p) && is.na(m)) return(sum(t == "<NA>") >= 2L)
    (if (is.na(p)) "<NA>" else as.character(p)) %in% t && (if (is.na(m)) "<NA>" else as.character(m)) %in% t
  }
  vapply(seq_along(ids$prompt_id), function(i) {
    hit <- which(seq_along(tokens) > header[1] &
                   vapply(tokens, shows, NA, p = ids$prompt_id[i], m = ids$model_id[i]))
    if (length(hit)) hit[1] else NA_integer_
  }, 0L)
}

# K-M4r-4: R-squared with two observations ---------------------------------------------------

# docs/05 K-M4r-4, wording of the criterion (checked against the spec line in
# the test file).
acc_m4r_r2_sentence <- "R-squared is undefined for numerically constant targets."

# Mini-reference of docs/05 §M4r Nr. 4.1 (ADR-052 Nr. 17.3.2): targets with
# standard error 0 or below ten times the machine precision times the absolute
# mean are numerically constant; `ratio` is SE / (eps |mean|) for the margin of
# a test case from the bound 10.
acc_m4r_constant <- function(y) {
  n <- length(y)
  m <- sum(y) / n
  se <- sqrt(sum((y - m)^2) / (n - 1)) / sqrt(n)
  list(constant = se == 0 || se < 10 * .Machine$double.eps * abs(m), ratio = se / (.Machine$double.eps * abs(m)))
}

# Cases (test parameters): regressions with exactly two observations and
# constant, nearly constant (difference 4 eps) or clearly different targets;
# `affected` names the regressions with two observations and constant targets.
acc_m4r_two_obs_cases <- list(
  both_constant = list(ref = c(1, 2), dev = list(0.5, 0.5), affected = c("handbook", "item_means")),
  both_near_constant = list(ref = c(1, 2), dev = list(1, 1 + 4 * .Machine$double.eps), affected = c("handbook", "item_means")),
  item_means_constant = list(ref = c(1, 2), dev = list(c(0.25, 0.75), c(0.375, 0.625)), affected = "item_means"),
  not_constant = list(ref = c(1, 2), dev = list(0.25, 0.75), affected = character()),
  item_means_not_constant = list(ref = c(1, 2), dev = list(c(0.25, 0.75), c(0.5, 1)), affected = character()))

acc_m4r_regex_escape <- function(x) gsub("([][{}()+*^$|\\\\?.])", "\\\\\\1", x)

acc_m4r_ws <- function(x) trimws(gsub("[[:space:]]+", " ", x))

# The existing sentence of the regression `label` on the missing residual
# degrees of freedom (Nr. 4.2: "bleibt wortgleich"), taken from the messages
# of done/M4q: the one message that starts with the label and holds the words
# of Nr. 4.2; NA if there is none.
acc_m4r_no_df_sentence <- function(messages, label) {
  hit <- messages[startsWith(messages, label) &
                    grepl("has no residual degrees of freedom; inference and the confidence band are undefined.", messages,
                          fixed = TRUE)]
  if (length(hit) != 1L) NA_character_ else trimws(hit)
}

# K-M4r-5: section 2 of the report ---------------------------------------------------------------

# Code lines of the R chunk `label` of the template of done/M4q.
acc_m4r_chunk <- function(label) {
  lines <- acc_m4r_m4q_template()
  open <- grep(sprintf("^```\\{r[[:space:]]+%s[[:space:]]*[,}]", label), lines)
  if (length(open) != 1L) stop("acceptance: no single chunk ", label, " in the template of done/M4q", call. = FALSE)
  close <- grep("^```[[:space:]]*$", lines)
  close <- close[close > open][1]
  if (is.na(close)) stop("acceptance: chunk ", label, " of done/M4q is not closed", call. = FALSE)
  if (close == open + 1L) character() else lines[(open + 1L):(close - 1L)]
}

# The text the template of done/M4q shows for a missing result (na_text in the
# setup chunk, a Markdown emphasis) and its sentence without the marks.
acc_m4r_na_text <- function() {
  exprs <- parse(text = acc_m4r_chunk("setup"), keep.source = FALSE)
  hit <- Filter(function(e) identical(as.character(e[[2]]), "na_text"), acc_m4q_calls(exprs, "<-"))
  if (length(hit) != 1L || !is.character(hit[[1]][[3]])) {
    stop("acceptance: no single na_text assignment in the template of done/M4q", call. = FALSE)
  }
  hit[[1]][[3]]
}

acc_m4r_na_sentence <- function() {
  x <- acc_m4r_na_text()
  if (!grepl("^\\*[^*]+\\*$", x)) stop("acceptance: na_text of done/M4q is no emphasis: ", x, call. = FALSE)
  substr(x, 2L, nchar(x) - 1L)
}

# What the chunks counts and counts-note of done/M4q give for `runs`
# (docs/05 §M4r Nr. 5.1: "mit derselben Beschriftung wie nach M4q", "Der Chunk
# counts-note und seine Sätze bleiben"): the caption of the table, the table
# (cnt) and the lines counts-note prints.
acc_m4r_counts_m4q <- function(runs) {
  env <- new.env(parent = globalenv())
  env$params <- list(runs = runs)
  env$na_text <- acc_m4r_na_text()
  counts <- parse(text = acc_m4r_chunk("counts"), keep.source = FALSE)
  kables <- Filter(function(e) !is.null(e$caption), acc_m4q_calls(counts, "kable"))
  if (length(kables) != 1L) stop("acceptance: no single captioned kable() in the counts chunk of done/M4q", call. = FALSE)
  for (e in counts) eval(e, env)
  note <- utils::capture.output(for (e in parse(text = acc_m4r_chunk("counts-note"), keep.source = FALSE)) eval(e, env))
  list(caption = eval(kables[[1]]$caption, env), table = env$cnt, note = acc_m4r_ws(note[nzchar(trimws(note))]))
}

# msa_report() as HTML (default output format) with the runs and the grr object
# of the K-M3d-4 study (acc_m3d_numeric_study()), parsed with xml2; or the
# error. Once per test run.
acc_m4r_report_runs <- function() {
  if (!is.null(acc_m4r$report_runs)) return(acc_m4r$report_runs)
  study <- acc_m3d_numeric_study()
  out <- tempfile("acc-m4r-report-", fileext = ".html")
  on.exit(unlink(out), add = TRUE)
  res <- acc_m3a_conditions(msa_report(study$grr, runs = study$runs, output_file = out, quiet = TRUE))
  value <- if (acc_m4r_is_error(res$value)) res$value else xml2::read_html(out, encoding = "UTF-8")
  acc_m4r$report_runs <- value
  value
}
