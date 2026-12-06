# Small synthetic designs; exact text checks below are presentation contracts.
test_that("design summary and print preserve the complete display and invisible object", {
  old_options <- options(width = 180)
  on.exit(options(old_options), add = TRUE)
  d <- msa_design(c(a = "x", b = "y"),
                  c(p39 = strrep("a", 39), p40 = strrep("b", 40), p41 = strrep("c", 41)),
                  c(first = "ma", second = "mb"), reps = 1, order = "fixed")
  header <- c("Crossed precision study for an LLM pipeline",
              "  items (parts):      2",
              "  prompt variants:    3  [p39, p40, p41]",
              "  models:             2  [first, second]",
              "  replicates/block:   1",
              "  blocks (sessions):  1",
              "  planned calls:      12")
  summary_text <- capture.output({
    visible <- withVisible(summary(d))
    cat("after-summary\n")
  })
  expect_identical(summary_text, c(header, "after-summary"))
  expect_identical(visible$value, d)
  expect_false(visible$visible)

  # Construct the displayed rows from the crossing, not from print(d).
  rows <- data.frame(block = rep(1L, 8), position = 1:8,
                     item_id = c(rep("a", 6), rep("b", 2)),
                     prompt_id = rep(c("p39", "p40", "p41", "p39"), each = 2),
                     model_id = rep(c("first", "second"), 4), rep = rep(1L, 8),
                     prompt = rep(c(strrep("a", 39), strrep("b", 40),
                                    paste0(strrep("c", 40), "..."), strrep("a", 39)), each = 2),
                     model = rep(c("ma", "mb"), 4), stringsAsFactors = FALSE)
  for (n in c(6L, 8L)) {
    printed <- capture.output({
      visible <- if (n == 6L) withVisible(print(d)) else withVisible(print(d, n = n))
      cat("after-print\n")
    })
    expected <- c(header, "", "First rows (prompt text truncated):",
                  capture.output(print(rows[seq_len(n), ], row.names = FALSE)), "after-print")
    expect_identical(printed, expected)
    expect_identical(visible$value, d)
    expect_false(visible$visible)
  }
})

test_that("design rejects invalid replication counts and models with exact diagnostics", {
  for (bad in list(0, 0.5, "2")) {
    rework_error(msa_design("x", "{text}", "m", reps = bad), "`reps` must be >= 1.")
    rework_error(msa_design("x", "{text}", "m", blocks = bad), "`blocks` must be >= 1.")
  }
  for (bad in list(1, character(), NULL)) {
    rework_error(msa_design("x", "{text}", bad), "`model` must be a non-empty character vector.")
  }
  d <- msa_design("x", "{text}", "m", reps = 1, blocks = 1, order = "fixed")
  expect_identical(d$rep, 1L)
  expect_identical(d$block, 1L)
  expect_identical(d$prompt_id, "P1")
  expect_identical(d$model_id, "m")
})

test_that("design randomization follows independent sample.int permutations for each block", {
  # Test seed 77, Mersenne-Twister / Inversion / Rejection.
  old_kind <- RNGkind()
  old_seed <- if (exists(".Random.seed", globalenv(), inherits = FALSE)) get(".Random.seed", globalenv()) else NULL
  on.exit({
    do.call(RNGkind, as.list(old_kind))
    if (is.null(old_seed)) {
      if (exists(".Random.seed", globalenv(), inherits = FALSE)) rm(".Random.seed", envir = globalenv())
    } else assign(".Random.seed", old_seed, globalenv())
  }, add = TRUE)
  RNGkind("Mersenne-Twister", "Inversion", "Rejection")
  args <- list(items = c(a = "x", b = "y", c = "z"), prompts = c(p = "{text}", q = "{item_id}"),
               models = c(first = "m1", second = "m2"), reps = 2, blocks = 2)
  fixed <- do.call(msa_design, c(args, list(order = "fixed")))
  set.seed(77)
  permutations <- lapply(1:2, function(b) sample.int(24L))
  randomized <- do.call(msa_design, c(args, list(order = "random", seed = 77)))
  keys <- c("block", "item_id", "prompt_id", "model_id", "rep", "prompt", "model")
  for (b in 1:2) {
    selected <- which(fixed$block == b)[permutations[[b]]]
    for (key in keys) expect_identical(randomized[[key]][randomized$block == b], fixed[[key]][selected])
    expect_identical(randomized$position[randomized$block == b], 1:24)
  }
  expect_false(identical(randomized$item_id, fixed$item_id))
})
