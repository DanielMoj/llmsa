# docs/05-ausbau-stufe1-2.md §M4a, K-M4a-4: on the two AP1 runs (protected
# files after §M4a Nr. 7) the counts of msa_failures(by = c("model", "prompt",
# "block")) per model, prompt, block and code and, with by = c("model",
# "prompt"), the number of items and of items with at least one content
# failure per model and prompt equal ANK-97; the test fails if a file is
# missing. The files are read only (table runs), the five classes of ANK-69 are
# passed as levels and the default list is used (§M4a Nr. 7.1). The files hold
# model answers verbatim and stay outside the repository; the anchor holds
# counts only. Interpretations: ACC-1 and ACC-16 in
# orchestrator/handoff/M4a/CRITERIA.json.

test_that("K-M4a-4: the two protected AP1 files are present with the SHA-256 of ANK-97", {
  a <- acc_m4a_ank97()
  expect_identical(length(a$runs), 2L, label = "ANK-97 names two runs")
  for (run in a$runs) {
    expect_true(file.exists(file.path(acc_repo_root(), run$file)), label = paste("protected file", run$file, "exists"))
    expect_identical(acc_m4a_ap1_sha(run), run$sha256, label = paste("SHA-256 of", run$file))
  }
})

test_that("K-M4a-4: ANK-97 uses the five classes, the eleven codes and the default list of the spec (construction of the test)", {
  a <- acc_m4a_ank97()
  expect_identical(unlist(a$levels), acc_m4a_classes(), label = "levels of ANK-97 against ANK-69")
  expect_identical(unlist(a$codes), acc_m4a_codes(), label = "codes of ANK-97 against the table of §M4a Nr. 1.1")
  expect_identical(a$refusal_list$sha256, acc_m4a_default_list()$sha256, label = "default list of ANK-97 against §M4a Nr. 2.1")
})

test_that("K-M4a-4: calls per model, prompt, block and code on both AP1 runs equal ANK-97", {
  p <- character()
  for (run in acc_m4a_ank97()$runs) {
    runs <- as_msa_runs(acc_m4a_ap1_table(run))
    what <- sprintf("AP1 run %s, by = c(\"model\", \"prompt\", \"block\")", run$run)
    res <- acc_m4a_result(acc_m4a_run(runs, by = c("model", "prompt", "block"), levels = acc_m4a_classes()), what)
    p <- c(p, res$findings)
    if (!is.null(res$value)) {
      p <- c(p, acc_m4a_anchor_rows_findings(res$value$summary, acc_m4a_records(run$calls), c("model", "prompt", "block"),
                                             c("planned", paste0("n_", acc_m4a_codes())), what))
    }
  }
  acc_m4a_expect_none(p, "K-M4a-4 calls")
})

test_that("K-M4a-4: items and items with a content failure per model and prompt on both AP1 runs equal ANK-97", {
  p <- character()
  for (run in acc_m4a_ank97()$runs) {
    runs <- as_msa_runs(acc_m4a_ap1_table(run))
    what <- sprintf("AP1 run %s, by = c(\"model\", \"prompt\")", run$run)
    res <- acc_m4a_result(acc_m4a_run(runs, by = c("model", "prompt"), levels = acc_m4a_classes()), what)
    p <- c(p, res$findings)
    if (!is.null(res$value)) {
      p <- c(p, acc_m4a_anchor_rows_findings(res$value$summary, acc_m4a_records(run$items), c("model", "prompt"),
                                             c("items", "items_nonevaluable"), what))
    }
  }
  acc_m4a_expect_none(p, "K-M4a-4 items")
})
