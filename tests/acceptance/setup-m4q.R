# Helpers for the M4q acceptance tests (docs/05-ausbau-stufe1-2.md, K-M4q-1 to
# K-M4q-7); a setup file for the reason given in setup-acceptance.R.
#
# The comparison state is the tag done/M4p (docs/05 §M4q, line 115: "wie nach
# M4p" means the same return value under identical()). ANK-36 names the tag, its
# commit and five files with SHA-256, size and blob id. acc_m4q_m4p() reads
# R/design.R, R/utils.R and R/plan.R with git cat-file into temporary files
# (never into the working tree), checks them against ANK-36 and sources them
# into one environment whose parent is the namespace under test (as
# acc_m4p_v020() does for v0.2.0); M4q changes no other file under R/ (docs/05
# §M4q, Dateien). The report template of done/M4p gives the caption of the
# bootstrap table, the two sentences on R_4s and the text for a missing result;
# inst/validation/m1d/findings.R of done/M4p gives the column names and labels
# of today's return of m1d_convergence_sensitivity() (Nr. 6.1).
# Reference values come from reference/anchors/: ANK-36, ANK-96 (size limits),
# ANK-93 (rounding of the bootstrap table), ANK-TOL.arithmetic and
# ANK-TOL.parser_cases (through acc_m4p_design_groups()). The mini-references
# are written independently of R/: acc_m4q_used_columns() and acc_m4q_missing()
# follow ADR-062 Nr. 13.1 and docs/05 §M4q Nr. 1; acc_m4q_md5_file() and
# acc_m4q_md5_digest() are the two routes of Nr. 2.3;
# acc_m4q_convergence_reference() recomputes the convergence tables from the
# replicate file in the repository with the formulas that
# inst/validation/m1d/README.md names (Nr. 6.5). Items, templates, seeds,
# charts and scenarios below are test parameters, not reference values.
# Interpretations of points on which the spec is silent are listed in
# orchestrator/handoff/M4q/CRITERIA.json under "open" (ACC-n).
#
# K-M4q-6 and K-M4q-7 build the package once per test run (acc_m4q_build(),
# docs/05 §M4q Nr. 7.1); their test files end in -build and are left out of the
# mutation run (MUT_TEST_EXCLUDE, ADR-063 Nr. 10). No other M4q test builds the
# package or renders a vignette.

acc_m4q <- new.env(parent = emptyenv())   # cache for one test run

# Comparison state done/M4p (ANK-36) ----------------------------------------------------

# A file of done/M4p in a temporary file, checked against the SHA-256 of ANK-36.
acc_m4q_m4p_file <- function(path) {
  value <- acc_anchor("ANK-36")$value
  entry <- value$files[[path]]
  if (is.null(entry)) stop("acceptance: ANK-36 lists no ", path, call. = FALSE)
  file <- acc_m1c_baseline_text(value$ref, path)
  if (!identical(acc_sha256(file), entry$sha256)) {
    unlink(file)
    stop("acceptance: ", value$ref, ":", path, " does not carry the SHA-256 of ANK-36", call. = FALSE)
  }
  file
}

acc_m4q_m4p_r_files <- c("R/design.R", "R/utils.R", "R/plan.R")

acc_m4q_m4p <- function() {
  if (!is.null(acc_m4q$m4p)) return(acc_m4q$m4p)
  env <- new.env(parent = asNamespace(acc_pkg))
  for (path in acc_m4q_m4p_r_files) {
    file <- acc_m4q_m4p_file(path)
    sys.source(file, envir = env, keep.source = FALSE)
    unlink(file)
  }
  acc_m4q$m4p <- env
  env
}

acc_m4q_m4p_template <- function() {
  if (!is.null(acc_m4q$template)) return(acc_m4q$template)
  file <- acc_m4q_m4p_file("inst/templates/validation_report.Rmd")
  lines <- readLines(file, warn = FALSE, encoding = "UTF-8")
  unlink(file)
  acc_m4q$template <- lines
  lines
}

# Code lines of the R chunk `label` of an R Markdown text.
acc_m4q_chunk <- function(lines, label) {
  open <- grep(sprintf("^```\\{r[[:space:]]+%s[[:space:]]*[,}]", label), lines)
  if (length(open) != 1L) stop("acceptance: no single chunk ", label, " in the template of done/M4p", call. = FALSE)
  close <- grep("^```[[:space:]]*$", lines)
  close <- close[close > open][1]
  if (is.na(close)) stop("acceptance: chunk ", label, " of done/M4p is not closed", call. = FALSE)
  if (close == open + 1L) character() else lines[(open + 1L):(close - 1L)]
}

# Calls to `fun` (a name, also as pkg::fun) in parsed code, depth first.
acc_m4q_calls <- function(exprs, fun) {
  found <- list()
  walk <- function(e) {
    if (!is.call(e)) return(invisible())
    head <- e[[1]]
    if ((is.name(head) && identical(as.character(head), fun)) ||
        (is.call(head) && length(head) == 3L && as.character(head[[1]]) %in% c("::", ":::") &&
           identical(as.character(head[[3]]), fun))) {
      found[[length(found) + 1L]] <<- e
    }
    for (k in seq_along(e)[-1]) if (!identical(e[[k]], quote(expr = ))) walk(e[[k]])
  }
  for (x in exprs) walk(x)
  found
}

# The text the template of done/M4p shows for a missing result: the value of
# na_text in its setup chunk, a Markdown emphasis.
acc_m4q_na_text <- function() {
  exprs <- parse(text = acc_m4q_chunk(acc_m4q_m4p_template(), "setup"), keep.source = FALSE)
  hit <- Filter(function(e) identical(as.character(e[[2]]), "na_text"), acc_m4q_calls(exprs, "<-"))
  if (length(hit) != 1L || !is.character(hit[[1]][[3]])) {
    stop("acceptance: no single na_text assignment in the template of done/M4p", call. = FALSE)
  }
  hit[[1]][[3]]
}

# The sentence of na_text without its emphasis marks ("Not assessed in this
# validation." in docs/05 K-M4q-4).
acc_m4q_na_sentence <- function() {
  x <- acc_m4q_na_text()
  if (!grepl("^\\*[^*]+\\*$", x)) stop("acceptance: na_text of done/M4p is no emphasis: ", x, call. = FALSE)
  substr(x, 2L, nchar(x) - 1L)
}

# Caption of the bootstrap table as the template of done/M4p builds it for
# `boot` (Nr. 4.1: "mit derselben Beschriftung wie nach M4p").
acc_m4q_boot_caption <- function(boot) {
  exprs <- parse(text = acc_m4q_chunk(acc_m4q_m4p_template(), "boot"), keep.source = FALSE)
  kables <- Filter(function(e) !is.null(e$caption), acc_m4q_calls(exprs, "kable"))
  if (length(kables) != 1L) stop("acceptance: no single captioned kable() in the boot chunk of done/M4p", call. = FALSE)
  env <- new.env(parent = baseenv())
  env$params <- list(boot = boot)
  eval(kables[[1]]$caption, env)
}

# The sentence on R_4s that the control-chart chunk of done/M4p prints for a
# chart with the rule R_4s in the given reading: its output lines that are not
# part of the table.
acc_m4q_r4s_sentence <- function(reading) {
  key <- paste0("r4s_", reading)
  if (!is.null(acc_m4q[[key]])) return(acc_m4q[[key]])
  code <- acc_m4q_chunk(acc_m4q_m4p_template(), "control-chart")
  env <- new.env(parent = globalenv())
  env$na_text <- acc_m4q_na_text()
  env$params <- list(control_chart = data.frame(Rule = c("R_4s", "reject"), Violations = c(0L, 0L),
                                                Positions = c("", ""), stringsAsFactors = FALSE),
                     control_chart_reading = reading)
  out <- utils::capture.output(eval(parse(text = code, keep.source = FALSE), envir = env))
  out <- trimws(out)
  sentence <- out[nzchar(out) & !startsWith(out, "|")]
  if (length(sentence) != 1L) {
    stop("acceptance: the control-chart chunk of done/M4p prints no single sentence for reading ", reading, call. = FALSE)
  }
  acc_m4q[[key]] <- sentence
  sentence
}

# K-M4q-1: missing templates and missing field values ------------------------------------
#
# Substitution sites (ADR-062 Nr. 13.1, docs/05 §M4q Nr. 1.3): every "{" name
# "}" in the original template whose name is a column of the converted items,
# found once from left to right without overlap. A site starting at a "{" ends at
# the next "}"; the name between them holds no "{". The column names of these
# tests hold no braces (ADR-062 Nr. 13.4 fixes nothing for such names).
acc_m4q_used_columns <- function(template, columns) {
  if (is.na(template)) return(character())
  ch <- strsplit(enc2utf8(template), "", fixed = TRUE)[[1]]
  columns <- enc2utf8(columns)
  opens <- which(ch == "{")
  closes <- which(ch == "}")
  used <- character()
  free <- 1L   # first character not taken by a site
  for (i in opens) {
    if (i < free) next
    j <- closes[closes > i][1]
    if (is.na(j)) break
    if (any(opens > i & opens < j)) next   # a "{" before the next "}": no site starts at i
    name <- if (j > i + 1L) paste(ch[(i + 1L):(j - 1L)], collapse = "") else ""
    if (name %in% columns) {
      used <- c(used, name)
      free <- j + 1L
    }
  }
  unique(used)
}

# docs/05 K-M4q-1 and §M4q Nr. 1.2: prompt ids of missing templates, and per
# prompt id the used columns with a missing value (is.na()) and the affected
# items in the row order of `items`. `items` and `prompts` are converted.
acc_m4q_missing <- function(items, prompts) {
  affected <- list()
  for (id in names(prompts)) {
    if (is.na(prompts[[id]])) next
    cols <- acc_m4q_used_columns(prompts[[id]], names(items))
    cols <- cols[vapply(cols, function(col) any(is.na(items[[col]])), NA)]
    if (!length(cols)) next
    rows <- Reduce(`|`, lapply(cols, function(col) is.na(items[[col]])))
    affected[[id]] <- list(columns = cols, items = as.character(items$item_id[rows]))
  }
  list(templates = names(prompts)[is.na(prompts)], affected = affected)
}

# Names the message must hold and names it must not hold (Nr. 1.4: beyond ten
# affected items, the first ten ids and their number). Items and prompts are
# converted as done/M4p converts them (as_items(), as_named()).
acc_m4q_expected_names <- function(items, prompts) {
  m4p <- acc_m4q_m4p()
  miss <- acc_m4q_missing(m4p$as_items(items), m4p$as_named(prompts, "prompt"))
  required <- miss$templates
  counts <- integer()
  beyond <- character()
  for (id in names(miss$affected)) {
    a <- miss$affected[[id]]
    required <- c(required, id, a$columns, utils::head(a$items, 10L))
    if (length(a$items) > 10L) {
      counts <- c(counts, length(a$items))
      beyond <- c(beyond, a$items[-seq_len(10L)])
    }
  }
  required <- unique(required)
  list(required = required, counts = unique(counts), beyond = setdiff(unique(beyond), required),
       error = length(miss$templates) > 0L || length(miss$affected) > 0L)
}

# Stages of the argument placeholders; NULL: not passed (the default).
acc_m4q_stages <- list(NULL, "warn", "error", "keep")

acc_m4q_stage_label <- function(stage) if (is.null(stage)) "placeholders not passed" else sprintf("placeholders = \"%s\"", stage)

acc_m4q_design <- function(items, prompts, stage = NULL, fun = msa_design, models = c(mq = "model-q"), reps = 1,
                           blocks = 1, order = "fixed", seed = NULL) {
  args <- list(items, prompts, models = models, reps = reps, blocks = blocks, order = order)
  if (!is.null(seed)) args$seed <- seed
  if (!is.null(stage)) args$placeholders <- stage
  acc_m3a_conditions(do.call(fun, args))
}

acc_m4q_named_in <- function(names, msg) names[vapply(names, function(n) grepl(n, msg, fixed = TRUE), NA)]

# A named error (ADR-062 Nr. 1.1) with the names of acc_m4q_expected_names(),
# without the names in `absent`, and without a warning or message before it
# (Nr. 1.1).
acc_m4q_expect_missing_error <- function(res, items, prompts, what, absent = character()) {
  exp <- acc_m4q_expected_names(items, prompts)
  if (!exp$error) stop("acceptance: test input without a missing template or used value: ", what, call. = FALSE)
  is_error <- inherits(res$value, "error")
  expect_true(is_error, label = sprintf("%s: msa_design() ends with an error and returns no plan", what))
  expect_identical(length(res$warnings), 0L,
                   label = sprintf("%s: warnings before the error (Nr. 1.1: none) [%s]", what, paste(res$warnings, collapse = " | ")))
  expect_identical(length(res$messages), 0L,
                   label = sprintf("%s: messages before the error [%s]", what, paste(res$messages, collapse = " | ")))
  if (!is_error) return(invisible(FALSE))
  msg <- conditionMessage(res$value)
  shown <- encodeString(msg, quote = "\"")
  lacking <- setdiff(exp$required, acc_m4q_named_in(exp$required, msg))
  expect_identical(lacking, character(),
                   label = sprintf("%s: names the message lacks (needed: %s; message %s)", what,
                                   paste(exp$required, collapse = ", "), shown))
  for (k in exp$counts) {
    expect_true(acc_m3d_has_number(msg, k),
                label = sprintf("%s: the message gives the number %d of affected items (Nr. 1.4; message %s)", what, k, shown))
  }
  wrong <- acc_m4q_named_in(unique(c(exp$beyond, absent)), msg)
  expect_identical(wrong, character(),
                   label = sprintf("%s: names in the message that are no missing template, used column or (first ten) affected item (message %s)",
                                   what, shown))
  invisible(TRUE)
}

# The plan and the conditions of done/M4p for the same input.
acc_m4q_expect_as_m4p <- function(items, prompts, what, stage = NULL, ...) {
  got <- acc_m4q_design(items, prompts, stage, ...)
  ref <- acc_m4q_design(items, prompts, stage, fun = acc_m4q_m4p()$msa_design, ...)
  if (inherits(ref$value, "error")) {
    stop("acceptance: done/M4p ends with an error for a test input: ", what, ": ", conditionMessage(ref$value), call. = FALSE)
  }
  expect_false(inherits(got$value, "error"),
               label = sprintf("%s: msa_design() returns a plan (%s)", what,
                               if (inherits(got$value, "error")) conditionMessage(got$value) else "ok"))
  expect_true(identical(got$value, ref$value), label = sprintf("%s: plan identical to done/M4p", what))
  expect_identical(got$warnings, ref$warnings, label = sprintf("%s: warnings as after M4p", what))
  expect_identical(got$messages, ref$messages, label = sprintf("%s: messages as after M4p", what))
  invisible(identical(got$value, ref$value))
}

# Items (test parameters): one column per type with one missing value at a
# different item, a column no template uses (note_x) and a column with empty
# strings. complete = TRUE: text and gene_sym without missing values.
acc_m4q_items <- function(complete = FALSE) {
  items <- data.frame(
    item_id = c("var_A1", "var_B2", "var_C3", "var_D4", "var_E5"),
    text = c("NM_000277.2:c.1A>G", "NM_007294.4:c.68_69del", "NM_000546.6:c.743G>A", "NM_000059.4:c.1813dupA",
             "NM_004006.3:c.10G>T"),
    gene_sym = c("PAH", NA, "TP53", "BRCA2", "DMD"),
    dose_mg = c(1.5, 2.5, NA, 4, 0.25),
    conc_um = c(0.1, 0.2, 0.3, NaN, 0.5),
    count_n = c(NA, 2L, 3L, 4L, 5L),
    flag_ok = c(TRUE, FALSE, TRUE, FALSE, NA),
    tier_lv = factor(c("low", "high", "mid", NA, "low")),
    note_x = c(NA, NA, "", "seen", NA),
    empty_s = c("", "x", "", "y", ""),
    stringsAsFactors = FALSE)
  if (complete) items$gene_sym[is.na(items$gene_sym)] <- "BRCA1"
  items
}

acc_m4q_item_ids <- function() acc_m4q_items()$item_id

# Column names outside the placeholder grammar (ADR-062 Nr. 13.2 and 13.5), one
# missing value each at a different item.
acc_m4q_items_tricky <- function() {
  data.frame(item_id = c("tk_1", "tk_2", "tk_3", "tk_4", "tk_5"),
             text = c("t one", "t two", "t three", "t four", "t five"),
             "gene symbol" = c(NA, "BRCA1", "TP53", "PAH", "DMD"),
             "1st" = c("a", NA, "c", "d", "e"),
             "_x" = c(1L, 2L, NA, 4L, 5L),
             "a-b" = c(0.5, 1.5, 2.5, NA, 4.5),
             "Größe" = c("S", "M", "L", "XL", NA),
             check.names = FALSE, stringsAsFactors = FALSE)
}

# Random templates of K-M4p-4 (acc_m4p_design_groups(), ANK-TOL.parser_cases):
# per group a variant with missing values only in unused columns (plus a new
# unused column) and empty strings in used character columns, and a variant
# with missing values in one used column. Item ids are replaced by plain ids
# so that the message can be searched for them. Seed: test parameter.
acc_m4q_group_seed <- 20261209L

acc_m4q_group_cases <- function() {
  if (!is.null(acc_m4q$group_cases)) return(acc_m4q$group_cases)
  groups <- acc_m4p_design_groups(FALSE)
  cases <- acc_m3a_with_seed(acc_m4q_group_seed, lapply(seq_along(groups), function(k) {
    g <- groups[[k]]
    items <- g$items
    n <- nrow(items)
    items$item_id <- sprintf("g%03d_it%d", k, seq_len(n))
    used <- unique(unlist(lapply(unname(g$prompts), acc_m4q_used_columns, columns = names(items))))
    valid <- items
    for (col in setdiff(names(items), c(used, "item_id"))) valid[[col]][sample.int(n, sample.int(n, 1L))] <- NA
    valid$zz_unused <- rep("u", n)
    valid$zz_unused[sample.int(n, 1L)] <- NA
    for (col in intersect(used, names(items)[vapply(items, is.character, NA)])) {
      if (col != "item_id") valid[[col]][sample.int(n, 1L)] <- ""
    }
    candidates <- setdiff(used, "item_id")
    broken <- NULL
    if (length(candidates)) {
      col <- candidates[sample.int(length(candidates), 1L)]
      broken <- items
      broken[[col]][sample.int(n, sample.int(n, 1L))] <- NA
    }
    list(prompts = g$prompts, valid = valid, broken = broken)
  }))
  acc_m4q$group_cases <- cases
  cases
}

# K-M4q-2: prompt_hash --------------------------------------------------------------------
#
# docs/05 K-M4q-2 and §M4q Nr. 2.3: MD5 of the bytes of the prompt in UTF-8 and
# exactly one appended LF (0x0A); two routes.
acc_m4q_prompt_bytes <- function(prompt) c(charToRaw(enc2utf8(prompt)), as.raw(0x0aL))

acc_m4q_md5_file <- function(prompt) {
  f <- tempfile("acc-m4q-md5-")
  on.exit(unlink(f), add = TRUE)
  writeBin(acc_m4q_prompt_bytes(prompt), f)
  unname(tools::md5sum(f))
}

acc_m4q_md5_digest <- function(prompt) digest::digest(acc_m4q_prompt_bytes(prompt), algo = "md5", serialize = FALSE)

acc_m4q_is_linux <- function() identical(unname(Sys.info()[["sysname"]]), "Linux")

# Templates and items (test parameters): ASCII text, characters outside ASCII
# (two-, three- and four-byte UTF-8), embedded LF, CRLF and CR, line breaks at
# both ends, an empty template; the second item text is marked latin1.
acc_m4q_hash_prompts <- c(
  ascii = "Classify the variant {text}. Answer with one class.",
  utf8 = "Größe µ — “{text}” 中文 😀 ß é",
  lf = "First line\nSecond line {text}\n\nLast line",
  crlf = "First line\r\nSecond line {text}\r\n",
  cr = "Old line\rNext line {text}",
  edges = "\n{text}\n",
  empty = "",
  controls = "\t{text}\t\v\f")

acc_m4q_hash_items <- function() {
  latin1 <- iconv("café crème", from = "UTF-8", to = "latin1")
  data.frame(item_id = c("h_ascii", "h_latin1"), text = c("NM_000277.2:c.1A>G", latin1), stringsAsFactors = FALSE)
}

# K-M4q-3: msa_plan() ----------------------------------------------------------------------

# Scenario and variance components (test parameters): fits of 6 items x 2 prompts
# x 2 models x 2 replicates take some milliseconds. With item variance zero the
# true %GRR is 100, and the seed gives REML fits whose item variance is exactly
# zero (estimate 100, Nr. 3.1).
acc_m4q_plan_scenarios <- function(rows = 1L) {
  data.frame(n_items = rep(6, rows), n_prompts = 2, n_models = 2, n_reps = 2)
}

acc_m4q_plan_vc <- list(item = 1, prompt = 0.05, model = 0.05, residual = 0.1)
acc_m4q_plan_vc_item0 <- list(item = 0, prompt = 0.05, model = 0.05, residual = 0.1)
acc_m4q_plan_seed <- 11L
acc_m4q_plan_seed_item0 <- 2L

# `expr` with grr_stats() of the namespace under test replaced by a test double
# (Nr. 3.1) that returns the real result with the %GRR estimate of the k-th call
# set to values[[k]]; msa_plan() calls it once per simulation. Returns the
# result of acc_m3a_conditions() and the number of calls.
acc_m4q_with_estimates <- function(values, expr) {
  real <- get("grr_stats", envir = asNamespace(acc_pkg))
  calls <- 0L
  fake <- function(vc) {
    calls <<- calls + 1L
    s <- real(vc)
    if (calls <= length(values)) s$summary[["grr_pct_study_var"]] <- values[[calls]]
    s
  }
  testthat::local_mocked_bindings(grr_stats = fake, .package = acc_pkg)
  res <- acc_m3a_conditions(expr)
  res$calls <- calls
  res
}

acc_m4q_plan <- function(fun, rows = 1L, nsim = 2, vc = acc_m4q_plan_vc, seed = acc_m4q_plan_seed) {
  fun(acc_m4q_plan_scenarios(rows), vc = vc, nsim = nsim, seed = seed, verbose = FALSE)
}

# K-M4q-4 and K-M4q-5: HTML report -------------------------------------------------------

# Control values (test parameter) on the z scale with center 0 and sd 1 that
# make every rule fire (acc_m3d_chart()).
acc_m4q_chart_x <- c(0.5, 0.3, 2.4, 2.2, 0.4, 3.5, -1.2, 0.6, 1.2, 1.4, 1.3, 1.6, 0.8, 0.2,
                     -0.3, -0.5, -0.2, -0.8, -0.4, -0.6, -0.1, -0.9, -0.3, -0.7)

# Reports (test parameters): five renders for both criteria. The grr object and
# the bootstrap are those of K-M3d-4 (acc_m3d_numeric_study(), acc_m3d_boot()).
acc_m4q_report_cases <- list(
  none = list(boot = FALSE, chart = NULL),
  boot_range = list(boot = TRUE, chart = list(r4s = "range", rules = c("1_2s", "1_3s", "2_2s", "R_4s", "4_1s", "10_x"))),
  westgard_r4s = list(boot = FALSE, chart = list(r4s = "westgard", rules = c("1_3s", "R_4s"))),
  range_without = list(boot = FALSE, chart = list(r4s = "range", rules = c("1_2s", "2_2s", "10_x"))),
  westgard_empty = list(boot = FALSE, chart = list(r4s = "westgard", rules = character())))

acc_m4q_chart <- function(spec) {
  msa_control_chart(acc_m4q_chart_x, center = 0, sd = 1, rules = spec$rules, r4s = spec$r4s)
}

# msa_report() as HTML (default output format) for a case of
# acc_m4q_report_cases, parsed with xml2; or the error. Cached per case.
acc_m4q_report <- function(key) {
  cache <- paste0("report_", key)
  if (!is.null(acc_m4q[[cache]])) return(acc_m4q[[cache]])
  spec <- acc_m4q_report_cases[[key]]
  out <- tempfile("acc-m4q-report-", fileext = ".html")
  on.exit(unlink(out), add = TRUE)
  args <- list(acc_m3d_numeric_study()$grr, output_file = out, quiet = TRUE)
  if (spec$boot) args$boot <- acc_m3d_boot()
  if (!is.null(spec$chart)) args$control_chart <- acc_m4q_chart(spec$chart)
  res <- acc_m3a_conditions(do.call(msa_report, args))
  value <- if (inherits(res$value, "error")) res$value else xml2::read_html(out, encoding = "UTF-8")
  acc_m4q[[cache]] <- value
  value
}

acc_m4q_report_ok <- function(doc, key) {
  expect_false(inherits(doc, "error"),
               label = sprintf("msa_report() renders the HTML report %s (%s)", key,
                               if (inherits(doc, "error")) conditionMessage(doc) else "ok"))
  !inherits(doc, "error")
}

acc_m4q_norm <- function(x) trimws(gsub("[[:space:]]+", " ", x))

# Element nodes of the level-2 section whose header starts with "<number>.":
# the siblings after the header up to the next level-2 header (inside a
# section container these are all its other children); NULL without exactly
# one such header.
acc_m4q_section <- function(doc, number) {
  h2 <- xml2::xml_find_all(doc, "//h2")
  hit <- h2[grepl(sprintf("^%d\\.", number), acc_m4q_norm(xml2::xml_text(h2)))]
  if (length(hit) != 1L) return(NULL)
  siblings <- xml2::xml_find_all(hit[[1]], "following-sibling::*")
  nodes <- list()
  for (i in seq_along(siblings)) {
    s <- siblings[[i]]
    if (xml2::xml_name(s) == "h2" || length(xml2::xml_find_all(s, ".//h2"))) break
    nodes[[length(nodes) + 1L]] <- s
  }
  nodes
}

acc_m4q_section_or_fail <- function(doc, number, key) {
  sec <- acc_m4q_section(doc, number)
  expect_false(is.null(sec), label = sprintf("report %s: exactly one level-2 header starting with \"%d.\"", key, number))
  sec
}

# Nodes of an xml_nodeset as a plain list.
acc_m4q_nodes <- function(ns) lapply(seq_along(ns), function(i) ns[[i]])

# Descendant-or-self elements of the section nodes matching an XPath step.
acc_m4q_find <- function(nodes, xpath) {
  found <- list()
  for (n in nodes) found <- c(found, acc_m4q_nodes(xml2::xml_find_all(n, paste0("descendant-or-self::", xpath))))
  found
}

acc_m4q_text <- function(nodes) acc_m4q_norm(paste(vapply(nodes, xml2::xml_text, ""), collapse = " "))

acc_m4q_count <- function(text, part) {
  m <- gregexpr(part, text, fixed = TRUE)[[1]]
  if (m[1] == -1L) 0L else length(m)
}

# Paragraphs whose whole text is `sentence` and that hold it in emphasis.
acc_m4q_emphasis_paragraphs <- function(nodes, sentence) {
  Filter(function(p) {
    em <- xml2::xml_find_all(p, "./em | ./i")
    identical(acc_m4q_norm(xml2::xml_text(p)), sentence) && length(em) == 1L &&
      identical(acc_m4q_norm(xml2::xml_text(em)), sentence)
  }, acc_m4q_find(nodes, "p"))
}

acc_m4q_markup <- function(node) acc_m4q_norm(as.character(node))

# Cells of an HTML table: header texts and one character vector per body row.
acc_m4q_html_table <- function(table) {
  header <- acc_m4q_norm(xml2::xml_text(xml2::xml_find_all(table, ".//thead//th | ./tr[1]/th")))
  rows <- xml2::xml_find_all(table, ".//tbody/tr")
  list(header = header,
       rows = lapply(rows, function(r) acc_m4q_norm(xml2::xml_text(xml2::xml_find_all(r, "./td")))))
}

acc_m4q_caption <- function(table) {
  cap <- xml2::xml_find_all(table, "./caption")
  if (length(cap) != 1L) NA_character_ else acc_m4q_norm(xml2::xml_text(cap))
}

# K-M4q-6: convergence sensitivity -----------------------------------------------------------

acc_m4q_sim_file <- function(name) file.path(acc_repo_root(), "inst", "validation", "sim", name)

acc_m4q_replicates_name <- "ordinal_recovery_replicates.csv"

# Result files of docs/05 §M4q Nr. 6.1.
acc_m4q_result_names <- c(tables = "ordinal_recovery_convergence.csv",
                          diagnostics = "ordinal_recovery_convergence_diagnostics.csv")

# Today's return of m1d_convergence_sensitivity() (findings.R of done/M4p, ANK-36)
# on the replicate file of the repository: column names of `tables` and
# `diagnostics`, the two labels of `selection` (the rows of a group come as
# all, then converged) and the labels of `status`. Values come from the
# mini-reference only.
acc_m4q_today <- function() {
  if (!is.null(acc_m4q$today)) return(acc_m4q$today)
  file <- acc_m4q_m4p_file("inst/validation/m1d/findings.R")
  env <- new.env(parent = globalenv())
  sys.source(file, envir = env, keep.source = FALSE)
  unlink(file)
  res <- env$m1d_convergence_sensitivity(acc_m4q_sim_file(acc_m4q_replicates_name))
  if (!isTRUE(res$available)) stop("acceptance: findings.R of done/M4p reads no replicate file", call. = FALSE)
  t <- res$tables
  odd <- seq(1L, nrow(t), by = 2L)
  labels <- c(all = unique(t$selection[odd]), converged = unique(t$selection[odd + 1L]))
  if (length(labels) != 2L || labels[[1]] == labels[[2]]) {
    stop("acceptance: the selections of done/M4p do not alternate between two labels", call. = FALSE)
  }
  status <- stats::setNames(t$status, paste(t$scenario, t$estimand, t$selection, sep = "\r"))
  today <- list(table_columns = names(t), diagnostic_columns = names(res$diagnostics), selection = labels,
                status = status)
  acc_m4q$today <- today
  today
}

# Mini-reference (docs/05 §M4q Nr. 6.5; inst/validation/m1d/README.md): per
# scenario and estimand the main group of all finite estimates and the
# comparison group of the finite estimates with converged == TRUE; singular
# estimates stay in both. n is the number of estimates in the group; bias is
# their mean minus the truth; EmpSE their sample standard deviation; the MCSE
# of the bias is EmpSE / sqrt(n); relative bias and its MCSE divide by the
# truth and by its absolute value; the MCSE of EmpSE is EmpSE / sqrt(2 (n - 1));
# below two estimates the MCSE is unavailable (NA). Diagnostics per scenario
# over the actual outer repetitions: counts of converged == FALSE and of
# singular == TRUE, missing flags counted separately, shares over all
# repetitions with MCSE sqrt(p (1 - p) / n). The file is read as text and
# parsed here; written independently of inst/validation/m1d/findings.R.
acc_m4q_convergence_reference <- function() {
  if (!is.null(acc_m4q$reference)) return(acc_m4q$reference)
  path <- acc_m4q_sim_file(acc_m4q_replicates_name)
  if (!file.exists(path)) stop("acceptance: replicate file missing in the repository: ", path, call. = FALSE)
  d <- utils::read.csv(path, colClasses = "character", check.names = FALSE, na.strings = character())
  flag <- function(x) ifelse(x == "TRUE", TRUE, ifelse(x == "FALSE", FALSE, NA))
  estimate <- suppressWarnings(as.numeric(d$estimate))
  truth <- as.numeric(d$true)
  converged <- flag(d$converged)
  singular <- flag(d$singular)
  labels <- acc_m4q_today()$selection
  group_values <- function(x, theta) {
    x <- x[is.finite(x)]
    n <- length(x)
    mean_x <- if (n) sum(x) / n else NA_real_
    ss <- if (n) sum((x - mean_x)^2) else NA_real_
    bias <- mean_x - theta
    empse <- if (n >= 2L) sqrt(ss / (n - 1)) else NA_real_
    mcse <- if (n >= 2L) sqrt(ss / (n * (n - 1))) else NA_real_
    c(n = n, bias = bias, bias_mcse = mcse, rel_bias = bias / theta, rel_bias_mcse = mcse / abs(theta),
      empse = empse, empse_mcse = if (n >= 2L) empse / sqrt(2 * (n - 1)) else NA_real_)
  }
  keys <- unique(d[c("scenario", "estimand")])
  rows <- list()
  for (k in seq_len(nrow(keys))) {
    in_group <- d$scenario == keys$scenario[k] & d$estimand == keys$estimand[k]
    theta <- unique(truth[in_group])
    if (length(theta) != 1L) stop("acceptance: no single truth for ", keys$scenario[k], " ", keys$estimand[k], call. = FALSE)
    for (sel in names(labels)) {
      take <- in_group & (sel == "all" | converged %in% TRUE)
      v <- group_values(estimate[take], theta)
      rows[[length(rows) + 1L]] <- data.frame(scenario = keys$scenario[k], estimand = keys$estimand[k],
                                              selection = labels[[sel]], t(v), stringsAsFactors = FALSE)
    }
  }
  tables <- do.call(rbind, rows)
  flags <- unique(data.frame(scenario = d$scenario, rep = d$rep, converged = converged, singular = singular,
                             stringsAsFactors = FALSE))
  if (anyDuplicated(flags[c("scenario", "rep")])) stop("acceptance: conflicting flags in the replicate file", call. = FALSE)
  diagnostics <- do.call(rbind, lapply(sort(unique(flags$scenario)), function(s) {
    f <- flags[flags$scenario == s, , drop = FALSE]
    n <- nrow(f)
    nc <- sum(f$converged %in% FALSE)
    sg <- sum(f$singular %in% TRUE)
    data.frame(scenario = s, n = n, nonconverged = nc, convergence_unknown = sum(is.na(f$converged)),
               nonconverged_share = nc / n, nonconverged_mcse = sqrt((nc / n) * (1 - nc / n) / n),
               singular = sg, singular_unknown = sum(is.na(f$singular)), singular_share = sg / n,
               singular_mcse = sqrt((sg / n) * (1 - sg / n) / n), stringsAsFactors = FALSE)
  }))
  ref <- list(tables = tables, diagnostics = diagnostics, sha256 = acc_sha256(path))
  acc_m4q$reference <- ref
  ref
}

acc_m4q_table_keys <- c("scenario", "estimand", "selection")

acc_m4q_key <- function(d, keys) do.call(paste, c(lapply(unname(as.list(d[keys])), as.character), sep = "\r"))

# A table (from a result file or a return value) against the mini-reference:
# the key columns identify one row each, numeric columns lie within
# ANK-TOL.arithmetic of the mini-reference (missing where it is missing), label
# columns equal `labels`; further columns are allowed.
acc_m4q_expect_reference_table <- function(got, ref, keys, numeric, what, labels = NULL) {
  needed <- c(keys, numeric, names(labels))
  ok <- is.data.frame(got) && all(needed %in% names(got))
  expect_true(ok, label = sprintf("%s: a data frame with the columns %s (has: %s)", what, paste(needed, collapse = ", "),
                                  if (is.data.frame(got)) paste(names(got), collapse = ", ") else class(got)[1]))
  if (!ok) return(invisible(FALSE))
  kg <- acc_m4q_key(got, keys)
  kr <- acc_m4q_key(ref, keys)
  expect_identical(anyDuplicated(kg), 0L, label = sprintf("%s: duplicated keys %s", what, paste(keys, collapse = "/")))
  expect_true(length(kg) == length(kr) && setequal(kg, kr),
              label = sprintf("%s: %d rows with the keys of the mini-reference (%d rows; missing e.g. %s; extra e.g. %s)", what,
                              length(kg), length(kr), paste(utils::head(gsub("\r", "/", setdiff(kr, kg)), 3L), collapse = "; "),
                              paste(utils::head(gsub("\r", "/", setdiff(kg, kr)), 3L), collapse = "; ")))
  m <- match(kr, kg)
  tol <- acc_m3d_arith()
  for (col in numeric) {
    a <- suppressWarnings(as.numeric(got[[col]][m]))
    b <- as.numeric(ref[[col]])
    same <- !is.na(m) & ((is.na(a) & is.na(b)) | (!is.na(a) & !is.na(b) & abs(a - b) <= tol))
    bad <- which(!same)
    expect_identical(length(bad), 0L,
                     label = sprintf("%s: rows of %s outside ANK-TOL.arithmetic of the mini-reference (e.g. %s)", what, col,
                                     paste(vapply(utils::head(bad, 3L), function(i) {
                                       sprintf("%s: %s vs %.15g", gsub("\r", "/", kr[i]), format(a[i], digits = 15), b[i])
                                     }, ""), collapse = "; ")))
  }
  for (col in names(labels)) {
    want <- unname(labels[[col]][kr])
    got_col <- as.character(got[[col]][m])
    bad <- which(is.na(m) | is.na(want) | got_col != want)
    expect_identical(length(bad), 0L, label = sprintf("%s: column %s as today's labels (e.g. row %s: %s)", what, col,
                                                      gsub("\r", "/", kr[bad[1]]), got_col[bad[1]]))
  }
  invisible(TRUE)
}

acc_m4q_numeric_columns <- function(columns) setdiff(columns, c(acc_m4q_table_keys, "status"))

# Reads a result file as write.csv() writes it.
acc_m4q_read_result <- function(path) {
  suppressWarnings(utils::read.csv(path, stringsAsFactors = FALSE, check.names = FALSE,
                                   colClasses = c(replicates_sha256 = "character")))
}

# A shown number (decimal or scientific notation, or NA) equals `value` within
# half a unit of its last shown digit plus ANK-TOL.arithmetic (docs/01 §2 Nr. 6).
acc_m4q_shows <- function(tok, value) {
  tok <- trimws(tok)
  if (is.na(value)) return(identical(tok, "NA"))
  x <- suppressWarnings(as.numeric(tok))
  if (is.na(x)) return(FALSE)
  mant <- sub("[eE].*$", "", tok)
  expo <- if (grepl("[eE]", tok)) as.numeric(sub("^.*[eE]", "", tok)) else 0
  dec <- if (grepl(".", mant, fixed = TRUE)) nchar(sub("^[^.]*\\.", "", mant)) else 0
  abs(x - value) <= 0.5 * 10^(expo - dec) + acc_m3d_arith()
}

# Tables of a knitted section with the scenario under which they stand: the
# last line before the table that equals a scenario name (the vignette prints
# the scenario above each table), NA before the first such line.
acc_m4q_section_tables <- function(lines, scenarios) {
  marks <- which(trimws(lines) %in% scenarios)
  bounds <- c(1L, marks, length(lines) + 1L)
  out <- list()
  for (k in seq_len(length(bounds) - 1L)) {
    from <- bounds[k]
    to <- bounds[k + 1L] - 1L
    if (to < from) next
    context <- if (k == 1L) NA_character_ else trimws(lines[from])
    for (t in acc_m1a_tables(lines[from:to])) out[[length(out) + 1L]] <- list(table = t, context = context)
  }
  out
}

# K-M4q-6 and K-M4q-7: package build (docs/05 §M4q Nr. 7) -------------------------------------

acc_m4q_timeout <- 3600L   # seconds per command, the default of orchestrator/lib/r-check.sh

# The eight full-run files (docs/05 §M4q Nr. 7.2, BL-114).
acc_m4q_full_run_files <- function() {
  studies <- c("binary_recovery", "boot_coverage", "ordinal_recovery", "two_level")
  sort(as.vector(outer(studies, c("_replicates.csv", "_session.txt"), paste0)))
}

acc_m4q_tarball_path <- function(name) paste0(acc_pkg, "/inst/validation/sim/", name)

# Runs `command args` in `dir` with stdout and stderr in <dir>/<name>.log.
acc_m4q_command <- function(dir, command, args, name, env = character()) {
  log <- file.path(dir, paste0(name, ".log"))
  old <- setwd(dir)
  on.exit(setwd(old), add = TRUE)
  t0 <- Sys.time()
  status <- suppressWarnings(system2(command, args, stdout = log, stderr = log, env = env, timeout = acc_m4q_timeout))
  list(status = as.integer(status), log = if (file.exists(log)) readLines(log, warn = FALSE) else character(),
       seconds = as.numeric(difftime(Sys.time(), t0, units = "secs")))
}

acc_m4q_log_tail <- function(run) paste(utils::tail(run$log, 15L), collapse = "\n")

# Versioned files of the repository (git ls-files -z), as r-check.sh exports them.
acc_m4q_tracked_files <- function(root) {
  listing <- tempfile("acc-m4q-ls-files-")
  on.exit(unlink(listing), add = TRUE)
  res <- acc_git(root, "ls-files", "-z", stdout_file = listing)
  if (res$status != 0L) stop("acceptance: git ls-files failed: ", paste(res$stderr, collapse = " "), call. = FALSE)
  size <- file.size(listing)
  bytes <- if (is.na(size) || !size) raw() else readBin(listing, "raw", size)
  ends <- which(bytes == as.raw(0L))
  starts <- c(1L, utils::head(ends, -1L) + 1L)
  paths <- vapply(seq_along(ends), function(k) rawToChar(bytes[starts[k]:(ends[k] - 1L)]), "")
  Encoding(paths) <- "UTF-8"
  paths
}

# One build per test run (Nr. 7.1): the versioned files that exist in the
# working tree are copied into a temporary directory outside the repository,
# R CMD build --no-manual builds the source package with its vignettes there, and
# R CMD INSTALL installs the tarball into a temporary library.
acc_m4q_build <- function() {
  if (!is.null(acc_m4q$build)) return(acc_m4q$build)
  root <- acc_repo_root()
  work <- tempfile("acc-m4q-build-")
  dir.create(work, recursive = TRUE)
  work <- normalizePath(work, mustWork = TRUE)
  withr::defer(unlink(work, recursive = TRUE, force = TRUE), envir = testthat::teardown_env())
  b <- list(work = work, outside = !startsWith(paste0(work, "/"), paste0(root, "/")), build = NULL, install = NULL,
            tarball = NA_character_, listing = character(), lib = NA_character_)
  if (b$outside) {
    paths <- acc_m4q_tracked_files(root)
    paths <- paths[file.exists(file.path(root, paths))]
    src <- file.path(work, "src")
    for (d in unique(dirname(file.path(src, paths)))) dir.create(d, recursive = TRUE, showWarnings = FALSE)
    b$copied <- length(paths) > 0L &&
      all(file.copy(file.path(root, paths), file.path(src, paths), copy.mode = TRUE, copy.date = TRUE))
    b$n_files <- length(paths)
    r <- file.path(R.home("bin"), "R")
    b$build <- acc_m4q_command(work, r, c("CMD", "build", "--no-manual", "src"), "build")
    tarballs <- list.files(work, pattern = sprintf("^%s_.*\\.tar\\.gz$", acc_pkg), full.names = TRUE)
    if (length(tarballs) == 1L) {
      b$tarball <- tarballs
      b$listing <- utils::untar(tarballs, list = TRUE)
      lib <- file.path(work, "lib")
      dir.create(lib)
      b$install <- acc_m4q_command(work, r, c("CMD", "INSTALL", paste0("--library=", shQuote(lib)), shQuote(tarballs)),
                                   "install")
      b$lib <- lib
    }
  }
  acc_m4q$build <- b
  b
}

acc_m4q_build_ok <- function(b) {
  expect_true(b$outside, label = sprintf("build directory %s lies outside the repository", b$work))
  expect_true(isTRUE(b$copied), label = sprintf("%s versioned files copied into the build directory", format(b$n_files)))
  expect_identical(b$build$status, 0L, label = sprintf("R CMD build --no-manual (exit status; log:\n%s)", acc_m4q_log_tail(b$build)))
  expect_false(is.na(b$tarball), label = "R CMD build wrote one source tarball")
  expect_identical(b$install$status, 0L,
                   label = sprintf("R CMD INSTALL of the tarball (exit status; log:\n%s)", acc_m4q_log_tail(b$install)))
  isTRUE(b$outside) && isTRUE(b$copied) && identical(b$build$status, 0L) && !is.na(b$tarball) &&
    identical(b$install$status, 0L)
}

# Code of the R process that uses the installed package (K-M4q-6): library
# path first, REPO_ROOT unset; it records where llmsa and its files are,
# calls m1d_convergence_sensitivity() of the installed findings.R with its
# default path and knits validation.Rmd of the tarball into Markdown.
acc_m4q_installed_code <- c(
  "args <- commandArgs(trailingOnly = TRUE)",
  "lib <- args[[1]]; vig_dir <- args[[2]]; out_dir <- args[[3]]; rds <- args[[4]]",
  "Sys.unsetenv(\"REPO_ROOT\")",
  "res <- list(lib_paths = .libPaths())",
  "res$package_dir <- tryCatch(normalizePath(find.package(\"llmsa\")), error = function(e) paste(\"error:\", conditionMessage(e)))",
  "sim <- function(name) system.file(\"validation\", \"sim\", name, package = \"llmsa\")",
  "res$replicates <- sim(\"ordinal_recovery_replicates.csv\")",
  "res$result_files <- c(tables = sim(\"ordinal_recovery_convergence.csv\"), diagnostics = sim(\"ordinal_recovery_convergence_diagnostics.csv\"))",
  "res$result_sha256 <- vapply(res$result_files, function(p) if (nzchar(p)) unname(tools::sha256sum(p)) else NA_character_, \"\")",
  "findings <- new.env(parent = globalenv())",
  "res$sensitivity <- tryCatch({",
  "  sys.source(system.file(\"validation\", \"m1d\", \"findings.R\", package = \"llmsa\", mustWork = TRUE), envir = findings)",
  "  findings$m1d_convergence_sensitivity()",
  "}, error = function(e) e)",
  "setwd(out_dir)",
  "knitr::opts_knit$set(root.dir = vig_dir, base.dir = out_dir)",
  "knitr::opts_chunk$set(error = FALSE, fig.path = \"figure/\")",
  "md <- file.path(out_dir, \"validation.md\")",
  "res$knit_error <- tryCatch({",
  "  suppressMessages(suppressWarnings(knitr::knit(file.path(vig_dir, \"validation.Rmd\"), output = md, quiet = TRUE,",
  "                                                envir = new.env(parent = globalenv()))))",
  "  NULL",
  "}, error = function(e) conditionMessage(e))",
  "res$md <- if (file.exists(md)) readLines(md, warn = FALSE, encoding = \"UTF-8\") else character()",
  "saveRDS(res, rds)")

acc_m4q_installed <- function() {
  if (!is.null(acc_m4q$installed)) return(acc_m4q$installed)
  b <- acc_m4q_build()
  r <- list(ok = FALSE)
  if (identical(b$build$status, 0L) && !is.null(b$install) && identical(b$install$status, 0L)) {
    extract <- file.path(b$work, "extract")
    dir.create(extract)
    utils::untar(b$tarball, exdir = extract)
    knit_dir <- file.path(b$work, "knit")
    dir.create(knit_dir)
    script <- file.path(b$work, "installed-run.R")
    writeLines(acc_m4q_installed_code, script)
    rds <- file.path(b$work, "installed.rds")
    lib_env <- paste0("R_LIBS=", shQuote(paste(c(b$lib, .libPaths()), collapse = .Platform$path.sep)))
    r$run <- acc_m4q_command(b$work, file.path(R.home("bin"), "Rscript"),
                             c("--vanilla", shQuote(script), shQuote(b$lib), shQuote(file.path(extract, acc_pkg, "vignettes")),
                               shQuote(knit_dir), shQuote(rds)), "installed", env = lib_env)
    if (file.exists(rds)) r <- c(list(ok = TRUE, run = r$run), readRDS(rds))
  }
  acc_m4q$installed <- r
  r
}

acc_m4q_installed_ok <- function(r) {
  expect_true(isTRUE(r$ok), label = sprintf("R process with the installed package ran (log:\n%s)",
                                            if (is.null(r$run)) "build or installation failed" else acc_m4q_log_tail(r$run)))
  if (!isTRUE(r$ok)) return(FALSE)
  want <- normalizePath(file.path(acc_m4q_build()$lib, acc_pkg), mustWork = FALSE)
  expect_identical(r$package_dir, want, label = "the R process loads llmsa from the temporary library")
  identical(r$package_dir, want)
}
