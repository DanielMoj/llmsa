# K-M4q-1 (docs/05-ausbau-stufe1-2.md, §M4q Nr. 1): msa_design() ends with a
# named error and returns no plan when a template in `prompts` is NA or uses a
# column of `items` whose value is missing for at least one item. The message
# names the prompt ids in the first case and, per prompt id, the columns and the
# affected item ids in the second (beyond ten affected items the first ten and
# their number). Missing values in unused columns change nothing; every other
# input gives the plan of done/M4p (ANK-36). Expected names come from the
# mini-reference acc_m4q_missing() (setup-m4q.R); inputs are test parameters.
# Interpretations: orchestrator/handoff/M4q/CRITERIA.json, ACC-n.

test_that("K-M4q-1: a missing template ends with a named error that names its prompt ids, in every stage of placeholders", {
  items <- acc_m4q_items(complete = TRUE)
  named <- c(ok_first = "Classify {text}.", tpl_gone = NA_character_, ok_last = "Gene {gene_sym}: {text}")
  for (stage in acc_m4q_stages) {
    acc_m4q_expect_missing_error(acc_m4q_design(items, named, stage), items, named,
                                 what = sprintf("template tpl_gone missing, %s", acc_m4q_stage_label(stage)),
                                 absent = c("ok_first", "ok_last"))
  }
  unnamed <- c("Classify {text}.", NA_character_, NA_character_)
  acc_m4q_expect_missing_error(acc_m4q_design(items, unnamed), items, unnamed,
                               what = "unnamed templates, the second and third missing (prompt ids P2, P3)")
  only <- NA_character_
  acc_m4q_expect_missing_error(acc_m4q_design(items, only), items, only, what = "the only template missing (prompt id P1)")
  # Nr. 1.1: checked before the diagnosis of unknown placeholders, also in the
  # stage "error", and no warning before the error in the stage "warn".
  mixed <- c(ok_unknown = "Classify {text} in {tissue_type}.", tpl_gone = NA_character_)
  for (stage in acc_m4q_stages) {
    acc_m4q_expect_missing_error(acc_m4q_design(items, mixed, stage), items, mixed,
                                 what = sprintf("template missing next to an unknown placeholder, %s", acc_m4q_stage_label(stage)))
  }
})

test_that("K-M4q-1: a missing value in a used column of each type ends with a named error that names prompt id, column and item", {
  items <- acc_m4q_items()
  cases <- list(
    character = c(pr_char = "Gene {gene_sym}: classify {text}."),
    double = c(pr_dbl = "Dose {dose_mg} mg for {text}"),
    double_nan = c(pr_nan = "Concentration {conc_um} uM"),
    integer = c(pr_int = "Count {count_n} for {text}"),
    logical = c(pr_lgl = "Flag {flag_ok};{empty_s}"),
    factor = c(pr_fct = "Tier {tier_lv} of {text}"))
  for (type in names(cases)) {
    prompts <- cases[[type]]
    exp <- acc_m4q_expected_names(items, prompts)
    others <- setdiff(acc_m4q_item_ids(), exp$required)
    for (stage in acc_m4q_stages) {
      acc_m4q_expect_missing_error(acc_m4q_design(items, prompts, stage), items, prompts,
                                   what = sprintf("%s column missing at one item, %s", type, acc_m4q_stage_label(stage)),
                                   absent = c(others, "note_x"))
    }
  }
})

test_that("K-M4q-1: with several prompts the message names per prompt id the columns and the affected items, also next to an unknown placeholder", {
  items <- acc_m4q_items()
  prompts <- c(alpha_pr = "Gene {gene_sym} at dose {dose_mg}: {text}", beta_pr = "Flag {flag_ok}",
               gamma_pr = "Plain {text} with {empty_s}")
  for (stage in acc_m4q_stages) {
    acc_m4q_expect_missing_error(acc_m4q_design(items, prompts, stage, models = c(ma = "model-a", mb = "model-b"),
                                                reps = 2, blocks = 2, order = "random", seed = 7L),
                                 items, prompts, what = sprintf("three prompts, two affected, %s", acc_m4q_stage_label(stage)),
                                 absent = c("gamma_pr", "var_A1", "var_D4", "note_x"))
  }
  unknown <- c(prompts, delta_pr = "Unknown {tissue_type} placeholder for {text}")
  for (stage in acc_m4q_stages) {
    acc_m4q_expect_missing_error(acc_m4q_design(items, unknown, stage), items, unknown,
                                 what = sprintf("missing used values next to an unknown placeholder, %s", acc_m4q_stage_label(stage)),
                                 absent = c("gamma_pr", "var_A1", "var_D4", "note_x"))
  }
})

test_that("K-M4q-1: substitution sites (ADR-062 Nr. 13) decide which columns a template uses", {
  items <- acc_m4q_items_tricky()
  used <- list(
    c(pq_json = "Answer as {\"tier\": \"{gene symbol}\"} only."),
    c(pq_nest = "Nested {{1st}} value"),
    c(pq_under = "Under {_x}."),
    c(pq_dash = "Dash {a-b}."),
    c(pq_size = "Size {Größe}."))
  ids <- items$item_id
  for (prompts in used) {
    exp <- acc_m4q_expected_names(items, prompts)
    acc_m4q_expect_missing_error(acc_m4q_design(items, prompts), items, prompts,
                                 what = sprintf("template %s", encodeString(prompts[[1]], quote = "\"")),
                                 absent = setdiff(ids, exp$required))
  }
  unused <- c(pq_none = paste("Spaced { a-b} and {1st } and {GENE SYMBOL} and {\"classification\": \"<tier>\"}",
                              "and {{ _x }} and {größe} for {text}"))
  for (stage in list(NULL, "warn", "keep")) {
    acc_m4q_expect_as_m4p(items, unused, sprintf("no substitution site of a column with missing values, %s", acc_m4q_stage_label(stage)),
                          stage = stage)
  }
})

test_that("K-M4q-1: beyond ten affected items the message names the first ten item ids and their number", {
  many <- data.frame(item_id = sprintf("row_%02d", 1:15), text = sprintf("variant %d", 1:15),
                     hgvs_c = ifelse(1:15 %in% c(3L, 8L), "c.1A>G", NA_character_), stringsAsFactors = FALSE)
  prompts <- c(pr_many = "Variant {hgvs_c} of {text}")
  exp <- acc_m4q_expected_names(many, prompts)
  expect_identical(exp$counts, 13L, label = "test input: thirteen affected items")
  acc_m4q_expect_missing_error(acc_m4q_design(many, prompts), many, prompts, what = "thirteen affected items",
                               absent = c("row_03", "row_08"))
  ten <- data.frame(item_id = sprintf("row_%02d", 1:12), text = sprintf("variant %d", 1:12),
                    hgvs_c = ifelse(1:12 > 10L, "c.1A>G", NA_character_), stringsAsFactors = FALSE)
  acc_m4q_expect_missing_error(acc_m4q_design(ten, prompts), ten, prompts, what = "exactly ten affected items",
                               absent = c("row_11", "row_12"))
})

test_that("K-M4q-1: items given as a character vector with a missing text end with a named error", {
  named <- c(cv_one = "NM_000277.2:c.1A>G", cv_two = NA_character_, cv_three = "NM_000546.6:c.743G>A")
  prompts <- c(pc_cls = "Classify {text}.")
  acc_m4q_expect_missing_error(acc_m4q_design(named, prompts), named, prompts, what = "named character items",
                               absent = c("cv_one", "cv_three"))
  unnamed <- c("NM_000277.2:c.1A>G", NA_character_)
  acc_m4q_expect_missing_error(acc_m4q_design(unnamed, prompts), unnamed, prompts,
                               what = "unnamed character items (item ids I001, I002)", absent = "I001")
  acc_m4q_expect_as_m4p(named, c(pc_fixed = "A fixed prompt without fields."),
                        "character items with a missing text that no template uses")
})

test_that("K-M4q-1: missing values in unused columns and empty strings change nothing: the plan is as after M4p", {
  items <- acc_m4q_items(complete = TRUE)
  items$dose_mg[2] <- NA
  items$conc_um[1] <- NaN
  prompts <- c(ok_text = "Classify {text} ({empty_s}).", ok_ids = "{item_id}: {gene_sym}", ok_plain = "No fields at all.")
  for (stage in acc_m4q_stages) {
    acc_m4q_expect_as_m4p(items, prompts, sprintf("unused columns with missing values, fixed order, %s", acc_m4q_stage_label(stage)),
                          stage = stage)
  }
  acc_m4q_expect_as_m4p(items, prompts, "unused columns with missing values, random order with seed, two blocks",
                        models = c(ma = "model-a", mb = "model-b"), reps = 2, blocks = 2, order = "random", seed = 20261209L)
  text_na <- items
  text_na$gene_sym <- c("NA", "", "TP53", "NA", "DMD")
  acc_m4q_expect_as_m4p(text_na, prompts, "used character values \"NA\" and \"\" (not missing)")
  acc_m4q_expect_as_m4p(items, c(ok_unknown = "Classify {text} in {tissue_type}."),
                        "unused missing values next to an unknown placeholder, placeholders not passed")
})

test_that("K-M4q-1: random templates (ANK-TOL.parser_cases): plan as after M4p without, named error with a missing used value", {
  cases <- acc_m4q_group_cases()
  m4p <- acc_m4q_m4p()
  differ <- integer()
  failed <- character()
  broken <- 0L
  for (k in seq_along(cases)) {
    cs <- cases[[k]]
    got <- acc_m3a_conditions(acc_m4p_plan(msa_design, list(items = cs$valid, prompts = cs$prompts)))
    ref <- acc_m3a_conditions(acc_m4p_plan(m4p$msa_design, list(items = cs$valid, prompts = cs$prompts)))
    if (inherits(ref$value, "error")) stop("acceptance: done/M4p fails for random group ", k, call. = FALSE)
    if (!identical(got$value, ref$value) || !identical(got$warnings, ref$warnings)) differ <- c(differ, k)
    if (is.null(cs$broken)) next
    broken <- broken + 1L
    exp <- acc_m4q_expected_names(cs$broken, cs$prompts)
    res <- acc_m3a_conditions(acc_m4p_plan(msa_design, list(items = cs$broken, prompts = cs$prompts)))
    ok <- inherits(res$value, "error") && !length(res$warnings) &&
      !length(setdiff(exp$required, acc_m4q_named_in(exp$required, conditionMessage(res$value))))
    if (!ok) {
      failed <- c(failed, sprintf("group %d: %s", k, if (inherits(res$value, "error")) conditionMessage(res$value) else "no error"))
    }
  }
  expect_identical(differ, integer(),
                   label = sprintf("random groups (%d templates) whose plan or warnings differ from done/M4p",
                                   sum(vapply(cases, function(cs) length(cs$prompts), 0L))))
  expect_gt(broken, length(cases) / 2)
  expect_identical(utils::head(failed, 3L), character(),
                   label = sprintf("random groups with a missing used value without a named error (%d of %d)", length(failed), broken))
  braces <- acc_m4p_design_groups(TRUE)
  differ <- integer()
  for (k in seq_along(braces)) {
    got <- acc_m3a_conditions(acc_m4p_plan(msa_design, braces[[k]]))
    ref <- acc_m3a_conditions(acc_m4p_plan(m4p$msa_design, braces[[k]]))
    if (!identical(got$value, ref$value) || !identical(got$warnings, ref$warnings)) differ <- c(differ, k)
  }
  expect_identical(differ, integer(), label = "random groups with braces in field values whose plan differs from done/M4p")
})
