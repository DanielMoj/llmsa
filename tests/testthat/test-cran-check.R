test_that("blocks are skipped for CRAN only inside R CMD check without NOT_CRAN=true", {
  vars <- c("_R_CHECK_PACKAGE_NAME_", "NOT_CRAN")
  old <- Sys.getenv(vars, unset = NA_character_)
  set <- function(values) {
    for (i in seq_along(vars)) {
      if (is.na(values[[i]])) Sys.unsetenv(vars[i]) else
        do.call(Sys.setenv, stats::setNames(list(values[[i]]), vars[i]))
    }
  }
  on.exit(set(old), add = TRUE)
  # Each case: _R_CHECK_PACKAGE_NAME_, NOT_CRAN, whether the block is skipped.
  cases <- list(
    list(NA, NA, FALSE),           # test_dir() without NOT_CRAN
    list(NA, "true", FALSE),       # test_dir() with NOT_CRAN=true, devtools::test()
    list(NA, "false", FALSE),
    list("llmsa", NA, TRUE),       # R CMD check as on CRAN
    list("llmsa", "false", TRUE),
    list("llmsa", "true", FALSE),  # R CMD check with NOT_CRAN=true, devtools::check()
    list("llmsa", "TRUE", FALSE)
  )
  for (case in cases) {
    set(case[1:2])
    label <- sprintf("_R_CHECK_PACKAGE_NAME_=%s, NOT_CRAN=%s", case[[1]], case[[2]])
    expect_identical(in_cran_like_check(), case[[3]], label = label)
    signal <- tryCatch(skip_in_cran_like_check(), skip = function(cond) conditionMessage(cond))
    if (case[[3]]) {
      expect_identical(signal, "Reason: Long-running test; not run in CRAN-like checks (set NOT_CRAN=true to run)",
                       label = label)
    } else {
      expect_null(signal, label = label)
    }
  }
})
