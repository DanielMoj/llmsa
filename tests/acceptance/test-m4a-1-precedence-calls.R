# docs/05-ausbau-stufe1-2.md §M4a, K-M4a-1: msa_failures(runs)$calls has one
# row per call of the plan and per row of runs, and status is the first code of
# the precedence table of §M4a Nr. 1 that applies, for every combination of the
# generator of Nr. 1.9 (number and seed of the generated texts:
# ANK-TOL.parser_cases), compared with the mini-reference acc_m4a_classify()
# (tests/acceptance/setup-m4a.R). The default refusal list comes from the spec
# text (Nr. 2.1), the levels from ANK-69. Interpretations: ACC-4 to ACC-12 in
# orchestrator/handoff/M4a/CRITERIA.json.

test_that("K-M4a-1: msa_failures() is exported with the signature of §M4a Nr. 1.10", {
  ns <- asNamespace(acc_pkg)
  expect_true("msa_failures" %in% getNamespaceExports(ns), label = "msa_failures is among the exports of the package")
  want <- formals(function(runs, by = c("model", "prompt"), conf_level = 0.95, decompose = FALSE,
                           refusal_patterns = NULL, levels = NULL, labels = NULL) NULL)
  got <- if (exists("msa_failures", envir = ns, inherits = FALSE)) formals(get("msa_failures", envir = ns)) else NULL
  expect_identical(got, want, label = "formals(msa_failures)")
})

test_that("K-M4a-1: the default refusal list is shipped as printed in §M4a Nr. 2.1", {
  dl <- acc_m4a_default_list()
  expect_identical(dl$patterns$pattern_id, c("en-01", "en-02", "de-01", "de-02", "de-03"),
                   label = "pattern ids of the code block (test of the extraction)")
  dir <- do.call(file.path, as.list(c(acc_pkg_root(), dl$dir)))
  file <- file.path(dir, dl$file)
  expect_true(file.exists(file), label = paste(file, "exists"))
  expect_identical(if (file.exists(file)) acc_sha256(file) else NA_character_, dl$sha256,
                   label = "SHA-256 of the shipped refusal_patterns.csv")
  sums <- file.path(dir, "SHA256SUMS")
  lines <- if (file.exists(sums)) readLines(sums, warn = FALSE) else character()
  expect_true(any(grepl(paste0("^", dl$sha256, " [ *](\\./)?refusal_patterns\\.csv$"), lines)),
              label = "SHA256SUMS beside the list names refusal_patterns.csv with the SHA-256 of the spec")
  expect_true(file.exists(file.path(dir, "QUELLE.txt")), label = "QUELLE.txt beside the list")
})

test_that("K-M4a-1: the generator covers Nr. 1.9 (construction of the test)", {
  expect_identical(length(acc_m4a_texts()), acc_m3d_parser_n(), label = "number of generated texts (ANK-TOL.parser_cases)")
  a <- acc_m4a_generator(TRUE)
  b <- acc_m4a_generator(FALSE)
  expect_true(all(acc_m4a_texts() %in% c(a$response, b$response)), label = "every generated text stands in a row of runs")
  expect_false("http_status" %in% names(b), label = "the second data set has no column http_status")
  for (pass in c(TRUE, FALSE)) {
    ref <- acc_m4a_memo(sprintf("gen_ref_%s_%s", TRUE, pass), acc_m4a_classify(a, if (pass) acc_m4a_classes()))
    want <- if (pass) acc_m4a_codes() else setdiff(acc_m4a_codes(), c("out_of_scale", "ambiguous"))
    expect_true(all(want %in% ref$status), label = sprintf("the reference reaches every code (levels %s)", pass))
    expect_false(anyNA(ref$status), label = "no row of the open point ACC-5 in the generator")
    expect_true(any(ref$http_reading), label = "rows of the reading ACC-4 are present")
  }
})

test_that("K-M4a-1: every combination of the generator with a column http_status, levels passed and not passed", {
  acc_m4a_expect_none(c(acc_m4a_generator_findings(TRUE, TRUE), acc_m4a_generator_findings(TRUE, FALSE)),
                      "K-M4a-1 generator with http_status")
})

test_that("K-M4a-1: every combination of the generator without a column http_status, levels passed and not passed", {
  acc_m4a_expect_none(c(acc_m4a_generator_findings(FALSE, TRUE), acc_m4a_generator_findings(FALSE, FALSE)),
                      "K-M4a-1 generator without http_status")
})

test_that("K-M4a-1: http_status 408 or 504 without a belegter backend error text (reading ACC-4)", {
  acc_m4a_expect_none(c(acc_m4a_generator_findings(TRUE, TRUE, "http"), acc_m4a_generator_findings(TRUE, FALSE, "http")),
                      "K-M4a-1 http_status 408/504 (ACC-4)")
})

test_that("K-M4a-1: columns meta, error, response or block absent, no plan, two arms (§M4a Nr. 1.4, 1.6, 1.7, 1.10)", {
  p <- character()
  for (name in c("no_meta", "no_error", "no_response", "no_block", "no_plan", "arms")) {
    runs <- acc_m4a_variant(name)
    for (pass in c(TRUE, FALSE)) p <- c(p, acc_m4a_variant_findings(runs, pass, paste("variant", name)))
  }
  acc_m4a_expect_none(p, "K-M4a-1 variants")
})

test_that("K-M4a-1: an own refusal list is used in its order (§M4a Nr. 2.2, 2.3)", {
  runs <- acc_m4a_generator(FALSE)
  p <- c(acc_m4a_variant_findings(runs, TRUE, "own refusal list", acc_m4a_own_patterns),
         acc_m4a_variant_findings(runs, FALSE, "own refusal list", acc_m4a_own_patterns))
  acc_m4a_expect_none(p, "K-M4a-1 own refusal list")
})

test_that("K-M4a-1: a column status is imported row by row (§M4a Nr. 1.8)", {
  runs <- acc_m4a_variant("status")
  p <- c(acc_m4a_variant_findings(runs, TRUE, "imported status"), acc_m4a_variant_findings(runs, FALSE, "imported status"))
  d <- as.data.frame(runs, stringsAsFactors = FALSE)
  wrap <- function(x) structure(x, class = c("msa_runs", "data.frame"), design = attr(runs, "design"))
  open <- which(!acc_m4a_set(d$status))
  bogus <- d
  bogus$status[open[1:7]] <- "bogus"
  p <- c(p, acc_m4a_error_findings(acc_m4a_run(wrap(bogus)), "runs", 7L, "seven entries outside the eleven codes"))
  no_value <- d
  no_value$status[intersect(open, which(!acc_m4a_set(d$value)))[1:5]] <- "ok"
  p <- c(p, acc_m4a_error_findings(acc_m4a_run(wrap(no_value)), "runs", 5L, "five entries ok without a belegtes value"))
  acc_m4a_expect_none(p, "K-M4a-1 imported status")
})

test_that("K-M4a-1: a call that stands more than once in runs ends with an error giving their number (§M4a Nr. 1.6)", {
  runs <- acc_m4a_generator(FALSE)
  d <- as.data.frame(runs, stringsAsFactors = FALSE)
  extra <- d[c(2L, 40L, 400L), ]
  extra$run_id <- paste0(extra$run_id, "-again")
  twice <- structure(rbind(d, extra), class = c("msa_runs", "data.frame"), design = attr(runs, "design"))
  acc_m4a_expect_none(acc_m4a_error_findings(acc_m4a_run(twice), "runs", 3L, "three calls twice"),
                      "K-M4a-1 calls more than once")
})

test_that("K-M4a-1: invalid input ends with a named error naming the argument (§M4a Nr. 1.10, 2.3; ACC-12)", {
  runs <- acc_m4a_small_runs()
  d <- as.data.frame(runs, stringsAsFactors = FALSE)
  own <- acc_m4a_own_patterns
  cases <- list(
    list(list(d[setdiff(names(d), "value")]), "runs", "runs without a column value"),
    list(list(d[setdiff(names(d), "item_id")]), "runs", "runs without a column item_id"),
    list(list("runs"), "runs", "runs as text"),
    list(list(runs, by = "item"), "by", "by = \"item\""),
    list(list(runs, by = "arm"), "by", "by = \"arm\" without a column arm"),
    list(list(runs, by = 1), "by", "by = 1"),
    list(list(runs, conf_level = 1), "conf_level", "conf_level = 1"),
    list(list(runs, conf_level = 0), "conf_level", "conf_level = 0"),
    list(list(runs, conf_level = 1.5), "conf_level", "conf_level = 1.5"),
    list(list(runs, conf_level = NA_real_), "conf_level", "conf_level = NA"),
    list(list(runs, conf_level = c(0.9, 0.95)), "conf_level", "conf_level of length 2"),
    list(list(runs, conf_level = "0.95"), "conf_level", "conf_level as text"),
    list(list(runs, decompose = NA), "decompose", "decompose = NA"),
    list(list(runs, decompose = "TRUE"), "decompose", "decompose as text"),
    list(list(runs, decompose = c(TRUE, FALSE)), "decompose", "decompose of length 2"),
    list(list(runs, levels = c("Benign", NA)), "levels", "levels with NA"),
    list(list(runs, levels = c("Benign", "Benign")), "levels", "levels with a duplicate"),
    list(list(runs, refusal_patterns = "en-01"), "refusal_patterns", "refusal_patterns as text"),
    list(list(runs, refusal_patterns = own["pattern_id"]), "refusal_patterns", "refusal_patterns without regex"),
    list(list(runs, refusal_patterns = own[0, ]), "refusal_patterns", "refusal_patterns without rows"),
    list(list(runs, refusal_patterns = rbind(own, own[1, ])), "refusal_patterns", "duplicated pattern_id"),
    list(list(runs, refusal_patterns = transform(own, regex = c(NA, own$regex[-1]))), "refusal_patterns", "regex NA"),
    list(list(runs, refusal_patterns = data.frame(pattern_id = c("ok-1", "bad-1"), regex = c("x", "(unclosed"),
                                                stringsAsFactors = FALSE)), c("refusal_patterns", "bad-1"),
         "a regex that does not compile"))
  p <- unlist(lapply(cases, function(k) acc_m4a_error_findings(do.call(acc_m4a_run, k[[1]]), k[[2]], what = k[[3]])))
  acc_m4a_expect_none(p, "K-M4a-1 invalid input")
})
