# CRAN limits the time a package check may take. Blocks that call
# skip_in_cran_like_check() are therefore not run when the package is checked
# the way CRAN checks it: inside `R CMD check` and without NOT_CRAN=true.
# Everywhere else they run: under testthat::test_dir() and devtools, with or
# without NOT_CRAN, and in `R CMD check` with NOT_CRAN=true (ADR-067).
#
# testthat::skip_on_cran() is not used for this. It skips in every
# non-interactive session without NOT_CRAN, hence also in test runs outside
# `R CMD check` that do not set the variable.
#
# `R CMD check` sets _R_CHECK_PACKAGE_NAME_ for the package under check, and
# the process that runs the tests inherits it (check_pkg() in tools). NOT_CRAN
# is read the way testthat reads it.
in_cran_like_check <- function() {
  in_check <- nzchar(Sys.getenv("_R_CHECK_PACKAGE_NAME_"))
  not_cran <- isTRUE(as.logical(Sys.getenv("NOT_CRAN")))
  in_check && !not_cran
}

skip_in_cran_like_check <- function(why = "Long-running test") {
  testthat::skip_if(in_cran_like_check(),
                    paste0(why, "; not run in CRAN-like checks (set NOT_CRAN=true to run)"))
}
