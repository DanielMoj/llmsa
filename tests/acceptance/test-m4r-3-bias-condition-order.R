# K-M4r-3 (docs/05-ausbau-stufe1-2.md, §M4r Nr. 3): msa_bias()$by_condition
# lists the observed conditions ascending by model_id and, within a model,
# ascending by prompt_id (Nr. 3.1). The order does not depend on the order of
# the rows in runs: after every permutation of the rows the same conditions
# stand in the same order, each row agreeing with the row before the
# permutation, with identical() or within ANK-TOL.arithmetic by Nr. 3.2.
# Against M4q only the order changes: each row is as after M4q after matching
# prompt_id and model_id (done/M4q, ANK-37). print() shows the conditions in
# this order. acc_m4r_condition_order() in setup-m4r.R is the mini-reference of
# Nr. 3.1 and 3.3; split() and stats::aggregate() are the second evidence for
# the conditions without a missing id. Runs, id variants and permutations are
# test parameters.

acc_m4r_3_bias <- function(runs) acc_m4r_call(acc_m4r_fun("msa_bias"), list(runs, reference = "reference"))

acc_m4r_3_keys <- function(b) acc_m4r_key(b$prompt_id, b$model_id)

test_that("K-M4r-3: by_condition lists the observed conditions ascending by model_id and within a model ascending by prompt_id, a missing id last in its column (Nr. 3.1, 3.3)", {
  for (variant in names(acc_m4r_condition_variants())) {
    d <- acc_m4r_condition_variants()[[variant]]
    want <- acc_m4r_condition_order(d)
    oracle <- acc_m4r_oracle_orders(d)
    no_na <- !is.na(want$prompt_id) & !is.na(want$model_id)
    expect_identical(want$key[no_na], oracle$split, label = sprintf("test construction (%s ids): mini-reference against split()", variant))
    expect_identical(want$key[no_na], oracle$aggregate,
                     label = sprintf("test construction (%s ids): mini-reference against stats::aggregate()", variant))
    res <- acc_m4r_3_bias(d)
    expect_false(acc_m4r_is_error(res$value), label = sprintf("%s ids: msa_bias() returns a result", variant))
    if (acc_m4r_is_error(res$value)) next
    got <- acc_m4r_3_keys(res$value$by_condition)
    expect_identical(gsub("\r", "/", got), gsub("\r", "/", want$key), label = sprintf("%s ids: conditions of by_condition in their order", variant))
  }
  d <- acc_m4r_condition_variants()$character
  old <- acc_m4r_call(acc_m4r_m4q_fun("msa_bias"), list(d, reference = "reference"))
  expect_false(identical(acc_m4r_3_keys(old$value$by_condition), acc_m4r_condition_order(d)$key),
               label = "test construction: done/M4q gives another order, so the runs discriminate")
})

test_that("K-M4r-3: after a permutation of the rows the same conditions stand in the same order, each row agreeing with the row before the permutation by Nr. 3.2", {
  tol <- acc_m3a_arith()
  ids <- c("prompt_id", "model_id", "n", "n_excluded")
  findings <- list()
  for (variant in names(acc_m4r_condition_variants())) {
    d <- acc_m4r_condition_variants()[[variant]]
    base <- acc_m4r_3_bias(d)
    if (acc_m4r_is_error(base$value)) {
      findings[[variant]] <- paste("msa_bias() ends with an error:", conditionMessage(base$value))
      next
    }
    b0 <- base$value$by_condition
    n <- nrow(d)
    perms <- acc_m3a_with_seed(20261213L, {
      free <- lapply(1:3, function(i) sample.int(n))
      kept <- lapply(1:2, function(i) acc_m4r_keep_within(d, sample.int(n)))
      c(stats::setNames(free, paste("arbitrary permutation", 1:3)), stats::setNames(kept, paste("permutation keeping the order within each condition", 1:2)))
    })
    if (variant != "character") perms <- perms[c(1L, 4L)]
    for (pn in names(perms)) {
      dp <- as.data.frame(d)[perms[[pn]], , drop = FALSE]
      rownames(dp) <- NULL
      res <- acc_m4r_3_bias(dp)
      what <- sprintf("%s ids, %s", variant, pn)
      if (acc_m4r_is_error(res$value)) {
        findings[[what]] <- paste("msa_bias() ends with an error:", conditionMessage(res$value))
        next
      }
      b1 <- res$value$by_condition
      p <- character()
      if (!identical(names(b1), names(b0)) || nrow(b1) != nrow(b0)) {
        findings[[what]] <- "by_condition has other columns or rows"
        next
      }
      if (!identical(b1[ids], b0[ids])) p <- c(p, "prompt_id, model_id, n or n_excluded differ")
      others <- setdiff(names(b0), ids)
      if (startsWith(pn, "permutation keeping")) {
        if (!identical(b1[others], b0[others])) p <- c(p, "the other columns are not identical")
      } else {
        near <- vapply(others, function(col) all(acc_m4r_near(b1[[col]], b0[[col]], tol)), NA)
        if (!all(near)) p <- c(p, paste("beyond ANK-TOL.arithmetic:", paste(others[!near], collapse = ", ")))
      }
      if (!identical(res$messages, base$messages)) p <- c(p, "the messages differ from those before the permutation")
      findings[[what]] <- p
    }
  }
  acc_m4r_expect_no_findings(findings, "by_condition after a permutation of the rows")
})

test_that("K-M4r-3: against M4q only the order changes: each row after matching prompt_id and model_id, the other fields and the messages per condition in the order of by_condition are as after M4q (Nr. 3.4)", {
  findings <- list()
  for (variant in names(acc_m4r_condition_variants())) {
    d <- acc_m4r_condition_variants()[[variant]]
    pair <- acc_m4r_bias_pair(d, "reference")
    if (acc_m4r_is_error(pair$ref$value)) stop("acceptance: done/M4q ends with an error for the ", variant, " ids", call. = FALSE)
    if (acc_m4r_is_error(pair$got$value)) {
      findings[[variant]] <- paste("msa_bias() ends with an error:", conditionMessage(pair$got$value))
      next
    }
    p <- acc_m4r_bias_findings(pair$got$value, pair$ref$value)
    p <- c(p, acc_m4r_message_findings(pair$got$messages, pair$ref$messages, pair$got$value$by_condition))
    if (!identical(pair$got$warnings, pair$ref$warnings)) p <- c(p, "warnings differ from done/M4q")
    findings[[sprintf("%s ids", variant)]] <- p
  }
  acc_m4r_expect_no_findings(findings, "msa_bias() against done/M4q")
  d <- acc_m4r_condition_variants()$character
  old <- acc_m4r_call(acc_m4r_m4q_fun("msa_bias"), list(d, reference = "reference"))
  by <- old$value$by_condition
  pos <- acc_m4r_message_conditions(old$messages, by$prompt_id, by$model_id)
  expect_identical(sum(!is.na(pos)), 4L, label = "test construction: done/M4q gives one message for each of the four constant conditions")
})

test_that("K-M4r-3: by_condition holds exactly the observed conditions, also one without a valid pair, and n + n_excluded equals the input rows overall and per condition (Nr. 3.3)", {
  for (variant in names(acc_m4r_condition_variants())) {
    d <- acc_m4r_condition_variants()[[variant]]
    want <- acc_m4r_condition_order(d)
    res <- acc_m4r_3_bias(d)
    expect_false(acc_m4r_is_error(res$value), label = sprintf("%s ids: msa_bias() returns a result", variant))
    if (acc_m4r_is_error(res$value)) next
    b <- res$value$by_condition
    keys <- acc_m4r_3_keys(b)
    expect_identical(sort(gsub("\r", "/", keys)), sort(gsub("\r", "/", want$key)),
                     label = sprintf("%s ids: the set of conditions of by_condition", variant))
    rows <- want$rows[match(keys, want$key)]
    expect_identical(as.numeric(b$n + b$n_excluded), as.numeric(rows), label = sprintf("%s ids: n + n_excluded per condition", variant))
    expect_identical(sum(b$n + b$n_excluded), as.numeric(nrow(d)), label = sprintf("%s ids: n + n_excluded over all conditions", variant))
    o <- res$value$overall
    expect_identical(as.numeric(o[["n"]] + o[["n_excluded"]]), as.numeric(nrow(d)), label = sprintf("%s ids: n + n_excluded overall", variant))
    empty <- keys == acc_m4r_key("p02", if (variant == "numeric") 10 else "m03")
    expect_identical(as.numeric(b$n[empty]), 0, label = sprintf("%s ids: the condition without a valid pair has a row with n = 0", variant))
  }
})

test_that("K-M4r-3: print() shows the conditions in the order of by_condition", {
  for (variant in c("character", "factor")) {
    d <- acc_m4r_condition_variants()[[variant]]
    want <- acc_m4r_condition_order(d)
    res <- acc_m4r_3_bias(d)
    expect_false(acc_m4r_is_error(res$value), label = sprintf("%s ids: msa_bias() returns a result", variant))
    if (acc_m4r_is_error(res$value)) next
    out <- utils::capture.output(print(res$value))
    lines <- acc_m4r_print_lines(out, want)
    expect_false(anyNA(lines), label = sprintf("%s ids: every condition is printed", variant))
    if (anyNA(lines)) next
    expect_false(is.unsorted(lines, strictly = TRUE), label = sprintf("%s ids: printed lines of the conditions in the order of Nr. 3.1", variant))
  }
})
