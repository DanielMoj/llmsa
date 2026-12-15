# QA / Red Team fuzz & property tests for M4b (fixed seed: 20261215)

qa_m4b_fuzz_capture <- function(expr) {
  warnings <- list()
  messages <- list()
  value <- tryCatch(
    withCallingHandlers(
      expr,
      warning = function(w) {
        warnings[[length(warnings) + 1L]] <<- w
        invokeRestart("muffleWarning")
      },
      message = function(m) {
        messages[[length(messages) + 1L]] <<- m
        invokeRestart("muffleMessage")
      }
    ),
    error = function(e) e
  )
  list(value = value, warnings = warnings, messages = messages)
}

qa_m4b_fuzz_conds <- function(conds) {
  lapply(conds, function(cnd) {
    list(class = class(cnd), message = conditionMessage(cnd), call = conditionCall(cnd))
  })
}

# Independent step-by-step reference implementation of parse_lenient() (docs/05 §M4b Nr. 2.2)
qa_m4b_oracle_lenient_scalar <- function(x, levels, field = NULL, aliases = NULL, rules = c("fences", "json", "case", "synonyms")) {
  if (is.null(x) || !length(x) || is.na(x[1L])) return(NA_character_)
  t <- enc2utf8(as.character(x[1L]))
  nl <- intToUtf8(10L)
  bs <- intToUtf8(92L)
  qt <- intToUtf8(34L)
  ws_chars <- rawToChar(as.raw(c(32L, 9L, 13L, 10L, 12L, 11L)))
  ws_pat <- paste0("^[", ws_chars, "]+|[", ws_chars, "]+$")

  # (a) fences
  if ("fences" %in% rules && nzchar(t)) {
    lines <- strsplit(t, nl, fixed = TRUE)[[1L]]
    ticks <- which(startsWith(lines, "```"))
    if (length(ticks) >= 2L) {
      i1 <- ticks[1L]
      i2 <- ticks[2L]
      t <- if (i2 > i1 + 1L) paste(lines[(i1 + 1L):(i2 - 1L)], collapse = nl) else ""
    }
  }

  # (b) json
  if ("json" %in% rules && !is.null(field)) {
    pos <- regexpr("{", t, fixed = TRUE)
    if (pos > 0L) {
      chars <- strsplit(substring(t, pos), "", fixed = TRUE)[[1L]]
      depth <- 0L
      in_str <- FALSE
      esc <- FALSE
      obj_str <- NULL
      for (i in seq_along(chars)) {
        ch <- chars[i]
        if (in_str) {
          if (esc) {
            esc <- FALSE
          } else if (ch == bs) {
            esc <- TRUE
          } else if (ch == qt) {
            in_str <- FALSE
          }
          next
        }
        if (ch == qt) {
          in_str <- TRUE
        } else if (ch == "{") {
          depth <- depth + 1L
        } else if (ch == "}") {
          depth <- depth - 1L
          if (depth == 0L) {
            obj_str <- paste(chars[seq_len(i)], collapse = "")
            break
          }
        }
      }
      if (!is.null(obj_str)) {
        parsed <- tryCatch(
          jsonlite::parse_json(obj_str, simplifyVector = FALSE),
          error = function(e) NULL,
          warning = function(w) NULL
        )
        if (is.list(parsed) && !is.null(names(parsed)) && field %in% names(parsed)) {
          val <- parsed[[which(names(parsed) == field)[1L]]]
          if (length(val) == 1L && is.character(val) && !is.na(val)) {
            t <- enc2utf8(val)
          } else if (length(val) == 1L && is.numeric(val) && !is.na(val)) {
            t <- as.character(val)
          }
        }
      }
    }
  }

  # (c) trim ASCII whitespace at both ends
  t <- gsub(ws_pat, "", t, perl = TRUE)

  # (d) compare with levels, then synonyms
  lv <- enc2utf8(as.character(levels))
  hit <- match(t, lv)
  if (is.na(hit) && "case" %in% rules) {
    hit <- match(tolower(t), tolower(lv))
  }
  if (!is.na(hit)) return(lv[hit])

  if ("synonyms" %in% rules && !is.null(aliases) && length(aliases)) {
    syn_names <- enc2utf8(names(aliases))
    syn_vals <- enc2utf8(as.character(unlist(aliases, use.names = FALSE)))
    hit <- match(t, syn_names)
    if (is.na(hit) && "case" %in% rules) {
      hit <- match(tolower(t), tolower(syn_names))
    }
    if (!is.na(hit)) return(lv[match(syn_vals[hit], lv)])
  }

  # (e) otherwise NA
  NA_character_
}

test_that("QA-M4b-FUZZ-1: parse_lenient agrees with independent step-by-step oracle across all 16 rule subsets, randomized rule orders, and adversarial inputs (seed = 20261215)", {
  skip_if_not_installed("jsonlite")
  set.seed(20261215L)

  nl <- intToUtf8(10L)
  cr <- intToUtf8(13L)
  tb <- intToUtf8(9L)
  bs <- intToUtf8(92L)
  qt <- intToUtf8(34L)
  nbsp <- intToUtf8(0x00a0L)

  all_rules <- c("fences", "json", "case", "synonyms")
  subsets <- list(character())
  for (k in seq_along(all_rules)) {
    subsets <- c(subsets, utils::combn(all_rules, k, simplify = FALSE))
  }

  levels <- c("Benign", "Likely benign", "Uncertain significance", "42", "A+B")
  aliases_vec <- c(B = "Benign", LB = "Likely benign", VUS = "Uncertain significance", plus = "A+B")

  raw_atoms <- c(
    "Benign", "benign", "BENIGN", "Likely benign", "likely benign",
    "VUS", "vus", "LB", "lb", "42", "A+B", "a+b", "Unknown", "", "   ",
    "The variant is Benign.", "Benign.", "**Benign**"
  )
  json_templates <- c(
    '{"classification": "%s"}',
    paste0('{"note": "} { ', bs, qt, '", "classification": "%s"}'),
    '{"Classification": "%s"}',
    '{"nested": {"classification": "%s"}}',
    '{"other": 1} {"classification": "%s"}',
    '{"classification": ["%s"]}',
    '{"classification": 42}',
    '{"classification": 99}',
    '{"classification": true}',
    '{"classification": null}',
    '{"classification": bad_json}'
  )
  fence_templates <- c(
    paste("```", "%s", "```", sep = nl),
    paste("```json", "%s", "```", sep = paste0(cr, nl)),
    paste("Intro line", "```r", "%s", "```trailing", "```", "Benign", "```", sep = nl),
    paste("```{r}", "%s", "```", sep = nl),
    paste("```", "%s", sep = nl),
    paste("  ```", "%s", "```", sep = nl),
    paste("```", "%s", "  ```", sep = nl),
    paste("```%s", "```", sep = nl)
  )
  ws_pool <- c("", " ", tb, paste0(cr, nl), rawToChar(as.raw(c(12L, 11L))), nbsp)

  n_samples <- 120L
  samples <- character(n_samples)
  for (i in seq_len(n_samples)) {
    if (i %% 15L == 0L) {
      samples[i] <- NA_character_
      next
    }
    core <- sample(raw_atoms, 1L)
    mode <- sample(1:4, 1L)
    if (mode == 2L) {
      tmpl <- sample(json_templates, 1L)
      core <- if (grepl("%s", tmpl, fixed = TRUE)) sprintf(tmpl, core) else tmpl
    } else if (mode == 3L) {
      tmpl <- sample(fence_templates, 1L)
      core <- sprintf(tmpl, core)
    } else if (mode == 4L) {
      j_tmpl <- sample(json_templates, 1L)
      j_str <- if (grepl("%s", j_tmpl, fixed = TRUE)) sprintf(j_tmpl, core) else j_tmpl
      f_tmpl <- sample(fence_templates, 1L)
      core <- sprintf(f_tmpl, j_str)
    }
    w1 <- sample(ws_pool, 1L)
    w2 <- sample(ws_pool, 1L)
    samples[i] <- paste0(w1, core, w2)
  }

  for (sub_idx in seq_along(subsets)) {
    rset <- subsets[[sub_idx]]
    rset_perm <- if (length(rset) > 1L) sample(rset) else rset
    use_field <- (sub_idx %% 4L != 0L)
    use_aliases <- (sub_idx %% 5L != 0L)
    fld <- if (use_field) "classification" else NULL
    al <- if (!use_aliases) NULL else if (sub_idx %% 2L == 0L) aliases_vec else as.list(aliases_vec)

    p <- parse_lenient(levels, field = fld, aliases = al, rules = rset_perm)
    expected_vec <- vapply(
      samples,
      function(s) qa_m4b_oracle_lenient_scalar(s, levels, field = fld, aliases = al, rules = rset),
      character(1),
      USE.NAMES = FALSE
    )

    got_vec <- qa_m4b_fuzz_capture(p(samples))
    expect_identical(got_vec$value, expected_vec)
    expect_identical(got_vec$warnings, list())
    expect_identical(got_vec$messages, list())
  }
})

test_that("QA-M4b-FUZZ-2: vector-vs-scalar concatenation and warning equivalence holds across all 5 parser families for randomized lengths, types, and NAs (seed = 20261215)", {
  skip_if_not_installed("jsonlite")
  set.seed(20261215L)

  nl <- intToUtf8(10L)
  lv <- c("Benign", "Likely benign", "VUS", "Likely pathogenic", "Pathogenic")
  al <- list(B = "Benign", LB = "Likely benign", LP = "Likely pathogenic", P = "Pathogenic")

  parsers <- list(
    id = parse_identity,
    num_dot_warn = parse_number(".", ambiguous = "warn"),
    num_dot_na = parse_number(".", ambiguous = "na"),
    num_dot_first = parse_number(".", ambiguous = "first"),
    num_comma_warn = parse_number(",", ambiguous = "warn"),
    num_comma_na = parse_number(",", ambiguous = "na"),
    choice_implicit = parse_choice(lv, aliases = al),
    choice_sub = parse_choice(lv, aliases = al, whole_word = FALSE),
    choice_word = parse_choice(lv, aliases = al, whole_word = TRUE),
    json_field = parse_json_field("val"),
    lenient_all = parse_lenient(lv, field = "val", aliases = al),
    lenient_none = parse_lenient(lv, field = "val", aliases = al, rules = character())
  )

  pool <- c(
    "Benign", "  likely benign ", "benignity", "Benign or Pathogenic",
    "LP", "vus", "12.5", "-0,75", "between 2 and 4", "< 5", "H2O",
    '{"val": "Likely pathogenic"}', '{"val": 3.5}', '{"val": true}',
    paste("```", "VUS", "```", sep = nl), "", "   ", NA_character_
  )

  for (iter in seq_len(25L)) {
    len <- sample(2:12, 1L)
    vec <- sample(pool, len, replace = TRUE)
    if (iter %% 3L == 0L) {
      names(vec) <- paste0("nm_", seq_len(len))
    } else if (iter %% 5L == 0L) {
      vec <- factor(vec)
    }

    for (p_name in names(parsers)) {
      p <- parsers[[p_name]]
      scalar_res <- lapply(seq_along(vec), function(i) qa_m4b_fuzz_capture(p(vec[i])))
      want_val <- unname(do.call(c, lapply(scalar_res, `[[`, "value")))
      want_warn <- Reduce(c, lapply(scalar_res, function(r) qa_m4b_fuzz_conds(r$warnings)), init = list())
      want_msg <- Reduce(c, lapply(scalar_res, function(r) qa_m4b_fuzz_conds(r$messages)), init = list())

      got <- qa_m4b_fuzz_capture(p(vec))
      expect_identical(got$value, want_val, info = paste(p_name, "iter", iter))
      expect_null(names(got$value))
      expect_identical(qa_m4b_fuzz_conds(got$warnings), want_warn, info = paste(p_name, "warnings iter", iter))
      expect_identical(qa_m4b_fuzz_conds(got$messages), want_msg, info = paste(p_name, "messages iter", iter))
    }
  }
})

test_that("QA-M4b-FUZZ-3: msa_parse_sensitivity transition accounting invariants hold across randomized multi-parser runs with errors, warnings, and unexecuted design calls (seed = 20261215)", {
  skip_if_not_installed("jsonlite")
  set.seed(20261215L)

  nl <- intToUtf8(10L)
  lv <- c("A", "B", "C")
  format_codes <- c("out_of_scale", "ambiguous", "parse_error")
  non_format_codes <- setdiff(
    c("not_run", "timeout", "backend_error", "truncated", "content_filter", "empty", "refusal"),
    format_codes
  )

  p_ref <- parse_choice(lv, whole_word = FALSE)
  p_word <- parse_choice(lv, whole_word = TRUE)
  p_len <- parse_lenient(lv, field = "ans", aliases = c(x = "A", y = "B"))
  p_warn_err <- function(text) {
    if (grepl("WARN", text, fixed = TRUE)) {
      warning("w1", call. = FALSE)
      warning("w2")
    }
    if (grepl("ERR", text, fixed = TRUE)) stop("boom")
    if (grepl("TWO", text, fixed = TRUE)) return(c("A", "B"))
    if (grepl("OUT", text, fixed = TRUE)) return("OUTSIDE")
    p_len(text)
  }

  resp_pool <- c(
    "A", "b", paste("```json", '{"ans": "C"}', "```", sep = nl), "x", "A or B",
    "WARN and A", "WARN and ERR", "TWO values", "OUT of scale",
    "I cannot help with that request.", "", "   ", NA_character_
  )
  err_pool <- c(
    NA_character_, NA_character_, NA_character_, "",
    "HTTP 500 Server Error", "Request timed out",
    "Empty response: message content is an empty string."
  )
  meta_pool <- c(
    NA_character_, '{"finish_reason":"stop"}',
    '{"finish_reason":"length"}', '{"finish_reason":"content_filter"}'
  )

  parsers <- list(ref = p_ref, word = p_word, lenient = p_len, quirky = p_warn_err)

  for (iter in seq_len(20L)) {
    n_rows <- sample(8:20, 1L)
    runs <- data.frame(
      block = sample(1:2, n_rows, replace = TRUE),
      item_id = sprintf("it_%02d", seq_len(n_rows)),
      prompt_id = sample(c("p1", "p2"), n_rows, replace = TRUE),
      model_id = sample(c("m1", "m2"), n_rows, replace = TRUE),
      rep = 1L,
      response = sample(resp_pool, n_rows, replace = TRUE),
      value = NA_character_,
      error = sample(err_pool, n_rows, replace = TRUE),
      meta = sample(meta_pool, n_rows, replace = TRUE),
      stringsAsFactors = FALSE
    )

    if (iter %% 2L == 0L) {
      plan_extra <- rbind(
        runs[, c("block", "item_id", "prompt_id", "model_id", "rep")],
        data.frame(block = 1L, item_id = "it_99", prompt_id = "p1", model_id = "m1", rep = 1L, stringsAsFactors = FALSE)
      )
      attr(runs, "design") <- plan_extra
    }

    use_lv <- if (iter %% 3L == 0L) NULL else lv
    got <- qa_m4b_fuzz_capture(msa_parse_sensitivity(runs, parsers, levels = use_lv))
    expect_s3_class(got$value, "msa_parse_sensitivity")
    expect_identical(got$warnings, list())

    res <- got$value
    ref_calls <- res$failures$ref$calls
    ref_status <- ref_calls$status
    ref_val <- as.character(ref_calls$value)
    ref_fe <- ref_status %in% format_codes

    for (p_idx in 2:length(parsers)) {
      p_nm <- names(parsers)[p_idx]
      p_calls <- res$failures[[p_nm]]$calls
      p_status <- p_calls$status
      p_val <- as.character(p_calls$value)

      # Non-format error rows where neither parser produces an 'ok' value keep identical non-format status
      both_no_ok <- (ref_status != "ok") & (p_status != "ok") & (ref_status %in% non_format_codes)
      expect_identical(p_status[both_no_ok], ref_status[both_no_ok])

      # Exact $resolved accounting
      fe_count <- sum(ref_fe)
      res_count <- sum(ref_fe & p_status == "ok")
      prop_want <- if (fe_count > 0L) res_count / fe_count else NA_real_
      new_fail <- sum(ref_status == "ok" & p_status != "ok")
      same_val <- (!is.na(ref_val) & !is.na(p_val) & ref_val == p_val) | (is.na(ref_val) & is.na(p_val))
      chg_val <- sum(ref_status == "ok" & p_status == "ok" & !same_val)

      r_row <- res$resolved[res$resolved$parser == p_nm, , drop = FALSE]
      expect_identical(r_row$format_errors, fe_count)
      expect_identical(r_row$resolved, res_count)
      expect_identical(r_row$prop_resolved, prop_want)
      expect_identical(r_row$new_failures, new_fail)
      expect_identical(r_row$changed_values, chg_val)
    }
  }
})
