# Helpers for the M4p acceptance tests (docs/05-ausbau-stufe1-2.md, K-M4p-1 to
# K-M4p-7); a setup file for the reason given in setup-acceptance.R.
#
# The comparison state is the tag v0.2.0 (docs/05, line 6: "wie v0.2.0" means the
# same return value under identical()). ANK-35 names the tag, its commit and the
# five files under R/ that M4p changes and the tests compare with v0.2.0 (the
# sixth, R/report.R, is not compared: K-M4p-7 has no v0.2.0 reference), each
# with SHA-256, size and blob id; acc_m4p_v020() reads them with git cat-file
# into temporary files (never into the working tree), checks them against
# ANK-35 and sources them into one
# environment whose parent is the namespace under test. M4p changes no other file
# under R/ (docs/05 §M4p, Dateien), so the helpers from other files are those of
# v0.2.0 as well.
# Reference values come from reference/anchors/: ANK-95 (case list of
# parse_number()), ANK-69 (classes, aliases, the json template and its example),
# ANK-TOL.parser_cases (number and seed of the random inputs of K-M4p-1, K-M4p-2
# and K-M4p-4), ANK-TOL.engine_boot, ANK-02 (API snapshot). The mini-references
# are written independently of R/: acc_m4p_na() follows docs/05 §M4p Nr. 1.1 to
# 1.5 character by character, acc_m4p_render() and acc_m4p_unknown() follow
# Nr. 3.1 and K-M4p-4. Generators, seeds, designs and fixed inputs below are test
# parameters, not reference values.
# Interpretations of points on which the spec is silent are listed in
# orchestrator/handoff/M4p/CRITERIA.json under "open" (ACC-n).

acc_m4p <- new.env(parent = emptyenv())   # cache for one test run

# Comparison state v0.2.0 (ANK-35) ---------------------------------------------------

acc_m4p_v020_files <- c("R/parse.R", "R/utils.R", "R/design.R", "R/grr.R", "R/spc.R")

acc_m4p_v020 <- function() {
  if (!is.null(acc_m4p$v020)) return(acc_m4p$v020)
  value <- acc_anchor("ANK-35")$value
  env <- new.env(parent = asNamespace(acc_pkg))
  for (path in acc_m4p_v020_files) {
    entry <- value$files[[path]]
    if (is.null(entry)) stop("acceptance: ANK-35 lists no ", path, call. = FALSE)
    file <- acc_m1c_baseline_text(value$ref, path)
    if (!identical(acc_sha256(file), entry$sha256)) {
      unlink(file)
      stop("acceptance: ", value$ref, ":", path, " does not carry the SHA-256 of ANK-35", call. = FALSE)
    }
    sys.source(file, envir = env, keep.source = FALSE)
    unlink(file)
  }
  acc_m4p$v020 <- env
  env
}

# Conditions and wording ------------------------------------------------------------

acc_m4p_is_error <- function(x) inherits(x, "error")

acc_m4p_contains <- function(text, part) grepl(part, text, fixed = TRUE)

# A warning that announces a change of a default (docs/05 §M4p Nr. 1.6, 2.3, 3.3):
# it names the argument, the coming default (a quoted value, or TRUE), the word
# "default" and a later version (a word for it or a version number; ACC-3).
acc_m4p_announces <- function(msg, argument, value) {
  q <- "[\"'`‘’“”]"
  coming <- if (identical(value, "TRUE")) "\\bTRUE\\b" else paste0(q, value, q)
  acc_m4p_contains(msg, argument) && grepl(coming, msg, perl = TRUE) &&
    grepl("(?i)\\bdefault", msg, perl = TRUE) &&
    grepl("(?i)\\b(version|release|future|later|upcoming|next)\\b|\\b[0-9]+\\.[0-9]+(\\.[0-9]+)?\\b", msg, perl = TRUE)
}

# Compares calls (results of acc_m3a_conditions()) with expected values under
# identical() and with expected numbers of warnings; messages are not expected.
# Reports errors, wrong values, wrong warning counts and messages with examples.
acc_m4p_expect_calls <- function(cases, got, expected, warnings, what, show) {
  err <- vapply(got, function(g) acc_m4p_is_error(g$value), NA)
  value_ok <- mapply(function(g, e) !acc_m4p_is_error(g$value) && identical(g$value, e), got, expected)
  n_warn <- vapply(got, function(g) length(g$warnings), 0L)
  n_msg <- vapply(got, function(g) length(g$messages), 0L)
  ex <- function(idx, f) paste(vapply(utils::head(idx, 5L), f, ""), collapse = "; ")
  show_error <- function(i) sprintf("%s -> %s", show(cases[[i]]), conditionMessage(got[[i]]$value))
  show_value <- function(i) {
    sprintf("%s -> %s, expected %s", show(cases[[i]]), format(got[[i]]$value), format(expected[[i]]))
  }
  show_warn <- function(i) {
    sprintf("%s -> %d warning(s), expected %d", show(cases[[i]]), n_warn[i], as.integer(warnings[i]))
  }
  show_msg <- function(i) sprintf("%s -> %s", show(cases[[i]]), got[[i]]$messages[1])
  wrong <- !value_ok & !err
  expect_identical(sum(err), 0L,
                   label = sprintf("%s: calls raising an error (examples: %s)", what, ex(which(err), show_error)))
  expect_identical(sum(wrong), 0L,
                   label = sprintf("%s: wrong values out of %d (examples: %s)", what, length(cases),
                                   ex(which(wrong), show_value)))
  expect_identical(sum(n_warn != warnings), 0L,
                   label = sprintf("%s: wrong number of warnings out of %d (examples: %s)", what, length(cases),
                                   ex(which(n_warn != warnings), show_warn)))
  expect_identical(sum(n_msg), 0L,
                   label = sprintf("%s: messages (examples: %s)", what, ex(which(n_msg > 0L), show_msg)))
  invisible(!any(err))
}

# K-M4p-1: mini-reference of the stage "na" ------------------------------------------
#
# docs/05 §M4p Nr. 1.1 to 1.5: a number expression is a longest run of digits,
# "." and "," that ends in a digit, with a directly following exponent (e or E,
# optional sign, digits) and a directly preceding sign (-, +, U+2212); the sign
# counts only if no letter, digit or underscore stands before it. An expression
# is free if the character before it is no letter, digit or underscore (the
# start of the text is free). The result is the number if the text holds exactly
# one free expression, it is valid (digits, at most one decimal mark and only
# that of the parser, digits before it optional, optional exponent) and no
# comparison sign (<, >, U+2264, U+2265, each also followed by "=") precedes it
# with only spaces in between; otherwise NA_real_. Letters are Unicode letters
# (\p{L}), spaces are U+0020 (ACC-3). Inputs of length other than one are not
# part of the mini-reference (Nr. 1.10).

acc_m4p_signs <- c("-", "+", "−")
acc_m4p_comparisons <- c("<", ">", "≤", "≥")

acc_m4p_na <- function(text, decimal) {
  if (length(text) != 1L || is.na(text)) return(NA_real_)
  ch <- strsplit(enc2utf8(as.character(text)), "", fixed = TRUE)[[1]]
  n <- length(ch)
  if (!n) return(NA_real_)
  digit <- ch %in% as.character(0:9)
  run <- digit | ch %in% c(".", ",")
  word <- digit | ch == "_" | grepl("^\\p{L}$", ch, perl = TRUE)
  free <- list()
  i <- 1L
  while (i <= n) {
    if (!run[i]) {
      i <- i + 1L
      next
    }
    j <- i
    while (j < n && run[j + 1L]) j <- j + 1L
    last <- i - 1L + max(c(0L, which(digit[i:j])))
    if (last < i) {
      i <- j + 1L
      next
    }
    start <- i
    end <- last
    if (end < n && ch[end + 1L] %in% c("e", "E")) {
      k <- end + 2L
      if (k <= n && ch[k] %in% acc_m4p_signs) k <- k + 1L
      if (k <= n && digit[k]) {
        while (k < n && digit[k + 1L]) k <- k + 1L
        end <- k
      }
    }
    if (start > 1L && ch[start - 1L] %in% acc_m4p_signs && (start == 2L || !word[start - 2L])) start <- start - 1L
    if (start == 1L || !word[start - 1L]) free[[length(free) + 1L]] <- c(start, end)
    i <- end + 1L
  }
  if (length(free) != 1L) return(NA_real_)
  s <- free[[1]][1]
  e <- free[[1]][2]
  p <- s - 1L
  while (p >= 1L && ch[p] == " ") p <- p - 1L
  if (p >= 1L && (ch[p] %in% acc_m4p_comparisons ||
                  (ch[p] == "=" && p >= 2L && ch[p - 1L] %in% acc_m4p_comparisons))) {
    return(NA_real_)
  }
  tok <- ch[s:e]
  sign <- ""
  if (tok[1] %in% acc_m4p_signs) {
    sign <- if (tok[1] == "+") "+" else "-"
    tok <- tok[-1]
  }
  ex <- which(tok %in% c("e", "E"))
  mantissa <- if (length(ex)) tok[seq_len(ex[1] - 1L)] else tok
  exponent <- if (length(ex)) tok[ex[1]:length(tok)] else character()
  other <- if (identical(decimal, ",")) "." else ","
  if (any(mantissa == other) || sum(mantissa == decimal) > 1L) return(NA_real_)
  mantissa[mantissa == decimal] <- "."
  exponent[exponent == "−"] <- "-"
  as.numeric(paste0(sign, paste(mantissa, collapse = ""), paste(exponent, collapse = "")))
}

# K-M4p-1: random inputs (docs/05 §M4p Nr. 1.8) --------------------------------------
#
# Half of the inputs follow the test form of ADR-053 Nr. 2 (acc_m3d_number_case()
# of K-M3d-2, valid and invalid); the other half are one class per case of
# Nr. 1.5, embedded in the prefixes, units and suffixes of that test form. Every
# class input is NA in the stage "na"; the test checks that against the
# mini-reference (ACC-3).

acc_m4p_number_classes <- c("thousands", "comparison", "range", "plus_minus", "several", "power_of_ten", "glued")

acc_m4p_glued_tokens <- c("IC50", "EC50", "pIC50", "CYP3A4", "H2O", "pH7.4", "USD12.50", "B12", "COVID19", "x2",
                          "mg/m3", "CO2", "Vitamin D3", "T4", "HbA1c", "MP3")

acc_m4p_digits <- function(min, max) paste(sample(0:9, sample(min:max, 1L), replace = TRUE), collapse = "")

# A number in the form of the parser: optional sign, integer part (none before a
# leading decimal mark), optional fraction behind the decimal mark of the parser.
acc_m4p_number_text <- function(decimal, sign = TRUE) {
  s <- if (sign) acc_m3d_pick(c("", "", "", "-", "+", "−")) else ""
  lead <- stats::runif(1) < 0.1
  int <- if (lead) "" else if (stats::runif(1) < 0.15) "0" else paste0(sample(1:9, 1L), acc_m4p_digits(0L, 3L))
  frac <- if (lead || stats::runif(1) < 0.6) acc_m4p_digits(1L, 4L) else ""
  paste0(s, int, if (nzchar(frac)) paste0(decimal, frac))
}

acc_m4p_superscript <- function(n) {
  sup <- c("⁰", "¹", "²", "³", "⁴", "⁵", "⁶", "⁷", "⁸", "⁹")
  paste(sup[as.integer(strsplit(as.character(n), "", fixed = TRUE)[[1]]) + 1L], collapse = "")
}

acc_m4p_number_core <- function(class, decimal) {
  other <- if (decimal == ".") "," else "."
  num <- function(sign = TRUE) acc_m4p_number_text(decimal, sign)
  switch(class,
    thousands = {
      sep <- acc_m3d_pick(c(other, other, " "))
      groups <- c(paste0(sample(1:9, 1L), acc_m4p_digits(0L, 2L)), replicate(sample.int(3L, 1L), acc_m4p_digits(3L, 3L)))
      core <- paste(groups, collapse = sep)
      if (sep == other && stats::runif(1) < 0.4) core <- paste0(core, decimal, acc_m4p_digits(1L, 3L))
      paste0(acc_m3d_pick(c("", "", "-", "+")), core)
    },
    comparison = paste0(acc_m3d_pick(c("", "", "p", "p ", "IC50 ", "value ")),
                        acc_m3d_pick(c("<", ">", "≤", "≥", "<=", ">=", "≤=", "≥=")),
                        strrep(" ", sample(0:2, 1L)), num()),
    range = {
      a <- num(FALSE)
      b <- num(FALSE)
      switch(acc_m3d_pick(c("joined", "spaced", "from", "between")),
        joined = paste0(a, acc_m3d_pick(c("-", "–", "—", "−", "~", "..")), b),
        spaced = paste0(a, acc_m3d_pick(c(" - ", " – ", " to ", " bis ", " ~ ")), b),
        from = paste0("from ", a, " to ", b),
        between = paste0("between ", a, " and ", b))
    },
    plus_minus = paste0(num(), acc_m3d_pick(c(" ± ", "±", " +/- ", "+/-", " +- ")), num(FALSE)),
    several = switch(acc_m3d_pick(c("replicate", "and", "list", "step", "ratio", "time")),
      replicate = paste0(num(), " nM (replicate ", sample.int(9L, 1L), ": ", num(FALSE), " nM)"),
      and = paste0(num(), " and ", num()),
      list = paste0(num(), "; ", num(FALSE), "; ", num(FALSE)),
      step = paste0("Step ", sample.int(9L, 1L), ": ", num()),
      ratio = paste0(sample.int(9L, 1L), "/", sample.int(9L, 1L)),
      time = paste0(sample(0:23, 1L), ":", sprintf("%02d", sample(0:59, 1L)))),
    power_of_ten = {
      e <- sample.int(12L, 1L)
      paste0(num(), acc_m3d_pick(c(" × ", "×", " * ", "*", " · ", "·", " x ")), "10",
             switch(acc_m3d_pick(c("caret", "superscript", "stars")),
               caret = paste0("^", acc_m3d_pick(c("", "-", "+")), e),
               superscript = paste0(acc_m3d_pick(c("", "⁻")), acc_m4p_superscript(e)),
               stars = paste0("**", acc_m3d_pick(c("", "-")), e)))
    },
    glued = paste(sample(acc_m4p_glued_tokens, sample.int(3L, 1L)), collapse = acc_m3d_pick(c(" ", ", ", " and ", "; "))),
    stop("acceptance: unknown class ", class, call. = FALSE))
}

acc_m4p_number_case <- function() {
  if (stats::runif(1) < 0.5) {
    cs <- acc_m3d_number_case()
    cs$class <- cs$form
    return(cs)
  }
  decimal <- acc_m3d_pick(c(".", ","))
  class <- acc_m3d_pick(acc_m4p_number_classes)
  prefix <- if (stats::runif(1) < 0.6) paste0(acc_m3d_pick(acc_m3d_number_prefixes), acc_m3d_pick(c(" ", " ", "\n", " \t"))) else ""
  text <- paste0(prefix, acc_m4p_number_core(class, decimal), acc_m3d_pick(acc_m3d_number_units),
                 acc_m3d_pick(acc_m3d_number_suffixes))
  list(text = text, decimal = decimal, valid = FALSE, expected = NA_real_, form = "class", class = class)
}

acc_m4p_number_cases <- function() {
  if (is.null(acc_m4p$number_cases)) {
    acc_m4p$number_cases <- acc_m3d_cases(acc_m4p_number_case, acc_m3d_parser_n(), acc_m3d_parser_seed())
  }
  acc_m4p$number_cases
}

acc_m4p_show_number <- function(cs) {
  sprintf("[%s, decimal %s] %s", if (is.null(cs$class)) cs$form else cs$class, cs$decimal,
          encodeString(format(cs$text), quote = "\""))
}

# Case list ANK-95: list(text, decimal, class, v020, na), JSON null as NA_real_.
acc_m4p_anchor_cases <- function() {
  num <- function(x) if (is.null(x)) NA_real_ else as.numeric(x)
  lapply(acc_anchor("ANK-95")$value$cases, function(cs) {
    list(text = cs$text, decimal = cs$decimal, class = cs$class, v020 = num(cs$v020), na = num(cs$na))
  })
}

acc_m4p_stages <- c("warn", "na", "first")

# Parsers of the package under test for both decimal marks in one stage, or the
# error of the factory.
acc_m4p_number_parsers <- function(stage) {
  tryCatch(list("." = parse_number(".", ambiguous = stage), "," = parse_number(",", ambiguous = stage)),
           error = function(e) e)
}

acc_m4p_parse_all <- function(parsers, cases) {
  lapply(cases, function(cs) acc_m3a_conditions(parsers[[cs$decimal]](cs$text)))
}

# K-M4p-2: parse_choice() ----------------------------------------------------------------

# Parsers of the package under test: whole_word not passed, passed as FALSE and
# as TRUE; each the result of acc_m3a_conditions() for the factory call.
acc_m4p_choice_parsers <- function(classes, aliases) {
  al <- if (length(aliases)) as.list(aliases) else NULL
  list(default = acc_m3a_conditions(parse_choice(classes, aliases = al)),
       false = acc_m3a_conditions(parse_choice(classes, aliases = al, whole_word = FALSE)),
       true = acc_m3a_conditions(parse_choice(classes, aliases = al, whole_word = TRUE)))
}

acc_m4p_show_choice <- function(cs) {
  sprintf("[%s] %s", if (isTRUE(cs$whole_word)) "aliases of the whole-word form" else "aliases of the substring form",
          encodeString(format(cs$text), quote = "\""))
}

# K-M4p-3 and K-M4p-4: placeholders and single-pass substitution ------------------------
#
# docs/05 §M4p Nr. 3.1: a placeholder is "{" name "}" in a template; the name
# starts with a letter and consists of letters, digits, "." and "_" (ASCII
# letters, ACC-5). acc_m4p_render() replaces every placeholder whose name is a
# field by as.character() of the field value, once, from left to right, and
# keeps every other placeholder; inserted text is never searched again.

acc_m4p_placeholder_re <- "\\{[A-Za-z][A-Za-z0-9._]*\\}"

acc_m4p_placeholders <- function(template) {
  m <- regmatches(template, gregexpr(acc_m4p_placeholder_re, template, perl = TRUE))[[1]]
  substr(m, 2L, nchar(m) - 1L)
}

# Placeholders of a template whose names are no column, unique, in order.
acc_m4p_unknown <- function(template, columns) unique(setdiff(acc_m4p_placeholders(template), columns))

acc_m4p_render <- function(template, fields) {
  m <- gregexpr(acc_m4p_placeholder_re, template, perl = TRUE)[[1]]
  if (m[1] == -1L) return(template)
  start <- as.integer(m)
  end <- start + attr(m, "match.length") - 1L
  out <- character()
  pos <- 1L
  for (k in seq_along(start)) {
    name <- substr(template, start[k] + 1L, end[k] - 1L)
    value <- if (name %in% names(fields)) as.character(fields[[name]]) else substr(template, start[k], end[k])
    out <- c(out, substr(template, pos, start[k] - 1L), value)
    pos <- end[k] + 1L
  }
  paste(c(out, substr(template, pos, nchar(template))), collapse = "")
}

# Fields of the item of every design row: the row of `items` as a list, as
# msa_design() of v0.2.0 takes them.
acc_m4p_row_fields <- function(design, items) {
  per_item <- lapply(seq_len(nrow(items)), function(i) as.list(items[i, , drop = FALSE]))
  per_item[match(as.character(design$item_id), as.character(items$item_id))]
}

# Expected prompt of every design row under a render function.
acc_m4p_expected_prompts <- function(design, items, prompts, render = acc_m4p_render) {
  fields <- acc_m4p_row_fields(design, items)
  vapply(seq_len(nrow(design)), function(i) render(prompts[[design$prompt_id[i]]], fields[[i]]), "")
}

acc_m4p_bytes <- function(x) lapply(enc2utf8(as.character(x)), function(s) if (is.na(s)) NA else charToRaw(s))

# Rows whose strings differ in their UTF-8 bytes. After enc2utf8() string
# equality in R compares the UTF-8 bytes (R's string comparison translates both
# sides to UTF-8 and compares them byte for byte).
acc_m4p_byte_diff <- function(a, b) {
  if (length(a) != length(b)) return(seq_len(max(length(a), length(b))))
  a <- enc2utf8(as.character(a))
  b <- enc2utf8(as.character(b))
  same <- (is.na(a) & is.na(b)) | (!is.na(a) & !is.na(b) & a == b)
  which(!same)
}

acc_m4p_design_keys <- c("block", "position", "item_id", "prompt_id", "model_id", "rep", "model")

acc_m4p_columns_of <- function(d, cols) lapply(stats::setNames(cols, cols), function(k) d[[k]])

# Random templates and items (docs/05 §M4p Nr. 4.1): templates of text without
# braces and placeholders with column names in random number and order, also the
# same one several times; items with further columns of several types; field
# values without braces, or (braces = TRUE) with {column}, unknown placeholders,
# single braces and a JSON object in them. No missing values (BL-153, ACC-6).
acc_m4p_chars <- c(letters, LETTERS, as.character(0:9), " ", " ", " ", ".", ",", ";", ":", "!", "?", "-", "_", "/",
                   "(", ")", "[", "]", "<", ">", "\"", "'", "=", "+", "*", "&", "%", "$", "#", "@", "\\", "^", "~",
                   "|", "\n", "\t", "ä", "é", "µ", "ß", "—", "“", "”")

acc_m4p_column_names <- c("gene", "hgvs", "reference", "x1", "Dose.mg", "ref_2", "note", "A", "zz9",
                          "organism_name", "Text", "panel.v2", "b")

acc_m4p_chars_text <- function(min, max) {
  n <- sample(min:max, 1L)
  if (!n) "" else paste(sample(acc_m4p_chars, n, replace = TRUE), collapse = "")
}

acc_m4p_field_text <- function(braces, columns) {
  if (!braces) return(acc_m4p_chars_text(0L, 20L))
  pieces <- replicate(sample.int(4L, 1L), switch(acc_m3d_pick(c("chars", "column", "column", "unknown", "brace", "nested", "json", "empty")),
    chars = acc_m4p_chars_text(1L, 8L),
    column = paste0("{", acc_m3d_pick(columns), "}"),
    unknown = paste0("{", acc_m3d_pick(c("unknown", "Gene", "x_1", "q.z")), "}"),
    brace = acc_m3d_pick(c("{", "}", "}{")),
    nested = paste0("{{", acc_m3d_pick(columns), "}}"),
    json = "{\"classification\": \"<tier>\"}",
    empty = "{}"))
  paste(pieces, collapse = "")
}

acc_m4p_column_values <- function(n, type, braces, columns) {
  switch(type,
    character = vapply(seq_len(n), function(i) acc_m4p_field_text(braces, columns), ""),
    integer = sample(-1000L:100000L, n, replace = TRUE),
    double = sample(c(1 / 3, 1e-20, 123456789.123, -0.5, 1e15, 1e5, 2.5, pi, -1e-7, 0), n, replace = TRUE),
    logical = sample(c(TRUE, FALSE), n, replace = TRUE),
    factor = factor(sample(c("low", "high", "mid level", "über"), n, replace = TRUE)))
}

acc_m4p_template <- function(columns) {
  parts <- character()
  for (k in seq_len(sample(0:6, 1L))) {
    if (stats::runif(1) < 0.5) parts <- c(parts, acc_m4p_chars_text(0L, 12L))
    parts <- c(parts, paste0("{", acc_m3d_pick(columns), "}"))
  }
  if (stats::runif(1) < 0.7) parts <- c(parts, acc_m4p_chars_text(0L, 12L))
  paste(parts, collapse = "")
}

acc_m4p_design_group <- function(n_templates, braces) {
  n <- sample.int(3L, 1L)
  extra <- sample(acc_m4p_column_names, sample(0:4, 1L))
  columns <- c("item_id", "text", extra)
  items <- data.frame(item_id = paste0("I", seq_len(n), "_", vapply(seq_len(n), function(i) acc_m4p_chars_text(1L, 4L), "")),
                      stringsAsFactors = FALSE)
  items$text <- acc_m4p_column_values(n, "character", braces, columns)
  types <- sample(c("character", "character", "integer", "double", "logical", "factor"), length(extra), replace = TRUE)
  for (k in seq_along(extra)) items[[extra[k]]] <- acc_m4p_column_values(n, types[k], braces, columns)
  items <- items[, sample(columns), drop = FALSE]
  prompts <- vapply(seq_len(n_templates), function(k) acc_m4p_template(columns), "")
  names(prompts) <- sprintf("T%03d", seq_len(n_templates))
  list(items = items, prompts = prompts)
}

# Templates in groups of 100 that share one item table: without braces in field
# values ANK-TOL.parser_cases templates (Nr. 4.1), with braces acc_m4p_brace_n
# templates (test parameter, first sentence of K-M4p-4); seed of
# ANK-TOL.parser_cases.
acc_m4p_brace_n <- 2000L

acc_m4p_design_groups <- function(braces) {
  key <- if (braces) "groups_braces" else "groups_plain"
  if (is.null(acc_m4p[[key]])) {
    n <- if (braces) acc_m4p_brace_n else acc_m3d_parser_n()
    sizes <- diff(unique(c(seq(0L, n, by = 100L), n)))
    acc_m4p[[key]] <- acc_m3a_with_seed(acc_m3d_parser_seed(), lapply(sizes, acc_m4p_design_group, braces = braces))
  }
  acc_m4p[[key]]
}

acc_m4p_plan <- function(fun, g, ...) {
  fun(g$items, g$prompts, models = c(m = "model"), reps = 1, blocks = 1, order = "fixed", ...)
}

# Fixed inputs of K-M4p-3 (test parameters): three items, one text holding a
# placeholder (item texts are never checked, Nr. 3.2), and three templates, two
# of them with placeholders that name no column (names are case-sensitive:
# {GENE} is no column next to gene). acc_m4p_ph_unknown lists them per prompt.
acc_m4p_ph_items <- function() {
  data.frame(item_id = c("v1", "v2", "v3"),
             text = c("PAH NM_000277.2:c.1A>G", "BRCA1 NM_007294.4:c.68_69del", "TP53 {gene_symbol} c.743G>A"),
             gene = c("PAH", "BRCA1", "TP53"), stringsAsFactors = FALSE)
}

acc_m4p_ph_prompts <- c(alpha = "Classify {text} of {gene_symbol}.",
                        beta3 = "Gene {gene}: {text}",
                        gamma_x = "{tissue.type} sample, {gene_symbol} and {Zone2}: {text} {tissue.type} ({GENE})")

acc_m4p_ph_unknown <- list(alpha = "gene_symbol", gamma_x = c("tissue.type", "gene_symbol", "Zone2", "GENE"))

acc_m4p_ph_design <- function(placeholders, items = acc_m4p_ph_items(), prompts = acc_m4p_ph_prompts) {
  args <- list(items, prompts, models = c(ma = "model-a", mb = "model-b"), reps = 2, blocks = 2, order = "fixed")
  if (!is.null(placeholders)) args$placeholders <- placeholders
  acc_m3a_conditions(do.call(msa_design, args))
}

# K-M4p-5: random stream -----------------------------------------------------------------

# Bootstrap runs (test parameters): the fits of K-M1c-1 (setup-m1c.R) with a
# small number of replicates; the seeds of K-M1c-1.
acc_m4p_boot_runs <- list(numeric = list(design = "numeric", nsim = 3L, seed = 101L),
                          binary = list(design = "binary", nsim = 3L, seed = 202L))

# `expr` under a known caller stream: RNG `kind` (docs/01 §5 by default) and the
# state after set.seed(state) and three draws; state NULL: no .Random.seed.
# Returns the value (or error), the warnings and .Random.seed before and after
# (NULL if absent). The caller's RNG kind and state are restored afterwards.
acc_m4p_stream <- function(state, expr, kind = c("Mersenne-Twister", "Inversion", "Rejection")) {
  acc_m1c_with_rng({
    RNGkind(kind[1], kind[2], kind[3])
    if (is.null(state)) {
      if (exists(".Random.seed", envir = globalenv(), inherits = FALSE)) rm(".Random.seed", envir = globalenv())
    } else {
      set.seed(state)
      stats::runif(3)
    }
    seed_now <- function() if (exists(".Random.seed", envir = globalenv(), inherits = FALSE)) get(".Random.seed", envir = globalenv()) else NULL
    before <- seed_now()
    res <- acc_m1b_catch(expr)
    list(value = res$value, warnings = res$warnings, before = before, after = seed_now(), kind = RNGkind())
  })
}

# lme4::bootMer() with the mini-reference FUN of K-M1c-1 on a run of
# acc_m4p_boot_runs, once per test run; list(t0, t).
acc_m4p_reference_boot <- function(type) {
  key <- paste0("ref_", type)
  if (is.null(acc_m4p[[key]])) {
    r <- acc_m4p_boot_runs[[type]]
    fit <- acc_m1c_fit(r$design)
    fun <- acc_m1c_reference_fun(fit$type, fit$link)
    res <- acc_m1c_with_rng(acc_m1b_catch(lme4::bootMer(fit$model, FUN = fun, nsim = r$nsim, seed = r$seed,
                                                        type = "parametric")))
    if (acc_m4p_is_error(res$value)) {
      stop("acceptance: lme4::bootMer with the reference FUN failed (", type, "): ", conditionMessage(res$value), call. = FALSE)
    }
    acc_m4p[[key]] <- list(t0 = res$value$t0, t = res$value$t)
  }
  acc_m4p[[key]]
}

# The parts of an msa_boot() result that K-M4p-5 compares with v0.2.0.
acc_m4p_boot_core <- function(b) {
  list(statistic = as.character(b$statistic), estimate = b$estimate, lower = b$lower, upper = b$upper,
       boot = attr(b, "boot", exact = TRUE))
}

# The replicates in attribute `boot` equal those of the direct lme4::bootMer()
# call: relative tolerance ANK-TOL.engine_boot, ndc equal (as K-M1c-1).
acc_m4p_expect_replicates <- function(b, ref, label) {
  t <- attr(b, "boot", exact = TRUE)
  ok_shape <- is.matrix(t) && nrow(t) == nrow(ref$t) && all(acc_m1c_statistics %in% colnames(t))
  expect_true(ok_shape, label = sprintf("%s: attribute boot holds %d replicates of the six statistics", label, nrow(ref$t)))
  if (!ok_shape) return(invisible(FALSE))
  tol <- acc_m1c_boot_tol()
  for (s in acc_m1c_statistics) {
    got <- unname(t[, s])
    want <- unname(ref$t[, s])
    if (s == "ndc") {
      expect_identical(as.numeric(got), as.numeric(want), label = sprintf("%s: replicates of ndc", label))
    } else {
      dev <- abs(got - want)
      expect_true(all(is.finite(got)) && all(dev <= tol * abs(want)),
                  label = sprintf("%s: replicates of %s within ANK-TOL.engine_boot (largest |deviation| %.3g)",
                                  label, s, max(dev)))
    }
  }
  invisible(TRUE)
}

# `expr` with lme4::bootMer() replaced by a function that moves the random
# stream (set.seed(seed) for a given seed, then one draw) and fails (K-M4p-5,
# Nr. 5.1); the original is restored when this function returns.
acc_m4p_with_failing_bootmer <- function(expr) {
  failing <- function(x, FUN, nsim = 1, seed = NULL, ...) {
    if (!is.null(seed)) set.seed(seed)
    stats::runif(1)
    stop("acceptance: injected failure of lme4::bootMer (K-M4p-5)", call. = FALSE)
  }
  testthat::local_mocked_bindings(bootMer = failing, .package = "lme4")
  expr
}

# K-M4p-6: control chart -------------------------------------------------------------------

acc_m4p_chart_rules <- c("1_2s", "1_3s", "2_2s", "R_4s", "4_1s", "10_x")   # docs/05 K-M4p-6

# Control values (test parameter) on the z scale.
acc_m4p_chart_x <- c(0.5, 0.3, 2.4, 2.2, 0.4, 3.5, -1.2, 0.6, 1.2, 1.4, 1.3, 1.6, 0.8, 0.2, -0.3, -0.5, -0.2, -0.8,
                     -0.4, -0.6)

acc_m4p_chart_n <- 1000L   # random inputs of "jede andere Eingabe" (test parameter, ACC-8)

# Random input without an unknown rule name and with a usable n_baseline
# whenever center or sd is estimated (docs/05 §M4p Nr. 6.1); otherwise any
# n_baseline. sd may be unusable (v0.2.0 ends with its error).
acc_m4p_chart_case <- function() {
  n <- sample(0:30, 1L)
  x <- round(stats::rnorm(n, 0, 1.5), 3)
  if (n && stats::runif(1) < 0.2) x[sample.int(n, 1L)] <- NA
  center <- if (stats::runif(1) < 0.5) NULL else round(stats::rnorm(1, 0, 0.5), 2)
  sd <- if (stats::runif(1) < 0.5) NULL else acc_m3d_pick(list(1, 0.7, 2, 0.25, 0, -1, NA_real_))[[1]]
  n_baseline <- if (!is.null(center) && !is.null(sd)) {
    acc_m3d_pick(list(10, 0, -1, NA, 2.5, "x", NULL, c(3, 4), 1))[[1]]
  } else if (is.null(sd)) {
    acc_m3d_pick(list(2, 3L, 5, 10, 40, 1e6))[[1]]
  } else {
    acc_m3d_pick(list(1, 1L, 2, 10, 40))[[1]]
  }
  rules <- switch(acc_m3d_pick(c("all", "empty", "null", "subset", "repeated")),
    all = acc_m4p_chart_rules, empty = character(), null = NULL,
    subset = sample(acc_m4p_chart_rules, sample.int(6L, 1L)),
    repeated = sample(acc_m4p_chart_rules, sample(2:8, 1L), replace = TRUE))
  list(x = x, center = center, sd = sd, n_baseline = n_baseline, rules = rules,
       r4s = acc_m3d_pick(c("range", "westgard")))
}

acc_m4p_chart_args <- function(cs) {
  list(x = cs$x, center = cs$center, sd = cs$sd, n_baseline = cs$n_baseline, rules = cs$rules, r4s = cs$r4s)
}

acc_m4p_show_chart <- function(cs) {
  sprintf("x of length %d, center %s, sd %s, n_baseline %s, rules %s, r4s %s", length(cs$x),
          paste(deparse(cs$center), collapse = ""), paste(deparse(cs$sd), collapse = ""),
          paste(deparse(cs$n_baseline), collapse = ""), paste(deparse(cs$rules), collapse = ""), cs$r4s)
}

# K-M4p-7: report ----------------------------------------------------------------------------

acc_m4p_grr <- function() {
  if (is.null(acc_m4p$grr)) acc_m4p$grr <- msa_grr(acc_m1c_fit("numeric"))
  acc_m4p$grr
}

# Files and directories below `dir`.
acc_m4p_listing <- function(dir) {
  sort(list.files(dir, all.files = TRUE, recursive = TRUE, include.dirs = TRUE, no.. = TRUE))
}

# The calls of msa_report() in the R chunks of vignettes/llmsa.Rmd (read from the
# repository root: the package copy of the mutation gates has no vignettes/).
acc_m4p_vignette_report_calls <- function() {
  path <- file.path(acc_repo_root(), "vignettes", "llmsa.Rmd")
  if (!file.exists(path)) stop("acceptance: vignette missing: ", path, call. = FALSE)
  lines <- readLines(path, warn = FALSE, encoding = "UTF-8")
  opens <- grep("^[[:space:]]*```[[:space:]]*\\{r[ ,}]", lines)
  fences <- grep("^[[:space:]]*```[[:space:]]*$", lines)
  code <- character()
  for (s in opens) {
    e <- fences[fences > s][1]
    if (!is.na(e) && e > s + 1L) code <- c(code, lines[(s + 1L):(e - 1L)])
  }
  calls <- list()
  walk <- function(e) {
    if (!is.call(e)) return(invisible())
    head <- e[[1]]
    if ((is.name(head) && identical(as.character(head), "msa_report")) ||
        (is.call(head) && length(head) == 3L && identical(as.character(head[[1]]), "::") &&
           identical(as.character(head[[3]]), "msa_report"))) {
      calls[[length(calls) + 1L]] <<- e
    }
    for (k in seq_along(e)[-1]) if (!identical(e[[k]], quote(expr = ))) walk(e[[k]])
  }
  for (x in parse(text = code, keep.source = FALSE)) walk(x)
  calls
}
