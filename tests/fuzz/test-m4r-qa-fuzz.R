# QA / Red Team fuzz & boundary tests for M4r (fixed seed: 20261211)

qa_m4r_fuzz_conditions <- function(expr) {
  warnings <- character()
  messages <- character()
  value <- tryCatch(
    withCallingHandlers(
      expr,
      warning = function(w) {
        warnings <<- c(warnings, conditionMessage(w))
        invokeRestart("muffleWarning")
      },
      message = function(m) {
        messages <<- c(messages, conditionMessage(m))
        invokeRestart("muffleMessage")
      }
    ),
    error = function(e) e
  )
  list(value = value, warnings = warnings, messages = messages)
}

qa_m4r_levels_oracle <- function(levels) {
  x <- as.character(levels)
  dup <- unique(x[duplicated(x) & !is.na(x)])
  list(missing = anyNA(x), duplicated = dup, error = anyNA(x) || length(dup) > 0L)
}

qa_m4r_slr_oracle <- function(x, y) {
  n <- length(x)
  mx <- sum(x) / n
  my <- sum(y) / n
  sxx <- sum((x - mx)^2)
  sxy <- sum((x - mx) * (y - my))
  slope <- sxy / sxx
  intercept <- my - slope * mx
  rss <- sum((y - intercept - slope * x)^2)
  df <- n - 2L
  t_int <- if (df >= 1L && rss > 0) intercept / sqrt(rss / df * (1 / n + mx^2 / sxx)) else NA_real_
  list(intercept = intercept, slope = slope, t_intercept = t_int, sxy = sxy, rss = rss, df = df)
}

qa_m4r_rank_oracle <- function(x) {
  r <- if (is.factor(x)) match(as.character(x), levels(x)) else match(x, sort(unique(x[!is.na(x)])))
  r[is.na(x)] <- .Machine$integer.max
  r
}

qa_m4r_cond_key <- function(prompt, model) {
  k <- function(x) ifelse(is.na(x), "<NA>", paste0("=", as.character(x)))
  paste(k(prompt), k(model), sep = "||")
}

test_that("QA-M4r-FUZZ-1: randomized scale fuzzing in msa_agreement across character, numeric, integer, logical, and factor scales (seed = 20261211)", {
  set.seed(20261211L)

  base_runs <- data.frame(
    item_id = rep(sprintf("it%02d", 1:5), each = 4L),
    prompt_id = rep(c("p1", "p2"), each = 2L, times = 5L),
    model_id = rep(c("m1", "m2"), times = 10L),
    rep = rep(1:2, times = 10L),
    value = sample(c("A", "B", "C", "1", "2", "TRUE", NA_character_), 20L, replace = TRUE),
    reference = rep(c("A", "B", "C", "A", "B"), each = 4L),
    stringsAsFactors = FALSE
  )

  pool_chr <- c("A", "B", "C", "D", "", " ", 'x"y', "a/b", "aeoeue", "NaN", "NA", NA_character_)
  pool_num <- c(0, -0, 1, 2, 0.1 + 0.2, 0.3, NaN, Inf, -Inf, NA_real_)
  pool_int <- c(0L, 1L, 2L, 3L, -1L, NA_integer_)

  for (iter in seq_len(120L)) {
    kind <- sample(c("chr", "num", "int", "fct", "fct_addna", "lgl"), 1L)
    len <- sample(0:7, 1L)
    lv <- switch(
      kind,
      chr = sample(pool_chr, len, replace = TRUE),
      num = sample(pool_num, len, replace = TRUE),
      int = sample(pool_int, len, replace = TRUE),
      lgl = sample(c(TRUE, FALSE, NA), len, replace = TRUE),
      fct = factor(sample(c("A", "B", "C", NA_character_), len, replace = TRUE),
                   levels = sample(c("A", "B", "C", "D"), 4L)),
      fct_addna = addNA(factor(sample(c("A", "B", "C", NA_character_), len, replace = TRUE)))
    )

    oracle <- qa_m4r_levels_oracle(lv)
    use_ref <- (iter %% 2L == 0L) && !oracle$error && all(c("A", "B", "C") %in% as.character(lv))
    ref_arg <- if (use_ref || (oracle$error && iter %% 3L == 0L)) "reference" else NULL
    w_arg <- sample(c("unweighted", "linear", "quadratic"), 1L)
    fl_arg <- (iter %% 2L == 1L)

    res <- qa_m4r_fuzz_conditions(
      msa_agreement(base_runs, levels = lv, reference = ref_arg, weights = w_arg, fleiss = fl_arg)
    )

    if (oracle$error) {
      expect_s3_class(res$value, "error")
      expect_null(conditionCall(res$value))
      expect_identical(res$warnings, character())
      expect_identical(res$messages, character())
      msg <- conditionMessage(res$value)
      expect_match(msg, "levels", fixed = TRUE)
      for (d_entry in oracle$duplicated) {
        q <- encodeString(d_entry, quote = '"')
        hits <- gregexpr(q, msg, fixed = TRUE)[[1L]]
        n_hits <- if (hits[1L] < 0L) 0L else length(hits)
        expect_identical(n_hits, 1L)
      }
    } else {
      expect_s3_class(res$value, "msa_agreement")
      expect_identical(res$value$levels, lv)
      expect_identical(res$warnings, character())
    }
  }
})

test_that("QA-M4r-FUZZ-2: randomized extreme-exponent slope underflow and exact-zero scaled coefficient fuzzing in msa_bias against closed OLS and stats::lm (seed = 20261211)", {
  set.seed(20261211L)
  tol <- 1e-6

  for (iter in seq_len(60L)) {
    # Nonzero deviations placed strictly at reference = 0 so value = 0 + dev = dev is exact in double precision
    exp_u <- sample(c(500L, 550L, 600L, 700L), 1L)
    exp_v <- sample(c(-700L, -650L, -600L, -564L, -530L), 1L)
    u <- 2^exp_u
    v <- 2^exp_v

    is_symmetric_zero <- (iter %% 4L == 0L)
    if (is_symmetric_zero) {
      # Symmetric references around 0: c(-2, -1, 0, 1, 2) with nonzero deviations only at reference = 0
      x_scaled <- c(-2, -1, 0, 1, 2)
      k_reps0 <- sample(1:3, 1L)
      dev0 <- sample(c(-8, -4, -2, -1, 1, 2, 4, 8), k_reps0, replace = TRUE)
      dev_scaled <- list(rep(0, sample(1:2, 1L)), 0, dev0, 0, rep(0, sample(1:2, 1L)))
    } else {
      n_items <- sample(3:6, 1L)
      x_scaled <- seq(0, n_items - 1L)
      dev_scaled <- lapply(seq_len(n_items), function(i) {
        if (i == 1L) {
          k_reps <- sample(1:3, 1L)
          sample(c(-8, -4, -2, -1, 1, 2, 4, 8), k_reps, replace = TRUE)
        } else {
          rep(0, sample(1:2, 1L))
        }
      })
    }

    n_reps <- lengths(dev_scaled)
    item_id <- rep(sprintf("u%02d", seq_along(x_scaled)), n_reps)
    ref_vec <- rep(x_scaled * u, n_reps)
    dev_vec <- unlist(dev_scaled) * v
    val_vec <- ref_vec + dev_vec
    expect_identical(val_vec - ref_vec, dev_vec)

    d <- data.frame(
      item_id = item_id,
      prompt_id = "p1",
      model_id = "m1",
      rep = sequence(n_reps),
      reference = ref_vec,
      value = val_vec,
      stringsAsFactors = FALSE
    )

    res <- qa_m4r_fuzz_conditions(msa_bias(d, reference = "reference"))
    expect_s3_class(res$value, "msa_bias")
    expect_identical(res$warnings, character())

    xs_hb <- rep(x_scaled, n_reps)
    ys_hb <- unlist(dev_scaled)
    xs_im <- x_scaled
    ys_im <- vapply(dev_scaled, mean, numeric(1))

    reg_inputs <- list(
      linearity = list(x = xs_hb, y = ys_hb, label = "Handbook regression"),
      linearity_item_means = list(x = xs_im, y = ys_im, label = "Regression on item means")
    )

    for (field in names(reg_inputs)) {
      inp <- reg_inputs[[field]]
      ora <- qa_m4r_slr_oracle(inp$x, inp$y)
      lm_fit <- stats::lm(inp$y ~ inp$x)
      co <- res$value[[field]]

      expect_lte(abs(co[["intercept"]] / v - ora$intercept), tol)
      expect_lte(abs(co[["intercept"]] / v - unname(stats::coef(lm_fit)[1L])), tol)

      if (is.na(ora$t_intercept) || ora$rss <= 10 * .Machine$double.eps * sum((inp$y - mean(inp$y))^2)) {
        expect_true(is.na(co[["t_intercept"]]))
      } else {
        lm_t <- unname(suppressWarnings(summary(lm_fit))$coefficients[1L, "t value"])
        expect_lte(abs(co[["t_intercept"]] - ora$t_intercept), tol)
        expect_lte(abs(co[["t_intercept"]] - lm_t), tol)
      }

      slope_msgs <- res$messages[grepl(inp$label, res$messages, fixed = TRUE) &
                                 grepl("slope", res$messages, fixed = TRUE)]
      expect_msg <- (co[["slope"]] == 0) && (ora$sxy != 0)
      expect_length(slope_msgs, as.integer(expect_msg))
      if (expect_msg) {
        expect_match(res$value$linearity_note, trimws(slope_msgs[1L]), fixed = TRUE)
      }
    }
  }
})

test_that("QA-M4r-FUZZ-3: randomized condition-order and permutation invariance in msa_bias across character, numeric, and factor identifiers with NAs and empty conditions (seed = 20261211)", {
  set.seed(20261211L)
  tol <- 1e-10

  for (iter in seq_len(40L)) {
    id_type <- sample(c("chr", "num", "fct"), 1L)
    n_rows <- sample(18:30, 1L)
    items <- sample(sprintf("i%02d", 1:6), n_rows, replace = TRUE)
    refs <- c(i01 = 1.0, i02 = 2.0, i03 = 3.0, i04 = 4.0, i05 = 5.0, i06 = 6.0)

    if (id_type == "chr") {
      p_pool <- c("p_b", "p_A", "p_a", "p_10", "p_2", NA_character_)
      m_pool <- c("m_z", "m_A", "m_a", "m_9", "m_10", NA_character_)
      p_col <- sample(p_pool, n_rows, replace = TRUE)
      m_col <- sample(m_pool, n_rows, replace = TRUE)
    } else if (id_type == "num") {
      p_col <- sample(c(10, 2, 100, -5, NA_real_), n_rows, replace = TRUE)
      m_col <- sample(c(20, 3, 100, 0, NA_real_), n_rows, replace = TRUE)
    } else {
      p_levels <- c("p_third", "p_first", "p_second", "p_unused")
      m_levels <- c("m_beta", "m_alpha", "m_gamma", "m_unused")
      p_col <- factor(sample(c(p_levels[1:3], NA_character_), n_rows, replace = TRUE), levels = p_levels)
      m_col <- factor(sample(c(m_levels[1:3], NA_character_), n_rows, replace = TRUE), levels = m_levels)
    }

    val_col <- unname(refs[items]) + stats::rnorm(n_rows, mean = 0.2, sd = 0.1)
    # Inject a few missing responses, keeping at least 6 valid rows
    na_idx <- sample(seq_len(n_rows), min(4L, n_rows - 6L))
    val_col[na_idx] <- NA_real_

    d <- data.frame(
      item_id = items,
      prompt_id = p_col,
      model_id = m_col,
      rep = seq_len(n_rows),
      reference = unname(refs[items]),
      value = val_col,
      stringsAsFactors = FALSE
    )

    res0 <- qa_m4r_fuzz_conditions(msa_bias(d, reference = "reference"))
    expect_s3_class(res0$value, "msa_bias")
    b0 <- res0$value$by_condition

    # Verify ordering against independent rank oracle
    key_all <- qa_m4r_cond_key(d$prompt_id, d$model_id)
    first_idx <- !duplicated(key_all)
    rm_rank <- qa_m4r_rank_oracle(d$model_id)[first_idx]
    rp_rank <- qa_m4r_rank_oracle(d$prompt_id)[first_idx]
    ord <- order(rm_rank, rp_rank, method = "radix")
    expected_keys <- key_all[first_idx][ord]
    actual_keys <- qa_m4r_cond_key(b0$prompt_id, b0$model_id)
    expect_identical(actual_keys, expected_keys)
    expect_identical(sum(b0$n + b0$n_excluded), as.numeric(nrow(d)))

    # Arbitrary row permutation invariance
    perm <- sample.int(nrow(d))
    dp <- d[perm, , drop = FALSE]
    rownames(dp) <- NULL
    res_perm <- qa_m4r_fuzz_conditions(msa_bias(dp, reference = "reference"))
    expect_s3_class(res_perm$value, "msa_bias")
    b_perm <- res_perm$value$by_condition

    id_cols <- c("prompt_id", "model_id", "n", "n_excluded")
    num_cols <- setdiff(names(b0), id_cols)
    expect_identical(b_perm[id_cols], b0[id_cols])
    expect_equal(b_perm[num_cols], b0[num_cols], tolerance = tol)
    expect_identical(res_perm$messages, res0$messages)
  }
})
