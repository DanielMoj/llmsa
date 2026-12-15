# QA / Red Team E2E tests for M4b (fixed seed: 20261215)

qa_m4b_conditions <- function(expr) {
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

qa_m4b_cond_desc <- function(conds) {
  lapply(conds, function(cnd) {
    list(class = class(cnd), message = conditionMessage(cnd), call = conditionCall(cnd))
  })
}

qa_m4b_codes <- c(
  "not_run", "timeout", "backend_error", "ok", "truncated",
  "content_filter", "empty", "refusal", "out_of_scale",
  "ambiguous", "parse_error"
)

test_that("QA-M4b-E2E-1: full workflow msa_design -> msa_run -> msa_parse_sensitivity with parse_by_prompt, non-standard row order, key-colliding parser names, and RNG preservation (seed = 20261215)", {
  skip_if_not_installed("jsonlite")
  set.seed(20261215L)
  rng_before <- .Random.seed

  scale_lv <- c("Benign", "Likely benign", "Uncertain significance", "Likely pathogenic", "Pathogenic")
  aliases <- c(B = "Benign", LB = "Likely benign", VUS = "Uncertain significance", LP = "Likely pathogenic", P = "Pathogenic")

  design <- msa_design(
    items = c(i1 = "var 1", i2 = "var 2", i3 = "var 3", i4 = "var 4", i5 = "var 5"),
    prompts = c(P_text = "Classify {text}", P_json = "JSON for {text}"),
    models = c("m1", "m2"),
    reps = 1L,
    blocks = 1L,
    order = "fixed"
  )

  nl <- intToUtf8(10L)
  cr <- intToUtf8(13L)
  tb <- intToUtf8(9L)

  outcomes <- list(
    list(text = "Benign"),
    list(text = paste("```json", '{"classification": "lp"}', "```", sep = nl)),
    list(text = paste0("  vus ", cr, nl)),
    list(text = "The variant is likely benign."),
    list(text = "Pathogenic or benign"),
    list(text = "I'm sorry, I cannot help with that request."),
    list(text = ""),
    list(text = paste0("   ", tb, nl)),
    list(error = "HTTP 503 Service Unavailable"),
    list(list = list(text = "Uncertain", meta = list(finish_reason = "length")))
  )

  call_idx <- 0L
  backend <- function(prompt, model, row) {
    call_idx <<- call_idx + 1L
    o <- outcomes[[(call_idx - 1L) %% length(outcomes) + 1L]]
    if (!is.null(o$error)) stop(o$error, call. = FALSE)
    if (!is.null(o$list)) return(o$list)
    o$text
  }

  p_sub <- parse_choice(scale_lv, whole_word = FALSE)
  p_word <- parse_choice(scale_lv, aliases = aliases, whole_word = TRUE)
  p_len <- parse_lenient(scale_lv, field = "classification", aliases = aliases)
  p_implicit <- parse_choice(scale_lv)

  runs <- suppressWarnings(
    msa_run(
      design,
      backend,
      parse = p_sub,
      parse_by_prompt = list(P_json = p_len),
      verbose = FALSE
    )
  )

  # Permute rows and attach an unexecuted design row to verify row-order preservation vs planned-call counting
  perm <- rev(seq_len(nrow(runs)))
  runs_perm <- runs[perm, , drop = FALSE]
  base_plan <- as.data.frame(design, stringsAsFactors = FALSE)
  extra_row <- base_plan[1L, , drop = FALSE]
  extra_row$item_id <- "i5"
  extra_row$prompt_id <- "P_text"
  extra_row$model_id <- "m2"
  extra_row$rep <- 2L
  extra_plan <- rbind(base_plan, extra_row)
  attr(runs_perm, "design") <- extra_plan
  runs_snapshot <- serialize(runs_perm, NULL)

  # Parser list includes names that collide with key columns ('block', 'value') and an extra prompt_id
  parsers <- list(
    block = list(P_text = p_sub, P_json = p_len, P_unused = function(x) stop("must not be called")),
    value = p_word,
    lenient = p_len,
    warn_choice = p_implicit
  )

  set.seed(20261215L)
  rng_before <- .Random.seed
  res <- qa_m4b_conditions(
    msa_parse_sensitivity(runs_perm, parsers, levels = scale_lv, by = c("model", "prompt"))
  )

  expect_s3_class(res$value, "msa_parse_sensitivity")
  expect_identical(res$warnings, list())
  expect_identical(res$messages, list())
  expect_identical(.Random.seed, rng_before)
  expect_identical(serialize(runs_perm, NULL), runs_snapshot)

  out <- res$value
  expect_identical(names(out$values), c("block", "item_id", "prompt_id", "model_id", "rep", names(parsers)))
  expect_identical(nrow(out$values), nrow(runs_perm))
  for (k in 1:5) {
    expect_identical(out$values[[k]], runs_perm[[names(out$values)[k]]])
  }
  # First parser ('block', index 6) matches the exact parse_by_prompt setup of msa_run()
  expect_identical(out$values[[6L]], runs_perm$value)

  # $counts includes the 1 unexecuted planned call (n_not_run == 1) and counts warnings of warn_choice (> 0)
  expect_identical(out$counts$parser, names(parsers))
  expect_identical(out$counts$n_not_run, rep(1L, length(parsers)))
  expect_true(out$counts$n_warnings[4L] > 0L)
  expect_identical(out$counts$n_warnings[1:3], c(0L, 0L, 0L))

  for (idx in seq_along(parsers)) {
    p_name <- names(parsers)[idx]
    row_sum <- sum(unlist(out$counts[idx, paste0("n_", qa_m4b_codes)]))
    expect_identical(row_sum, nrow(runs_perm) + 1L)

    alt_runs <- runs_perm
    alt_runs$value <- out$values[[5L + idx]]
    direct_fail <- msa_failures(alt_runs, levels = scale_lv, by = c("model", "prompt"), decompose = FALSE)
    expect_identical(out$failures[[p_name]], direct_fail)
  }

  # Verify print.msa_parse_sensitivity contract
  printed <- capture.output(vis <- withVisible(print(out)))
  expect_identical(vis$value, out)
  expect_false(vis$visible)
  expect_true(any(grepl("Parser counts:", printed, fixed = TRUE)))
  expect_true(any(grepl("Changes relative to the first parser:", printed, fixed = TRUE)))
})

test_that("QA-M4b-E2E-2: parse_lenient adversarial boundary cases (Latin-1 vs UTF-8, multiple fences, JSON escape traps, numeric JSON values, and strict edge whitespace) (seed = 20261215)", {
  skip_if_not_installed("jsonlite")
  set.seed(20261215L)

  nl <- intToUtf8(10L)
  bs <- intToUtf8(92L)
  qt <- intToUtf8(34L)
  oe <- intToUtf8(0x00f6L)
  ae <- intToUtf8(0x00e4L)
  ue <- intToUtf8(0x00fcL)
  ue_up <- intToUtf8(0x00dcL)
  sz <- intToUtf8(0x00dfL)
  al_gr <- intToUtf8(0x03b1L)
  nbsp <- intToUtf8(0x00a0L)

  lv_gr <- paste0("Gr", oe, sz, "e ", al_gr)
  lv_ma <- paste0("M", ae, sz, "ig")
  lv_go <- paste0("Gro", sz)

  u_levels <- c(lv_gr, lv_ma, "42", "-0.5", "A+B.C?")
  u_aliases <- stats::setNames(c(lv_gr, lv_ma), c("ga", "m_alias"))

  p_all <- parse_lenient(u_levels, field = "val", aliases = u_aliases)
  p_strict <- parse_lenient(u_levels, field = "val", aliases = u_aliases, rules = character())
  p_no_case <- parse_lenient(u_levels, field = "val", aliases = u_aliases, rules = c("fences", "json", "synonyms"))

  # 1. Latin-1 encoded levels, aliases, and inputs
  raw_maessig <- paste("```text", paste0('{"val": " m', ae, sz, 'ig "}'), "```", sep = nl)
  lat1_maessig <- iconv(raw_maessig, from = "UTF-8", to = "latin1")
  expect_identical(p_all(lat1_maessig), lv_ma)
  expect_identical(p_no_case(lat1_maessig), NA_character_)

  lat1_levels <- iconv(c(lv_ma, lv_go), from = "UTF-8", to = "latin1")
  lat1_aliases <- stats::setNames(lat1_levels[1L], iconv(paste0(ue, "ber"), from = "UTF-8", to = "latin1"))
  p_lat1 <- parse_lenient(lat1_levels, aliases = lat1_aliases)
  res_lat1 <- p_lat1(paste0(ue_up, "BER"))
  expect_identical(res_lat1, lat1_levels[1L])
  expect_identical(enc2utf8(res_lat1), lv_ma)

  # 2. Fences interaction with JSON when language tag has braces (e.g. ```{r})
  txt_rmd <- paste("```{r}", '{"val": "GA"}', "```", '{"val": "42"}', sep = nl)
  expect_identical(p_all(txt_rmd), lv_gr)
  p_json_only <- parse_lenient(u_levels, field = "val", aliases = u_aliases, rules = c("json", "case", "synonyms"))
  # Without fences, first '{' is '{r}', which is invalid JSON, so text stays unchanged and fails match
  expect_identical(p_json_only(txt_rmd), NA_character_)

  # 3. Multiple fence lines and unclosed fences
  expect_identical(p_all(paste("```", "42", "```", "```", "-0.5", "```", sep = nl)), "42")
  expect_identical(p_all(paste("```", "42", "  ```", sep = nl)), NA_character_)
  expect_identical(p_all(paste("  ```", "42", "```", sep = nl)), NA_character_)
  expect_identical(p_all(paste("```", "", "```", sep = nl)), NA_character_)

  # 4. JSON with escaped quotes, braces in strings, duplicate keys, and numeric values
  txt_json_esc <- paste0('Prefix "unmatched quote {"noise": "}', bs, qt, '" , "val": -0.5, "val": "42"} trailing')
  expect_identical(p_all(txt_json_esc), "-0.5")

  # 5. Regex metacharacters in levels are matched literally, never as regex
  expect_identical(p_all("a+b.c?"), "A+B.C?")
  expect_identical(p_all("AABXCC"), NA_character_)

  # 6. ASCII vs Unicode whitespace at edges
  ascii_ws <- rawToChar(as.raw(c(32L, 9L, 13L, 10L, 12L, 11L)))
  expect_identical(p_strict(paste0(ascii_ws, "42", ascii_ws)), "42")
  expect_identical(p_all(paste0(nbsp, "42")), NA_character_)
})

test_that("QA-M4b-E2E-3: msa_parse_sensitivity with type = 'numeric' handles partial fit failures, forwards dots, and preserves exact same-session msa_grr identity (seed = 20261215)", {
  set.seed(20261215L)

  design <- msa_design(
    items = c(v1 = "v1", v2 = "v2", v3 = "v3", v4 = "v4"),
    prompts = c(P1 = "Rate {text}", P2 = "Score {text}"),
    models = c("m1", "m2"),
    reps = 2L,
    order = "fixed"
  )
  truth <- c(v1 = -1.5, v2 = -0.2, v3 = 0.8, v4 = 2.1)
  mock_bk <- backend_mock(truth, p_fail = 0, seed = 20261215L)
  backend <- function(prompt, model, row) {
    if (as.integer(row$position) %% 6L == 0L) return("either 1.5 or 2.5")
    mock_bk(prompt, model, row)
  }

  p_na <- parse_number(ambiguous = "na")
  p_first <- parse_number(ambiguous = "first")
  p_fail_all <- function(x) NA_real_

  runs <- msa_run(design, backend, parse = p_na, verbose = FALSE)
  parsers <- list(strict = p_na, first = p_first, broken = p_fail_all, strict_copy = parse_number(ambiguous = "na"))

  sens <- msa_parse_sensitivity(runs, parsers, type = "numeric", interactions = FALSE)
  expect_s3_class(sens$grr$strict, "msa_grr")
  expect_s3_class(sens$grr$first, "msa_grr")
  expect_type(sens$grr$broken, "character")
  expect_length(sens$grr$broken, 1L)
  expect_identical(sens$grr$strict, sens$grr$strict_copy)
  expect_false(identical(sens$grr$strict, sens$grr$first))

  # Direct fit comparison in the same session
  runs_first <- runs
  runs_first$value <- sens$values$first
  direct_first <- msa_grr(msa_fit(runs_first, type = "numeric", levels = NULL, interactions = FALSE))
  expect_identical(sens$grr$first, direct_first)
})
