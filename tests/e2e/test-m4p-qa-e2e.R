# QA / Red Team E2E tests for M4p (fixed seed: 20261206)

qa_m4p_conditions <- function(expr) {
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

qa_m4p_rng_state <- function() {
  if (exists(".Random.seed", envir = globalenv(), inherits = FALSE)) {
    get(".Random.seed", envir = globalenv(), inherits = FALSE)
  } else {
    NULL
  }
}

test_that("QA-M4p-E2E-1: parse_number and parse_choice transition warnings integrate cleanly with msa_run and parse_by_prompt (seed = 20261206)", {
  set.seed(20261206L)

  items <- data.frame(
    item_id = sprintf("I%02d", 1:4),
    text = c(
      "Sample {item_id} with {extra_col}",
      "Sample {{text}} literal",
      "Sample with {unbekannt_im_feld}",
      "Sample plain"
    ),
    extra_col = c("{text}", "val2", "val3", "val4"),
    `1st col` = c("A", "B", "C", "D"),
    stringsAsFactors = FALSE,
    check.names = FALSE
  )

  prompts <- c(
    p_num = 'Numeric for {text} [{extra_col}] ({1st col}) JSON {"k": 1}',
    p_cat = "Category for {{text}} and {{{extra_col}}}"
  )

  # Verify placeholder error mode rejects unknown placeholders in template
  bad_prompts <- c(prompts, p_bad = "Template with {missing_col} and {Gr\u00f6\u00dfe}")
  res_err <- qa_m4p_conditions(
    msa_design(items, bad_prompts, models = "m1", reps = 1, blocks = 1,
               order = "fixed", placeholders = "error")
  )
  expect_s3_class(res_err$value, "error")
  expect_identical(res_err$warnings, character())
  expect_match(conditionMessage(res_err$value), "p_bad: missing_col, Gr\u00f6\u00dfe", fixed = TRUE)

  # Verify placeholder warn mode emits one warning and leaves unknown placeholders intact
  res_warn <- qa_m4p_conditions(
    msa_design(items, bad_prompts, models = "m1", reps = 1, blocks = 1,
               order = "fixed", placeholders = "warn")
  )
  expect_s3_class(res_warn$value, "msa_design")
  expect_identical(length(res_warn$warnings), 1L)
  expect_match(res_warn$warnings, "p_bad: missing_col, Gr\u00f6\u00dfe", fixed = TRUE)
  expect_match(res_warn$warnings, "0.4.0", fixed = TRUE)
  bad_rows <- res_warn$value[res_warn$value$prompt_id == "p_bad", ]
  expect_true(all(grepl("{missing_col}", bad_rows$prompt, fixed = TRUE)))
  expect_true(all(grepl("{Gr\u00f6\u00dfe}", bad_rows$prompt, fixed = TRUE)))

  # Verify single-pass substitution without unknown template placeholders
  res_ok <- qa_m4p_conditions(
    msa_design(items, prompts, models = "m1", reps = 2, blocks = 1,
               order = "random", seed = 4242L, placeholders = "error")
  )
  expect_s3_class(res_ok$value, "msa_design")
  expect_identical(res_ok$warnings, character())
  des <- res_ok$value

  # Item I01 in p_num: {text} has "{item_id} with {extra_col}" and {extra_col} has "{text}" -> neither re-substituted
  p_i01_num <- unique(des$prompt[des$item_id == "I01" & des$prompt_id == "p_num"])
  expect_identical(
    p_i01_num,
    'Numeric for Sample {item_id} with {extra_col} [{text}] (A) JSON {"k": 1}'
  )
  p_i01_cat <- unique(des$prompt[des$item_id == "I01" & des$prompt_id == "p_cat"])
  expect_identical(
    p_i01_cat,
    "Category for {Sample {item_id} with {extra_col}} and {{{text}}}"
  )

  # Run pipeline with parse_by_prompt exercising ambiguous = "warn" vs "na" vs "first" and parse_choice whole_word
  num_responses <- c(
    I01 = "12.5",
    I02 = "between 10 and 20",
    I03 = "< 5.5",
    I04 = "\u22123.25"
  )
  cat_responses <- c(
    I01 = "Likely benign",
    I02 = "Benign or likely benign",
    I03 = "Pathogenic",
    I04 = "Subpathogenic variant"
  )

  backend <- function(prompt, model, row) {
    if (row$prompt_id == "p_num") {
      num_responses[[row$item_id]]
    } else {
      cat_responses[[row$item_id]]
    }
  }

  tiers <- c("Benign", "Likely benign", "VUS", "Likely pathogenic", "Pathogenic")

  # Default transition warning mode in msa_run
  run_warn <- qa_m4p_conditions(
    msa_run(
      des,
      backend,
      parse_by_prompt = list(
        p_num = parse_number(decimal = "."),
        p_cat = parse_choice(tiers)
      ),
      verbose = FALSE
    )
  )
  expect_s3_class(run_warn$value, "msa_runs")
  # p_num has 2 ambiguous items x 2 reps = 4 number warnings; p_cat has 2 differing items x 2 reps = 4 choice warnings
  expect_identical(sum(grepl("ambiguous", run_warn$warnings, fixed = TRUE)), 4L)
  expect_identical(sum(grepl("whole_word", run_warn$warnings, fixed = TRUE)), 4L)

  # Strict 0.4.0 target mode: ambiguous = "na", whole_word = TRUE -> 0 transition warnings
  run_strict <- qa_m4p_conditions(
    msa_run(
      des,
      backend,
      parse_by_prompt = list(
        p_num = parse_number(decimal = ".", ambiguous = "na"),
        p_cat = parse_choice(tiers, whole_word = TRUE)
      ),
      verbose = FALSE
    )
  )
  expect_s3_class(run_strict$value, "msa_runs")
  expect_identical(run_strict$warnings, character())

  df_w <- as.data.frame(run_warn$value)
  df_s <- as.data.frame(run_strict$value)
  df_w <- df_w[order(df_w$prompt_id, df_w$item_id, df_w$rep), ]
  df_s <- df_s[order(df_s$prompt_id, df_s$item_id, df_s$rep), ]

  # Unambiguous items match between warn and strict; ambiguous ones become NA in strict
  expect_identical(
    df_w$value[df_w$prompt_id == "p_num" & df_w$item_id == "I01"],
    c("12.5", "12.5")
  )
  expect_identical(
    df_s$value[df_s$prompt_id == "p_num" & df_s$item_id == "I01"],
    c("12.5", "12.5")
  )
  expect_identical(
    df_w$value[df_w$prompt_id == "p_num" & df_w$item_id == "I04"],
    c("-3.25", "-3.25")
  )
  expect_identical(
    df_s$value[df_s$prompt_id == "p_num" & df_s$item_id == "I04"],
    c("-3.25", "-3.25")
  )
  expect_identical(
    df_w$value[df_w$prompt_id == "p_num" & df_w$item_id %in% c("I02", "I03")],
    c("10", "10", "5.5", "5.5")
  )
  expect_true(all(is.na(df_s$value[df_s$prompt_id == "p_num" & df_s$item_id %in% c("I02", "I03")])))

  expect_identical(
    df_w$value[df_w$prompt_id == "p_cat" & df_w$item_id == "I02"],
    c("Likely benign", "Likely benign")
  )
  expect_true(all(is.na(df_s$value[df_s$prompt_id == "p_cat" & df_s$item_id == "I02"])))
  expect_identical(
    df_w$value[df_w$prompt_id == "p_cat" & df_w$item_id == "I04"],
    c("Pathogenic", "Pathogenic")
  )
  expect_true(all(is.na(df_s$value[df_s$prompt_id == "p_cat" & df_s$item_id == "I04"])))
})

test_that("QA-M4p-E2E-2: caller RNG stream is preserved across msa_design and msa_boot with active or absent .Random.seed and across error paths (seed = 20261206)", {
  old_kind <- RNGkind()
  old_seed <- qa_m4p_rng_state()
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

  fit <- msa_fit(ic50_demo, type = "numeric")

  # Case 1: Active RNG stream in globalenv()
  set.seed(20261206L)
  stream_before <- qa_m4p_rng_state()
  expect_false(is.null(stream_before))

  d1 <- msa_design(c("a", "b", "c"), c(p1 = "{text}", p2 = "Ask {text}"),
                   models = c("m1", "m2"), reps = 2, seed = 77L, placeholders = "error")
  expect_identical(qa_m4p_rng_state(), stream_before)

  b1 <- msa_boot(fit, nsim = 4, seed = 88L)
  expect_identical(qa_m4p_rng_state(), stream_before)
  expect_identical(attr(b1, "seed"), 88L)

  # Error path in msa_boot with seed must also preserve .Random.seed
  err_boot <- qa_m4p_conditions(msa_boot("not_a_fit", nsim = 4, seed = 88L))
  expect_s3_class(err_boot$value, "error")
  expect_identical(qa_m4p_rng_state(), stream_before)

  # Draw next uniform number and confirm it matches fresh set.seed(20261206L)
  u_after <- runif(5)
  set.seed(20261206L)
  u_direct <- runif(5)
  expect_identical(u_after, u_direct)

  # Case 2: No .Random.seed in globalenv() before calls
  if (exists(".Random.seed", envir = globalenv(), inherits = FALSE)) {
    rm(".Random.seed", envir = globalenv())
  }
  expect_false(exists(".Random.seed", envir = globalenv(), inherits = FALSE))

  d2 <- msa_design(c("a", "b", "c"), c(p1 = "{text}", p2 = "Ask {text}"),
                   models = c("m1", "m2"), reps = 2, seed = 77L, placeholders = "error")
  expect_false(exists(".Random.seed", envir = globalenv(), inherits = FALSE))
  expect_identical(d1, d2)

  b2 <- msa_boot(fit, nsim = 4, seed = 88L)
  expect_false(exists(".Random.seed", envir = globalenv(), inherits = FALSE))
  expect_identical(b1, b2)

  err_boot_absent <- qa_m4p_conditions(msa_boot("not_a_fit", nsim = 4, seed = 88L))
  expect_s3_class(err_boot_absent$value, "error")
  expect_false(exists(".Random.seed", envir = globalenv(), inherits = FALSE))
})

test_that("QA-M4p-E2E-3: msa_control_chart validation and msa_report temporary output_file contract work end-to-end without polluting working directory (seed = 20261206)", {
  set.seed(20261206L)

  # Control chart rule validation and baseline validation
  x_ctrl <- c(0.91, 0.93, 0.92, 0.90, 0.94, 0.91, 0.85, 0.83)
  err_rules <- qa_m4p_conditions(
    msa_control_chart(x_ctrl, center = 0.92, sd = 0.02, rules = c("1_2s", "r_4s", "10_X"))
  )
  expect_s3_class(err_rules$value, "error")
  expect_match(conditionMessage(err_rules$value), "r_4s", fixed = TRUE)
  expect_match(conditionMessage(err_rules$value), "10_X", fixed = TRUE)

  err_nb_sd <- qa_m4p_conditions(
    msa_control_chart(x_ctrl, center = 0.92, sd = NULL, n_baseline = 1)
  )
  expect_s3_class(err_nb_sd$value, "error")
  expect_match(conditionMessage(err_nb_sd$value), "n_baseline", fixed = TRUE)

  err_nb_ctr <- qa_m4p_conditions(
    msa_control_chart(x_ctrl, center = NULL, sd = 0.02, n_baseline = 0)
  )
  expect_s3_class(err_nb_ctr$value, "error")
  expect_match(conditionMessage(err_nb_ctr$value), "n_baseline", fixed = TRUE)

  # With center = NULL and sd supplied, n_baseline = 1 is valid
  cc_nb1 <- msa_control_chart(x_ctrl, center = NULL, sd = 0.02, n_baseline = 1)
  expect_s3_class(cc_nb1, "msa_control_chart")
  expect_identical(attr(cc_nb1, "center"), x_ctrl[1])

  # When both center and sd are supplied, unusual n_baseline is ignored
  cc_both <- msa_control_chart(x_ctrl, center = 0.92, sd = 0.02, n_baseline = 0)
  expect_s3_class(cc_both, "msa_control_chart")

  skip_if_not_installed("rmarkdown")
  skip_if_not_installed("knitr")
  skip_if_not(rmarkdown::pandoc_available(), "pandoc not available")

  fit <- msa_fit(ic50_demo, type = "numeric")
  grr <- msa_grr(fit)

  work_dir <- tempfile("qa_m4p_wd_")
  dir.create(work_dir, recursive = TRUE)
  old_wd <- setwd(work_dir)
  on.exit({
    setwd(old_wd)
    unlink(work_dir, recursive = TRUE, force = TRUE)
  }, add = TRUE)

  # 1. Omitted output_file -> renders in tempdir(), returns existing path, emits 1 warning with directory, leaves getwd() empty
  res_omit <- qa_m4p_conditions(
    msa_report(grr, runs = ic50_demo, control_chart = cc_both, quiet = TRUE)
  )
  expect_true(is.character(res_omit$value) && length(res_omit$value) == 1L)
  expect_true(file.exists(res_omit$value))
  on.exit(unlink(dirname(res_omit$value), recursive = TRUE, force = TRUE), add = TRUE)
  expect_identical(
     normalizePath(dirname(dirname(res_omit$value)), winslash = "/", mustWork = TRUE),
     normalizePath(tempdir(), winslash = "/", mustWork = TRUE)
  )
  expect_identical(length(res_omit$warnings), 1L)
  expect_match(res_omit$warnings, "output_file", fixed = TRUE)
  expect_match(res_omit$warnings, dirname(res_omit$value), fixed = TRUE)
  expect_identical(list.files(work_dir, all.files = TRUE, no.. = TRUE), character())

  # 2. Explicit output_file = NULL -> renders in tempdir(), no warning, leaves getwd() empty
  res_null <- qa_m4p_conditions(
    msa_report(grr, runs = ic50_demo, control_chart = cc_both, output_file = NULL, quiet = TRUE)
  )
  expect_true(is.character(res_null$value) && length(res_null$value) == 1L)
  expect_true(file.exists(res_null$value))
  on.exit(unlink(dirname(res_null$value), recursive = TRUE, force = TRUE), add = TRUE)
  expect_identical(res_null$warnings, character())
  expect_identical(list.files(work_dir, all.files = TRUE, no.. = TRUE), character())

  # 3. Explicit output_file path -> renders at target, no warning, leaves getwd() empty
  target_dir <- tempfile("qa_m4p_target_")
  dir.create(target_dir, recursive = TRUE)
  on.exit(unlink(target_dir, recursive = TRUE, force = TRUE), add = TRUE)
  target_file <- file.path(target_dir, "custom_report.html")
  res_explicit <- qa_m4p_conditions(
    msa_report(grr, runs = ic50_demo, control_chart = cc_both, output_file = target_file, quiet = TRUE)
  )
  expect_identical(res_explicit$warnings, character())
  expect_true(file.exists(target_file))
  expect_identical(
    normalizePath(res_explicit$value, winslash = "/", mustWork = TRUE),
    normalizePath(target_file, winslash = "/", mustWork = TRUE)
  )
  expect_identical(list.files(work_dir, all.files = TRUE, no.. = TRUE), character())
})
