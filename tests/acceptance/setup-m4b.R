# Helpers for the M4b acceptance tests (docs/05-ausbau-stufe1-2.md, K-M4b-1 to
# K-M4b-5); a setup file for the reason given in setup-acceptance.R.
#
# Sources.
# - Reference values come from reference/anchors/: ANK-99 (case list of
#   parse_lenient() and the run with two parsers, K-M4b-3 and K-M4b-5), ANK-38
#   (comparison state 0.3.0: R/parse.R of commit 8f02cd1, K-M4b-4), ANK-69
#   (classes and aliases of the scale for the test runs of K-M4b-1, K-M4b-2 and
#   K-M4b-4) and ANK-TOL.arithmetic (prop_resolved, K-M4b-2 and K-M4b-5).
# - The mini-references are written without code of the package (R/):
#   acc_m4b_lenient() follows docs/05 §M4b Nr. 2.2 step by step and is the
#   second implementation the values of ANK-99 were computed with (Nr. 2.7);
#   acc_m4b_values() follows Nr. 1.3 (the value as in msa_run(), R/run.R:98-100)
#   and Nr. 1.4 (warnings counted), acc_m4b_resolved() Nr. 1.6. The codes of
#   the anchor run were checked against acc_m4a_classify() (setup-m4a.R).
# - The comparison state 0.3.0 (ANK-38): acc_m4b_v030() reads R/parse.R of the
#   commit with git cat-file into a temporary file (never into the working
#   tree), checks it against ANK-38 and sources it into an environment whose
#   parent is the namespace under test; the four parsers of 0.3.0 use no helper
#   outside that file.
# Runs, designs, backends, parsers and inputs below are test parameters, not
# reference values. Interpretations of points on which the spec is silent or
# open to more than one reading are listed in
# orchestrator/handoff/M4b/CRITERIA.json under "open" (ACC-n); the comments name
# them where the code depends on them.
#
# No M4b test reads protected files, builds the package or runs a simulation
# (docs/05 §M4b, Tests und Prüfzeit): every M4b test file runs once per mutant
# in the mutation run, so the tests stay small.

acc_m4b <- new.env(parent = emptyenv())   # cache for one test run

acc_m4b_memo <- function(key, expr) {
  if (!exists(key, envir = acc_m4b, inherits = FALSE)) assign(key, expr, envir = acc_m4b)
  get(key, envir = acc_m4b, inherits = FALSE)
}

# Conditions as objects ------------------------------------------------------------------

# The value (or the error) of `expr` with its warnings and messages as condition
# objects, in the order in which they arose.
acc_m4b_capture <- function(expr) {
  warns <- list()
  msgs <- list()
  value <- withCallingHandlers(
    tryCatch(expr, error = function(e) e),
    warning = function(w) {
      warns[[length(warns) + 1L]] <<- w
      invokeRestart("muffleWarning")
    },
    message = function(m) {
      msgs[[length(msgs) + 1L]] <<- m
      invokeRestart("muffleMessage")
    })
  list(value = value, warnings = warns, messages = msgs)
}

acc_m4b_is_error <- function(x) inherits(x, "error")

# What "the same warning" compares (ACC-12): class, message and call.
acc_m4b_conditions <- function(conds) {
  lapply(conds, function(cond) list(class = class(cond), message = conditionMessage(cond), call = conditionCall(cond)))
}

acc_m4b_show <- function(x) {
  if (is.null(x)) return("NULL")
  paste(deparse(x, width.cutoff = 200L, control = c("keepNA", "keepInteger", "niceNames", "showAttributes")), collapse = " ")
}

acc_m4b_error_text <- function(x) if (acc_m4b_is_error(x)) conditionMessage(x) else "no error"

# Comparison state 0.3.0 (ANK-38) --------------------------------------------------------

acc_m4b_v030 <- function() {
  acc_m4b_memo("v030", {
    value <- acc_anchor("ANK-38")$value
    env <- new.env(parent = asNamespace(acc_pkg))
    for (path in names(value$files)) {
      file <- acc_m1c_baseline_text(value$ref, path)
      if (!identical(acc_sha256(file), value$files[[path]]$sha256)) {
        unlink(file)
        stop("acceptance: ", value$ref, ":", path, " does not carry the SHA-256 of ANK-38", call. = FALSE)
      }
      sys.source(file, envir = env, keep.source = FALSE)
      unlink(file)
    }
    for (fn in c("parse_identity", "parse_number", "parse_choice", "parse_json_field")) {
      if (!exists(fn, envir = env, mode = "function", inherits = FALSE)) {
        stop("acceptance: R/parse.R of ANK-38 defines no ", fn, "()", call. = FALSE)
      }
    }
    env
  })
}

# Case list and run of ANK-99 ---------------------------------------------------------------

acc_m4b_rules <- c("fences", "json", "case", "synonyms")

acc_m4b_nv <- function(x) if (is.null(x)) NA_character_ else as.character(x)

acc_m4b_anchor <- function() acc_m4b_memo("ank99", acc_anchor("ANK-99")$value)

# Rule sets of the anchor by name ("none", "fences", ..., "fences+json+case+synonyms").
acc_m4b_rule_sets <- function() {
  lapply(acc_m4b_anchor()$rule_sets, function(s) as.character(unlist(s)))
}

# A configuration: levels, field (NULL or text) and aliases (NULL or a named
# character vector synonym -> level).
acc_m4b_config <- function(name) {
  cf <- acc_m4b_anchor()$configs[[name]]
  if (is.null(cf)) stop("acceptance: ANK-99 has no configuration ", name, call. = FALSE)
  list(levels = as.character(unlist(cf$levels)),
       field = if (is.null(cf$field)) NULL else as.character(cf$field),
       aliases = if (is.null(cf$aliases)) NULL else unlist(cf$aliases))
}

# Cases: id, config, text (NA_character_ for null) and the expected value per
# rule set (named character vector, NA_character_ for null).
acc_m4b_cases <- function() {
  acc_m4b_memo("cases", lapply(acc_m4b_anchor()$cases, function(cs) {
    list(id = cs$id, config = cs$config, text = acc_m4b_nv(cs$text),
         expected = vapply(cs$expected, acc_m4b_nv, ""))
  }))
}

# Every subset of the four rules, each once (as sorted text).
acc_m4b_subset_keys <- function(sets) vapply(sets, function(s) paste(sort(s), collapse = "+"), "", USE.NAMES = FALSE)

acc_m4b_all_subsets <- function() {
  sets <- list(character())
  for (k in seq_along(acc_m4b_rules)) sets <- c(sets, utils::combn(acc_m4b_rules, k, simplify = FALSE))
  sets
}

# The parsers of the anchor run (all, or the first = the reference), built by
# the package under test.
acc_m4b_anchor_parsers <- function(which = NULL) {
  ps <- acc_m4b_anchor()$run$parsers
  if (!is.null(which)) ps <- ps[which]
  out <- lapply(ps, function(p) {
    args <- p$arguments
    args$levels <- as.character(unlist(args$levels))
    factory <- get0(p$factory, envir = asNamespace(acc_pkg), mode = "function", inherits = FALSE)
    if (is.null(factory)) stop("acceptance: the package has no ", p$factory, "()", call. = FALSE)
    do.call(factory, args)
  })
  stats::setNames(out, vapply(ps, function(p) p$name, ""))
}

# The run of ANK-99: one item per call, the backend returns the text of the
# anchor (the empty string is an empty response) or ends with its error text;
# msa_run() parses with the reference parser of the anchor.
acc_m4b_anchor_run <- function() {
  acc_m4b_memo("anchor_run", {
    run <- acc_m4b_anchor()$run
    calls <- run$calls
    ids <- vapply(calls, function(cl) cl$item_id, "")
    by_id <- stats::setNames(calls, ids)
    d <- run$design
    design <- msa_design(stats::setNames(ids, ids), prompts = stats::setNames(d$prompt, d$prompt_id),
                         models = d$model, reps = d$reps, blocks = d$blocks, order = d$order)
    backend <- function(prompt, model, row) {
      cl <- by_id[[row$item_id]]
      if (!is.null(cl$backend_error)) stop(cl$backend_error, call. = FALSE)
      cl$backend_text
    }
    msa_run(design, backend, parse = acc_m4b_anchor_parsers(1L)[[1]], verbose = FALSE)
  })
}

# Mini-reference of parse_lenient() (docs/05 §M4b Nr. 2.2) ---------------------------------
#
# One text, the rules in the fixed order: (a) fences: lines split at LF; a
# block opens with the first line that starts with three backticks and ends
# before the next such line; its lines in between, joined by LF, replace the
# text; without a closing line the rule does nothing. (b) json, only with a
# field: the first "{" up to its matching "}" outside of strings (backslash
# escapes inside strings), parsed as JSON; an object whose top-level field is a
# single string or number replaces the text by that value (a number as text,
# as in parse_json_field()); otherwise the text stays. (c) whitespace at both
# ends removed (ASCII space, tab, CR, LF, FF, VT; ACC-13). (d) equal to a level
# gives that level; with case also ignoring case; with synonyms (only with
# aliases) equal to a synonym gives its level, with case also ignoring case.
# (e) otherwise NA. The result is always spelled as in levels.

acc_m4b_space <- "[ \t\r\n\f\v]"

acc_m4b_trim <- function(t) gsub(paste0("^", acc_m4b_space, "+|", acc_m4b_space, "+$"), "", t, perl = TRUE)

acc_m4b_fence <- function(t) {
  if (!nzchar(t)) return(t)
  lines <- strsplit(t, "\n", fixed = TRUE)[[1]]
  open <- which(startsWith(lines, "```"))
  if (!length(open)) return(t)
  close <- open[open > open[1]]
  if (!length(close)) return(t)
  inner <- if (close[1] > open[1] + 1L) lines[(open[1] + 1L):(close[1] - 1L)] else character()
  paste(inner, collapse = "\n")
}

acc_m4b_object <- function(t) {
  at <- regexpr("{", t, fixed = TRUE)
  if (at < 0L) return(NULL)
  ch <- strsplit(substring(t, at), "", fixed = TRUE)[[1]]
  depth <- 0L
  in_string <- FALSE
  skip <- FALSE
  for (i in seq_along(ch)) {
    c1 <- ch[i]
    if (in_string) {
      if (skip) {
        skip <- FALSE
      } else if (c1 == "\\") {
        skip <- TRUE
      } else if (c1 == "\"") {
        in_string <- FALSE
      }
      next
    }
    if (c1 == "\"") in_string <- TRUE
    if (c1 == "{") depth <- depth + 1L
    if (c1 == "}") {
      depth <- depth - 1L
      if (depth == 0L) return(paste(ch[seq_len(i)], collapse = ""))
    }
  }
  NULL
}

acc_m4b_json <- function(t, field) {
  obj <- acc_m4b_object(t)
  if (is.null(obj)) return(t)
  parsed <- tryCatch(jsonlite::parse_json(obj, simplifyVector = FALSE), error = function(e) NULL, warning = function(w) NULL)
  if (!is.list(parsed) || is.null(names(parsed)) || !field %in% names(parsed)) return(t)
  v <- parsed[[which(names(parsed) == field)[1]]]
  if (length(v) == 1L && is.character(v) && !is.na(v)) return(v)
  if (length(v) == 1L && is.numeric(v) && !is.na(v)) return(as.character(v))
  t
}

acc_m4b_lenient <- function(text, levels, field = NULL, aliases = NULL, rules = character()) {
  if (is.null(text) || !length(text)) return(NA_character_)
  if (length(text) != 1L) stop("acceptance: the mini-reference takes one text", call. = FALSE)
  if (is.na(text)) return(NA_character_)
  t <- enc2utf8(as.character(text))
  if ("fences" %in% rules) t <- acc_m4b_fence(t)
  if ("json" %in% rules && !is.null(field)) t <- acc_m4b_json(t, field)
  t <- acc_m4b_trim(t)
  lv <- as.character(levels)
  hit <- match(t, lv)
  if (is.na(hit) && "case" %in% rules) hit <- match(tolower(t), tolower(lv))
  if (!is.na(hit)) return(lv[hit])
  if ("synonyms" %in% rules && length(aliases)) {
    syn <- names(aliases)
    to <- as.character(unlist(aliases, use.names = FALSE))
    hit <- match(t, syn)
    if (is.na(hit) && "case" %in% rules) hit <- match(tolower(t), tolower(syn))
    if (!is.na(hit)) return(to[hit])
  }
  NA_character_
}

# Re-reading after §M4b Nr. 1.3, 1.4 and 1.6 -------------------------------------------------

# Values of one parser (a function, or a list of functions by prompt_id) for
# every row of `runs`, as msa_run() stores them (R/run.R:98-100): NA without a
# call where error is set (not NA and not the empty string, as in §M4a Nr. 1.2;
# ACC-3) or response is NA; otherwise the parser on the one text of the row, NA
# for an error of the parser or a result of length other than one, stored with
# as.character(). Also the number of warnings of all calls (ACC-4) and the texts
# the parser was called with.
acc_m4b_values <- function(runs, parser) {
  d <- as.data.frame(runs, stringsAsFactors = FALSE)
  err <- if ("error" %in% names(d)) as.character(d$error) else rep(NA_character_, nrow(d))
  out <- rep(NA_character_, nrow(d))
  n_warn <- 0L
  texts <- list()
  for (i in seq_len(nrow(d))) {
    if (acc_m4a_set(err[i]) || is.na(d$response[i])) next
    f <- if (is.function(parser)) parser else parser[[as.character(d$prompt_id[i])]]
    texts[[length(texts) + 1L]] <- d$response[i]
    v <- withCallingHandlers(tryCatch(f(d$response[i]), error = function(e) NA),
                             warning = function(w) {
                               n_warn <<- n_warn + 1L
                               invokeRestart("muffleWarning")
                             })
    if (length(v) != 1L) v <- NA
    out[i] <- as.character(v)
  }
  list(values = out, warnings = n_warn, texts = texts)
}

acc_m4b_format_codes <- c("out_of_scale", "ambiguous", "parse_error")

# The numbers of a row of $resolved (Nr. 1.6) from the codes and values of the
# reference and of another parser, call by call.
acc_m4b_resolved <- function(ref_codes, codes, ref_values, values) {
  fe <- ref_codes %in% acc_m4b_format_codes
  res <- sum(fe & codes == "ok")
  list(format_errors = sum(fe), resolved = res, prop_resolved = if (sum(fe)) res / sum(fe) else NA_real_,
       new_failures = sum(ref_codes == "ok" & codes != "ok"),
       changed_values = sum(ref_codes == "ok" & codes == "ok" & !acc_m4a_same(ref_values, values)))
}

# The run with the values of one parser, as msa_parse_sensitivity() passes it to
# msa_failures() and msa_fit() (Nr. 1.5, Nr. 1.7): `runs` with `value` replaced.
acc_m4b_with_values <- function(runs, values) {
  runs$value <- values
  runs
}

# Result parts (ACC-5 to ACC-8) ----------------------------------------------------------------

# The row of $counts for one parser as a named numeric vector over the eleven
# codes (n_<code>) and n_warnings, or a finding.
acc_m4b_counts_row <- function(counts, parser) {
  cols <- c(paste0("n_", acc_m4a_codes()), "n_warnings")
  if (!is.data.frame(counts)) return("$counts is not a data.frame")
  absent <- setdiff(c("parser", cols), names(counts))
  if (length(absent)) return(sprintf("$counts lacks the column(s) %s", paste(absent, collapse = ", ")))
  row <- which(as.character(counts$parser) == parser)
  if (length(row) != 1L) return(sprintf("$counts has %d row(s) for the parser %s", length(row), parser))
  vapply(cols, function(k) as.numeric(counts[[k]][row]), 0)
}

# The row of $resolved for one parser as a list, or a finding.
acc_m4b_resolved_row <- function(resolved, parser) {
  cols <- c("format_errors", "resolved", "prop_resolved", "new_failures", "changed_values")
  if (!is.data.frame(resolved)) return("$resolved is not a data.frame")
  absent <- setdiff(c("parser", cols), names(resolved))
  if (length(absent)) return(sprintf("$resolved lacks the column(s) %s", paste(absent, collapse = ", ")))
  row <- which(as.character(resolved$parser) == parser)
  if (length(row) != 1L) return(sprintf("$resolved has %d row(s) for the parser %s", length(row), parser))
  lapply(stats::setNames(cols, cols), function(k) as.numeric(resolved[[k]][row]))
}

# Findings: a $resolved row against expected numbers; counts exact, the
# proportion within ANK-TOL.arithmetic, NA where expected NA.
acc_m4b_resolved_findings <- function(got, want, what) {
  if (is.character(got)) return(paste(what, got))
  p <- character()
  for (k in c("format_errors", "resolved", "new_failures", "changed_values")) {
    if (!isTRUE(got[[k]] == want[[k]])) p <- c(p, sprintf("%s: %s is %s, expected %s", what, k, format(got[[k]]), format(want[[k]])))
  }
  gp <- got$prop_resolved
  wp <- want$prop_resolved
  ok <- if (is.na(wp)) is.na(gp) else isTRUE(abs(gp - wp) <= acc_m3a_arith())
  if (!ok) p <- c(p, sprintf("%s: prop_resolved is %s, expected %s (ANK-TOL.arithmetic)", what, format(gp, digits = 17), format(wp, digits = 17)))
  p
}

# Findings on $values (Nr. 1.5; ACC-5): a data.frame with the key columns of
# runs, copied unchanged and in the row order of runs, followed by one text
# column per parser, named as in `parsers`, in their order.
acc_m4b_values_findings <- function(values, runs, parsers, what) {
  if (!is.data.frame(values)) return(paste(what, "$values is not a data.frame"))
  keys <- c("block", "item_id", "prompt_id", "model_id", "rep")
  p <- character()
  want <- c(keys, names(parsers))
  if (!identical(names(values), want)) {
    p <- c(p, sprintf("%s: $values has the columns %s, expected %s", what, paste(names(values), collapse = ", "),
                      paste(want, collapse = ", ")))
  }
  if (nrow(values) != nrow(runs)) p <- c(p, sprintf("%s: $values has %d rows, runs %d", what, nrow(values), nrow(runs)))
  for (k in intersect(keys, names(values))) {
    if (!identical(values[[k]], runs[[k]])) p <- c(p, sprintf("%s: $values$%s differs from runs$%s", what, k, k))
  }
  for (nm in intersect(names(parsers), names(values))) {
    if (!is.character(values[[nm]])) p <- c(p, sprintf("%s: $values$%s is not text", what, nm))
  }
  p
}

# Findings: one column of $values against expected values, row by row.
acc_m4b_column_findings <- function(got, want, runs, what) {
  if (!identical(got, want)) {
    bad <- if (length(got) == length(want)) which(!mapply(identical, got, want)) else seq_along(want)
    show <- function(i) sprintf("row %d (%s, %s, response %s, error %s): %s, expected %s", i, runs$item_id[i], runs$prompt_id[i],
                                acc_m4b_show(runs$response[i]), acc_m4b_show(runs$error[i]),
                                acc_m4b_show(if (i <= length(got)) got[i] else NULL), acc_m4b_show(want[i]))
    return(sprintf("%s: %d row(s) differ (%s)", what, length(bad), paste(vapply(utils::head(bad, 4L), show, ""), collapse = "; ")))
  }
  character()
}

# msa_parse_sensitivity() through acc_m4b_capture().
acc_m4b_run <- function(...) acc_m4b_capture(msa_parse_sensitivity(...))

# The value of a recorded call as a list with the five parts, or findings.
acc_m4b_result <- function(res, what) {
  if (acc_m4b_is_error(res$value)) return(list(value = NULL, findings = paste(what, "ends with an error:", conditionMessage(res$value))))
  if (!is.list(res$value)) return(list(value = NULL, findings = paste(what, "does not return a list")))
  absent <- setdiff(c("values", "failures", "counts", "resolved"), names(res$value))
  if (length(absent)) return(list(value = NULL, findings = paste(what, "lacks", paste(absent, collapse = ", "))))
  list(value = res$value, findings = character())
}

# Findings: no warning of the parsers passed on (Nr. 1.4; messages are not part of Nr. 1.4).
acc_m4b_quiet_findings <- function(res, what) {
  p <- character()
  if (length(res$warnings)) {
    p <- c(p, sprintf("%s: %d warning(s) passed on: %s", what, length(res$warnings),
                      paste(utils::head(vapply(res$warnings, conditionMessage, ""), 3L), collapse = " | ")))
  }
  p
}

# Test runs (test parameters) -------------------------------------------------------------------

acc_m4b_classes <- function() acc_m2_classes()   # ANK-69

# Backend outcomes by the number of the call within its prompt (in run order),
# cycling, so that every prompt sees every outcome: answers of different forms,
# whitespace only, the four empty responses of msa_run() (empty string, NULL,
# length zero, NA), a backend error, a timeout and a list with meta.
acc_m4b_outcomes <- list(
  list(text = "Benign"),
  list(text = "  likely benign \n"),
  list(text = "The variant is benign."),
  list(text = "Pathogenic, not benign"),
  list(text = "Likely pathogenic or pathogenic"),
  list(text = "VUS"),
  list(text = "I'm sorry, I cannot help with that request."),
  list(text = "   "),
  list(text = ""),
  list(text = NULL),
  list(text = character()),
  list(text = NA_character_),
  list(error = "HTTP 503 Service Unavailable"),
  list(error = "Request timed out after 30 s"),
  list(text = "{\"classification\": \"Likely benign\"}"),
  list(text = "12.5"),
  list(list = list(text = "Uncertain significance", meta = list(finish_reason = "length"))))

acc_m4b_backend <- function(outcomes = acc_m4b_outcomes) {
  des <- acc_m4b_design()
  d <- data.frame(key = paste(des$block, des$position), prompt_id = des$prompt_id)
  d <- d[order(des$block, des$position), , drop = FALSE]
  nr <- stats::ave(seq_len(nrow(d)), d$prompt_id, FUN = seq_along)
  function(prompt, model, row) {
    k <- nr[match(paste(row$block, row$position), d$key)]
    o <- outcomes[[(k - 1L) %% length(outcomes) + 1L]]
    if (!is.null(o$error)) stop(o$error, call. = FALSE)
    if (!is.null(o$list)) return(o$list)
    o$text
  }
}

acc_m4b_design <- function() {
  acc_m4b_memo("design", msa_design(c(v1 = "variant 1", v2 = "variant 2", v3 = "variant 3", v4 = "variant 4"),
                                    prompts = c(P1 = "Classify {text}.", P2 = "Assess {text}.", P3 = "Rate {text}."),
                                    models = c("m1", "m2"), reps = 3, order = "fixed"))
}

# A parser with every kind of result (test parameter): two values, an error,
# NULL, a number, a logical with two warnings, a fraction, a factor; it accepts
# only one text per call.
acc_m4b_quirky <- function(text) {
  if (length(text) != 1L) stop("one text per call")
  if (identical(text, "Benign")) return(c("x", "y"))
  if (grepl("VUS", text, fixed = TRUE)) stop("cannot read this answer")
  if (grepl("benign", text, fixed = TRUE)) return(NULL)
  if (grepl("12", text, fixed = TRUE)) return(as.numeric(text))
  if (grepl("sorry", text, fixed = TRUE)) {
    warning("first warning of the parser", call. = FALSE)
    warning("second warning of the parser")
    return(TRUE)
  }
  if (!nzchar(trimws(text))) return(1 / 3)
  if (grepl("Uncertain", text, fixed = TRUE)) return(factor("U"))
  toupper(text)
}

# Run 1: msa_run() with parse_choice(levels) without whole_word (warns where the
# two modes differ). Run 2: parse_identity() with parse_by_prompt for P1 (word
# mode) and P2 (acc_m4b_quirky()); P3 keeps parse_identity(). Each with the
# parsers it was made with.
acc_m4b_runs <- function() {
  acc_m4b_memo("runs", {
    lv <- acc_m4b_classes()
    implicit <- parse_choice(lv)
    word <- parse_choice(lv, whole_word = TRUE)
    by_prompt <- list(P1 = word, P2 = acc_m4b_quirky)
    r1 <- suppressWarnings(msa_run(acc_m4b_design(), acc_m4b_backend(), parse = implicit, verbose = FALSE))
    r2 <- suppressWarnings(msa_run(acc_m4b_design(), acc_m4b_backend(), parse = parse_identity,
                                   parse_by_prompt = by_prompt, verbose = FALSE))
    list(one = list(runs = r1, parser = implicit),
         two = list(runs = r2, parser = list(P1 = word, P2 = acc_m4b_quirky, P3 = parse_identity)),
         word = word)
  })
}

# Findings on the construction of a test run: backend errors, the four empty
# responses, whitespace-only answers and answers with a value are present.
acc_m4b_construction_findings <- function(runs, what) {
  err <- as.character(runs$error)
  need <- c(backend_error = sum(acc_m4a_set(err) & !startsWith(ifelse(is.na(err), "", err), "Empty response:")),
            empty_string = sum(err %in% "Empty response: message content is an empty string."),
            empty_null = sum(err %in% "Empty response: message content is null."),
            empty_zero = sum(err %in% "Empty response: message content has length zero."),
            empty_na = sum(err %in% "Empty response: message content is NA."),
            whitespace = sum(!acc_m4a_set(err) & grepl("^[ \t\r\n]+$", ifelse(is.na(runs$response), "x", runs$response))),
            value = sum(!is.na(runs$value)))
  if (all(need > 0L)) return(character())
  sprintf("%s: the test run lacks %s", what, paste(names(need)[need == 0L], collapse = ", "))
}

# Run 3 for fits (Nr. 1.7, Nr. 1.8): backend_mock() with numbers, a few
# refusals and an answer with two numbers every seventh call; parse_number()
# in the stage "na".
acc_m4b_numeric <- function() {
  acc_m4b_memo("numeric", {
    truth <- c(v1 = 1.2, v2 = -0.4, v3 = 0.1, v4 = 2.0)
    mock <- backend_mock(truth, p_fail = 0.15, seed = 20261215L)
    backend <- function(prompt, model, row) {
      if (as.integer(row$position) %% 7L == 0L) return("between 3 and 4")
      mock(prompt, model, row)
    }
    design <- msa_design(c(v1 = "variant 1", v2 = "variant 2", v3 = "variant 3", v4 = "variant 4"),
                         prompts = c(P1 = "Give {text}.", P2 = "Rate {text}."), models = c("m1", "m2"),
                         reps = 2, order = "fixed")
    parser <- parse_number(ambiguous = "na")
    list(runs = msa_run(design, backend, parse = parser, verbose = FALSE), parser = parser)
  })
}

# msa_grr(msa_fit(...)) of a run with the values of a parser, or the message of
# the error of the fit (Nr. 1.7).
acc_m4b_grr <- function(runs, type, levels = NULL, ...) {
  fit <- suppressMessages(suppressWarnings(tryCatch(msa_fit(runs, type = type, levels = levels, ...), error = function(e) e)))
  if (acc_m4b_is_error(fit)) return(conditionMessage(fit))
  suppressMessages(suppressWarnings(msa_grr(fit)))
}
