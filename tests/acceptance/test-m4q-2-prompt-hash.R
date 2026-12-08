# K-M4q-2 (docs/05-ausbau-stufe1-2.md, §M4q Nr. 2): prompt_hash in the return
# of msa_run() is, for every prompt, the MD5 of the bytes of the prompt in UTF-8
# with exactly one appended LF (0x0A); line breaks in the prompt enter
# unchanged. Two routes (Nr. 2.3): tools::md5sum() of a file written with
# writeBin() and digest::digest(serialize = FALSE) of the raw vector
# (acc_m4q_md5_file(), acc_m4q_md5_digest()); under Linux also hash_text() of
# done/M4p (ANK-36) as mini-reference. Prompts and items are test parameters
# (acc_m4q_hash_prompts, acc_m4q_hash_items()).

test_that("K-M4q-2: prompt_hash is the MD5 of the prompt in UTF-8 and one LF, for ASCII, non-ASCII and embedded line breaks", {
  items <- acc_m4q_hash_items()
  design <- msa_design(items, acc_m4q_hash_prompts, models = c(mh = "model-h"), reps = 1, blocks = 1, order = "fixed")
  prompts <- as.data.frame(design)$prompt
  utf8 <- enc2utf8(prompts)
  non_ascii <- grepl("[^\\x00-\\x7F]", utf8, perl = TRUE)
  expect_true(any(!non_ascii & !grepl("[\r\n]", utf8)) && any(non_ascii) && any(grepl("\n", utf8, fixed = TRUE)) &&
                any(grepl("\r\n", utf8, fixed = TRUE)) && any(grepl("\r[^\n]", utf8, perl = TRUE)) &&
                any(Encoding(items$text) == "latin1"),
              label = "test input: prompts with ASCII text only, with characters outside ASCII, with LF, CRLF and CR, and a latin1 item")
  seen <- character()
  backend <- function(prompt, model, row) {
    seen[[paste(row$block, row$position)]] <<- prompt
    "ok"
  }
  res <- acc_m3a_conditions(msa_run(design, backend, verbose = FALSE))
  expect_false(inherits(res$value, "error"),
               label = sprintf("msa_run() with a function backend (%s)",
                               if (inherits(res$value, "error")) conditionMessage(res$value) else "ok"))
  if (inherits(res$value, "error")) return(invisible())
  runs <- as.data.frame(res$value)
  key_runs <- paste(runs$block, runs$position)
  key_design <- paste(design$block, design$position)
  expect_true(setequal(key_runs, key_design) && length(key_runs) == length(key_design),
              label = "one run per row of the design")
  expected <- prompts[match(key_runs, key_design)]
  expect_identical(enc2utf8(unname(seen[key_runs])), enc2utf8(expected), label = "the backend received the prompts of the design")
  by_file <- vapply(expected, acc_m4q_md5_file, "", USE.NAMES = FALSE)
  by_digest <- vapply(expected, acc_m4q_md5_digest, "", USE.NAMES = FALSE)
  expect_identical(by_file, by_digest, label = "the two routes of Nr. 2.3 agree")
  got <- as.character(runs$prompt_hash)
  wrong <- which(got != by_file | is.na(got))
  expect_identical(wrong, integer(),
                   label = sprintf("runs whose prompt_hash is not the MD5 of prompt + LF (e.g. %s)",
                                   paste(vapply(utils::head(wrong, 3L), function(i) {
                                     sprintf("%s: %s, expected %s", encodeString(expected[i], quote = "\""), got[i], by_file[i])
                                   }, ""), collapse = "; ")))
  if (acc_m4q_is_linux()) {
    helper <- acc_m4q_m4p()$hash_text
    by_m4p <- vapply(expected, helper, "", USE.NAMES = FALSE)
    expect_identical(got, by_m4p, label = "prompt_hash equals hash_text() of done/M4p under Linux (Nr. 2.1, 2.3)")
  }
})

test_that("K-M4q-2: line breaks enter unchanged: prompts that differ only in their line breaks have different hashes", {
  items <- data.frame(item_id = "h_one", text = "same text", stringsAsFactors = FALSE)
  prompts <- c(lf = "a\nb {text}", crlf = "a\r\nb {text}", cr = "a\rb {text}", none = "ab {text}", trailing = "ab {text}\n")
  design <- msa_design(items, prompts, models = c(mh = "model-h"), reps = 1, blocks = 1, order = "fixed")
  runs <- as.data.frame(msa_run(design, function(prompt, model, row) "ok", verbose = FALSE))
  rendered <- design$prompt[match(paste(runs$block, runs$position), paste(design$block, design$position))]
  expect_identical(as.character(runs$prompt_hash), vapply(rendered, acc_m4q_md5_digest, "", USE.NAMES = FALSE),
                   label = "prompt_hash of prompts that differ only in line breaks")
  expect_identical(anyDuplicated(runs$prompt_hash), 0L, label = "five different prompts, five different hashes")
})
