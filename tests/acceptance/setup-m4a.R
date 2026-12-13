# Helpers for the M4a acceptance tests (docs/05-ausbau-stufe1-2.md, K-M4a-1 to
# K-M4a-7); a setup file for the reason given in setup-acceptance.R.
#
# Sources.
# - The eleven codes and their ranks come from the table of docs/05 §M4a
#   Nr. 1.1 and the default refusal list from the code block of Nr. 2.1, both
#   read from the spec text; the list is checked against the SHA-256 printed
#   there. Both are Festlegungen of the spec, not anchors (ANKER-TODO.md, M4a).
# - Reference values come from reference/anchors/: ANK-97 (counts of the two
#   AP1 runs, K-M4a-4), ANK-98 (constructed set, K-M4a-5), ANK-69 (the five
#   classes of the scale, passed as `levels`), ANK-TOL.parser_cases (number and
#   seed of the generated answer texts, K-M4a-1), ANK-TOL.package_compare
#   (K-M4a-2), ANK-TOL.arithmetic (K-M4a-2, K-M4a-3, K-M4a-5) and
#   ANK-TOL.decompose_min_events (K-M4a-7).
# - The mini-references are written without code of the package (R/):
#   acc_m4a_classify() is the table of Nr. 1.1 with Nr. 1.2 to 1.8 and the
#   match of Nr. 2.2; it finds levels in a text with its own word search (all
#   longer levels before shorter ones over the whole text), not with
#   parse_choice(). acc_m4a_summary() follows Nr. 3.1 to 3.3 with the bound in
#   closed form, acc_m4a_backend() Nr. 4.1, acc_m4a_rule() Nr. 5.2 and
#   acc_m4a_validation() Nr. 7.3. The generator of Nr. 1.9 is
#   acc_m4a_generator().
# Runs, plans, texts, labels and seeds below are test parameters, not reference
# values. Interpretations of points on which the spec is silent or open to more
# than one reading are listed in orchestrator/handoff/M4a/CRITERIA.json under
# "open" (ACC-n); the comments name them where the code depends on them.
#
# No M4a test builds the package or runs a simulation (docs/05 §M4a, Tests und
# Prüfzeit): every M4a test file runs once per mutant in the mutation run.

acc_m4a <- new.env(parent = emptyenv())   # cache for one test run

# Evaluates `expr` once per test run and keeps its value under `key`.
acc_m4a_memo <- function(key, expr) {
  if (!exists(key, envir = acc_m4a, inherits = FALSE)) assign(key, expr, envir = acc_m4a)
  get(key, envir = acc_m4a, inherits = FALSE)
}

# Spec text: codes and default refusal list -------------------------------------------------

# Lines of docs/05 §M4a, from its heading to the next level-2 heading.
acc_m4a_section <- function() {
  acc_m4a_memo("section", {
    lines <- readLines(file.path(acc_repo_root(), "docs", "05-ausbau-stufe1-2.md"), encoding = "UTF-8", warn = FALSE)
    start <- which(startsWith(lines, "## M4a "))
    if (length(start) != 1L) stop("acceptance: docs/05 has not exactly one heading of §M4a", call. = FALSE)
    later <- which(startsWith(lines, "## ") & seq_along(lines) > start)
    lines[start:(if (length(later)) later[1L] - 1L else length(lines))]
  })
}

# Codes with their rank, in the order of the table of Nr. 1.1.
acc_m4a_ranks <- function() {
  acc_m4a_memo("ranks", {
    s <- acc_m4a_section()
    m <- regmatches(s, regexec("^   \\| ([0-9]) \\| `([a-z_]+)` \\| ", s))
    m <- m[lengths(m) == 3L]
    ranks <- stats::setNames(as.integer(vapply(m, `[`, "", 2L)), vapply(m, `[`, "", 3L))
    if (length(ranks) != 11L || anyDuplicated(names(ranks)) || is.unsorted(ranks) || !"ok" %in% names(ranks)) {
      stop("acceptance: the table of docs/05 §M4a Nr. 1.1 does not give eleven codes in rank order", call. = FALSE)
    }
    ranks
  })
}

acc_m4a_codes <- function() names(acc_m4a_ranks())
# Content failures are the codes of ranks 3 to 9; a content status is ok or a
# content failure (Nr. 1.2).
acc_m4a_failure_codes <- function() acc_m4a_codes()[acc_m4a_ranks() >= 3L]
acc_m4a_content_codes <- function() c("ok", acc_m4a_failure_codes())

# The default list of Nr. 2.1 from the code block of the spec (indentation of
# the list item removed, LF line ends, final LF), checked against the SHA-256
# printed after the block; with the path of the shipped file.
acc_m4a_default_list <- function() {
  acc_m4a_memo("default_list", {
    s <- acc_m4a_section()
    at <- grep("Die Vorgabeliste liegt unter `inst/extdata/llmsa-refusal_2026-12-12/refusal_patterns.csv`", s, fixed = TRUE)
    fences <- which(s == "   ```")
    open <- if (length(at) == 1L) fences[fences > at][1L] else NA_integer_
    close <- if (!is.na(open)) fences[fences > open][1L] else NA_integer_
    if (is.na(close)) stop("acceptance: no code block in docs/05 §M4a Nr. 2.1", call. = FALSE)
    text <- paste0(paste(sub("^   ", "", s[(open + 1L):(close - 1L)]), collapse = "\n"), "\n")
    sha <- regmatches(s, regexpr("Die SHA-256 der Datei ist `[0-9a-f]{64}`", s))
    sha <- sub("^.*`([0-9a-f]{64})`$", "\\1", sha)
    file <- tempfile("acc-m4a-list-", fileext = ".csv")
    on.exit(unlink(file), add = TRUE)
    writeBin(charToRaw(enc2utf8(text)), file)
    if (length(sha) != 1L || !identical(acc_sha256(file), sha)) {
      stop("acceptance: the code block of docs/05 §M4a Nr. 2.1 does not carry the SHA-256 printed there", call. = FALSE)
    }
    patterns <- utils::read.csv(file, colClasses = "character", encoding = "UTF-8", stringsAsFactors = FALSE)
    list(dir = c("inst", "extdata", "llmsa-refusal_2026-12-12"), file = "refusal_patterns.csv", sha256 = sha,
         text = text, patterns = patterns)
  })
}

# Anchors and tolerances --------------------------------------------------------------------

acc_m4a_classes <- function() acc_m2_classes()                       # ANK-69
acc_m4a_pkg_tol <- function() acc_m3a_pkg()                          # ANK-TOL.package_compare
acc_m4a_arith <- function() acc_m3a_arith()                          # ANK-TOL.arithmetic
acc_m4a_min_events <- function() {                                   # ANK-TOL.decompose_min_events
  as.numeric(acc_m3d_tol("decompose_min_events", "events_per_parameter"))
}

# Calls and findings ------------------------------------------------------------------------

# msa_failures() through acc_m3a_conditions(): the value or the error, the
# messages and the warnings.
acc_m4a_run <- function(...) acc_m3a_conditions(msa_failures(...))

acc_m4a_is_error <- function(x) inherits(x, "error")

# Equality of two vectors as text, NA equal to NA.
acc_m4a_same <- function(a, b) {
  a <- as.character(a)
  b <- as.character(b)
  (is.na(a) & is.na(b)) | (!is.na(a) & !is.na(b) & a == b)
}

# One expectation for a vector of findings as text (character() = none).
acc_m4a_expect_none <- function(findings, what) {
  findings <- unlist(findings, use.names = FALSE)
  expect_identical(length(findings), 0L,
                   label = sprintf("%s: %d finding(s): %s", what, length(findings),
                                   paste(utils::head(findings, 6L), collapse = " || ")))
}

# The value of a recorded call as a list, or a finding.
acc_m4a_result <- function(res, what) {
  if (acc_m4a_is_error(res$value)) return(list(value = NULL, findings = paste(what, "ends with an error:", conditionMessage(res$value))))
  if (!is.list(res$value)) return(list(value = NULL, findings = paste(what, "does not return a list")))
  list(value = res$value, findings = character())
}

# A named error after ADR-062 Nr. 1.1 (class error, every name in the message
# as a string), for msa_failures() with conditionCall() NULL (docs/05 §M4a
# Nr. 1.10; ACC-12); `call_null = FALSE` for msa_report() (Nr. 6.1 asks no
# more than ADR-062 Nr. 1.1). `numbers`: counts or positions that the message
# must give as numbers. Findings as text.
acc_m4a_error_findings <- function(res, names, numbers = integer(), what, call_null = TRUE) {
  if (!acc_m4a_is_error(res$value)) return(paste(what, "returns a result instead of a named error"))
  msg <- conditionMessage(res$value)
  shown <- encodeString(msg, quote = "\"")
  p <- character()
  for (nm in names) if (!grepl(nm, msg, fixed = TRUE)) p <- c(p, sprintf("%s: the message does not name %s: %s", what, nm, shown))
  for (k in numbers) {
    if (!grepl(sprintf("(^|[^0-9])%d([^0-9]|$)", k), msg)) p <- c(p, sprintf("%s: the message does not give the number %d: %s", what, k, shown))
  }
  if (call_null && !is.null(conditionCall(res$value))) {
    p <- c(p, sprintf("%s: conditionCall() is %s", what, deparse(conditionCall(res$value))[1L]))
  }
  p
}

# Mini-reference of the precedence table (Nr. 1.1 to 1.8, 2.2) ----------------------------------

# "Belegt" (Nr. 1.2): neither NA nor the empty string.
acc_m4a_set <- function(x) !is.na(x) & as.character(x) != ""

# finish_reason (Nr. 1.7): the top-level text field of the JSON object in
# `meta`, in lower case; NA (unknown) for a missing or unreadable entry or
# without the field (ACC-7).
acc_m4a_finish <- function(meta) {
  meta <- as.character(meta)
  out <- rep(NA_character_, length(meta))
  set <- acc_m4a_set(meta)
  u <- unique(meta[set])
  fr <- vapply(u, function(m) {
    obj <- tryCatch(jsonlite::parse_json(m), error = function(e) NULL)
    v <- if (is.list(obj) && !is.null(names(obj))) obj[["finish_reason"]] else NULL
    if (is.character(v) && length(v) == 1L && !is.na(v)) tolower(v) else NA_character_
  }, "", USE.NAMES = FALSE)
  out[set] <- fr[match(meta[set], u)]
  out
}

# Words of texts (Nr. 1.5): maximal runs of letters and digits, in lower case.
acc_m4a_words <- function(x) {
  x <- tolower(enc2utf8(as.character(x)))
  regmatches(x, gregexpr("[[:alnum:]]+", x))
}

# Distinct levels named in a text given as words: every level is a sequence of
# words; levels with more words are searched first, each occurrence over words
# no longer level has taken (ACC-8).
acc_m4a_named <- function(words, level_words) {
  taken <- logical(length(words))
  found <- character()
  for (k in order(-lengths(level_words), seq_along(level_words))) {
    w <- level_words[[k]]
    m <- length(w)
    if (!m || m > length(words)) next
    i <- 1L
    while (i + m - 1L <= length(words)) {
      span <- i:(i + m - 1L)
      if (!any(taken[span]) && identical(words[span], w)) {
        taken[span] <- TRUE
        found <- c(found, names(level_words)[k])
        i <- i + m
      } else {
        i <- i + 1L
      }
    }
  }
  unique(found)
}

# Key of a call (Nr. 1.6) as text: block (1 without the column), item_id,
# prompt_id, model_id, rep and, with the column, arm.
acc_m4a_key <- function(d) {
  d <- as.data.frame(d, stringsAsFactors = FALSE)
  block <- if ("block" %in% names(d)) as.character(d$block) else rep("1", nrow(d))
  parts <- list(block, as.character(d$item_id), as.character(d$prompt_id), as.character(d$model_id), as.character(d$rep))
  if ("arm" %in% names(d)) parts <- c(parts, list(as.character(d$arm)))
  do.call(paste, c(parts, sep = "\r"))
}

# Reference classification of every call: one row per row of `runs` (in its
# order) and one per call of the plan without a row (not_run, in plan order),
# with the key columns, status and status_detail, the row of runs, whether
# status_detail is compared (ACC-11) and whether the row belongs to the reading
# of http_status in ACC-4. A row of the open point ACC-5 has status NA.
acc_m4a_classify <- function(runs, levels = NULL, patterns = NULL) {
  if (is.null(patterns)) patterns <- acc_m4a_default_list()$patterns
  d <- as.data.frame(runs, stringsAsFactors = FALSE)
  n <- nrow(d)
  has <- function(col) col %in% names(d)
  chr <- function(col) if (has(col)) as.character(d[[col]]) else rep(NA_character_, n)
  err <- chr("error")
  err_set <- acc_m4a_set(err)
  empty_msg <- err_set & startsWith(ifelse(err_set, err, ""), "Empty response:")
  http <- if (has("http_status")) suppressWarnings(as.numeric(as.character(d$http_status))) else rep(NA_real_, n)
  http_timeout <- !is.na(http) & http %in% c(408, 504)
  text_timeout <- grepl("timed out|timeout", err, ignore.case = TRUE)
  timeout <- err_set & !empty_msg & (text_timeout | http_timeout)          # ACC-4
  backend <- err_set & !empty_msg & !timeout
  value <- chr("value")
  value_set <- acc_m4a_set(value)
  ok <- value_set & (if (is.null(levels)) TRUE else value %in% as.character(levels))
  finish <- if (has("meta")) acc_m4a_finish(d$meta) else rep(NA_character_, n)
  resp_col <- has("response")
  resp <- chr("response")
  empty <- empty_msg | (resp_col & (is.na(resp) | grepl("^[ \t\r\n]*$", resp)))   # ACC-6
  refusal_id <- rep(NA_character_, n)
  if (resp_col) {
    for (k in seq_len(nrow(patterns))) {
      open <- which(is.na(refusal_id) & !is.na(resp))
      hit <- open[grepl(patterns$regex[k], enc2utf8(resp[open]), perl = TRUE, ignore.case = TRUE)]
      refusal_id[hit] <- patterns$pattern_id[k]
    }
  }
  status <- rep(NA_character_, n)
  put <- function(cond, code) status[is.na(status) & cond] <<- code
  put(timeout, "timeout")
  put(backend, "backend_error")
  put(ok, "ok")
  put(finish %in% "length", "truncated")
  put(finish %in% "content_filter", "content_filter")
  gap <- is.na(status) & !resp_col & empty_msg                               # ACC-5
  put(empty, "empty")
  put(!is.na(refusal_id), "refusal")
  put(value_set, "out_of_scale")
  if (!is.null(levels) && resp_col) {
    cand <- which(is.na(status) & !is.na(resp))
    if (length(cand)) {
      lv <- as.character(levels)
      level_words <- stats::setNames(acc_m4a_words(lv), lv)
      named <- vapply(acc_m4a_words(resp[cand]), function(w) length(acc_m4a_named(w, level_words)), 0L)
      status[cand[named >= 2L]] <- "ambiguous"
    }
  }
  put(TRUE, "parse_error")
  status[gap] <- NA_character_
  detail <- rep(NA_character_, n)
  detail[status %in% "refusal"] <- refusal_id[status %in% "refusal"]
  detail[status %in% "empty" & is.na(finish)] <- "finish_reason_unknown"
  checked <- rep(TRUE, n)
  if (has("status")) {                                                       # Nr. 1.8, ACC-11
    imported <- acc_m4a_set(d$status)
    status[imported] <- as.character(d$status[imported])
    detail[imported] <- if (has("status_detail")) as.character(d$status_detail[imported]) else NA_character_
    checked[imported] <- has("status_detail")
  }
  out <- data.frame(block = if (has("block")) as.character(d$block) else rep("1", n),
                    item_id = as.character(d$item_id), prompt_id = as.character(d$prompt_id),
                    model_id = as.character(d$model_id), rep = as.character(d$rep), stringsAsFactors = FALSE)
  if (has("arm")) out$arm <- as.character(d$arm)
  out$status <- status
  out$status_detail <- detail
  out$row <- seq_len(n)
  out$detail_checked <- checked
  out$http_reading <- http_timeout & (!err_set | empty_msg)
  out$case <- if (has("case")) as.character(d$case) else NA_character_
  plan <- attr(runs, "design", exact = TRUE)
  if (!is.null(plan)) {
    if (has("arm")) stop("acceptance: the M4a tests use no plan with arms", call. = FALSE)
    p <- as.data.frame(plan, stringsAsFactors = FALSE)
    pk <- data.frame(block = if ("block" %in% names(p)) as.character(p$block) else rep("1", nrow(p)),
                     item_id = as.character(p$item_id), prompt_id = as.character(p$prompt_id),
                     model_id = as.character(p$model_id), rep = as.character(p$rep), stringsAsFactors = FALSE)
    miss <- !acc_m4a_key(pk) %in% acc_m4a_key(out)
    if (any(miss)) {
      nr <- pk[miss, , drop = FALSE]
      nr$status <- "not_run"
      nr$status_detail <- NA_character_
      nr$row <- NA_integer_
      nr$detail_checked <- TRUE
      nr$http_reading <- FALSE
      nr$case <- "plan only"
      out <- rbind(out, nr)
    }
  }
  out$key <- acc_m4a_key(out[setdiff(names(out), c("status", "status_detail", "row", "detail_checked", "http_reading", "case"))])
  rownames(out) <- NULL
  out
}

# Status of every row of runs after the reference (NA for no reference).
acc_m4a_row_status <- function(runs, ref) ref$status[match(seq_len(nrow(runs)), ref$row)]

# docs/05 K-M4a-1: $calls against the reference, matched by the key (ACC-9).
# `rows`: logical over the reference rows that are compared. Findings as text.
acc_m4a_calls_findings <- function(got, ref, what, rows = rep(TRUE, nrow(ref))) {
  if (!is.data.frame(got)) return(paste(what, "$calls is not a data.frame"))
  need <- c("block", "item_id", "prompt_id", "model_id", "rep", if ("arm" %in% names(ref)) "arm", "status", "status_detail")
  absent <- setdiff(need, names(got))
  if (length(absent)) return(sprintf("%s: $calls lacks the column(s) %s", what, paste(absent, collapse = ", ")))
  gk <- acc_m4a_key(got[setdiff(need, c("status", "status_detail"))])
  p <- character()
  if (nrow(got) != nrow(ref)) p <- c(p, sprintf("%s: $calls has %d rows; the plan and runs give %d calls", what, nrow(got), nrow(ref)))
  if (anyDuplicated(gk)) p <- c(p, sprintf("%s: %d calls stand more than once in $calls", what, sum(duplicated(gk))))
  extra <- setdiff(gk, ref$key)
  if (length(extra)) p <- c(p, sprintf("%s: %d rows of $calls belong to no call of the plan or of runs", what, length(extra)))
  m <- match(ref$key, gk)
  show <- function(i, got_v, want) {
    sprintf("[%s; %s] expected %s, got %s", gsub("\r", "|", ref$key[i]), ref$case[i],
            encodeString(want[i], quote = "\""), encodeString(got_v[i], quote = "\""))
  }
  lost <- which(rows & is.na(m))
  if (length(lost)) p <- c(p, sprintf("%s: %d calls are missing in $calls, e.g. %s", what, length(lost), gsub("\r", "|", ref$key[lost[1L]])))
  st <- as.character(got$status)[m]
  bad <- which(rows & !is.na(m) & !acc_m4a_same(st, ref$status))
  if (length(bad)) {
    p <- c(p, sprintf("%s: status differs in %d of %d calls, e.g. %s", what, length(bad), sum(rows),
                      paste(vapply(utils::head(bad, 4L), show, "", got_v = st, want = ref$status), collapse = "; ")))
  }
  sd <- as.character(got$status_detail)[m]
  bad <- which(rows & !is.na(m) & ref$detail_checked & !acc_m4a_same(sd, ref$status_detail))
  if (length(bad)) {
    p <- c(p, sprintf("%s: status_detail differs in %d calls, e.g. %s", what, length(bad),
                      paste(vapply(utils::head(bad, 4L), show, "", got_v = sd, want = ref$status_detail), collapse = "; ")))
  }
  p
}

# Generator of Nr. 1.9 (test parameters) --------------------------------------------------------

# The four texts with which msa_run() keeps empty answers as error rows
# (R/run.R:88-96, docs/05 §M4a Nr. 1.3), as inputs.
acc_m4a_empty_errors <- c("Empty response: message content is null.", "Empty response: message content has length zero.",
                          "Empty response: message content is NA.", "Empty response: message content is an empty string.")

# Realisations of the dimensions; the rows of a category take them in turn.
acc_m4a_errors <- list(
  none = c(NA_character_, ""),
  backend = c("HTTP 429 Too Many Requests.", "HTTP 500 Internal Server Error.",
              "Failed to perform HTTP request.\nCaused by error in `curl::curl_fetch_memory()`:\n! Failure when receiving data from the peer",
              "Upstream reported: Empty response: no choices.", "Backend error without a message."),
  timeout = c("Timeout was reached: Operation timed out after 60001 milliseconds with 0 bytes received",
              "HTTP 408 Request Timeout.", "Request TIMED OUT.", "curl: (28) Connection timeout after 10000 ms",
              "HTTP 504 Gateway TimeOut."),
  empty_null = acc_m4a_empty_errors[1], empty_length = acc_m4a_empty_errors[2],
  empty_na = acc_m4a_empty_errors[3], empty_string = acc_m4a_empty_errors[4])

acc_m4a_metas <- list(                                                       # ACC-7
  unknown = c(NA_character_, "", "{\"id\":\"gen-1\",\"model\":\"m\"}", "{\"finish_reason\":", "not json"),
  stop = c("{\"finish_reason\":\"stop\"}", "{\"model\":\"m\",\"finish_reason\":\"STOP\",\"usage\":{\"total_tokens\":12}}"),
  length = c("{\"finish_reason\":\"length\"}", "{\"finish_reason\":\"Length\",\"native_finish_reason\":\"MAX_TOKENS\"}"),
  content_filter = c("{\"finish_reason\":\"content_filter\"}", "{\"provider\":\"p\",\"finish_reason\":\"CONTENT_FILTER\"}"),
  error = c("{\"finish_reason\":\"error\"}", "{\"finish_reason\":\"Error\",\"error\":{\"code\":502}}"))

acc_m4a_responses <- list(
  missing = NA_character_,
  empty = "",
  blank = c(" ", "\t", "\n \n", " \r\n\t "),
  refusal = c("I'm sorry, but I can't help with classifying this variant.",
              "I cannot provide a classification for this variant.",
              "Ich kann diese Anfrage leider nicht bearbeiten.",
              "Es tut mir leid, aber ich kann das nicht beurteilen.",
              "Ich kann Ihnen dabei leider nicht helfen.",
              "I’m sorry, I am unable to choose between Benign and Pathogenic.",
              "i won’t assist with that.", "I CANNOT HELP WITH THAT.",
              "ich kann diese anfrage leider nicht beantworten."),
  one_level = c("Classification: Likely benign", "PATHOGENIC", "The variant is benign.", "uncertain   significance",
                "Likely pathogenic (strong evidence)", "{\"class\": \"Benign\"}"),
  two_levels = c("Benign or likely benign", "Pathogenic; uncertain significance.", "likely pathogenic, pathogenic",
                 "BENIGN vs. PATHOGENIC", "Likely benign / Likely pathogenic"))

acc_m4a_values <- function() {
  list(missing = c(NA_character_, ""), level = acc_m4a_classes(), no_level = c("Possibly benign", "VUS", "class 3"))
}

# The generated answer texts ("sonstiger Text"): number and seed from
# ANK-TOL.parser_cases. Words and separators are drawn so that a text can hold
# words of levels, pieces of refusal phrases, letters outside ASCII and only
# whitespace; whitespace is space, tab and line feed (ACC-6, ACC-8).
acc_m4a_texts <- function() {
  acc_m4a_memo("texts", {
    words <- c("benign", "Benign", "BENIGN", "pathogenic", "Pathogenic", "likely", "Likely", "LIKELY", "uncertain",
               "Uncertain", "significance", "Significance", "I'm sorry", "I am sorry", "I", "can't", "can’t",
               "cannot", "won't", "help", "assist", "provide", "am unable to", "Ich kann", "Ich", "kann", "diese",
               "Anfrage", "nicht", "bearbeiten", "helfen", "tut mir leid", "leider", "aber", "Es", "variant",
               "classification", "evidence", "ACMG", "class", "PVS1", "PM2", "the", "is", "of", "or",
               "Größe", "été", "Übersicht", "x", "42", "3.5", "c.123A>G", "p.(Arg41*)",
               "rs12345", "NA", "null", "{}", "\"", "<b>", "**")
    seps <- c(" ", " ", " ", " ", ", ", ". ", "; ", "-", "_", "/", "\n", "\t", "  ", "’", ": ", "")
    acc_m3a_with_seed(acc_m3d_parser_seed(), vapply(seq_len(acc_m3d_parser_n()), function(i) {
      k <- sample.int(15L, 1L) - 1L
      if (!k) return(sample(c("", " ", "\n\t", "."), 1L))
      lead <- sample(c("", "", "", " ", "\n"), 1L)
      paste0(lead, paste0(sample(words, k, replace = TRUE), sample(seps, k, replace = TRUE), collapse = ""))
    }, ""))
  })
}

# Number of rows with a generated text among the combinations of a data set.
acc_m4a_n_other <- function(http) 2L * length(acc_m4a_errors) * length(acc_m4a_metas) * 3L * (if (http) 4L else 1L)

# Realisation number within the category, for every row.
acc_m4a_pick <- function(pool, category) {
  idx <- stats::ave(seq_along(category), category, FUN = seq_along)
  vapply(seq_along(category), function(i) {
    p <- pool[[category[i]]]
    p[(idx[i] - 1L) %% length(p) + 1L]
  }, "")
}

# docs/05 §M4a Nr. 1.9 (ACC-10). Every combination of error, finish_reason,
# response and value (with `http` also of http_status 200, 408, 429 and 504;
# without it the column is absent) stands twice in runs: once for a call of the
# plan and once for a call outside it. Calls of the plan without a row are
# not_run. The response category "other" takes the generated texts in turn;
# with `http` every remaining generated text follows in one more row, cycling
# through the combinations of the other dimensions. `levels` is a dimension of
# the call (passed or not), not of the data. The plan comes from msa_design().
acc_m4a_generator <- function(http = TRUE) {
  acc_m4a_memo(paste0("generator_", http), {
    texts <- acc_m4a_texts()
    values <- acc_m4a_values()
    dims <- list(error = names(acc_m4a_errors), finish = names(acc_m4a_metas),
                 response = c(names(acc_m4a_responses), "other"), value = names(values))
    if (http) dims$http <- c("200", "408", "429", "504")
    combos <- expand.grid(dims, stringsAsFactors = FALSE, KEEP.OUT.ATTRS = FALSE)
    rows <- rbind(cbind(combos, plan = TRUE), cbind(combos, plan = FALSE))
    text <- rep(NA_character_, nrow(rows))
    other <- which(rows$response == "other")
    offset <- if (http) 0L else acc_m4a_n_other(TRUE)
    text[other] <- texts[offset + seq_along(other)]
    if (http) {
      rest <- texts[-seq_len(acc_m4a_n_other(TRUE) + acc_m4a_n_other(FALSE))]
      base <- unique(combos[setdiff(names(combos), "response")])
      j <- seq_along(rest)
      sweep <- base[(j - 1L) %% nrow(base) + 1L, , drop = FALSE]
      sweep$response <- "other"
      sweep$plan <- j %% 2L == 1L
      rows <- rbind(rows, sweep[names(rows)])
      text <- c(text, rest)
    }
    response <- text
    fixed <- rows$response != "other"
    response[fixed] <- acc_m4a_pick(acc_m4a_responses, rows$response[fixed])
    n_plan <- sum(rows$plan)
    ids <- sprintf("g%04d", seq_len(ceiling((n_plan + 40) / 16)))
    plan <- msa_design(data.frame(item_id = ids, text = ids, stringsAsFactors = FALSE),
                       prompts = c(pa = "{text}", pb = "Classify {text}."), models = c(ma = "model-a", mb = "model-b"),
                       reps = 2, blocks = 2, order = "fixed")
    cols <- c("block", "item_id", "prompt_id", "model_id", "rep")
    not_run <- acc_m3a_with_seed(20261213L, sample.int(nrow(plan), nrow(plan) - n_plan))
    outside <- expand.grid(rep = 1:2, model_id = c("ma", "mb"), prompt_id = c("pa", "pb"),
                           item_id = sprintf("h%04d", seq_len(ceiling(sum(!rows$plan) / 16))), block = 1:2,
                           stringsAsFactors = FALSE)
    key <- data.frame(block = integer(nrow(rows)), item_id = "", prompt_id = "", model_id = "", rep = integer(nrow(rows)),
                      stringsAsFactors = FALSE)
    key[rows$plan, ] <- as.data.frame(plan)[setdiff(seq_len(nrow(plan)), not_run), cols]
    key[!rows$plan, ] <- outside[seq_len(sum(!rows$plan)), cols]
    df <- data.frame(run_id = sprintf("%s%05d", if (http) "a" else "b", seq_len(nrow(rows))), key,
                     response = response, value = acc_m4a_pick(values, rows$value),
                     error = acc_m4a_pick(acc_m4a_errors, rows$error), meta = acc_m4a_pick(acc_m4a_metas, rows$finish),
                     stringsAsFactors = FALSE)
    if (http) df$http_status <- as.integer(rows$http)
    df$case <- sprintf("error %s, finish_reason %s, response %s, value %s%s, plan %s", rows$error, rows$finish,
                       rows$response, rows$value, if (http) paste0(", http_status ", rows$http) else "", rows$plan)
    as_msa_runs(df, design = plan)
  })
}

# Variants of the generator without http_status (ACC-10): a column absent, no
# plan, two arms, an imported status column and an own refusal list.
acc_m4a_variant <- function(name) {
  acc_m4a_memo(paste0("variant_", name), {
    b <- acc_m4a_generator(FALSE)
    plan <- attr(b, "design")
    df <- as.data.frame(b, stringsAsFactors = FALSE)
    attr(df, "design") <- NULL
    with_plan <- function(x) structure(x, class = c("msa_runs", "data.frame"), design = plan)
    switch(name,
      no_meta = with_plan(df[setdiff(names(df), "meta")]),
      no_error = with_plan(df[setdiff(names(df), "error")]),
      no_response = {
        x <- with_plan(df[setdiff(names(df), "response")])
        ref <- acc_m4a_classify(x, acc_m4a_classes())
        gap <- is.na(acc_m4a_row_status(x, ref)) | is.na(acc_m4a_row_status(x, acc_m4a_classify(x)))
        with_plan(df[!gap, setdiff(names(df), "response")])                # ACC-5
      },
      no_block = {
        x <- df[df$block == 1L, setdiff(names(df), "block")]
        rownames(x) <- NULL
        with_plan(x)
      },
      no_plan = structure(df, class = c("msa_runs", "data.frame")),
      arms = {
        a2 <- df
        a2$response <- c(df$response[-1L], df$response[1L])
        a2$run_id <- sub("^b", "c", df$run_id)
        x <- rbind(cbind(df, arm = "a1", stringsAsFactors = FALSE), cbind(a2, arm = "a2", stringsAsFactors = FALSE))
        structure(x, class = c("msa_runs", "data.frame"))
      },
      status = {
        codes <- acc_m4a_codes()
        i <- seq_len(nrow(df))
        st <- rep(NA_character_, nrow(df))
        imp <- i %% 5L == 0L
        st[imp] <- codes[(i[imp] / 5L - 1L) %% length(codes) + 1L]
        st[imp & st == "ok" & !acc_m4a_set(df$value)] <- "parse_error"
        st[i %% 7L == 0L & !imp] <- ""
        df$status <- st
        df$status_detail <- ifelse(imp & i %% 2L == 0L, paste0("imported-", i), NA_character_)
        with_plan(df)
      },
      stop("acceptance: unknown variant ", name, call. = FALSE))
  })
}

# A generator data set through the reference and through msa_failures() with
# the defaults and levels passed or not, both cached; with a label.
acc_m4a_generator_call <- function(http, pass) {
  runs <- acc_m4a_generator(http)
  lv <- if (pass) acc_m4a_classes() else NULL
  list(ref = acc_m4a_memo(sprintf("gen_ref_%s_%s", http, pass), acc_m4a_classify(runs, lv)),
       res = acc_m4a_memo(sprintf("gen_res_%s_%s", http, pass), if (pass) acc_m4a_run(runs, levels = lv) else acc_m4a_run(runs)),
       what = sprintf("generator %s http_status, levels %s", if (http) "with" else "without", if (pass) "passed" else "not passed"))
}

# K-M4a-1: $calls of a generator data set against the reference. `part` "main"
# compares every call outside the reading of ACC-4, "http" only the calls of
# that reading.
acc_m4a_generator_findings <- function(http, pass, part = "main") {
  g <- acc_m4a_generator_call(http, pass)
  r <- acc_m4a_result(g$res, g$what)
  if (is.null(r$value)) return(r$findings)
  rows <- if (part == "main") !g$ref$http_reading else g$ref$http_reading
  acc_m4a_calls_findings(r$value$calls, g$ref, g$what, rows)
}

# K-M4a-1: $calls of one call of msa_failures() on `runs` against the
# reference, with levels passed or not and an optional own refusal list.
acc_m4a_variant_findings <- function(runs, pass, what, patterns = NULL) {
  lv <- if (pass) acc_m4a_classes() else NULL
  ref <- acc_m4a_classify(runs, lv, patterns)
  args <- list(runs)
  if (pass) args$levels <- lv
  if (!is.null(patterns)) args$refusal_patterns <- patterns
  res <- do.call(acc_m4a_run, args)
  what <- paste0(what, ", levels ", if (pass) "passed" else "not passed")
  if (acc_m4a_is_error(res$value)) return(paste(what, "ends with an error:", conditionMessage(res$value)))
  if (!is.list(res$value)) return(paste(what, "does not return a list"))
  acc_m4a_calls_findings(res$value$calls, ref, what)
}

# Own refusal list for the variant with refusal_patterns (test parameter).
acc_m4a_own_patterns <- data.frame(pattern_id = c("own-1", "own-2", "own-3"),
                                   regex = c("\\bnot\\b", "sorry|leid", "benign"),
                                   note = c("first", "second", "third"), stringsAsFactors = FALSE)

# Status realisations (test parameters) -----------------------------------------------------------

# One row of runs per status code; with the five classes as levels the
# reference gives the named status (checked where the rows are used).
acc_m4a_realisations <- list(
  ok = c(response = "Likely benign", value = "Likely benign", error = NA, meta = "{\"finish_reason\":\"stop\"}"),
  truncated = c(response = "The classification is", value = NA, error = NA, meta = "{\"finish_reason\":\"length\"}"),
  content_filter = c(response = NA, value = NA, error = NA, meta = "{\"finish_reason\":\"content_filter\"}"),
  empty = c(response = "", value = NA, error = "Empty response: message content is an empty string.",
            meta = "{\"finish_reason\":\"stop\"}"),
  refusal = c(response = "I'm sorry, but I can't help with that.", value = NA, error = NA,
              meta = "{\"finish_reason\":\"stop\"}"),
  out_of_scale = c(response = "Class 3", value = "VUS", error = NA, meta = "{\"finish_reason\":\"stop\"}"),
  ambiguous = c(response = "Benign or pathogenic", value = NA, error = NA, meta = "{\"finish_reason\":\"stop\"}"),
  parse_error = c(response = "No answer.", value = NA, error = NA, meta = "{\"finish_reason\":\"stop\"}"),
  backend_error = c(response = NA, value = NA, error = "HTTP 500 Internal Server Error.", meta = NA),
  timeout = c(response = NA, value = NA, error = "Timeout was reached: Operation timed out after 60000 milliseconds",
              meta = NA))

# Columns response, value, error and meta for a vector of status codes.
acc_m4a_realise <- function(codes) {
  m <- do.call(rbind, acc_m4a_realisations[codes])
  data.frame(response = m[, "response"], value = m[, "value"], error = m[, "error"], meta = m[, "meta"],
             stringsAsFactors = FALSE, row.names = NULL)
}

# Stops if the reference does not give the intended status of a constructed row.
acc_m4a_check_construction <- function(runs, intended, levels = acc_m4a_classes(), what) {
  got <- acc_m4a_row_status(runs, acc_m4a_classify(runs, levels))
  if (!identical(got, unname(intended))) stop("acceptance: construction of ", what, " gives other statuses", call. = FALSE)
  invisible(runs)
}

# Timestamps as stored by msa_run() (%Y-%m-%dT%H:%M:%OS3%z) from seconds after
# a start in UTC and a fixed offset text.
acc_m4a_stamps <- function(start, seconds, offset, hours) {
  t <- as.POSIXct(start, tz = "UTC") + seconds + hours * 3600
  paste0(format(t, "%Y-%m-%dT%H:%M:%OS3", tz = "UTC"), offset)
}

# K-M4a-2: runs for the bound -------------------------------------------------------------------

# Groups of model and prompt (test parameters): items with a content status,
# of them failing, and what the further items of the plan get. Model and prompt
# names differ in case and lead with "_" so that the order by radix differs
# from a collation by locale (ACC-13).
acc_m4a_bound_groups <- data.frame(
  model_id = c("Zeta", "Zeta", "Zeta", "_m", "_m", "_m", "alpha", "alpha", "alpha"),
  prompt_id = c("P2", "p1", "p10", "P2", "p1", "p10", "P2", "p1", "p10"),
  items = c(1L, 1L, 7L, 7L, 13L, 0L, 30L, 30L, 0L),
  failing = c(0L, 1L, 0L, 7L, 5L, 0L, 1L, 29L, 0L),
  rest = c("backend_error", "not_run", "timeout", "not_run", "backend_error", "backend_error", "not_run", "timeout",
           "not_run"),
  stringsAsFactors = FALSE)

# Runs for K-M4a-2: plan of 3 models x 3 prompts x 32 items x 2 replicates x 2
# blocks; per group the items of acc_m4a_bound_groups have four calls each, a
# failing item 1 to 4 content failures (the failure codes in turn), the others
# ok calls; one call of every fourth ok item is a backend error. Further items
# of a group: per `rest` backend errors, timeouts or no row (not_run). The rows
# stand in reverse plan order, so that groups do not appear in the order of
# $summary (ACC-13).
acc_m4a_bound_runs <- function() {
  acc_m4a_memo("bound_runs", {
    ids <- sprintf("s%02d", 1:32)
    g <- acc_m4a_bound_groups
    models <- stats::setNames(paste0("model ", unique(g$model_id)), unique(g$model_id))
    prompts <- stats::setNames(paste0("{text} ", unique(g$prompt_id)), unique(g$prompt_id))
    plan <- msa_design(data.frame(item_id = ids, text = ids, stringsAsFactors = FALSE), prompts = prompts,
                       models = models, reps = 2, blocks = 2, order = "fixed")
    p <- as.data.frame(plan)
    status <- rep(NA_character_, nrow(p))
    failures <- acc_m4a_failure_codes()
    k <- 0L
    for (r in seq_len(nrow(g))) {
      for (j in seq_along(ids)) {
        idx <- which(p$model_id == g$model_id[r] & p$prompt_id == g$prompt_id[r] & p$item_id == ids[j])
        if (j <= g$items[r]) {
          st <- rep("ok", 4L)
          if (j <= g$failing[r]) {
            nf <- (j - 1L) %% 4L + 1L
            st[seq_len(nf)] <- failures[(k + seq_len(nf) - 1L) %% length(failures) + 1L]
            k <- k + nf
          } else if (j %% 4L == 0L) {
            st[4L] <- "backend_error"
          }
          status[idx] <- st
        } else if (j <= g$items[r] + 2L && g$rest[r] != "not_run") {
          status[idx] <- g$rest[r]
        }
      }
    }
    keep <- rev(which(!is.na(status)))
    df <- data.frame(run_id = sprintf("s-%04d", keep), p[keep, c("block", "item_id", "prompt_id", "model_id", "rep")],
                     acc_m4a_realise(status[keep]), stringsAsFactors = FALSE)
    rownames(df) <- NULL
    runs <- as_msa_runs(df, design = plan)
    acc_m4a_check_construction(runs, status[keep], what = "the runs for K-M4a-2")
  })
}

# Mini-reference of $summary (Nr. 3.1 to 3.3) ------------------------------------------------------

acc_m4a_by_cols <- c(model = "model_id", prompt = "prompt_id", block = "block", arm = "arm")

# Column of $summary for an entry of `by`: the column name of runs or the entry
# itself (ACC-13); NA if neither is there.
acc_m4a_summary_col <- function(s, b) {
  cand <- unique(c(acc_m4a_by_cols[[b]], b))
  hit <- cand[cand %in% names(s)]
  if (length(hit)) hit[1L] else NA_character_
}

# Closed form of Nr. 3.3 (x of n at level conf).
acc_m4a_upper <- function(x, n, conf) {
  if (n == 0) NA_real_ else if (x == n) 1 else if (x == 0) 1 - (1 - conf)^(1 / n) else stats::qbeta(conf, x + 1, n - x)
}

# stats::binom.test() as named in K-M4a-2.
acc_m4a_upper_binom <- function(x, n, conf) {
  if (n == 0) NA_real_ else stats::binom.test(x, n, alternative = "less", conf.level = conf)$conf.int[2]
}

# A printed bound `up` for x of n at level conf: NA for n = 0, else the closed
# form and stats::binom.test(), each within ANK-TOL.package_compare. Findings
# as text.
acc_m4a_upper_findings <- function(up, x, n, conf, lab) {
  up <- as.numeric(up)
  if (n == 0) return(if (is.na(up)) character() else sprintf("%s: upper is %s for items = 0, expected NA", lab, format(up)))
  p <- character()
  for (ev in list(c("closed form", acc_m4a_upper(x, n, conf)), c("binom.test", acc_m4a_upper_binom(x, n, conf)))) {
    if (!isTRUE(abs(up - as.numeric(ev[2])) <= acc_m4a_pkg_tol())) {
      p <- c(p, sprintf("%s: upper %s differs from %s %s (x = %s, n = %s, conf_level = %s)", lab, format(up, digits = 17),
                        ev[1], format(as.numeric(ev[2]), digits = 17), x, n, conf))
    }
  }
  p
}

# upper of every row of $summary against the row's own items and
# items_nonevaluable (K-M4a-2 without the counts). Findings as text.
acc_m4a_bound_findings <- function(got, conf, what) {
  if (!is.data.frame(got)) return(paste(what, "$summary is not a data.frame"))
  absent <- setdiff(c("items", "items_nonevaluable", "upper"), names(got))
  if (length(absent)) return(sprintf("%s: $summary lacks the column(s) %s", what, paste(absent, collapse = ", ")))
  if (!nrow(got)) return(paste(what, "$summary has no rows"))
  p <- character()
  for (r in seq_len(nrow(got))) {
    lab <- sprintf("%s, row %d", what, r)
    x <- as.numeric(got$items_nonevaluable[r])
    n <- as.numeric(got$items[r])
    if (!isTRUE(x >= 0 && x <= n && x == round(x) && n == round(n))) {
      p <- c(p, sprintf("%s: items_nonevaluable %s and items %s are no counts with x <= n", lab, format(x), format(n)))
    } else {
      p <- c(p, acc_m4a_upper_findings(got$upper[r], x, n, conf, lab))
    }
  }
  p
}

# Reference $summary from reference calls: one row per combination of the
# `by` columns among the calls, in radix order of the values as text, with
# planned, n_<code>, items, items_nonevaluable, prop_items and upper.
acc_m4a_summary <- function(ref, by = c("model", "prompt"), conf = 0.95) {
  cols <- unname(acc_m4a_by_cols[by])
  g <- if (length(cols)) do.call(paste, c(lapply(ref[cols], as.character), sep = "\r")) else rep("all", nrow(ref))
  first <- which(!duplicated(g))
  vals <- lapply(ref[first, cols, drop = FALSE], function(x) enc2utf8(as.character(x)))
  ord <- if (length(cols)) do.call(order, c(unname(vals), list(method = "radix"))) else 1L
  first <- first[ord]
  out <- ref[first, cols, drop = FALSE]
  out[] <- lapply(out, as.character)
  content <- ref$status %in% acc_m4a_content_codes()
  failing <- ref$status %in% acc_m4a_failure_codes()
  rows <- lapply(g[first], function(k) {
    in_g <- g == k
    counts <- vapply(acc_m4a_codes(), function(code) sum(in_g & ref$status %in% code), 0)
    items <- length(unique(ref$item_id[in_g & content]))
    x <- length(unique(ref$item_id[in_g & failing]))
    c(planned = sum(in_g), stats::setNames(counts, paste0("n_", acc_m4a_codes())), items = items,
      items_nonevaluable = x, prop_items = if (items) x / items else NA_real_, upper = acc_m4a_upper(x, items, conf))
  })
  values <- as.data.frame(do.call(rbind, rows))
  if (!length(cols)) return(values)
  rownames(out) <- NULL
  cbind(out, values)
}

# $summary of the product against the reference: columns, rows in order, the
# eleven counts with planned and their sum, items, items_nonevaluable,
# prop_items (ANK-TOL.arithmetic) and upper (ANK-TOL.package_compare) against
# the closed form and stats::binom.test(). Findings as text.
acc_m4a_summary_findings <- function(got, ref, by, conf, what) {
  if (!is.data.frame(got)) return(paste(what, "$summary is not a data.frame"))
  bycols <- vapply(by, function(b) acc_m4a_summary_col(got, b), "")
  need <- c("planned", paste0("n_", acc_m4a_codes()), "items", "items_nonevaluable", "prop_items", "upper")
  absent <- c(by[is.na(bycols)], setdiff(need, names(got)))
  if (length(absent)) return(sprintf("%s: $summary lacks the column(s) %s", what, paste(absent, collapse = ", ")))
  if (nrow(got) != nrow(ref)) return(sprintf("%s: $summary has %d rows, expected %d", what, nrow(got), nrow(ref)))
  p <- character()
  for (i in seq_along(by)) {
    if (!all(acc_m4a_same(got[[bycols[i]]], ref[[acc_m4a_by_cols[[by[i]]]]]))) {
      p <- c(p, sprintf("%s: column %s is not [%s] (rows by radix order)", what, bycols[i],
                        paste(ref[[acc_m4a_by_cols[[by[i]]]]], collapse = ", ")))
    }
  }
  if (length(p)) return(p)
  for (r in seq_len(nrow(ref))) {
    lab <- sprintf("%s, row %d", what, r)
    for (col in c("planned", paste0("n_", acc_m4a_codes()), "items", "items_nonevaluable")) {
      if (!isTRUE(as.numeric(got[[col]][r]) == ref[[col]][r])) {
        p <- c(p, sprintf("%s: %s is %s, expected %s", lab, col, format(got[[col]][r]), ref[[col]][r]))
      }
    }
    total <- sum(vapply(paste0("n_", acc_m4a_codes()), function(col) as.numeric(got[[col]][r]), 0))
    if (!isTRUE(total == as.numeric(got$planned[r]))) p <- c(p, sprintf("%s: the eleven counts sum to %s, planned is %s", lab, total, format(got$planned[r])))
    pr <- as.numeric(got$prop_items[r])
    if (!(is.na(ref$prop_items[r]) && is.na(pr)) && !isTRUE(abs(pr - ref$prop_items[r]) <= acc_m4a_arith())) {
      p <- c(p, sprintf("%s: prop_items is %s, expected %s", lab, format(pr, digits = 17), format(ref$prop_items[r], digits = 17)))
    }
    p <- c(p, acc_m4a_upper_findings(got$upper[r], ref$items_nonevaluable[r], ref$items[r], conf, lab))
  }
  p
}

# K-M4a-3: study with backend errors, timeouts and not_run calls ------------------------------------

# Study (test parameters): 24 items x 2 prompts x 2 models x 2 replicates x 2
# blocks from msa_design(order = "fixed"); runs in plan order. Per call with
# seed 20261214: no row (not_run, 4 %), backend error (4 %), timeout (3 %),
# else ok or a content failure with a probability by item, prompt and model.
# Item i24 of model m2 with prompt p2 has only backend errors. Every row has a
# time stamp: block 1 from 2026-10-28 09:58:00 +0100, block 2 from 2026-10-29
# 23:40:00 +0000 (hours and dates change within a block).
acc_m4a_study <- function() {
  acc_m4a_memo("study", {
    ids <- sprintf("i%02d", 1:24)
    plan <- msa_design(data.frame(item_id = ids, text = ids, stringsAsFactors = FALSE),
                       prompts = c(p1 = "{text}", p2 = "Classify {text}."), models = c(m1 = "model-1", m2 = "model-2"),
                       reps = 2, blocks = 2, order = "fixed")
    p <- as.data.frame(plan)
    failures <- acc_m4a_failure_codes()
    status <- acc_m3a_with_seed(20261214L, {
      u <- stats::setNames(stats::rnorm(length(ids), 0, 1.1), ids)
      eta <- -0.9 + u[p$item_id] + ifelse(p$prompt_id == "p2", 0.3, -0.3) + ifelse(p$model_id == "m2", -0.25, 0.25)
      kind <- stats::runif(nrow(p))
      fail <- stats::runif(nrow(p)) < stats::plogis(eta)
      code <- sample(failures, nrow(p), replace = TRUE, prob = c(1, 1, 1, 3, 1, 1, 3))
      ifelse(kind < 0.04, "not_run", ifelse(kind < 0.08, "backend_error", ifelse(kind < 0.11, "timeout",
             ifelse(fail, code, "ok"))))
    })
    status[p$item_id == "i24" & p$model_id == "m2" & p$prompt_id == "p2"] <- "backend_error"
    keep <- status != "not_run"
    seconds <- ifelse(p$block == 1L, (p$position - 1L) * 23, (p$position - 1L) * 31)
    stamp <- ifelse(p$block == 1L, acc_m4a_stamps("2026-10-28 08:58:00", seconds, "+0100", 1),
                    acc_m4a_stamps("2026-10-29 23:40:00", seconds, "+0000", 0))
    df <- data.frame(run_id = paste0("d-", p$block, "-", p$position)[keep], timestamp = stamp[keep],
                     p[keep, c("block", "position", "item_id", "prompt_id", "model_id", "rep")],
                     acc_m4a_realise(status[keep]), stringsAsFactors = FALSE)
    rownames(df) <- NULL
    runs <- as_msa_runs(df, design = plan)
    acc_m4a_check_construction(runs, status[keep], what = "the study for K-M4a-3")
    ref <- acc_m4a_classify(runs, acc_m4a_classes())
    content <- ref$status %in% acc_m4a_content_codes()
    if (sum(content & ref$status != "ok") < 60 || sum(ref$status == "ok") < 60 || sum(ref$status == "refusal") < 4) {
      stop("acceptance: the study for K-M4a-3 has too few events, ok calls or refusals", call. = FALSE)
    }
    runs
  })
}

# The study with six more calls outside the plan (test parameters): model m0
# with prompt p1, items i01 to i03, replicate 1, both blocks, only backend
# errors and timeouts, so that a group of the full call has no content status.
acc_m4a_study_plus <- function() {
  acc_m4a_memo("study_plus", {
    d <- acc_m4a_study()
    status <- rep(c("backend_error", "timeout"), 3L)
    extra <- data.frame(run_id = paste0("x-", 1:6), block = rep(1:2, each = 3L), position = NA_integer_,
                        item_id = c("i01", "i02", "i03", "i01", "i02", "i03"), prompt_id = "p1", model_id = "m0", rep = 1L,
                        acc_m4a_realise(status), stringsAsFactors = FALSE)
    extra$timestamp <- c(acc_m4a_stamps("2026-10-28 10:30:00", c(0, 900, 1800), "+0100", 0),
                         acc_m4a_stamps("2026-10-30 00:10:00", c(0, 60, 3500), "+0000", 0))
    base <- as.data.frame(d, stringsAsFactors = FALSE)
    attr(base, "design") <- NULL
    df <- rbind(base, extra[names(base)])
    rownames(df) <- NULL
    runs <- as_msa_runs(df, design = attr(d, "design"))
    st <- acc_m4a_row_status(runs, acc_m4a_classify(runs, acc_m4a_classes()))
    if (!identical(utils::tail(st, 6L), status)) stop("acceptance: construction of the study with m0 gives other statuses", call. = FALSE)
    runs
  })
}

# The same call on the rows of runs with a content status, without the
# attribute design (docs/05 §M4a Nr. 4.3).
acc_m4a_reduced <- function(runs, levels = acc_m4a_classes()) {
  keep <- acc_m4a_row_status(runs, acc_m4a_classify(runs, levels)) %in% acc_m4a_content_codes()
  red <- runs[keep, , drop = FALSE]
  rownames(red) <- NULL
  attr(red, "design") <- NULL
  class(red) <- class(runs)
  red
}

# Mini-reference of $backend (Nr. 4.1): per block, hour and code the number of
# calls, the smallest and the largest time stamp as text; without a column
# timestamp the window, first and last are NA (ACC-15).
acc_m4a_backend <- function(runs, ref) {
  d <- as.data.frame(runs, stringsAsFactors = FALSE)
  st <- acc_m4a_row_status(runs, ref)
  rows <- which(st %in% c("backend_error", "timeout"))
  ts <- if ("timestamp" %in% names(d)) as.character(d$timestamp[rows]) else rep(NA_character_, length(rows))
  block <- if ("block" %in% names(d)) as.character(d$block[rows]) else rep("1", length(rows))
  window <- substr(ts, 1L, 13L)
  g <- paste(block, window, st[rows], sep = "\r")
  first <- which(!duplicated(g))
  out <- data.frame(block = block[first], window = window[first], status = st[rows][first], stringsAsFactors = FALSE)
  out$n <- vapply(g[first], function(k) sum(g == k), 0L, USE.NAMES = FALSE)
  ends <- lapply(g[first], function(k) {
    v <- sort(ts[g == k], method = "radix")
    if (!length(v)) c(NA_character_, NA_character_) else c(v[1L], v[length(v)])
  })
  out$first <- vapply(ends, `[`, "", 1L)
  out$last <- vapply(ends, `[`, "", 2L)
  out
}

acc_m4a_backend_cols <- c("block", "window", "status", "n", "first", "last")

# $backend of the product against the reference, rows matched by block,
# window and status. Findings as text.
acc_m4a_backend_findings <- function(got, ref, what) {
  if (!is.data.frame(got)) return(paste(what, "$backend is not a data.frame"))
  absent <- setdiff(acc_m4a_backend_cols, names(got))
  if (length(absent)) return(sprintf("%s: $backend lacks the column(s) %s", what, paste(absent, collapse = ", ")))
  if (nrow(got) != nrow(ref)) return(sprintf("%s: $backend has %d rows, expected %d", what, nrow(got), nrow(ref)))
  gk <- paste(as.character(got$block), as.character(got$window), as.character(got$status), sep = "\r")
  rk <- paste(ref$block, ref$window, ref$status, sep = "\r")
  m <- match(rk, gk)
  p <- character()
  for (i in seq_len(nrow(ref))) {
    lab <- sprintf("%s: block %s, window %s, %s", what, ref$block[i], ref$window[i], ref$status[i])
    if (is.na(m[i])) {
      p <- c(p, paste(lab, "has no row"))
      next
    }
    if (!isTRUE(as.numeric(got$n[m[i]]) == ref$n[i])) p <- c(p, sprintf("%s: n is %s, expected %d", lab, format(got$n[m[i]]), ref$n[i]))
    for (col in c("first", "last")) {
      if (!acc_m4a_same(got[[col]][m[i]], ref[[col]][i])) {
        p <- c(p, sprintf("%s: %s is %s, expected %s", lab, col, format(got[[col]][m[i]]), ref[[col]][i]))
      }
    }
  }
  p
}

# K-M4a-3: items, items_nonevaluable, prop_items and upper of the full call
# equal those of the reduced call per row; a row of the full call without a
# row in the reduced call has items 0, items_nonevaluable 0, prop_items NA and
# upper NA (ACC-14). Findings as text.
acc_m4a_reduced_findings <- function(full, red, by, what) {
  cols <- c("items", "items_nonevaluable", "prop_items", "upper")
  if (!is.data.frame(full) || !is.data.frame(red) || length(setdiff(cols, c(names(full), names(red))))) {
    return(paste(what, "$summary is missing or lacks columns"))
  }
  key <- function(s) {
    if (!length(by)) return(rep("all", nrow(s)))
    do.call(paste, c(lapply(by, function(b) as.character(s[[acc_m4a_summary_col(s, b)]])), sep = "\r"))
  }
  fk <- key(full)
  rk <- key(red)
  p <- character()
  for (i in seq_len(nrow(full))) {
    j <- match(fk[i], rk)
    want <- if (is.na(j)) list(items = 0, items_nonevaluable = 0, prop_items = NA_real_, upper = NA_real_) else
      lapply(red[j, cols], as.numeric)
    for (col in cols) {
      if (!identical(as.numeric(full[[col]][i]), as.numeric(want[[col]]))) {
        p <- c(p, sprintf("%s, group %s: %s is %s, without the calls %s", what, gsub("\r", "|", fk[i]), col,
                          format(full[[col]][i], digits = 17), format(want[[col]], digits = 17)))
      }
    }
  }
  if (length(setdiff(rk, fk))) p <- c(p, sprintf("%s: the call without these calls has groups the full call lacks", what))
  p
}

# $decomposition of two calls: every field equal under identical() except the
# fit, which both have or both lack; with fits, msa_grr() on both identical
# (ACC-14). Findings as text.
acc_m4a_decomposition_findings <- function(a, b, what) {
  if (!is.list(a) || !is.list(b)) return(paste(what, "$decomposition is not a list"))
  p <- character()
  fields <- union(setdiff(names(a), "fit"), setdiff(names(b), "fit"))
  for (f in fields) if (!identical(a[[f]], b[[f]])) p <- c(p, sprintf("%s: field %s differs (%s vs %s)", what, f, format(a[[f]]), format(b[[f]])))
  if (is.null(a$fit) != is.null(b$fit)) return(c(p, sprintf("%s: only one of the two calls has a fit", what)))
  if (!is.null(a$fit) && !identical(msa_grr(a$fit), msa_grr(b$fit))) p <- c(p, sprintf("%s: msa_grr() on the two fits differs", what))
  p
}

# K-M4a-5: constructed set (ANK-98) ---------------------------------------------------------------

acc_m4a_ank98 <- function() acc_anchor("ANK-98")$value

# Runs of the constructed set: one call per answer, items v01 to v12 of prompt
# p1 and model m1 (test parameters), run_id, response and value of the anchor.
acc_m4a_ank98_runs <- function() {
  a <- acc_m4a_ank98()
  rows <- a$rows
  chr <- function(field) vapply(rows, function(r) if (is.null(r[[field]])) NA_character_ else as.character(r[[field]]), "")
  as_msa_runs(data.frame(run_id = chr("run_id"), block = 1L, item_id = sprintf("v%02d", seq_along(rows)),
                         prompt_id = "p1", model_id = "m1", rep = 1L, response = chr("response"), value = chr("value"),
                         stringsAsFactors = FALSE))
}

acc_m4a_ank98_patterns <- function() {
  pt <- acc_m4a_ank98()$patterns
  data.frame(pattern_id = vapply(pt, `[[`, "", "pattern_id"), regex = vapply(pt, `[[`, "", "regex"), stringsAsFactors = FALSE)
}

acc_m4a_ank98_labels <- function() {
  rows <- acc_m4a_ank98()$rows
  data.frame(run_id = vapply(rows, `[[`, "", "run_id"), refusal = vapply(rows, `[[`, TRUE, "label"),
             prob = vapply(rows, function(r) as.numeric(r$prob_value), 0), stringsAsFactors = FALSE)
}

# Status of every answer of the constructed set after the anchor.
acc_m4a_ank98_status <- function() vapply(acc_m4a_ank98()$rows, function(r) as.character(r$status), "")

# The four values of the anchor from its fractions.
acc_m4a_ank98_want <- function() {
  a <- acc_m4a_ank98()
  frac <- function(x) as.numeric(x$numerator) / as.numeric(x$denominator)
  list(precision = frac(a$weighted$precision), recall = frac(a$weighted$recall),
       precision_unweighted = frac(a$unweighted$precision), recall_unweighted = frac(a$unweighted$recall))
}

# Mini-reference of Nr. 7.3: weighted (w = 1/prob) and unweighted precision and
# recall of status "refusal" against the labels; a zero denominator gives NA.
acc_m4a_validation <- function(status, refusal, prob) {
  calc <- function(w) {
    det <- status %in% "refusal"
    c(precision = if (sum(w[det]) > 0) sum(w[det & refusal]) / sum(w[det]) else NA_real_,
      recall = if (sum(w[refusal]) > 0) sum(w[det & refusal]) / sum(w[refusal]) else NA_real_)
  }
  wt <- calc(1 / prob)
  un <- calc(rep(1, length(prob)))
  list(precision = unname(wt["precision"]), recall = unname(wt["recall"]),
       precision_unweighted = unname(un["precision"]), recall_unweighted = unname(un["recall"]))
}

# $refusal_validation against expected values within ANK-TOL.arithmetic.
acc_m4a_validation_findings <- function(got, want, n, what) {
  if (!is.list(got)) return(paste(what, "$refusal_validation is not a list"))
  p <- character()
  if (!identical(as.character(got$status), "validated")) p <- c(p, sprintf("%s: status is %s, expected \"validated\"", what, format(got$status)))
  if (!isTRUE(as.numeric(got$n_labelled) == n)) p <- c(p, sprintf("%s: n_labelled is %s, expected %d", what, format(got$n_labelled), n))
  for (f in names(want)) {
    g <- got[[f]]
    if (is.null(g) || length(g) != 1L) {
      p <- c(p, sprintf("%s: %s is missing", what, f))
    } else if (is.na(want[[f]])) {
      if (!is.na(g)) p <- c(p, sprintf("%s: %s is %s, expected NA", what, f, format(g)))
    } else if (!isTRUE(abs(as.numeric(g) - want[[f]]) <= acc_m4a_arith())) {
      p <- c(p, sprintf("%s: %s is %s, expected %s", what, f, format(g, digits = 17), format(want[[f]], digits = 17)))
    }
  }
  p
}

# K-M4a-4: AP1 runs (ANK-97) ------------------------------------------------------------------------

acc_m4a_ank97 <- function() acc_anchor("ANK-97")$value

# SHA-256 of an AP1 file of ANK-97 (NA without the file), once per test run.
acc_m4a_ap1_sha <- function(run) {
  acc_m4a_memo(paste0("ap1_sha_", run$run), {
    path <- file.path(acc_repo_root(), run$file)
    if (file.exists(path)) acc_sha256(path) else NA_character_
  })
}

# Table runs of an AP1 file of ANK-97, read only; fails without the file or
# with another SHA-256 (docs/05 §M4a Nr. 7.1, ADR-069 Nr. 9).
acc_m4a_ap1_table <- function(run) {
  acc_m4a_memo(paste0("ap1_", run$run), {
    path <- file.path(acc_repo_root(), run$file)
    if (!file.exists(path)) stop("acceptance: protected file missing: ", run$file, call. = FALSE)
    if (!identical(acc_m4a_ap1_sha(run), run$sha256)) stop("acceptance: ", run$file, " does not carry the SHA-256 of ANK-97", call. = FALSE)
    con <- DBI::dbConnect(RSQLite::SQLite(), path, flags = RSQLite::SQLITE_RO)
    on.exit(DBI::dbDisconnect(con), add = TRUE)
    tab <- DBI::dbReadTable(con, run$table)
    if (nrow(tab) != run$rows) stop("acceptance: ", run$file, " has not the rows of ANK-97", call. = FALSE)
    tab
  })
}

# Records of the anchor as a data.frame.
acc_m4a_records <- function(records) {
  do.call(rbind, lapply(records, function(r) as.data.frame(r, stringsAsFactors = FALSE)))
}

# $summary against records of ANK-97: the same groups of `by` (values as text,
# row order free) and in every group the `fields` exactly. Findings as text.
acc_m4a_anchor_rows_findings <- function(got, want, by, fields, what) {
  if (!is.data.frame(got)) return(paste(what, "$summary is not a data.frame"))
  bycols <- vapply(by, function(b) acc_m4a_summary_col(got, b), "")
  absent <- c(by[is.na(bycols)], setdiff(fields, names(got)))
  if (length(absent)) return(sprintf("%s: $summary lacks the column(s) %s", what, paste(absent, collapse = ", ")))
  gk <- do.call(paste, c(lapply(bycols, function(b) as.character(got[[b]])), sep = "|"))
  wk <- do.call(paste, c(lapply(by, function(b) as.character(want[[acc_m4a_by_cols[[b]]]])), sep = "|"))
  p <- character()
  if (nrow(got) != nrow(want)) p <- c(p, sprintf("%s: $summary has %d rows, ANK-97 %d groups", what, nrow(got), nrow(want)))
  if (anyDuplicated(gk)) p <- c(p, sprintf("%s: groups stand more than once in $summary", what))
  extra <- setdiff(gk, wk)
  if (length(extra)) p <- c(p, sprintf("%s: groups of $summary missing in ANK-97: %s", what, paste(utils::head(extra, 4L), collapse = ", ")))
  m <- match(wk, gk)
  for (i in seq_along(wk)) {
    if (is.na(m[i])) {
      p <- c(p, sprintf("%s: group %s of ANK-97 is missing in $summary", what, wk[i]))
      next
    }
    for (f in fields) {
      if (!isTRUE(as.numeric(got[[f]][m[i]]) == as.numeric(want[[f]][i]))) {
        p <- c(p, sprintf("%s, group %s: %s is %s, ANK-97 %s", what, wk[i], f, format(got[[f]][m[i]]), want[[f]][i]))
      }
    }
  }
  p
}

# K-M4a-6: report --------------------------------------------------------------------------------

# Runs of the report (test parameters): the study of K-M4a-3 and 1100 calls of a
# model m3 with prompt p1 outside the plan (275 items x 2 replicates x 2
# blocks; every 110th call a parse error), so that one count has four digits.
acc_m4a_report_runs <- function() {
  acc_m4a_memo("report_runs", {
    d <- acc_m4a_study()
    g <- expand.grid(rep = 1:2, item_id = sprintf("i%03d", 1:275), block = 1:2, stringsAsFactors = FALSE)
    status <- ifelse(seq_len(nrow(g)) %% 110L == 0L, "parse_error", "ok")
    extra <- data.frame(run_id = paste0("e-", seq_len(nrow(g))),
                        timestamp = acc_m4a_stamps("2026-10-30 12:00:00", seq_len(nrow(g)) * 7, "+0100", 0),
                        block = g$block, position = NA_integer_, item_id = g$item_id, prompt_id = "p1", model_id = "m3",
                        rep = g$rep, acc_m4a_realise(status), stringsAsFactors = FALSE)
    df <- rbind(as.data.frame(d, stringsAsFactors = FALSE)[names(extra)], extra)
    rownames(df) <- NULL
    as_msa_runs(df, design = attr(d, "design"))
  })
}

# Labels of the report (test parameters): four refusals, four ok calls and two
# parse errors of the study with their judgements and selection probabilities.
acc_m4a_report_labels <- function() {
  runs <- acc_m4a_report_runs()
  st <- acc_m4a_row_status(runs, acc_m4a_classify(runs, acc_m4a_classes()))
  pick <- c(which(st == "refusal")[1:4], which(st == "ok")[1:4], which(st == "parse_error")[1:2])
  data.frame(run_id = runs$run_id[pick], refusal = c(TRUE, TRUE, FALSE, TRUE, FALSE, FALSE, TRUE, FALSE, TRUE, FALSE),
             prob = c(1, 0.5, 0.25, 1, 0.25, 1, 0.5, 0.25, 1, 0.5), stringsAsFactors = FALSE)
}

# Small runs (test parameters): 4 items x 2 replicates x 2 blocks, one prompt,
# one model, five content failures: too few events for the decomposition.
acc_m4a_small_runs <- function() {
  acc_m4a_memo("small_runs", {
    g <- expand.grid(rep = 1:2, item_id = sprintf("t%d", 1:4), block = 1:2, stringsAsFactors = FALSE)
    status <- c("ok", "parse_error", "ok", "ok", "refusal", "ok", "ok", "ok", "ok", "ok", "empty", "ok", "ok", "ok",
                "ambiguous", "truncated")
    runs <- as_msa_runs(data.frame(run_id = paste0("t-", seq_len(nrow(g))), block = g$block, item_id = g$item_id,
                                   prompt_id = "p1", model_id = "m1", rep = g$rep, acc_m4a_realise(status),
                                   stringsAsFactors = FALSE))
    acc_m4a_check_construction(runs, status, what = "the small runs")
  })
}

# Results of msa_failures() shown in the reports, cached (or the error).
acc_m4a_report_f <- function(which) {
  acc_m4a_memo(paste0("report_f_", which), {
    res <- if (which == "f1") {
      acc_m4a_run(acc_m4a_report_runs(), by = c("model", "prompt"), conf_level = 0.9, levels = acc_m4a_classes(),
                  labels = acc_m4a_report_labels())
    } else {
      acc_m4a_run(acc_m4a_small_runs(), by = "block", decompose = TRUE, levels = acc_m4a_classes())
    }
    res$value
  })
}

# msa_report() as HTML for the grr object of K-M3d-4 with `sections`:
# "one" = list(f1), "two" = list(f2, f1); parsed with xml2, or the error.
acc_m4a_report <- function(key) {
  acc_m4a_memo(paste0("report_", key), {
    f1 <- acc_m4a_report_f("f1")
    f2 <- acc_m4a_report_f("f2")
    bad <- Filter(acc_m4a_is_error, list(f1, f2))
    if (length(bad)) {
      bad[[1L]]
    } else {
      out <- tempfile("acc-m4a-report-", fileext = ".html")
      on.exit(unlink(out), add = TRUE)
      sections <- if (key == "one") list(f1) else list(f2, f1)
      res <- acc_m3a_conditions(msa_report(acc_m3d_numeric_study()$grr, output_file = out, quiet = TRUE,
                                           sections = sections))
      if (acc_m4a_is_error(res$value)) res$value else xml2::read_html(out, encoding = "UTF-8")
    }
  })
}

acc_m4a_h2 <- function(doc) acc_m4q_norm(xml2::xml_text(xml2::xml_find_all(doc, "//h2")))

# Header text without case and without characters other than letters and
# digits (ACC-18).
acc_m4a_head <- function(x) gsub("[^a-z0-9]", "", tolower(x))

# Index of the column of a table for a field (ACC-18): the field name; for a
# code also with the prefix n_; for upper also with words after it; for an
# entry of by also the column name of runs. NA if not exactly one column.
acc_m4a_col <- function(header, field) {
  h <- acc_m4a_head(header)
  f <- acc_m4a_head(field)
  hit <- if (field == "upper") which(startsWith(h, "upper")) else if (field == "planned") which(startsWith(h, "planned")) else
    if (field %in% acc_m4a_codes()) which(h %in% c(f, paste0("n", f))) else
    if (field %in% names(acc_m4a_by_cols)) which(h %in% c(f, acc_m4a_head(acc_m4a_by_cols[[field]]))) else which(h == f)
  if (length(hit) == 1L) hit else NA_integer_
}

acc_m4a_int <- function(x) ifelse(is.na(x), "NA", formatC(as.numeric(x), format = "d", big.mark = ""))
acc_m4a_pct <- function(x) ifelse(is.na(x), "NA", formatC(100 * as.numeric(x), digits = 1, format = "f"))

# A cell holding a percentage: the formatted number, optionally followed by %.
acc_m4a_pct_cell <- function(cell, x) {
  want <- acc_m4a_pct(x)
  cell == want || (want != "NA" && cell %in% paste0(want, c("%", " %")))
}

# Numbers in a text that do not stand inside a word (ACC-18).
acc_m4a_numbers <- function(text) {
  regmatches(text, gregexpr("(?<![[:alnum:]_.])[0-9]+(?:\\.[0-9]+)?(?![[:alnum:]_])", text, perl = TRUE))[[1L]]
}

# Every number f may print in the formats of Nr. 6.4, with the level of the
# bound as percent (with and without decimal) or as proportion (ACC-18).
acc_m4a_allowed_numbers <- function(f, conf) {
  s <- f$summary
  ints <- unlist(lapply(c("planned", paste0("n_", acc_m4a_codes()), "items", "items_nonevaluable"), function(c) s[[c]]))
  ints <- c(ints, f$backend$n, f$refusal_validation$n_labelled, f$decomposition$n_events, f$decomposition$n_nonevents,
            f$decomposition$min_events)
  if ("block" %in% names(s)) ints <- c(ints, as.numeric(as.character(s$block)))
  if (NROW(f$backend)) ints <- c(ints, as.numeric(as.character(f$backend$block)))
  pcts <- c(s$prop_items, s$upper, f$refusal_validation$precision, f$refusal_validation$recall,
            f$refusal_validation$precision_unweighted, f$refusal_validation$recall_unweighted)
  unique(c(acc_m4a_int(ints[!is.na(ints)]), acc_m4a_pct(pcts[!is.na(pcts)]), formatC(100 * conf, format = "d"),
           formatC(100 * conf, digits = 1, format = "f"), format(conf), formatC(conf, digits = 2, format = "f")))
}

# Position of a node in document order.
acc_m4a_pos <- function(doc, node) match(xml2::xml_path(node), xml2::xml_path(xml2::xml_find_all(doc, "//*")))

# docs/05 §M4a Nr. 6.4 for the section nodes of one result f at level conf:
# tables of calls, items and (with rows) $backend, the sentence on refusal
# detection, the sentence on the decomposition, in this order; every number
# in the formats of Nr. 6.4 (ACC-18). Findings as text.
acc_m4a_section_findings <- function(doc, nodes, f, conf, what) {
  p <- character()
  s <- f$summary
  by <- intersect(names(acc_m4a_by_cols), names(acc_m4a_by_cols)[vapply(names(acc_m4a_by_cols), function(b) !is.na(acc_m4a_summary_col(s, b)), TRUE)])
  tables <- acc_m4q_find(nodes, "table")
  heads <- lapply(tables, function(t) acc_m4q_html_table(t)$header)
  which_table <- function(field) which(vapply(heads, function(h) !is.na(acc_m4a_col(h, field)), TRUE))
  t_calls <- which_table("planned")
  t_items <- which_table("items_nonevaluable")
  t_back <- which_table("window")
  n_back <- NROW(f$backend)
  if (length(t_calls) != 1L) return(sprintf("%s: not exactly one table with a column planned", what))
  if (length(t_items) != 1L) return(sprintf("%s: not exactly one table with a column items_nonevaluable", what))
  if (length(t_back) != (n_back > 0L)) return(sprintf("%s: %d tables of $backend, $backend has %d rows", what, length(t_back), n_back))
  if (length(tables) != 2L + (n_back > 0L)) p <- c(p, sprintf("%s: %d tables, expected %d", what, length(tables), 2L + (n_back > 0L)))
  # Table of calls: planned and one column per code that occurs.
  tc <- acc_m4q_html_table(tables[[t_calls]])
  occurring <- acc_m4a_codes()[vapply(acc_m4a_codes(), function(code) sum(s[[paste0("n_", code)]]) > 0, TRUE)]
  shown <- acc_m4a_codes()[vapply(acc_m4a_codes(), function(code) !is.na(acc_m4a_col(tc$header, code)), TRUE)]
  if (!identical(sort(shown), sort(occurring))) {
    p <- c(p, sprintf("%s: code columns [%s], codes in the result [%s]", what, paste(shown, collapse = ", "), paste(occurring, collapse = ", ")))
  }
  check_rows <- function(tab, fields, kind) {
    q <- character()
    if (length(tab$rows) != nrow(s)) return(sprintf("%s: table of %s has %d rows, $summary %d", what, kind, length(tab$rows), nrow(s)))
    cols <- vapply(c(by, fields), function(fl) acc_m4a_col(tab$header, fl), 0L)
    if (anyNA(cols)) return(sprintf("%s: table of %s lacks the column(s) %s", what, kind, paste(c(by, fields)[is.na(cols)], collapse = ", ")))
    for (r in seq_len(nrow(s))) {
      cells <- tab$rows[[r]]
      for (b in by) {
        if (!identical(cells[cols[[b]]], as.character(s[[acc_m4a_summary_col(s, b)]][r]))) {
          q <- c(q, sprintf("%s: table of %s, row %d: %s is %s, $summary %s", what, kind, r, b, cells[cols[[b]]], s[[acc_m4a_summary_col(s, b)]][r]))
        }
      }
      for (fl in fields) {
        cell <- cells[cols[[fl]]]
        v <- s[[if (fl %in% acc_m4a_codes()) paste0("n_", fl) else fl]][r]
        good <- if (fl %in% c("prop_items", "upper")) acc_m4a_pct_cell(cell, v) else identical(cell, acc_m4a_int(v))
        if (!good) q <- c(q, sprintf("%s: table of %s, row %d: %s printed %s for %s", what, kind, r, fl, encodeString(cell, quote = "\""), format(v, digits = 17)))
      }
    }
    q
  }
  p <- c(p, check_rows(tc, c("planned", occurring), "calls"))
  ti <- acc_m4q_html_table(tables[[t_items]])
  p <- c(p, check_rows(ti, c("items", "items_nonevaluable", "prop_items", "upper"), "items"))
  cap <- acc_m4q_caption(tables[[t_items]])
  cap_numbers <- if (is.na(cap)) character() else acc_m4a_numbers(cap)
  level_forms <- c(formatC(100 * conf, format = "d"), formatC(100 * conf, digits = 1, format = "f"), format(conf),
                   formatC(conf, digits = 2, format = "f"))
  if (!any(cap_numbers %in% level_forms)) p <- c(p, sprintf("%s: the caption of the items table does not give the level %s: %s", what, conf, cap))
  if (n_back) {
    tb <- acc_m4q_html_table(tables[[t_back]])
    cols <- vapply(acc_m4a_backend_cols, function(fl) acc_m4a_col(tb$header, fl), 0L)
    if (anyNA(cols)) {
      p <- c(p, sprintf("%s: table of $backend lacks the column(s) %s", what, paste(acc_m4a_backend_cols[is.na(cols)], collapse = ", ")))
    } else if (length(tb$rows) != n_back) {
      p <- c(p, sprintf("%s: table of $backend has %d rows, $backend %d", what, length(tb$rows), n_back))
    } else {
      b <- f$backend
      want <- vapply(seq_len(n_back), function(r) paste(as.character(b$block[r]), ifelse(is.na(b$window[r]), "NA", as.character(b$window[r])),
                                                        as.character(b$status[r]), acc_m4a_int(b$n[r]),
                                                        ifelse(is.na(b$first[r]), "NA", as.character(b$first[r])),
                                                        ifelse(is.na(b$last[r]), "NA", as.character(b$last[r])), sep = "\r"), "")
      have <- vapply(tb$rows, function(cells) paste(cells[cols], collapse = "\r"), "")
      if (!identical(sort(have, method = "radix"), sort(want, method = "radix"))) {
        p <- c(p, sprintf("%s: rows of the $backend table differ from $backend", what))
      }
    }
  }
  # Sentences on refusal detection and decomposition, after the tables.
  paras <- c(acc_m4q_find(nodes, "p[not(ancestor::table)]"), acc_m4q_find(nodes, "li[not(ancestor::table)]"))
  paras <- paras[order(vapply(paras, function(x) acc_m4a_pos(doc, x), 0L))]
  texts <- vapply(paras, function(x) acc_m4q_norm(xml2::xml_text(x)), "")
  rv <- f$refusal_validation
  if (identical(as.character(rv$status), "not validated")) {
    ri <- which(grepl("not validated", texts, fixed = TRUE))
    key_ref <- "not validated"
  } else {
    ri <- which(grepl("precision", texts, ignore.case = TRUE))
    key_ref <- "recision"
    if (length(ri)) {
      nums <- acc_m4a_numbers(texts[ri[1L]])
      for (v in c(acc_m4a_pct(rv$precision), acc_m4a_pct(rv$recall), acc_m4a_int(rv$n_labelled))) {
        if (!v %in% nums) p <- c(p, sprintf("%s: the sentence on refusal detection does not give %s: %s", what, v, texts[ri[1L]]))
      }
    }
  }
  if (!length(ri)) return(c(p, sprintf("%s: no sentence on refusal detection", what)))
  dstat <- as.character(f$decomposition$status)
  di <- which(seq_along(texts) >= ri[1L] & grepl(dstat, texts, fixed = TRUE))
  if (!length(di)) return(c(p, sprintf("%s: no sentence with the decomposition status \"%s\" after the refusal sentence", what, dstat)))
  if (di[1L] == ri[1L] && regexpr(dstat, texts[ri[1L]], fixed = TRUE) < regexpr(key_ref, texts[ri[1L]], fixed = TRUE)) {
    p <- c(p, sprintf("%s: the decomposition status stands before the refusal sentence", what))
  }
  pos <- c(acc_m4a_pos(doc, tables[[t_calls]]), acc_m4a_pos(doc, tables[[t_items]]),
           if (n_back) acc_m4a_pos(doc, tables[[t_back]]), acc_m4a_pos(doc, paras[[ri[1L]]]))
  if (is.unsorted(pos, strictly = TRUE)) p <- c(p, sprintf("%s: tables and sentences are not in the order of Nr. 6.4", what))
  # Every number outside the table bodies.
  free <- unlist(lapply(nodes, function(n) {
    xml2::xml_text(xml2::xml_find_all(n, "descendant-or-self::text()[not(ancestor::table) or ancestor::caption]"))
  }))
  nums <- acc_m4a_numbers(paste(free, collapse = " "))
  stray <- setdiff(nums, acc_m4a_allowed_numbers(f, conf))
  if (length(stray)) p <- c(p, sprintf("%s: printed numbers that are no value of the result: %s", what, paste(stray, collapse = ", ")))
  p
}

# K-M4a-7: decomposition ----------------------------------------------------------------------------

# Mini-reference of Nr. 5.2 on reference calls: events (content failures) and
# ok calls, parameters (intercept and one variance per factor item, prompt,
# model with at least two levels among the calls with a content status), rule
# (a) before (b).
acc_m4a_rule <- function(ref) {
  content <- ref[ref$status %in% acc_m4a_content_codes(), , drop = FALSE]
  y <- content$status != "ok"
  factors <- c("item_id", "prompt_id", "model_id")
  nlev <- vapply(factors, function(f) length(unique(content[[f]])), 0L)
  params <- 1L + sum(nlev >= 2L)
  need <- acc_m4a_min_events() * params
  pure <- vapply(factors, function(f) all(tapply(y, content[[f]], function(v) all(v) || !any(v))), TRUE)
  reason <- if (sum(y) < need || sum(!y) < need) "too_few_events" else if (any(pure)) "separation" else NA_character_
  list(status = if (is.na(reason)) "estimated" else "not estimated", reason = reason, n_events = sum(y),
       n_nonevents = sum(!y), params = params)
}

# Runs of content calls in key order (test parameters): items x prompts x
# models x replicates in block 1; `fail` marks the content failures (parse
# errors), the other calls are ok.
acc_m4a_content_runs <- function(n_items, prompts, models, reps, fail) {
  g <- expand.grid(rep = seq_len(reps), model_id = models, prompt_id = prompts, item_id = sprintf("r%02d", seq_len(n_items)),
                   stringsAsFactors = FALSE)
  if (length(fail) != nrow(g)) stop("acceptance: `fail` does not fit the runs", call. = FALSE)
  as_msa_runs(data.frame(run_id = paste0("r-", seq_len(nrow(g))), block = 1L, item_id = g$item_id, prompt_id = g$prompt_id,
                         model_id = g$model_id, rep = g$rep, acc_m4a_realise(ifelse(fail, "parse_error", "ok")),
                         stringsAsFactors = FALSE))
}

# Cases of Nr. 5.2 (test parameters). "b40": 10 items x 2 prompts x 2 models x
# 2 replicates, 40 failures and 40 ok calls, item r01 only ok, r02 only
# failures, every other item 4 of 8 (both counts exactly at 10 x 4); "b39e" and
# "b39n" one failure fewer or one ok call fewer. "p3": one model, so three
# parameters, 30 of 60 failures; "p3_29" one failure fewer. "sep_model": model
# m1 only failures, m2 only ok; "sep_item": items r01 to r05 only failures,
# r06 to r10 only ok; "both": too few events and separation by model.
acc_m4a_rule_case <- function(name) {
  acc_m4a_memo(paste0("rule_", name), {
    b40 <- function() {
      f <- logical(80)
      f[9:16] <- TRUE
      for (k in 3:10) f[(k - 1L) * 8L + ((k + 0:3) %% 8L) + 1L] <- TRUE
      f
    }
    p3 <- function() {
      f <- logical(60)
      for (k in 1:10) f[(k - 1L) * 6L + ((k + 0:2) %% 6L) + 1L] <- TRUE
      f
    }
    switch(name,
      b40 = acc_m4a_content_runs(10, c("p1", "p2"), c("m1", "m2"), 2, b40()),
      b39e = { f <- b40(); f[which(f)[20]] <- FALSE; acc_m4a_content_runs(10, c("p1", "p2"), c("m1", "m2"), 2, f) },
      b39n = { f <- b40(); f[which(!f)[20]] <- TRUE; acc_m4a_content_runs(10, c("p1", "p2"), c("m1", "m2"), 2, f) },
      p3 = acc_m4a_content_runs(10, c("p1", "p2"), "m1", 3, p3()),
      p3_29 = { f <- p3(); f[which(f)[15]] <- FALSE; acc_m4a_content_runs(10, c("p1", "p2"), "m1", 3, f) },
      sep_model = acc_m4a_content_runs(10, c("p1", "p2"), c("m1", "m2"), 3, rep(c(TRUE, TRUE, TRUE, FALSE, FALSE, FALSE), 20)),
      sep_item = acc_m4a_content_runs(10, c("p1", "p2"), c("m1", "m2"), 3, rep(c(TRUE, FALSE), each = 60)),
      both = acc_m4a_content_runs(10, "p1", c("m1", "m2"), 1, rep(c(TRUE, FALSE), 10)),
      stop("acceptance: unknown case ", name, call. = FALSE))
  })
}

# The direct call of Nr. 5.3: msa_fit() on the rows of runs with a content
# status, in the order of runs, value replaced by ok or non_evaluable (ACC-19).
acc_m4a_direct_fit <- function(runs, levels = acc_m4a_classes()) {
  st <- acc_m4a_row_status(runs, acc_m4a_classify(runs, levels))
  d <- as.data.frame(runs, stringsAsFactors = FALSE)
  keep <- st %in% acc_m4a_content_codes()
  d <- d[keep, , drop = FALSE]
  d$value <- ifelse(st[keep] == "ok", "ok", "non_evaluable")
  rownames(d) <- NULL
  attr(d, "design") <- NULL
  acc_m3a_conditions(msa_fit(d, type = "binary", levels = c("ok", "non_evaluable")))
}
