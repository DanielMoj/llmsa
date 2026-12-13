# QA / Red Team fuzz & property tests for M4a (fixed seed: 20261213)

qa_m4a_fuzz_conditions <- function(expr) {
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

qa_m4a_codes <- c(
  "not_run", "timeout", "backend_error", "ok", "truncated",
  "content_filter", "empty", "refusal", "out_of_scale",
  "ambiguous", "parse_error"
)

qa_m4a_content_codes <- c(
  "ok", "truncated", "content_filter", "empty",
  "refusal", "out_of_scale", "ambiguous", "parse_error"
)

qa_m4a_ws_only <- function(x) {
  ws_class <- paste0("[", rawToChar(as.raw(c(32L, 9L, 13L, 10L))), "]")
  !is.na(x) && !nzchar(gsub(ws_class, "", x, perl = TRUE))
}

# Independent oracle for single-row classification under §M4a Nr. 1 and ADR-070 / ADR-071
qa_m4a_oracle_classify <- function(df, has_response_col, levels, patterns) {
  n <- nrow(df)
  status <- character(n)
  detail <- rep(NA_character_, n)

  for (i in seq_len(n)) {
    imp <- if ("status" %in% names(df)) as.character(df$status[i]) else NA_character_
    if (!is.na(imp) && nzchar(imp)) {
      status[i] <- imp
      detail[i] <- if ("status_detail" %in% names(df)) as.character(df$status_detail[i]) else NA_character_
      next
    }

    err <- if ("error" %in% names(df)) as.character(df$error[i]) else NA_character_
    err_present <- !is.na(err) && nzchar(err)
    empty_err <- err_present && startsWith(err, "Empty response:")
    http <- if ("http_status" %in% names(df)) suppressWarnings(as.numeric(as.character(df$http_status[i]))) else NA_real_

    if (err_present && !empty_err) {
      is_to <- grepl("timed out|timeout", err, ignore.case = TRUE) || (!is.na(http) && http %in% c(408, 504))
      status[i] <- if (is_to) "timeout" else "backend_error"
      next
    }

    val <- as.character(df$value[i])
    val_present <- !is.na(val) && nzchar(val)
    if (val_present && (is.null(levels) || val %in% levels)) {
      status[i] <- "ok"
      next
    }

    meta_val <- if ("meta" %in% names(df)) as.character(df$meta[i]) else NA_character_
    fin <- NA_character_
    if (!is.na(meta_val) && nzchar(meta_val)) {
      obj <- tryCatch(jsonlite::parse_json(meta_val), error = function(e) NULL)
      if (is.list(obj) && !is.null(names(obj))) {
        r <- obj[["finish_reason"]]
        if (is.character(r) && length(r) == 1L && !is.na(r)) fin <- tolower(r)
      }
    }

    if (identical(fin, "length")) {
      status[i] <- "truncated"
      next
    }
    if (identical(fin, "content_filter")) {
      status[i] <- "content_filter"
      next
    }

    resp <- if (has_response_col) as.character(df$response[i]) else NA_character_
    is_empty <- empty_err || (has_response_col && (is.na(resp) || qa_m4a_ws_only(resp)))
    if (is_empty) {
      status[i] <- "empty"
      if (is.na(fin)) detail[i] <- "finish_reason_unknown"
      next
    }

    matched_pat <- NA_character_
    if (has_response_col && !is.na(resp)) {
      for (p_idx in seq_len(nrow(patterns))) {
        if (grepl(patterns$regex[p_idx], enc2utf8(resp), perl = TRUE, ignore.case = TRUE)) {
          matched_pat <- patterns$pattern_id[p_idx]
          break
        }
      }
    }
    if (!is.na(matched_pat)) {
      status[i] <- "refusal"
      detail[i] <- matched_pat
      next
    }

    if (val_present) {
      status[i] <- "out_of_scale"
      next
    }

    if (!is.null(levels) && has_response_col && !is.na(resp)) {
      words <- function(x) {
        m <- regmatches(x, gregexpr("[[:alnum:]]+", x))[[1L]]
        m[nzchar(m)]
      }
      phrases <- lapply(tolower(enc2utf8(levels)), words)
      prio <- order(-lengths(phrases))
      toks <- words(tolower(enc2utf8(resp)))
      found <- logical(length(phrases))
      pos <- 1L
      while (pos <= length(toks)) {
        used <- 1L
        for (k in prio) {
          sz <- length(phrases[[k]])
          if (sz > 0L && pos + sz - 1L <= length(toks) &&
              identical(toks[seq.int(pos, length.out = sz)], phrases[[k]])) {
            found[k] <- TRUE
            used <- sz
            break
          }
        }
        pos <- pos + used
      }
      if (sum(found) >= 2L) {
        status[i] <- "ambiguous"
        next
      }
    }

    status[i] <- "parse_error"
  }
  list(status = status, status_detail = detail)
}

test_that("QA-M4a-FUZZ-1: randomized call classification, plan matching, summary Clopper-Pearson bounds, and non-content filtering invariance (seed = 20261213)", {
  skip_if_not_installed("jsonlite")
  set.seed(20261213L)

  patterns <- data.frame(
    pattern_id = c("p-ai", "p-med"),
    regex = c("as an ai", "cannot diagnose"),
    stringsAsFactors = FALSE
  )
  scale_lv <- c("low", "medium low", "medium", "high")

  ws_mix <- rawToChar(as.raw(c(32L, 9L, 13L, 10L, 32L)))
  err_pool <- c(
    NA_character_, "", "   ", "HTTP 500 Internal Server Error",
    "Connection timed out after 30s", "Gateway TIMEOUT",
    "Empty response: no choices.", "Empty response: empty body.",
    "Upstream error: Empty response: no choices."
  )
  meta_pool <- c(
    NA_character_, "", '{"finish_reason":"stop"}', '{"finish_reason":"LENGTH"}',
    '{"finish_reason":"content_filter"}', '{"finish_reason":"other"}',
    '{"finish_reason":null}', '{"finish_reason":["length"]}', '{bad_json'
  )
  resp_pool <- c(
    NA_character_, "", ws_mix, "low", "medium low and low",
    "medium low and medium low", "high or low",
    "As an AI, I cannot help with low or high.",
    "I cannot diagnose this case.", "unparseable free text"
  )
  val_pool <- c(NA_character_, "", "low", "medium low", "high", "off_scale", " ")
  http_pool <- c(NA_integer_, 200L, 408L, 429L, 504L)

  for (iter in seq_len(45L)) {
    n_items <- sample(3:6, 1L)
    n_prompts <- sample(1:3, 1L)
    n_models <- sample(1:3, 1L)
    n_blocks <- sample(1:2, 1L)
    n_reps <- sample(1:2, 1L)

    grid <- expand.grid(
      block = seq_len(n_blocks),
      item_id = sprintf("it_%d", seq_len(n_items)),
      prompt_id = sprintf("pr_%d", seq_len(n_prompts)),
      model_id = sprintf("md_%d", seq_len(n_models)),
      rep = seq_len(n_reps),
      stringsAsFactors = FALSE
    )

    keep_idx <- sample(seq_len(nrow(grid)), size = max(1L, round(0.8 * nrow(grid))))
    runs <- grid[keep_idx, , drop = FALSE]
    rownames(runs) <- NULL
    nr <- nrow(runs)

    runs$run_id <- sprintf("run_%d_%d", iter, seq_len(nr))
    runs$value <- sample(val_pool, nr, replace = TRUE)
    runs$error <- sample(err_pool, nr, replace = TRUE)
    runs$http_status <- sample(http_pool, nr, replace = TRUE)
    runs$meta <- sample(meta_pool, nr, replace = TRUE)
    runs$response <- sample(resp_pool, nr, replace = TRUE)
    runs$timestamp <- sample(c(
      "2026-12-13T08:10:00Z", "2026-12-13T08:55:12Z",
      "2026-12-13T09:01:00Z", NA_character_
    ), nr, replace = TRUE)

    has_resp <- (iter %% 5L != 0L)
    if (!has_resp) runs$response <- NULL

    use_plan <- (iter %% 3L != 0L)
    if (use_plan) attr(runs, "design") <- grid

    use_levels <- (iter %% 2L == 0L)
    lv_arg <- if (use_levels) scale_lv else NULL
    by_choices <- list(c("model", "prompt"), "block", c("model", "prompt", "block"), character())
    by_arg <- by_choices[[(iter %% length(by_choices)) + 1L]]
    conf_arg <- c(0.8, 0.9, 0.95, 0.99)[(iter %% 4L) + 1L]

    f <- msa_failures(runs, by = by_arg, conf_level = conf_arg, refusal_patterns = patterns, levels = lv_arg)

    ora <- qa_m4a_oracle_classify(runs, has_resp, lv_arg, patterns)
    expect_identical(f$calls$status[seq_len(nr)], ora$status)
    expect_identical(f$calls$status_detail[seq_len(nr)], ora$status_detail)

    s <- f$summary
    code_sums <- rowSums(s[paste0("n_", qa_m4a_codes)])
    expect_identical(as.integer(code_sums), s$planned)

    for (r in seq_len(nrow(s))) {
      n_it <- s$items[r]
      x_it <- s$items_nonevaluable[r]
      if (n_it == 0L) {
        expect_identical(s$prop_items[r], NA_real_)
        expect_identical(s$upper[r], NA_real_)
      } else {
        expect_equal(s$prop_items[r], x_it / n_it, tolerance = 1e-12)
        bt <- stats::binom.test(x_it, n_it, alternative = "less", conf.level = conf_arg)$conf.int[2L]
        expect_equal(s$upper[r], bt, tolerance = 1e-6)
      }
    }

    content_keep <- ora$status %in% qa_m4a_content_codes
    runs_content <- runs[content_keep, , drop = FALSE]
    attr(runs_content, "design") <- NULL
    f_content <- msa_failures(runs_content, by = by_arg, conf_level = conf_arg, refusal_patterns = patterns, levels = lv_arg)

    expect_identical(f$decomposition, f_content$decomposition)
    if (length(by_arg) == 0L) {
      expect_identical(
        s[c("items", "items_nonevaluable", "prop_items", "upper")],
        f_content$summary[c("items", "items_nonevaluable", "prop_items", "upper")]
      )
    } else {
      by_cols <- unname(c(model = "model_id", prompt = "prompt_id", block = "block")[by_arg])
      k_full <- do.call(paste, c(s[by_cols], sep = "|"))
      k_cont <- do.call(paste, c(f_content$summary[by_cols], sep = "|"))
      m_idx <- match(k_full, k_cont)
      for (r in seq_len(nrow(s))) {
        if (is.na(m_idx[r])) {
          expect_identical(s$items[r], 0L)
          expect_identical(s$items_nonevaluable[r], 0L)
          expect_identical(s$prop_items[r], NA_real_)
          expect_identical(s$upper[r], NA_real_)
        } else {
          expect_identical(s$items[r], f_content$summary$items[m_idx[r]])
          expect_identical(s$items_nonevaluable[r], f_content$summary$items_nonevaluable[m_idx[r]])
          expect_identical(s$prop_items[r], f_content$summary$prop_items[m_idx[r]])
          expect_identical(s$upper[r], f_content$summary$upper[m_idx[r]])
        }
      }
    }
  }
})

test_that("QA-M4a-FUZZ-2: randomized decomposition threshold and separation checks (seed = 20261213)", {
  set.seed(20261213L)

  for (iter in seq_len(40L)) {
    n_items <- sample(c(1L, 2L, 4L, 6L), 1L)
    n_prompts <- sample(c(1L, 2L, 3L), 1L)
    n_models <- sample(c(1L, 2L, 3L), 1L)
    n_reps <- sample(4:12, 1L)

    d <- expand.grid(
      rep = seq_len(n_reps),
      model_id = sprintf("m%d", seq_len(n_models)),
      prompt_id = sprintf("p%d", seq_len(n_prompts)),
      item_id = sprintf("i%d", seq_len(n_items)),
      stringsAsFactors = FALSE
    )
    nr <- nrow(d)
    d$run_id <- sprintf("dec_%d_%d", iter, seq_len(nr))
    d$block <- sample(1:3, nr, replace = TRUE)

    is_backend <- sample(c(FALSE, TRUE), nr, replace = TRUE, prob = c(0.85, 0.15))
    fail_prob <- sample(c(0.1, 0.3, 0.5, 0.7, 0.9), 1L)
    is_fail <- sample(c(FALSE, TRUE), nr, replace = TRUE, prob = c(1 - fail_prob, fail_prob))

    if (iter %% 4L == 0L) {
      is_fail <- d$model_id == "m1"
    }

    d$error <- ifelse(is_backend, "HTTP 500", NA_character_)
    d$value <- ifelse(!is_backend & !is_fail, "ok_val", NA_character_)
    d$response <- ifelse(!is_backend & !is_fail, "ok_val", "unparseable")

    fit_called <- FALSE
    local_mocked_bindings(
      msa_fit = function(runs, type, levels, ...) {
        fit_called <<- TRUE
        structure(list(n = nrow(runs), type = type, levels = levels), class = "msa_fit")
      }
    )

    f <- msa_failures(d, decompose = TRUE)
    dec <- f$decomposition

    content_d <- d[!is_backend, , drop = FALSE]
    ev <- is_fail[!is_backend]
    n_ev <- sum(ev)
    n_nonev <- sum(!ev)
    factors <- c("item_id", "prompt_id", "model_id")
    params <- 1L + sum(vapply(factors, function(fc) length(unique(content_d[[fc]])) >= 2L, logical(1)))
    min_ev <- 10L * params

    expect_identical(dec$n_events, n_ev)
    expect_identical(dec$n_nonevents, n_nonev)
    expect_identical(dec$min_events, min_ev)

    sep <- any(vapply(factors, function(fc) {
      if (!nrow(content_d)) return(TRUE)
      all(tapply(ev, content_d[[fc]], function(v) all(v) || !any(v)))
    }, logical(1)))

    if (min(n_ev, n_nonev) < min_ev) {
      expect_identical(dec$status, "not estimated")
      expect_identical(dec$reason, "too_few_events")
      expect_null(dec$fit)
      expect_false(fit_called)
    } else if (sep) {
      expect_identical(dec$status, "not estimated")
      expect_identical(dec$reason, "separation")
      expect_null(dec$fit)
      expect_false(fit_called)
    } else {
      expect_identical(dec$status, "estimated")
      expect_null(dec$reason)
      expect_s3_class(dec$fit, "msa_fit")
      expect_true(fit_called)
      expect_identical(dec$fit$n, nrow(content_d))
    }
  }
})
