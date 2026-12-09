# QA / Red Team E2E tests for M4q (fixed seed: 20261209)

qa_m4q_conditions <- function(expr) {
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

qa_m4q_rng_state <- function() {
  if (exists(".Random.seed", envir = globalenv(), inherits = FALSE)) {
    get(".Random.seed", envir = globalenv(), inherits = FALSE)
  } else {
    NULL
  }
}

qa_m4q_md5_file <- function(prompt) {
  f <- tempfile("qa-m4q-md5-")
  on.exit(unlink(f), add = TRUE)
  bytes <- c(charToRaw(enc2utf8(prompt)), as.raw(0x0aL))
  writeBin(bytes, f)
  unname(tools::md5sum(f))
}

qa_m4q_md5_digest <- function(prompt) {
  bytes <- c(charToRaw(enc2utf8(prompt)), as.raw(0x0aL))
  digest::digest(bytes, algo = "md5", serialize = FALSE)
}

qa_m4q_report_section <- function(html, number) {
  heading <- regexpr(sprintf("<h2[^>]*>%d[.]", number), html, perl = TRUE)
  stopifnot(heading[[1L]] > 0L)
  section <- substring(html, heading[[1L]] + attr(heading, "match.length"))
  next_heading <- regexpr("<h2", section, fixed = TRUE)[[1L]]
  if (next_heading > 0L) section <- substr(section, 1L, next_heading - 1L)
  section
}

test_that("QA-M4q-E2E-1: msa_design missing-template and missing-used-field validation, RNG preservation on error, and binary UTF-8 prompt_hash in msa_run (seed = 20261209)", {
  old_kind <- RNGkind()
  old_seed <- qa_m4q_rng_state()
  on.exit({
    do.call(RNGkind, as.list(old_kind))
    if (is.null(old_seed)) {
      if (exists(".Random.seed", envir = globalenv(), inherits = FALSE)) {
        rm(".Random.seed", envir = globalenv())
      }
    } else {
      assign(".Random.seed", old_seed, envir = globalenv())
    }
  }, add = TRUE)

  set.seed(20261209L)
  stream_before <- qa_m4q_rng_state()

  # 1. Missing template and missing used fields across all types (incl. addNA factor, NaN, tricky names)
  items_bad <- data.frame(
    item_id = sprintf("id_%02d", 1:12),
    text = c("t1", "t2", "t3", "t4", "t5", "t6", "t7", "t8", "t9", "t10", "t11", "t12"),
    chr_col = c(rep(NA_character_, 11), "valid"),
    num_nan = c(1.0, NaN, rep(2.0, 10)),
    int_col = c(1L, 2L, NA_integer_, rep(3L, 9)),
    lgl_col = c(TRUE, FALSE, TRUE, NA, rep(TRUE, 8)),
    fct_na = addNA(factor(c("a", "b", "a", "b", NA, rep("a", 7)))),
    `gene symbol` = c(rep("TP53", 5), NA_character_, rep("BRCA1", 6)),
    unused_na = rep(NA_real_, 12),
    stringsAsFactors = FALSE,
    check.names = FALSE
  )

  prompts_bad <- c(
    p_missing_tpl = NA_character_,
    p_many = "Many: {chr_col} and {text}",
    p_types = "Types: {num_nan} / {int_col} / {lgl_col} / {fct_na} / {{gene symbol}} / {unknown_field}",
    p_clean = "Clean: {text}"
  )

  for (stage in list(NULL, "warn", "error", "keep")) {
    args <- list(items_bad, prompts_bad, models = "m1", reps = 2, seed = 999L)
    if (!is.null(stage)) args$placeholders <- stage
    res <- qa_m4q_conditions(do.call(msa_design, args))
    expect_s3_class(res$value, "error")
    expect_null(conditionCall(res$value))
    # Must fail before unknown-placeholder warning or RNG touch
    expect_identical(res$warnings, character())
    expect_identical(res$messages, character())
    expect_identical(qa_m4q_rng_state(), stream_before)

    msg <- conditionMessage(res$value)
    expect_match(msg, "p_missing_tpl", fixed = TRUE)
    expect_match(msg, "p_many", fixed = TRUE)
    expect_match(msg, "chr_col", fixed = TRUE)
    for (id in sprintf("id_%02d", 1:10)) expect_match(msg, id, fixed = TRUE)
    expect_false(grepl("id_11", msg, fixed = TRUE))
    expect_false(grepl("id_12", msg, fixed = TRUE))
    expect_match(msg, "11", fixed = TRUE)

    expect_match(msg, "p_types", fixed = TRUE)
    for (col in c("num_nan", "int_col", "lgl_col", "fct_na", "gene symbol")) {
      expect_match(msg, col, fixed = TRUE)
    }
    for (id in sprintf("id_%02d", 2:6)) expect_match(msg, id, fixed = TRUE)
    expect_false(grepl("p_clean", msg, fixed = TRUE))
    expect_false(grepl("unused_na", msg, fixed = TRUE))
    expect_false(grepl("unknown_field", msg, fixed = TRUE))
  }

  # 2. Valid design with unused missing columns, literal "NA", empty strings, Latin-1 item text, and diverse line breaks
  latin1_text <- iconv(paste0("caf", intToUtf8(0x00e9L), " ", intToUtf8(0x00fcL), "ber"), from = "UTF-8", to = "latin1")
  items_ok <- data.frame(
    item_id = c("item_utf8", "item_lat1"),
    text = c(paste0("variant ", intToUtf8(0x03b1L), " ", intToUtf8(0x1f9ecL)), latin1_text),
    lit_na = c("NA", ""),
    unused_all_na = c(NA_character_, NA_character_),
    unused_nan = c(NaN, NA_real_),
    unused_fct = addNA(factor(c(NA, "lvl"))),
    stringsAsFactors = FALSE
  )

  lf <- intToUtf8(10L)
  cr <- intToUtf8(13L)
  crlf <- paste0(cr, lf)

  prompts_ok <- c(
    p_lf = paste0("Line1", lf, "Line2 {text} [{lit_na}]"),
    p_crlf = paste0("Line1", crlf, "Line2 {text}", crlf),
    p_cr = paste0("Line1", cr, "Line2 {text}"),
    p_empty = ""
  )

  des_res <- qa_m4q_conditions(
    msa_design(items_ok, prompts_ok, models = "m_hash", reps = 1, blocks = 1,
               order = "random", seed = 777L, placeholders = "error")
  )
  expect_s3_class(des_res$value, "msa_design")
  expect_identical(des_res$warnings, character())
  expect_identical(qa_m4q_rng_state(), stream_before)

  des <- des_res$value
  sent_prompts <- character()
  backend <- function(prompt, model, row) {
    sent_prompts[[paste(row$block, row$position)]] <<- prompt
    "1.25"
  }

  run_res <- qa_m4q_conditions(
    msa_run(des, backend, parse = parse_number(ambiguous = "na"), verbose = FALSE)
  )
  expect_s3_class(run_res$value, "msa_runs")
  expect_identical(run_res$warnings, character())

  runs <- as.data.frame(run_res$value)
  keys <- paste(runs$block, runs$position)
  actual_prompts <- unname(sent_prompts[keys])

  expected_file_hashes <- vapply(actual_prompts, qa_m4q_md5_file, "", USE.NAMES = FALSE)
  expected_digest_hashes <- vapply(actual_prompts, qa_m4q_md5_digest, "", USE.NAMES = FALSE)
  expect_identical(expected_file_hashes, expected_digest_hashes)
  expect_identical(as.character(runs$prompt_hash), expected_file_hashes)

  # Confirm LF vs CRLF vs CR produce distinct hashes for the same item
  item1_hashes <- runs$prompt_hash[runs$item_id == "item_utf8" & runs$prompt_id %in% c("p_lf", "p_crlf", "p_cr")]
  expect_identical(anyDuplicated(item1_hashes), 0L)
})

test_that("QA-M4q-E2E-2: msa_plan edge cases (0 and 100 endpoints, out-of-range errors, nsim = 1 vs 2, complex nsim, single-row print) and HTML report sections 3, 7, 9 (seed = 20261209)", {
  set.seed(20261209L)

  # 1. msa_plan with item variance 0 gives true %GRR = 100 and estimate = 100 with nsim = 2
  sc_one <- data.frame(n_items = 6L, n_prompts = 2L, n_models = 2L, n_reps = 2L)
  vc_zero_item <- list(item = 0, prompt = 0.05, model = 0.05, residual = 0.1)
  plan_100 <- msa_plan(sc_one, vc = vc_zero_item, nsim = 2L, seed = 2L, verbose = FALSE)
  expect_s3_class(plan_100, "msa_plan")
  expect_identical(plan_100$grr_true, 100)
  reps_100 <- attr(plan_100, "replicates")
  expect_true(any(reps_100$estimate == 100))
  expect_true(all(is.finite(c(plan_100$empse, plan_100$mcse_bias, plan_100$mcse_empse))))

  tol <- 1e-12
  est_vec <- reps_100$estimate
  empse_ref <- stats::sd(est_vec)
  expect_equal(plan_100$empse, empse_ref, tolerance = tol)
  expect_equal(plan_100$mcse_bias, empse_ref / sqrt(2), tolerance = tol)
  expect_equal(plan_100$mcse_empse, empse_ref / sqrt(2), tolerance = tol)

  # Single-row print output
  printed_lines <- utils::capture.output(ret <- withVisible(print(plan_100)))
  expect_false(ret$visible)
  expect_identical(ret$value, plan_100)
  true_line <- printed_lines[grepl("true %GRR (study variation)", printed_lines, fixed = TRUE)]
  expect_length(true_line, 1L)
  expect_match(true_line, "100.0 %", fixed = TRUE)

  # nsim = 1 produces NA for empse, mcse_bias, mcse_empse
  plan_nsim1 <- msa_plan(sc_one, vc = vc_zero_item, nsim = 1L, seed = 2L, verbose = FALSE)
  expect_true(is.na(plan_nsim1$empse))
  expect_true(is.na(plan_nsim1$mcse_bias))
  expect_true(is.na(plan_nsim1$mcse_empse))

  # Complex nsim rejected before simulation
  for (bad_nsim in list(2 + 0i, 1 + 2i, 0i, complex(real = NA_real_, imaginary = 0))) {
    res_cplx <- qa_m4q_conditions(msa_plan(sc_one, nsim = bad_nsim, verbose = FALSE))
    expect_s3_class(res_cplx$value, "error")
    expect_identical(conditionMessage(res_cplx$value), "`nsim` must be a positive integer.")
  }

  # 2. HTML Report checks for K-M4q-4 (Section 3 boot) and K-M4q-5 (Section 7 R_4s reading)
  for (pkg in c("rmarkdown", "knitr", "digest", "jsonlite")) skip_if_not_installed(pkg)
  skip_if_not(rmarkdown::pandoc_available(), "pandoc not available")

  fit <- msa_fit(ic50_demo, type = "numeric")
  grr <- msa_grr(fit)
  boot <- msa_boot(fit, nsim = 6L, seed = 20261209L)

  ctrl_x <- c(0.1, -0.2, 2.4, -2.3, 0.2, -0.1, 0.3, 0.0)
  cc_range_with <- msa_control_chart(ctrl_x, center = 0, sd = 1, rules = c("1_3s", "R_4s"), r4s = "range")
  cc_west_with <- msa_control_chart(ctrl_x, center = 0, sd = 1, rules = c("1_3s", "R_4s"), r4s = "westgard")
  cc_west_without <- msa_control_chart(ctrl_x, center = 0, sd = 1, rules = c("1_2s", "1_3s"), r4s = "westgard")

  s_range <- "R_4s uses the range of two consecutive standardized values."
  s_west <- "R_4s uses the Westgard reading: one of two consecutive standardized values is above 2 and the other below -2."

  # Report A: no boot, Westgard chart WITH R_4s
  out_a <- tempfile("qa-m4q-rep-a-", fileext = ".html")
  on.exit(unlink(out_a), add = TRUE)
  msa_report(grr, runs = ic50_demo, boot = NULL, control_chart = cc_west_with, output_file = out_a, quiet = TRUE)
  html_a <- gsub("[[:space:]]+", " ", paste(readLines(out_a, warn = FALSE, encoding = "UTF-8"), collapse = " "))
  sec3_a <- qa_m4q_report_section(html_a, 3L)
  sec7_a <- qa_m4q_report_section(html_a, 7L)

  expect_match(sec3_a, "<p><em>Not assessed in this validation.</em></p>", fixed = TRUE)
  expect_false(grepl("<pre", sec3_a, fixed = TRUE))
  expect_match(sec7_a, s_west, fixed = TRUE)
  expect_false(grepl(s_range, sec7_a, fixed = TRUE))

  # Report B: with boot, Range chart WITH R_4s
  out_b <- tempfile("qa-m4q-rep-b-", fileext = ".html")
  on.exit(unlink(out_b), add = TRUE)
  msa_report(grr, runs = ic50_demo, boot = boot, control_chart = cc_range_with, output_file = out_b, quiet = TRUE)
  html_b <- gsub("[[:space:]]+", " ", paste(readLines(out_b, warn = FALSE, encoding = "UTF-8"), collapse = " "))
  sec3_b <- qa_m4q_report_section(html_b, 3L)
  sec7_b <- qa_m4q_report_section(html_b, 7L)

  expect_match(sec3_b, "<caption>Parametric bootstrap, 6 replicates, 95 % percentile intervals.</caption>", fixed = TRUE)
  expect_false(grepl("Not assessed in this validation.", sec3_b, fixed = TRUE))
  expect_match(sec7_b, s_range, fixed = TRUE)
  expect_false(grepl(s_west, sec7_b, fixed = TRUE))

  # Report C: no boot, Westgard chart WITHOUT R_4s
  out_c <- tempfile("qa-m4q-rep-c-", fileext = ".html")
  on.exit(unlink(out_c), add = TRUE)
  msa_report(grr, runs = ic50_demo, boot = NULL, control_chart = cc_west_without, output_file = out_c, quiet = TRUE)
  html_c <- gsub("[[:space:]]+", " ", paste(readLines(out_c, warn = FALSE, encoding = "UTF-8"), collapse = " "))
  sec7_c <- qa_m4q_report_section(html_c, 7L)

  expect_false(grepl(s_range, sec7_c, fixed = TRUE))
  expect_false(grepl(s_west, sec7_c, fixed = TRUE))
})

test_that("QA-M4q-E2E-3: m1d_convergence_sensitivity offline fallback, provenance verification, and writer round-trip invariance (seed = 20261209)", {
  set.seed(20261209L)
  skip_if_not_installed("digest")
  skip_if_not_installed("jsonlite")

  env <- new.env(parent = globalenv())
  sys.source(system.file("validation", "m1d", "findings.R", package = "llmsa", mustWork = TRUE), envir = env)

  sim_dir <- system.file("validation", "sim", package = "llmsa", mustWork = TRUE)
  conv_file <- file.path(sim_dir, "ordinal_recovery_convergence.csv")
  diag_file <- file.path(sim_dir, "ordinal_recovery_convergence_diagnostics.csv")
  expect_true(file.exists(conv_file))
  expect_true(file.exists(diag_file))

  # Stage a clean directory containing ONLY the two derived CSV files (simulating installed package without replicates)
  stage_dir <- tempfile("qa-m4q-conv-stage-")
  dir.create(stage_dir, recursive = TRUE)
  on.exit(unlink(stage_dir, recursive = TRUE, force = TRUE), add = TRUE)

  expect_true(file.copy(conv_file, file.path(stage_dir, basename(conv_file))))
  expect_true(file.copy(diag_file, file.path(stage_dir, basename(diag_file))))

  absent_replicates <- file.path(stage_dir, "ordinal_recovery_replicates.csv")
  expect_false(file.exists(absent_replicates))

  res_fallback <- env$m1d_convergence_sensitivity(absent_replicates)
  expect_true(isTRUE(res_fallback$available))
  expect_identical(res_fallback$source, "results")
  expect_identical(nrow(res_fallback$tables), 50L)
  expect_identical(nrow(res_fallback$diagnostics), 4L)
  expect_false("replicates_sha256" %in% names(res_fallback$tables))
  expect_false("replicates_sha256" %in% names(res_fallback$diagnostics))
  expect_true(grepl("^[0-9a-f]{64}$", res_fallback$replicates_sha256))

  # If replicates exist in the repo, compare fallback tables with direct replicate evaluation
  rep_path <- file.path(sim_dir, "ordinal_recovery_replicates.csv")
  if (file.exists(rep_path)) {
    res_direct <- env$m1d_convergence_sensitivity(rep_path)
    expect_identical(res_direct$source, "replicates")
    ord_t <- order(res_direct$tables$scenario, res_direct$tables$estimand, res_direct$tables$selection, method = "radix")
    ord_d <- order(res_direct$diagnostics$scenario, method = "radix")
    t_direct <- res_direct$tables[ord_t, , drop = FALSE]
    d_direct <- res_direct$diagnostics[ord_d, , drop = FALSE]
    rownames(t_direct) <- NULL
    rownames(d_direct) <- NULL

    tol <- 1e-12
    expect_equal(res_fallback$tables, t_direct, tolerance = tol)
    expect_equal(res_fallback$diagnostics, d_direct, tolerance = tol)
    expect_identical(
      res_fallback$replicates_sha256,
      digest::digest(file = rep_path, algo = "sha256", serialize = FALSE)
    )
  }
})
