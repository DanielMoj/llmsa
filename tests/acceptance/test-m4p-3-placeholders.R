# K-M4p-3: msa_design() gains a last argument placeholders = c("warn", "error",
# "keep"). If a template of `prompts` holds a placeholder (docs/05 §M4p Nr. 3.1:
# "{" name "}", the name starts with a letter and consists of letters, digits,
# "." and "_") whose name is no column of `items`, "warn" gives exactly one
# warning per call that names every such placeholder with its prompt id and
# leaves it in the prompt; "error" ends with a named error of the same content
# and returns no plan; "keep" leaves it without a message. Without such a
# placeholder no stage gives a message. Only templates are checked, never item
# texts (Nr. 3.2); the message refers to placeholders = "keep", the warning
# announces the default "error" for a later version (Nr. 3.3). Expected prompts
# come from the single-pass mini-reference acc_m4p_render() (setup-m4p.R).

acc_m4p_3_stages <- list(warn = "warn", error = "error", keep = "keep", default = NULL)

# The message names every unknown placeholder of every affected prompt and the
# prompt ids, and refers to placeholders = "keep".
acc_m4p_3_expect_content <- function(msg, unknown, label) {
  for (id in names(unknown)) {
    expect_true(acc_m4p_contains(msg, id), label = sprintf("%s: names the prompt id %s (%s)", label, id, msg))
    for (nm in unknown[[id]]) {
      expect_true(acc_m4p_contains(msg, nm), label = sprintf("%s: names the placeholder %s of prompt %s (%s)", label, nm, id, msg))
    }
  }
  expect_true(acc_m4p_contains(msg, "placeholders") && grepl("\\bkeep\\b", msg, perl = TRUE),
              label = sprintf("%s: refers to placeholders = \"keep\" (%s)", label, msg))
}

test_that("K-M4p-3: msa_design() keeps the arguments of v0.2.0 and gains the last argument placeholders = c(\"warn\", \"error\", \"keep\") (ankerRef: ANK-35)", {
  v020 <- acc_m4p_v020()
  expect_identical(acc_signature(msa_design),
                   c(acc_signature(v020$msa_design), list(list(name = "placeholders", default = "c(\"warn\", \"error\", \"keep\")"))))
})

test_that("K-M4p-3: \"warn\" and the default give exactly one warning per call that names every placeholder without column with its prompt id, refers to placeholders = \"keep\", announces the default \"error\" and leaves the placeholder in the prompt", {
  items <- acc_m4p_ph_items()
  v020 <- acc_m4p_v020()
  plan <- v020$msa_design(items, acc_m4p_ph_prompts, models = c(ma = "model-a", mb = "model-b"), reps = 2, blocks = 2,
                          order = "fixed")
  for (stage in c("warn", "default")) {
    res <- acc_m4p_ph_design(acc_m4p_3_stages[[stage]])
    label <- sprintf("stage %s", stage)
    expect_false(acc_m4p_is_error(res$value),
                 label = sprintf("%s: a plan (%s)", label, if (acc_m4p_is_error(res$value)) conditionMessage(res$value) else "ok"))
    if (acc_m4p_is_error(res$value)) next
    expect_identical(res$messages, character(), label = sprintf("%s: messages", label))
    expect_identical(length(res$warnings), 1L,
                     label = sprintf("%s: one warning per call over %d planned calls", label, nrow(plan)))
    msg <- paste(res$warnings, collapse = "\n")
    acc_m4p_3_expect_content(msg, acc_m4p_ph_unknown, label)
    expect_true(acc_m4p_announces(msg, "placeholders", "error"),
                label = sprintf("%s: warning announces the default \"error\" for a later version (%s)", label, msg))
    d <- res$value
    expect_identical(acc_m4p_columns_of(d, acc_m4p_design_keys), acc_m4p_columns_of(plan, acc_m4p_design_keys),
                     label = sprintf("%s: plan rows as in v0.2.0", label))
    expect_identical(as.character(d$prompt), acc_m4p_expected_prompts(d, items, acc_m4p_ph_prompts),
                     label = sprintf("%s: prompts with the unknown placeholders left in place", label))
  }
  # pairing of name and prompt id: one affected prompt per call
  for (id in names(acc_m4p_ph_unknown)) {
    res <- acc_m4p_ph_design("warn", prompts = acc_m4p_ph_prompts[id])
    label <- sprintf("only prompt %s", id)
    expect_identical(length(res$warnings), 1L, label = sprintf("%s: number of warnings", label))
    acc_m4p_3_expect_content(paste(res$warnings, collapse = "\n"), acc_m4p_ph_unknown[id], label)
  }
  # items as a character vector: the columns are item_id and text
  items_b <- c(v1 = "BRCA2 c.68_69del", v2 = "TP53 c.743G>A")
  prompts_b <- c(delta = "Assess {text} against {reference} for {item_id}.")
  res <- acc_m3a_conditions(msa_design(items_b, prompts_b, models = c(m = "model"), reps = 1, order = "fixed",
                                       placeholders = "warn"))
  expect_false(acc_m4p_is_error(res$value), label = "character items: a plan")
  if (!acc_m4p_is_error(res$value)) {
    expect_identical(length(res$warnings), 1L, label = "character items: number of warnings")
    acc_m4p_3_expect_content(paste(res$warnings, collapse = "\n"), list(delta = "reference"), "character items")
    expect_identical(as.character(res$value$prompt),
                     acc_m4p_expected_prompts(res$value, data.frame(item_id = names(items_b), text = unname(items_b),
                                                                    stringsAsFactors = FALSE), prompts_b))
  }
})

test_that("K-M4p-3: \"error\" ends with a named error that names every placeholder without column with its prompt id and refers to placeholders = \"keep\"; no plan, no warning", {
  res <- acc_m4p_ph_design("error")
  expect_true(acc_m4p_is_error(res$value), label = "stage error: the call ends with an error")
  if (acc_m4p_is_error(res$value)) acc_m4p_3_expect_content(conditionMessage(res$value), acc_m4p_ph_unknown, "stage error")
  expect_identical(res$warnings, character(), label = "stage error: warnings")
  expect_identical(res$messages, character(), label = "stage error: messages")
  items_b <- c(v1 = "BRCA2 c.68_69del", v2 = "TP53 c.743G>A")
  res <- acc_m3a_conditions(msa_design(items_b, c(delta = "Assess {text} against {reference}."), models = "m",
                                       placeholders = "error"))
  expect_true(acc_m4p_is_error(res$value), label = "character items, stage error: an error")
  if (acc_m4p_is_error(res$value)) {
    acc_m4p_3_expect_content(conditionMessage(res$value), list(delta = "reference"), "character items, stage error")
  }
})

test_that("K-M4p-3: \"keep\" leaves placeholders without column in the prompt without any message; the plan equals the one of \"warn\"", {
  items <- acc_m4p_ph_items()
  keep <- acc_m4p_ph_design("keep")
  warn <- acc_m4p_ph_design("warn")
  expect_false(acc_m4p_is_error(keep$value), label = "stage keep: a plan")
  expect_identical(keep$notes, character(), label = "stage keep: conditions")
  if (!acc_m4p_is_error(keep$value)) {
    expect_identical(as.character(keep$value$prompt), acc_m4p_expected_prompts(keep$value, items, acc_m4p_ph_prompts))
    expect_false(acc_m4p_is_error(warn$value))
    if (!acc_m4p_is_error(warn$value)) {
      expect_identical(acc_m4p_columns_of(keep$value, c(acc_m4p_design_keys, "prompt")),
                       acc_m4p_columns_of(warn$value, c(acc_m4p_design_keys, "prompt")))
    }
  }
})

test_that("K-M4p-3: without a placeholder that names no column no stage gives a message, also with braces that are no placeholder in templates and with placeholders in item texts (Nr. 3.1, 3.2; ankerRef: ANK-69)", {
  json <- acc_anchor("ANK-69")$value$templates$json
  items <- data.frame(item_id = c("a1", "a2"),
                      text = c("see {gene_symbol} and {Zone2}", "{unknown} {{text}} {item_id}"),
                      gene = c("PAH", "{GENE}"), hgvs = c("NM_000277.2:c.1A>G", "{tissue.type}"),
                      stringsAsFactors = FALSE)
  prompts <- c(json = json,
               braces = "Braces {} {1abc} {_x} {a-b} { text} {text } {.x} {{text}} and {item_id}: {text}",
               plain = "No placeholder at all.")
  for (stage in names(acc_m4p_3_stages)) {
    args <- list(items, prompts, models = c(ma = "model-a"), reps = 2, order = "fixed")
    if (!is.null(acc_m4p_3_stages[[stage]])) args$placeholders <- acc_m4p_3_stages[[stage]]
    res <- acc_m3a_conditions(do.call(msa_design, args))
    label <- sprintf("stage %s", stage)
    expect_false(acc_m4p_is_error(res$value),
                 label = sprintf("%s: a plan (%s)", label, if (acc_m4p_is_error(res$value)) conditionMessage(res$value) else "ok"))
    expect_identical(res$notes, character(), label = sprintf("%s: conditions", label))
    if (!acc_m4p_is_error(res$value)) {
      expect_identical(as.character(res$value$prompt), acc_m4p_expected_prompts(res$value, items, prompts),
                       label = sprintf("%s: prompts", label))
    }
  }
})
