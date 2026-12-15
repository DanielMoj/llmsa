# QA / Red Team fuzz & boundary tests for M4p (fixed seed: 20261206)

qa_m4p_fuzz_conditions <- function(expr) {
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

qa_m4p_reference_na <- function(text, decimal) {
  if (is.null(text) || !length(text) || is.na(text[1L])) return(NA_real_)
  ch <- strsplit(enc2utf8(as.character(text)[1L]), "", fixed = TRUE)[[1L]]
  n <- length(ch)
  if (!n) return(NA_real_)
  signs <- c("-", "+", "\u2212")
  comparisons <- c("<", ">", "\u2264", "\u2265")
  digit <- ch %in% as.character(0:9)
  run <- digit | ch %in% c(".", ",")
  bs <- intToUtf8(92L)
  word <- digit | ch == "_" | grepl(paste0("^", bs, "p{L}$"), ch, perl = TRUE)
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
      if (k <= n && ch[k] %in% signs) k <- k + 1L
      if (k <= n && digit[k]) {
        while (k < n && digit[k + 1L]) k <- k + 1L
        end <- k
      }
    }
    if (start > 1L && ch[start - 1L] %in% signs && (start == 2L || !word[start - 2L])) start <- start - 1L
    if (start == 1L || !word[start - 1L]) free[[length(free) + 1L]] <- c(start, end)
    i <- end + 1L
  }
  if (length(free) != 1L) return(NA_real_)
  s <- free[[1L]][1L]
  e <- free[[1L]][2L]
  p <- s - 1L
  while (p >= 1L && ch[p] == " ") p <- p - 1L
  if (p >= 1L && (ch[p] %in% comparisons ||
                  (ch[p] == "=" && p >= 2L && ch[p - 1L] %in% comparisons))) {
    return(NA_real_)
  }
  tok <- ch[s:e]
  sign <- ""
  if (tok[1L] %in% signs) {
    sign <- if (tok[1L] == "+") "+" else "-"
    tok <- tok[-1L]
  }
  ex <- which(tok %in% c("e", "E"))
  mantissa <- if (length(ex)) tok[seq_len(ex[1L] - 1L)] else tok
  exponent <- if (length(ex)) tok[ex[1L]:length(tok)] else character()
  other <- if (identical(decimal, ",")) "." else ","
  if (any(mantissa == other) || sum(mantissa == decimal) > 1L) return(NA_real_)
  mantissa[mantissa == decimal] <- "."
  exponent[exponent == "\u2212"] <- "-"
  as.numeric(paste0(sign, paste(mantissa, collapse = ""), paste(exponent, collapse = "")))
}

test_that("QA-M4p-FUZZ-1: parse_number stages ('warn', 'na', 'first') satisfy reference invariants across randomized adversarial strings and encodings (seed = 20261206)", {
  set.seed(20261206L)

  prefixes <- c(
    "", " ", "IC50 = ", "approx. ", "<", "< ", "<=", "<=  ", ">", ">= ",
    "\u2264", "\u2264=", "\u2265 ", "\u2265= ", paste0("<", intToUtf8(9L)), paste0("<", intToUtf8(10L)), "==", "!=",
    "p=", "ID_", "v1", "\u00e4", "\u03b1", "(", "["
  )
  numbers <- c(
    "0", "-0", "12", "+12.5", "-12.5", "\u221212.5", ".5", "-.5", "\u2212,5",
    "12,5", "1e-3", "1.25E+04", "1,25e-2", "1.2.3", "1,2,3", "1.2,3", "1,000",
    "10 - 20", "10\u221220", "12.", "1e309", "-1e309", "3/4", "10^3", ""
  )
  suffixes <- c(
    "", " nM", " %", ".", ",", " (ok)", " [1]", " or 5", "_x", "a", "\u00fc", intToUtf8(10L)
  )

  n_fuzz <- 250L
  samples <- character(n_fuzz)
  for (i in seq_len(n_fuzz)) {
    p <- sample(prefixes, 1L)
    n1 <- sample(numbers, 1L)
    s <- sample(suffixes, 1L)
    if (runif(1L) < 0.25) {
      n2 <- sample(numbers, 1L)
      samples[i] <- paste0(p, n1, sample(c(" ", " / ", " to ", "; "), 1L), n2, s)
    } else {
      samples[i] <- paste0(p, n1, s)
    }
  }

  # Add explicit boundary cases including Latin-1 encoded strings and NA/empty vectors
  lat1_preceded <- iconv("\u00e4-2.5", from = "UTF-8", to = "latin1")
  lat1_freestanding <- iconv("Wert: -2.5 \u00b5M", from = "UTF-8", to = "latin1")
  extra_cases <- list(
    lat1_preceded, lat1_freestanding, NA_character_, "", "   ",
    character(0)
  )

  for (dec in c(".", ",")) {
    p_warn <- parse_number(decimal = dec, ambiguous = "warn")
    p_na <- parse_number(decimal = dec, ambiguous = "na")
    p_first <- parse_number(decimal = dec, ambiguous = "first")

    for (txt in c(as.list(samples), extra_cases)) {
      r_warn <- qa_m4p_fuzz_conditions(p_warn(txt))
      r_na <- qa_m4p_fuzz_conditions(p_na(txt))
      r_first <- qa_m4p_fuzz_conditions(p_first(txt))

      ref_na <- qa_m4p_reference_na(txt, dec)

      expect_identical(r_na$value, ref_na)
      expect_identical(r_na$warnings, character())
      expect_identical(r_first$warnings, character())
      expect_identical(r_warn$value, r_first$value)

      if (identical(r_first$value, ref_na)) {
        expect_identical(r_warn$warnings, character())
      } else {
        expect_identical(length(r_warn$warnings), 1L)
        expect_match(r_warn$warnings, "ambiguous", fixed = TRUE)
        expect_match(r_warn$warnings, "0.4.0", fixed = TRUE)
      }
    }

    # Length > 1 inputs are parsed elementwise in all three stages (docs/05 §M4b K-M4b-4, Nr. 3.4)
    for (p in list(p_warn, p_na, p_first)) {
      r_vec <- qa_m4p_fuzz_conditions(p(c("1.5", "2.5")))
      r_1 <- qa_m4p_fuzz_conditions(p("1.5"))
      r_2 <- qa_m4p_fuzz_conditions(p("2.5"))
      expect_identical(r_vec$value, c(r_1$value, r_2$value))
      expect_identical(r_vec$warnings, c(r_1$warnings, r_2$warnings))
    }
  }
})

test_that("QA-M4p-FUZZ-2: parse_choice warning contract holds across randomized label sets, aliases, and calling conventions (seed = 20261206)", {
  set.seed(20261206L)

  levels <- c("Benign", "Likely benign", "VUS", "Likely pathogenic", "Pathogenic")
  aliases <- list(B = "Benign", LB = "Likely benign", LP = "Likely pathogenic", P = "Pathogenic")

  p_omit_1 <- parse_choice(levels, aliases)
  p_omit_2 <- parse_choice(aliases = aliases, levels = levels)
  p_false <- parse_choice(levels, aliases, whole_word = FALSE)
  p_true <- parse_choice(levels, aliases, whole_word = TRUE)

  tokens <- c(
    "Benign", "likely benign", "VUS", "Pathogenic", "LP", "B", "P",
    "subpathogenic", "non-benign", "unclassified", "B1", "P53", "LP-like",
    "not", "or", "and", "/", ",", ":", "(", ")"
  )

  for (i in seq_len(150L)) {
    k <- sample(1:5, 1L)
    txt <- paste(sample(tokens, k, replace = TRUE), collapse = sample(c(" ", ", ", "/", "-"), 1L))
    r_o1 <- qa_m4p_fuzz_conditions(p_omit_1(txt))
    r_o2 <- qa_m4p_fuzz_conditions(p_omit_2(txt))
    r_f <- qa_m4p_fuzz_conditions(p_false(txt))
    r_t <- qa_m4p_fuzz_conditions(p_true(txt))

    expect_identical(r_f$warnings, character())
    expect_identical(r_t$warnings, character())
    expect_identical(r_o1$value, r_f$value)
    expect_identical(r_o2$value, r_f$value)
    expect_identical(r_o1$warnings, r_o2$warnings)

    if (identical(r_f$value, r_t$value)) {
      expect_identical(r_o1$warnings, character())
    } else {
      expect_identical(length(r_o1$warnings), 1L)
      expect_match(r_o1$warnings, "whole_word", fixed = TRUE)
      expect_match(r_o1$warnings, "0.4.0", fixed = TRUE)
    }
  }
})

test_that("QA-M4p-FUZZ-3: msa_design placeholder grammar, single-pass substitution, and msa_control_chart input boundaries hold under randomized combinations (seed = 20261206)", {
  set.seed(20261206L)

  # Placeholder grammar & single-pass substitution fuzzing with Unicode and Latin-1 names
  col_u <- "Gr\u00f6\u00dfe_1"
  items <- data.frame(
    item_id = c("I1", "I2"),
    text = c("item {col_b} and {{text}}", "second {unknown_inside_field}"),
    col_b = c("{text} + {item_id}", "plain_b"),
    `123_num` = c("num1", "num2"),
    `with space` = c("sp1", "sp2"),
    stringsAsFactors = FALSE,
    check.names = FALSE
  )
  items[[col_u]] <- c("u1", "u2")

  known_tokens <- c("{item_id}", "{text}", "{col_b}", "{123_num}", "{with space}", paste0("{", col_u, "}"))
  non_placeholder_tokens <- c("{}", "{1bad}", "{_bad}", "{.bad}", "{a b}", '{"json": 1}', "{{text}}")
  unknown_names <- c("missingA", "Fehl_Spalte", "x.1", "\u03b1_var")

  for (i in seq_len(60L)) {
    has_unk <- (i %% 2L == 0L)
    picked_unk <- if (has_unk) sample(unknown_names, sample(1:2, 1L)) else character()
    parts <- sample(c(
      sample(known_tokens, 2L),
      sample(non_placeholder_tokens, 2L),
      if (length(picked_unk)) paste0("{", picked_unk, "}") else character()
    ))
    tmpl <- paste(parts, collapse = " | ")
    prompts <- c(p1 = tmpl)

    r_keep <- qa_m4p_fuzz_conditions(
      msa_design(items, prompts, models = "m", reps = 1, order = "fixed", placeholders = "keep")
    )
    expect_s3_class(r_keep$value, "msa_design")
    expect_identical(r_keep$warnings, character())

    r_warn <- qa_m4p_fuzz_conditions(
      msa_design(items, prompts, models = "m", reps = 1, order = "fixed", placeholders = "warn")
    )
    r_err <- qa_m4p_fuzz_conditions(
      msa_design(items, prompts, models = "m", reps = 1, order = "fixed", placeholders = "error")
    )

    if (!has_unk) {
      expect_s3_class(r_warn$value, "msa_design")
      expect_identical(r_warn$warnings, character())
      expect_s3_class(r_err$value, "msa_design")
      expect_identical(r_err$warnings, character())
      expect_identical(r_warn$value$prompt, r_keep$value$prompt)
    } else {
      expect_s3_class(r_warn$value, "msa_design")
      expect_identical(length(r_warn$warnings), 1L)
      expect_identical(r_warn$value$prompt, r_keep$value$prompt)
      expect_s3_class(r_err$value, "error")
      expect_identical(r_err$warnings, character())
      for (u in picked_unk) {
        expect_match(r_warn$warnings, u, fixed = TRUE)
        expect_match(conditionMessage(r_err$value), u, fixed = TRUE)
      }
    }
  }

  # Control chart invalid n_baseline fuzzing
  bad_nb_all <- list(
    0, -1, -10L, 1.5, 2.0001, NA_real_, NA_integer_, NaN, Inf, -Inf,
    "5", TRUE, FALSE, NULL, integer(0), c(5L, 6L), 5 + 0i
  )
  for (nb in bad_nb_all) {
    r1 <- qa_m4p_fuzz_conditions(msa_control_chart(1:10, center = NULL, sd = 1, n_baseline = nb))
    expect_s3_class(r1$value, "error")
    expect_match(conditionMessage(r1$value), "n_baseline", fixed = TRUE)

    r2 <- qa_m4p_fuzz_conditions(msa_control_chart(1:10, center = 0, sd = NULL, n_baseline = nb))
    expect_s3_class(r2$value, "error")
    expect_match(conditionMessage(r2$value), "n_baseline", fixed = TRUE)

    # Ignored when both center and sd are given
    r3 <- qa_m4p_fuzz_conditions(msa_control_chart(1:10, center = 0, sd = 1, n_baseline = nb))
    expect_s3_class(r3$value, "msa_control_chart")
  }
})
