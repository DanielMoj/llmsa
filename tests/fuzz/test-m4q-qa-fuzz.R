# QA / Red Team fuzz & boundary tests for M4q (fixed seed: 20261209)

qa_m4q_fuzz_conditions <- function(expr) {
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

qa_m4q_used_columns_ref <- function(template, columns) {
  if (is.na(template)) return(character())
  ch <- strsplit(enc2utf8(template), "", fixed = TRUE)[[1L]]
  columns <- enc2utf8(columns)
  opens <- which(ch == "{")
  closes <- which(ch == "}")
  used <- character()
  free <- 1L
  for (i in opens) {
    if (i < free) next
    j <- closes[closes > i][1L]
    if (is.na(j)) break
    if (any(opens > i & opens < j)) next
    name <- if (j > i + 1L) paste(ch[(i + 1L):(j - 1L)], collapse = "") else ""
    if (name %in% columns) {
      used <- c(used, name)
      free <- j + 1L
    }
  }
  unique(used)
}

test_that("QA-M4q-FUZZ-1: msa_design missing-template and missing-field checks satisfy reference invariants across randomized multi-type item tables and templates (seed = 20261209)", {
  set.seed(20261209L)

  col_oe <- paste0("Gr", intToUtf8(c(0x00f6L, 0x00dfL)), "e")
  col_names <- c("text", "gene symbol", "1st_col", "_under", "a-b", col_oe, "num_val", "fct_val")
  tokens_pool <- c(
    paste0("{", col_names, "}"),
    paste0("{{", col_names, "}}"),
    '{"json": "{gene symbol}"}',
    "{ 1st_col }",
    "{_under }",
    "{unknown_A}",
    paste0("{Unbekannt_", intToUtf8(0x00e4L), "}"),
    "{}",
    "{",
    "}",
    "plain text"
  )

  for (iter in seq_len(80L)) {
    n_items <- sample(c(3L, 10L, 11L, 14L), 1L)
    ids <- sprintf("it_%02d_%02d", iter, seq_len(n_items))
    items <- data.frame(
      item_id = ids,
      text = paste0("txt_", seq_len(n_items)),
      `gene symbol` = paste0("g_", seq_len(n_items)),
      `1st_col` = seq_len(n_items),
      `_under` = rep(c(TRUE, FALSE), length.out = n_items),
      `a-b` = as.numeric(seq_len(n_items)) * 0.5,
      num_val = as.numeric(seq_len(n_items)),
      fct_val = factor(rep(c("low", "high"), length.out = n_items)),
      stringsAsFactors = FALSE,
      check.names = FALSE
    )
    items[[col_oe]] <- paste0("sz_", seq_len(n_items))

    # Randomly inject missing values (NA, NaN, addNA factor) into a subset of columns
    na_cols <- sample(setdiff(col_names, "item_id"), sample(0:3, 1L))
    affected_by_col <- list()
    for (col in na_cols) {
      k_na <- sample(seq_len(n_items), sample(1:n_items, 1L))
      affected_by_col[[col]] <- ids[sort(k_na)]
      if (col == "num_val") {
        items[[col]][k_na] <- sample(c(NA_real_, NaN), length(k_na), replace = TRUE)
      } else if (col == "fct_val") {
        items[[col]][k_na] <- NA
        if (runif(1L) < 0.5) items[[col]] <- addNA(items[[col]])
      } else {
        items[[col]][k_na] <- NA
      }
    }

    # Build 2 to 3 templates, occasionally injecting an NA template
    n_prompts <- sample(2:3, 1L)
    p_names <- paste0("P_", iter, "_", seq_len(n_prompts))
    prompts <- stats::setNames(character(n_prompts), p_names)
    for (p_idx in seq_len(n_prompts)) {
      if (runif(1L) < 0.12) {
        prompts[p_idx] <- NA_character_
      } else {
        prompts[p_idx] <- paste(sample(tokens_pool, sample(2:6, 1L), replace = TRUE), collapse = " ")
      }
    }

    # Reference calculation of missing templates and used columns with missing values
    missing_tpls <- p_names[is.na(prompts)]
    prompt_Verify <- list()
    for (pid in p_names[!is.na(prompts)]) {
      u_cols <- qa_m4q_used_columns_ref(prompts[[pid]], names(items))
      bad_u <- intersect(u_cols, na_cols)
      if (length(bad_u)) {
        aff_rows <- Reduce(`|`, lapply(bad_u, function(c_nm) {
          f <- items[[c_nm]]
          if (is.factor(f)) is.na(f) | is.na(as.character(f)) else is.na(f)
        }))
        prompt_Verify[[pid]] <- list(
          cols = bad_u,
          items = ids[aff_rows]
        )
      }
    }

    expect_err <- (length(missing_tpls) > 0L) || (length(prompt_Verify) > 0L)
    stage <- sample(c("warn", "error", "keep"), 1L)
    res <- qa_m4q_fuzz_conditions(
      msa_design(items, prompts, models = "m", reps = 1, order = "fixed", placeholders = stage)
    )

    if (expect_err) {
      expect_s3_class(res$value, "error")
      expect_identical(res$warnings, character())
      expect_identical(res$messages, character())
      msg <- conditionMessage(res$value)
      for (mt in missing_tpls) expect_match(msg, mt, fixed = TRUE)
      for (pid in names(prompt_Verify)) {
        pv <- prompt_Verify[[pid]]
        expect_match(msg, pid, fixed = TRUE)
        for (c_nm in pv$cols) expect_match(msg, c_nm, fixed = TRUE)
        for (it_id in utils::head(pv$items, 10L)) expect_match(msg, it_id, fixed = TRUE)
        if (length(pv$items) > 10L) {
          for (it_beyond in pv$items[-seq_len(10L)]) {
            # Ensure omitted items are not listed unless they appeared in the first 10 of another prompt
            in_other_head <- any(vapply(prompt_Verify, function(other) it_beyond %in% utils::head(other$items, 10L), logical(1)))
            if (!in_other_head) expect_false(grepl(it_beyond, msg, fixed = TRUE))
          }
          expect_match(msg, as.character(length(pv$items)), fixed = TRUE)
        }
      }
    } else {
      # When no missing template or missing used field exists, only unknown-placeholder error can trigger in stage == "error"
      if (inherits(res$value, "error")) {
        expect_identical(stage, "error")
        expect_match(conditionMessage(res$value), "Unknown placeholders", fixed = TRUE)
      } else {
        expect_s3_class(res$value, "msa_design")
      }
    }
  }
})

test_that("QA-M4q-FUZZ-2: hash_text and msa_run prompt_hash match both binary file and digest routes across randomized UTF-8, Latin-1, and control/newline sequences (seed = 20261209)", {
  set.seed(20261209L)
  skip_if_not_installed("digest")

  lf <- intToUtf8(10L)
  cr <- intToUtf8(13L)
  crlf <- paste0(cr, lf)
  tab <- intToUtf8(9L)
  vt <- intToUtf8(11L)
  ff <- intToUtf8(12L)

  atoms <- c(
    "A", "z", "0", " ", tab, vt, ff,
    lf, crlf, cr, paste0(lf, lf), paste0(cr, crlf),
    intToUtf8(0x00e4L), intToUtf8(0x00dfL), intToUtf8(0x00b5L), intToUtf8(0x03b1L),
    intToUtf8(0x2014L), intToUtf8(0x2212L), intToUtf8(c(0x4e2dL, 0x6587L)),
    intToUtf8(0x1f600L), intToUtf8(0x1f9ecL)
  )

  n_samples <- 120L
  prompts <- character(n_samples)
  for (i in seq_len(n_samples)) {
    k <- sample(0:15, 1L)
    prompts[i] <- if (k == 0L) "" else paste(sample(atoms, k, replace = TRUE), collapse = "")
  }
  names(prompts) <- sprintf("P%03d", seq_len(n_samples))

  # Add explicit Latin-1 encoded strings
  lat1_vec <- iconv(
    c(
      paste0("caf", intToUtf8(0x00e9L), crlf, "lait"),
      paste0("Gr", intToUtf8(c(0x00f6L, 0x00dfL)), "e", lf),
      paste0(intToUtf8(0x00fcL), cr)
    ),
    from = "UTF-8",
    to = "latin1"
  )
  all_inputs <- c(as.list(prompts), as.list(lat1_vec))

  tmp_f <- tempfile("qa-m4q-fuzz-md5-")
  on.exit(unlink(tmp_f), add = TRUE)

  for (inp in all_inputs) {
    bytes <- c(charToRaw(enc2utf8(inp)), as.raw(0x0aL))
    writeBin(bytes, tmp_f)
    h_file <- unname(tools::md5sum(tmp_f))
    h_digest <- digest::digest(bytes, algo = "md5", serialize = FALSE)
    h_prod <- llmsa:::hash_text(inp)

    expect_identical(h_file, h_digest)
    expect_identical(h_prod, h_file)
  }
})

test_that("QA-M4q-FUZZ-3: m1d_convergence_sensitivity reader rejects malformed CSV schemas, negative counts, duplicate keys, and mismatched SHA-256 provenance (seed = 20261209)", {
  set.seed(20261209L)
  skip_if_not_installed("digest")

  env <- new.env(parent = globalenv())
  sys.source(system.file("validation", "m1d", "findings.R", package = "llmsa", mustWork = TRUE), envir = env)

  work <- tempfile("qa-m4q-fuzz-conv-")
  dir.create(work, recursive = TRUE)
  on.exit(unlink(work, recursive = TRUE, force = TRUE), add = TRUE)

  # Generate valid synthetic replicate file and write baseline result CSVs
  rep_df <- data.frame(
    scenario = rep(c("S1", "S2"), each = 4L),
    rep = rep(1:4, 2L),
    estimand = "item",
    estimate = c(0.9, 1.1, 1.0, 1.2, 2.0, 2.2, 1.8, 2.1),
    true = rep(c(1.0, 2.0), each = 4L),
    converged = c(TRUE, TRUE, FALSE, TRUE, TRUE, FALSE, TRUE, NA),
    singular = c(FALSE, TRUE, FALSE, FALSE, TRUE, FALSE, FALSE, NA),
    stringsAsFactors = FALSE
  )
  rep_path <- file.path(work, "ordinal_recovery_replicates.csv")
  utils::write.csv(rep_df, rep_path, row.names = FALSE)

  written_paths <- env$m1d_write_convergence_sensitivity(rep_path, work)
  unlink(rep_path)

  base_tables <- utils::read.csv(written_paths[["tables"]], check.names = FALSE, stringsAsFactors = FALSE)
  base_diag <- utils::read.csv(written_paths[["diagnostics"]], check.names = FALSE, stringsAsFactors = FALSE)

  restore_files <- function() {
    utils::write.csv(base_tables, written_paths[["tables"]], row.names = FALSE)
    utils::write.csv(base_diag, written_paths[["diagnostics"]], row.names = FALSE)
  }

  # 1. Corruptions of ordinal_recovery_convergence.csv
  corrupt_tables <- list(
    # Negative integer count n
    { d <- base_tables; d$n[1L] <- -1L; d },
    # Non-integer n
    { d <- base_tables; d$n[1L] <- "1.5"; d },
    # Empty key cell
    { d <- base_tables; d$estimand[1L] <- ""; d },
    # Duplicate key (scenario, estimand, selection)
    { d <- base_tables; d[2L, c("scenario", "estimand", "selection")] <- d[1L, c("scenario", "estimand", "selection")]; d },
    # Malformed SHA-256 (uppercase or wrong length)
    { d <- base_tables; d$replicates_sha256[1L] <- toupper(d$replicates_sha256[1L]); d },
    { d <- base_tables; d$replicates_sha256[1L] <- substr(d$replicates_sha256[1L], 1L, 63L); d },
    # Extra unexpected column
    { d <- base_tables; d$extra_col <- 1L; d },
    # Zero rows
    base_tables[0L, , drop = FALSE]
  )

  for (bad_t in corrupt_tables) {
    utils::write.csv(bad_t, written_paths[["tables"]], row.names = FALSE)
    res <- qa_m4q_fuzz_conditions(env$m1d_convergence_sensitivity(rep_path))
    expect_s3_class(res$value, "error")
    restore_files()
  }

  # 2. Corruptions of ordinal_recovery_convergence_diagnostics.csv
  corrupt_diag <- list(
    # Negative nonconverged count
    { d <- base_diag; d$nonconverged[1L] <- -2L; d },
    # Negative singular_unknown count
    { d <- base_diag; d$singular_unknown[1L] <- -1L; d },
    # Duplicate scenario key
    { d <- base_diag; d$scenario[2L] <- d$scenario[1L]; d },
    # Conflicting valid SHA-256 between diagnostics and tables
    { d <- base_diag; d$replicates_sha256 <- paste(rep("a", 64L), collapse = ""); d },
    # Zero rows
    base_diag[0L, , drop = FALSE]
  )

  for (bad_d in corrupt_diag) {
    utils::write.csv(bad_d, written_paths[["diagnostics"]], row.names = FALSE)
    res <- qa_m4q_fuzz_conditions(env$m1d_convergence_sensitivity(rep_path))
    expect_s3_class(res$value, "error")
    restore_files()
  }

  # Confirm clean restoration works
  clean <- env$m1d_convergence_sensitivity(rep_path)
  expect_true(isTRUE(clean$available))
  expect_identical(clean$source, "results")
})
