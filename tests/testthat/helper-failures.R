# Small synthetic calls, never recorded responses or numerical reference data.
failures_test_runs <- function(n = 4L) {
  data.frame(run_id = sprintf("call-%d", seq_len(n)), item_id = sprintf("item-%d", seq_len(n)),
             prompt_id = rep.int("p", n), model_id = rep.int("m", n),
             rep = rep.int(1L, n), value = rep.int("valid", n), stringsAsFactors = FALSE)
}

failures_test_conditions <- function(expr) {
  warnings <- messages <- list()
  value <- tryCatch(withCallingHandlers(expr,
    warning = function(w) { warnings[[length(warnings) + 1L]] <<- w; invokeRestart("muffleWarning") },
    message = function(m) { messages[[length(messages) + 1L]] <<- m; invokeRestart("muffleMessage") }),
    error = identity)
  list(value = value, warnings = warnings, messages = messages)
}

failures_test_error <- function(expr, argument, number = NULL) {
  got <- failures_test_conditions(expr)
  testthat::expect_s3_class(got$value, "error")
  testthat::expect_length(got$warnings, 0L)
  testthat::expect_length(got$messages, 0L)
  if (!inherits(got$value, "error")) return(invisible(got))
  testthat::expect_null(conditionCall(got$value))
  for (name in argument) testthat::expect_match(conditionMessage(got$value), name, fixed = TRUE)
  if (!is.null(number)) {
    testthat::expect_match(conditionMessage(got$value), sprintf("(^|[^0-9])%d([^0-9]|$)", number))
  }
  invisible(got)
}

failures_test_min_events <- function() {
  testthat::skip_if_not_installed("jsonlite")
  roots <- c(Sys.getenv("REPO_ROOT", ""), testthat::test_path("..", ".."))
  paths <- file.path(roots[nzchar(roots)], "reference", "anchors", "ANK-TOL.json")
  paths <- paths[file.exists(paths)]
  # The source checkout holds the reference itself; an installed package holds
  # the copy that belongs to its validation files.
  if (!length(paths)) {
    paths <- system.file("validation", "numeric", "anchors", "ANK-TOL.json", package = "llmsa")
    if (!nzchar(paths)) stop("The installed copy of the event-count reference is missing.", call. = FALSE)
  }
  anchor <- jsonlite::fromJSON(paths[1L], simplifyVector = FALSE)
  value <- anchor$value$decompose_min_events$events_per_parameter
  stopifnot(identical(anchor$id, "ANK-TOL"), is.numeric(value), length(value) == 1L, value > 0)
  as.integer(value)
}

failures_test_binary <- function(multiplier) {
  d <- expand.grid(item_id = paste0("i", seq_len(2L * multiplier)),
                    prompt_id = c("p1", "p2"), model_id = c("m1", "m2"),
                    KEEP.OUT.ATTRS = FALSE, stringsAsFactors = FALSE)
  item <- match(d$item_id, unique(d$item_id))
  event <- (item + match(d$prompt_id, c("p1", "p2")) + match(d$model_id, c("m1", "m2"))) %% 2L == 0L
  event[item == 1L] <- FALSE
  event[item == 2L] <- TRUE
  d$rep <- 1L
  d$run_id <- paste0("b", seq_len(nrow(d)))
  d$value <- ifelse(event, NA_character_, "valid")
  d$response <- ifelse(event, "unreadable", "valid")
  d
}
