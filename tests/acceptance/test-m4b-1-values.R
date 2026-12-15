# K-M4b-1: msa_parse_sensitivity() reads the stored responses of a run again;
# with the parser msa_run() used, $values gives the stored value of every row
# (identical() with runs$value), also for rows with a backend error or an empty
# response and for a run with parse_by_prompt (docs/05 §M4b Nr. 1). Test runs:
# acc_m4b_runs() in setup-m4b.R (every kind of backend outcome, a parser that
# warns, a parser with every kind of result; once with its rows in reverse
# order) and acc_m4b_numeric() (numbers of backend_mock()). Also checked: signature and
# export (Nr. 1.1), the named errors of Nr. 1.2, the value of every row and the
# calls of the parser after Nr. 1.3, warnings counted and not passed on
# (Nr. 1.4), $values, $failures, $counts (Nr. 1.5) and no fit without type
# (Nr. 1.7).

test_that("K-M4b-1: msa_parse_sensitivity() and parse_lenient() are exported; msa_parse_sensitivity() has the signature of Nr. 1.1, without an argument for a backend", {
  api <- acc_package_api(c("msa_parse_sensitivity", "parse_lenient"))
  expect_true(all(c("msa_parse_sensitivity", "parse_lenient") %in% api$exports),
              label = "msa_parse_sensitivity() and parse_lenient() in the NAMESPACE exports")
  expected <- list(list(name = "runs", default = NULL), list(name = "parsers", default = NULL),
                   list(name = "levels", default = "NULL"), list(name = "type", default = "NULL"),
                   list(name = "by", default = "c(\"model\", \"prompt\")"), list(name = "refusal_patterns", default = "NULL"),
                   list(name = "...", default = NULL))
  fn <- api$functions$msa_parse_sensitivity
  expect_true(is.function(fn), label = "msa_parse_sensitivity() is a function of the package")
  expect_identical(if (is.function(fn)) acc_signature(fn) else list(), expected)
})

test_that("K-M4b-1: with the parser of msa_run(), first or second in the list, $values gives runs$value for every row in the order of the rows of runs, also for backend errors and the four empty responses; runs stays unchanged (Nr. 1.3, Nr. 1.5; ankerRef: ANK-69)", {
  r <- acc_m4b_runs()
  runs <- r$one$runs
  acc_m4a_expect_none(acc_m4b_construction_findings(runs, "run 1"), "run 1: construction")
  before <- runs
  # the rows of run 1 follow item_id; reversed, an order by keys differs from the order of the rows
  reversed <- runs[rev(seq_len(nrow(runs))), ]
  variants <- list("parser of the run first" = list(runs = runs, parsers = list(run = r$one$parser, word = r$word)),
                   "parser of the run second" = list(runs = runs, parsers = list(identity = parse_identity, run = r$one$parser)),
                   "rows in reverse order" = list(runs = reversed, parsers = list(run = r$one$parser, word = r$word)))
  for (v in names(variants)) {
    what <- sprintf("run 1, %s", v)
    x <- variants[[v]]$runs
    ps <- variants[[v]]$parsers
    res <- acc_m4b_run(x, ps)
    got <- acc_m4b_result(res, what)
    acc_m4a_expect_none(c(got$findings, acc_m4b_quiet_findings(res, what)), what)
    if (is.null(got$value)) next
    acc_m4a_expect_none(acc_m4b_values_findings(got$value$values, x, ps, what), paste(what, "$values"))
    acc_m4a_expect_none(acc_m4b_column_findings(got$value$values$run, x$value, x, paste(what, "against runs$value")), what)
    other <- setdiff(names(ps), "run")
    want <- acc_m4b_values(x, ps[[other]])$values
    acc_m4a_expect_none(acc_m4b_column_findings(got$value$values[[other]], want, x, paste(what, "other parser")), what)
  }
  expect_false(identical(reversed$item_id, sort(reversed$item_id)), label = "reversed rows are not ordered by item_id (test parameter)")
  expect_identical(runs, before, label = "runs after msa_parse_sensitivity()")
})

test_that("K-M4b-1: for a run made with parse_by_prompt, a list of the parsers by prompt_id gives runs$value for every row, also with an entry for a prompt_id outside the run (Nr. 1.2, Nr. 1.3)", {
  r <- acc_m4b_runs()
  runs <- r$two$runs
  acc_m4a_expect_none(acc_m4b_construction_findings(runs, "run 2"), "run 2: construction")
  # the parser of P2 returns every kind of result: two values, an error, NULL, a number, a logical, a fraction, a factor
  expect_true(all(c("12.5", "TRUE", as.character(1 / 3), "U") %in% runs$value[runs$prompt_id == "P2"]),
              label = "run 2: results of the parser of P2 as stored by msa_run()")
  parsers <- list(run = r$two$parser, identity = parse_identity, extra = c(r$two$parser, list(P9 = toupper)))
  res <- acc_m4b_run(runs, parsers)
  got <- acc_m4b_result(res, "run 2")
  acc_m4a_expect_none(c(got$findings, acc_m4b_quiet_findings(res, "run 2")), "run 2")
  if (!is.null(got$value)) {
    acc_m4a_expect_none(acc_m4b_values_findings(got$value$values, runs, parsers, "run 2"), "run 2 $values")
    acc_m4a_expect_none(acc_m4b_column_findings(got$value$values$run, runs$value, runs, "run 2 against runs$value"), "run 2")
    acc_m4a_expect_none(acc_m4b_column_findings(got$value$values$extra, runs$value, runs, "run 2, list with an entry for P9"), "run 2")
  }
})

test_that("K-M4b-1: for a run of backend_mock() made with parse_number(), $values gives runs$value as text for every row (Nr. 1.3, Nr. 1.5)", {
  num <- acc_m4b_numeric()
  runs <- num$runs
  parsers <- list(run = num$parser, first = parse_number(ambiguous = "first"))
  want <- acc_m4b_values(runs, parsers$first)$values
  expect_true(!identical(want, runs$value) && any(!is.na(runs$value)),
              label = "the two parsers differ on the numeric run and read numbers (test parameter)")
  res <- acc_m4b_run(runs, parsers)
  got <- acc_m4b_result(res, "numeric run")
  acc_m4a_expect_none(c(got$findings, acc_m4b_quiet_findings(res, "numeric run")), "numeric run")
  if (!is.null(got$value)) {
    acc_m4a_expect_none(acc_m4b_values_findings(got$value$values, runs, parsers, "numeric run"), "numeric run $values")
    acc_m4a_expect_none(acc_m4b_column_findings(got$value$values$run, runs$value, runs, "numeric run against runs$value"), "numeric run")
    acc_m4a_expect_none(acc_m4b_column_findings(got$value$values$first, want, runs, "numeric run, parser first"), "numeric run")
  }
})

test_that("K-M4b-1: the parser is called once per row with the one stored text and never for a row with an error or without response; its warnings are counted in n_warnings and not passed on (Nr. 1.3, Nr. 1.4; ACC-4)", {
  r <- acc_m4b_runs()
  runs <- r$one$runs
  seen <- list()
  recorder <- function(text) {
    seen[[length(seen) + 1L]] <<- text
    acc_m4b_quirky(text)
  }
  want <- acc_m4b_values(runs, acc_m4b_quirky)
  expect_true(want$warnings > 0L && length(want$texts) < nrow(runs), label = "run 1: warnings of the parser and rows without a call")
  res <- acc_m4b_run(runs, list(base = parse_identity, rec = recorder))
  got <- acc_m4b_result(res, "recording parser")
  acc_m4a_expect_none(c(got$findings, acc_m4b_quiet_findings(res, "recording parser")), "recording parser")
  expect_identical(length(seen), length(want$texts), label = "number of calls of the parser")
  expect_true(all(vapply(seen, function(t) is.character(t) && length(t) == 1L, NA)), label = "each call with one text")
  expect_identical(sort(unlist(seen)), sort(unlist(want$texts)), label = "texts the parser was called with")
  if (!is.null(got$value)) {
    acc_m4a_expect_none(acc_m4b_column_findings(got$value$values$rec, want$values, runs, "values of the recording parser"), "values")
    counts <- acc_m4b_counts_row(got$value$counts, "rec")
    base <- acc_m4b_counts_row(got$value$counts, "base")
    expect_identical(if (is.numeric(counts)) counts[["n_warnings"]] else counts, as.numeric(want$warnings),
                     label = "n_warnings of the recording parser")
    expect_identical(if (is.numeric(base)) base[["n_warnings"]] else base, 0, label = "n_warnings of parse_identity()")
  }
  # the parser of run 1 warns where the two modes of parse_choice() differ
  implicit <- acc_m4b_values(runs, r$one$parser)
  res <- acc_m4b_run(runs, list(run = r$one$parser, again = r$one$parser))
  got <- acc_m4b_result(res, "parser of run 1")
  acc_m4a_expect_none(c(got$findings, acc_m4b_quiet_findings(res, "parser of run 1")), "parser of run 1")
  expect_true(implicit$warnings > 0L, label = "run 1: the parser of the run warns")
  if (!is.null(got$value)) {
    counts <- acc_m4b_counts_row(got$value$counts, "again")
    expect_identical(if (is.numeric(counts)) counts[["n_warnings"]] else counts, as.numeric(implicit$warnings),
                     label = "n_warnings of the parser of run 1")
  }
})

test_that("K-M4b-1: in an imported run an error text that is empty counts as not set and the response is parsed; a set error or a missing response gives NA (Nr. 1.3; ACC-3)", {
  x <- data.frame(item_id = c("a", "b", "c", "d", "e"), prompt_id = "P1", model_id = "m1", rep = 1L,
                  response = c("Benign", "Pathogenic", NA, " Likely benign ", ""), value = NA_character_,
                  error = c("", "HTTP 500 Internal Server Error", NA, NA, "Empty response: message content is an empty string."),
                  stringsAsFactors = FALSE)
  runs <- as_msa_runs(x)
  parsers <- list(identity = parse_identity, upper = toupper)
  res <- acc_m4b_run(runs, parsers)
  got <- acc_m4b_result(res, "imported run")
  acc_m4a_expect_none(got$findings, "imported run")
  if (!is.null(got$value)) {
    for (p in names(parsers)) {
      want <- acc_m4b_values(runs, parsers[[p]])$values
      acc_m4a_expect_none(acc_m4b_column_findings(got$value$values[[p]], want, runs, paste("imported run,", p)), p)
    }
  }
})

test_that("K-M4b-1: $failures holds per parser msa_failures() of the run with its values, with by, levels and refusal_patterns as passed and without decomposition; $counts the calls per code and n_warnings (Nr. 1.5; ankerRef: ANK-69)", {
  r <- acc_m4b_runs()
  runs <- r$one$runs
  lv <- acc_m4b_classes()
  patterns <- data.frame(pattern_id = c("own-1", "own-2"), regex = c("\\bsorry\\b", "\\bnot benign\\b"), stringsAsFactors = FALSE)
  parsers <- list(run = r$one$parser, word = r$word, quirky = acc_m4b_quirky)
  calls <- list(list(by = c("model", "prompt"), levels = NULL, refusal_patterns = NULL),
                list(by = c("prompt", "block"), levels = lv, refusal_patterns = patterns))
  for (k in seq_along(calls)) {
    cl <- calls[[k]]
    what <- sprintf("call %d (by %s, %s, %s)", k, paste(cl$by, collapse = "+"), if (is.null(cl$levels)) "no levels" else "levels",
                    if (is.null(cl$refusal_patterns)) "default patterns" else "own patterns")
    res <- acc_m4b_run(runs, parsers, levels = cl$levels, by = cl$by, refusal_patterns = cl$refusal_patterns)
    got <- acc_m4b_result(res, what)
    acc_m4a_expect_none(got$findings, what)
    if (is.null(got$value)) next
    expect_identical(names(got$value$failures), names(parsers), label = paste(what, "names of $failures"))
    for (p in names(parsers)) {
      mine <- acc_m4b_values(runs, parsers[[p]])
      direct <- msa_failures(acc_m4b_with_values(runs, mine$values), by = cl$by, levels = cl$levels,
                             refusal_patterns = cl$refusal_patterns)
      expect_identical(got$value$failures[[p]], direct, label = sprintf("%s: $failures$%s", what, p))
      counts <- acc_m4b_counts_row(got$value$counts, p)
      codes <- acc_m4a_codes()
      want <- c(stats::setNames(vapply(codes, function(code) sum(direct$calls$status == code), 0), paste0("n_", codes)),
                n_warnings = mine$warnings)
      expect_identical(counts, want, label = sprintf("%s: $counts for %s", what, p))
    }
    expect_identical(got$value$failures$run$decomposition$status, "not requested", label = paste(what, "no decomposition"))
  }
})

test_that("K-M4b-1: without type $grr is NULL and no fit is run (Nr. 1.7)", {
  r <- acc_m4b_runs()
  fits <- 0L
  local_mocked_bindings(msa_fit = function(...) {
    fits <<- fits + 1L
    stop("acceptance: no fit expected")
  }, .package = acc_pkg)
  res <- acc_m4b_run(r$one$runs, list(run = r$one$parser, word = r$word), levels = acc_m4b_classes())
  got <- acc_m4b_result(res, "without type")
  acc_m4a_expect_none(got$findings, "without type")
  expect_identical(fits, 0L, label = "calls of msa_fit()")
  expect_null(got$value$grr)
})

test_that("K-M4b-1: a run without response and parsers that are not a list of at least two uniquely named functions or lists covering every prompt_id end with named errors (Nr. 1.2; ADR-062 Nr. 1.1)", {
  r <- acc_m4b_runs()
  runs <- r$one$runs
  no_response <- runs
  no_response$response <- NULL
  two <- list(a = parse_identity, b = parse_identity)
  cases <- list(
    list(list(no_response, two), "response", "runs without the column response"),
    list(list(runs, list(a = parse_identity)), "parsers", "one parser"),
    list(list(runs, parse_identity), "parsers", "a function instead of a list"),
    list(list(runs, list(parse_identity, parse_identity)), "parsers", "parsers without names"),
    list(list(runs, list(a = parse_identity, a = parse_identity)), "parsers", "duplicated names"),
    list(list(runs, stats::setNames(list(parse_identity, parse_identity), c("a", ""))), "parsers", "an empty name"),
    list(list(runs, stats::setNames(list(parse_identity, parse_identity), c("a", NA))), "parsers", "a missing name"),
    list(list(runs, list(first_entry = parse_identity, second_entry = "parse_identity")), "second_entry", "an entry that is text"),
    list(list(runs, list(first_entry = parse_identity, second_entry = list(P1 = parse_identity, P2 = parse_identity))),
         c("second_entry", "P3"), "a list by prompt_id without P3"),
    list(list(runs, list(first_entry = list(P2 = parse_identity), second_entry = parse_identity)),
         c("first_entry", "P1", "P3"), "a list by prompt_id without P1 and P3"),
    list(list(runs, list(first_entry = parse_identity, second_entry = list(P1 = parse_identity, P2 = "x", P3 = parse_identity))),
         "second_entry", "a list by prompt_id with an element that is no function"))
  for (cs in cases) {
    res <- acc_m4b_capture(do.call(msa_parse_sensitivity, cs[[1]]))
    acc_m4a_expect_none(acc_m4a_error_findings(res, cs[[2]], what = cs[[3]], call_null = FALSE), cs[[3]])
  }
})
