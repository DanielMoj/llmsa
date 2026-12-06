test_that("item normalization generates stable ids and preserves column types", {
  expect_identical(llmsa:::as_items(c("a", "b")),
                   data.frame(item_id = c("I001", "I002"), text = c("a", "b")))
  expect_identical(llmsa:::as_items(c(custom = "a", "b", last = "c")),
                   data.frame(item_id = c("custom", "I002", "last"), text = c("a", "b", "c")))
  items <- data.frame(text = factor(c("x", "y")), count = c(2L, 3L), active = c(TRUE, FALSE))
  expected <- items
  expected$item_id <- c("I001", "I002")
  expect_identical(llmsa:::as_items(items), expected)
  items$item_id <- c(10L, 20L)
  expected$item_id <- c("10", "20")
  expect_identical(llmsa:::as_items(items), expected)
  items$item_id <- factor(c("b", "a"))
  expected$item_id <- c("b", "a")
  expect_identical(llmsa:::as_items(items), expected)
})

test_that("item normalization has exact public diagnostics", {
  # Own-output contracts, not empirical reference values.
  for (bad in list(NULL, 1:2, list(text = "x"))) {
    rework_error(llmsa:::as_items(bad),
                 "`items` must be a character vector or a data.frame with columns `item_id` and `text`.")
  }
  rework_error(llmsa:::as_items(data.frame(item_id = "a")),
               "`items` needs a `text` column (the content inserted into the prompt).")
  rework_error(llmsa:::as_items(c(a = "x", a = "y")), "`item_id` must be unique.")
  rework_error(llmsa:::as_items(data.frame(item_id = c(1L, 1L), text = c("x", "y"))),
               "`item_id` must be unique.")
})

test_that("named-vector normalization fills only unnamed entries and reports its argument", {
  expect_identical(llmsa:::as_named(c("x", "y"), "prompt"), c(P1 = "x", P2 = "y"))
  expect_identical(llmsa:::as_named(c(custom = "x", "y", last = "z"), "variant"),
                   c(custom = "x", V2 = "y", last = "z"))
  expect_identical(llmsa:::as_named(c("m1", "m2"), "model", default = "value"), c(m1 = "m1", m2 = "m2"))
  expect_identical(llmsa:::as_named(c(custom = "m1", "m2"), "model", default = "value"),
                   c(custom = "m1", m2 = "m2"))
  for (prefix in c("prompt", "model")) {
    for (bad in list(NULL, character(), 1:2, list("x"))) {
      rework_error(llmsa:::as_named(bad, prefix),
                   sprintf("`%s` must be a non-empty character vector.", prefix))
    }
    rework_error(llmsa:::as_named(c(a = "x", a = "y"), prefix),
                 sprintf("names of `%s` must be unique.", prefix))
  }
})

test_that("required-column checks preserve order and return invisible TRUE", {
  x <- data.frame(present = 1L)
  rework_error(llmsa:::stop_if_missing_cols(x, c("second", "present", "first")),
               "data is missing required column(s): second, first")
  rework_error(llmsa:::stop_if_missing_cols(x, c("second", "first"), what = "measurements"),
               "measurements is missing required column(s): second, first")
  out <- withVisible(llmsa:::stop_if_missing_cols(x, "present"))
  expect_identical(out, list(value = TRUE, visible = FALSE))
})

test_that("text hashes cover the exact native line bytes", {
  skip_if_not_installed("digest")
  # writeLines() uses native text line endings. These bytes are formed
  # independently of hash_text(); no reference digest is stored.
  bytes <- charToRaw(if (.Platform$OS.type == "windows") "a\r\nb\r\n" else "a\nb\n")
  expected <- digest::digest(bytes, algo = "md5", serialize = FALSE)
  expect_identical(llmsa:::hash_text(c("a", "b")), expected)
  expect_false(identical(llmsa:::hash_text("ab"), expected))
})
