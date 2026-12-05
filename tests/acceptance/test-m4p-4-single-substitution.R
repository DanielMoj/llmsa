# K-M4p-4: msa_design() replaces every placeholder of a template whose name is a
# column of `items` exactly once by the field value of the item; inserted text
# is not searched again, so a string {column} inside a field value stands
# unchanged in the prompt. For the templates and items generated after docs/05
# §M4p Nr. 4.1 (number and seed from ANK-TOL.parser_cases; no braces in field
# values) and for the fixed template of Nr. 4.2 (the json template of ANK-69:
# two column placeholders and a literal JSON object) every prompt is byte-equal
# to v0.2.0: to msa_design() of the tag and, as second evidence (Nr. 4.3), to
# render_prompt() of the tag (ANK-35). The single-pass mini-reference
# acc_m4p_render() (setup-m4p.R) gives the expected prompts, also for field
# values with braces (Nr. 4.4). Missing field values are not part of the inputs
# (BL-153, ACC-6).

# Product plan and plan of v0.2.0 for one group of templates, with the prompts of
# render_prompt() of v0.2.0 (`render = TRUE`) or of the mini-reference
# (`mini = TRUE`) for every row.
acc_m4p_4_group <- function(g, v020, render = FALSE, mini = FALSE) {
  res <- acc_m3a_conditions(acc_m4p_plan(msa_design, g))
  plan <- acc_m4p_plan(v020$msa_design, g)
  fields <- acc_m4p_row_fields(plan, g$items)
  templates <- unname(g$prompts[plan$prompt_id])
  each <- function(f) vapply(seq_along(templates), function(i) f(templates[[i]], fields[[i]]), "")
  list(res = res, plan = plan, render = if (render) each(v020$render_prompt), mini = if (mini) each(acc_m4p_render))
}

acc_m4p_4_values <- function(groups) {
  unlist(lapply(groups, function(g) unlist(lapply(g$items, as.character), use.names = FALSE)), use.names = FALSE)
}

# Counts groups with failures of one kind and shows the first examples.
acc_m4p_4_report <- function(failures, what) {
  bad <- Filter(Negate(is.null), failures)
  expect_identical(length(bad), 0L,
                   label = sprintf("%s: groups with differences (first: %s)", what, paste(utils::head(unlist(bad), 3L), collapse = " || ")))
}

acc_m4p_4_show_row <- function(g, r, i, got, want) {
  sprintf("prompt %s, item %s: got %s, expected %s", r$plan$prompt_id[i], r$plan$item_id[i],
          encodeString(got[i], quote = "\""), encodeString(want[i], quote = "\""))
}

test_that("K-M4p-4: on the templates and items of Nr. 4.1 every prompt is byte-equal to msa_design() and render_prompt() of v0.2.0, without message (ankerRef: ANK-TOL.parser_cases, ANK-35)", {
  groups <- acc_m4p_design_groups(FALSE)
  expect_identical(sum(vapply(groups, function(g) length(g$prompts), 0L)), acc_m3d_parser_n())
  # generator: no braces in field values; templates without placeholder, with a repeated one, with item_id and
  # text; further columns of every type; backslash, dollar sign and non-ASCII text in field values
  values <- acc_m4p_4_values(groups)
  expect_false(any(grepl("[{}]", values)), label = "generator: field values without braces")
  templates <- unlist(lapply(groups, `[[`, "prompts"), use.names = FALSE)
  ph <- lapply(templates, acc_m4p_placeholders)
  expect_true(any(lengths(ph) == 0L) && any(vapply(ph, anyDuplicated, 0L) > 0L) &&
                any(vapply(ph, function(p) "item_id" %in% p, NA)) && any(vapply(ph, function(p) "text" %in% p, NA)),
              label = "generator: templates without placeholder, with a repeated placeholder, with {item_id} and {text}")
  types <- unique(unlist(lapply(groups, function(g) vapply(g$items[setdiff(names(g$items), c("item_id", "text"))],
                                                         function(col) class(col)[1], ""))))
  expect_true(all(c("character", "integer", "numeric", "logical", "factor") %in% types),
              label = sprintf("generator: further columns of every type (found: %s)", paste(types, collapse = ", ")))
  expect_true(any(grepl("\\", values, fixed = TRUE)) && any(grepl("$", values, fixed = TRUE)) &&
                any(grepl("[^\\x01-\\x7f]", values, perl = TRUE)),
              label = "generator: field values with backslash, dollar sign and non-ASCII characters")
  v020 <- acc_m4p_v020()
  out <- lapply(groups, acc_m4p_4_group, v020 = v020, render = TRUE)
  acc_m4p_4_report(Map(function(g, r) {
    if (acc_m4p_is_error(r$res$value)) return(conditionMessage(r$res$value))
    if (length(r$res$notes)) return(paste("condition:", r$res$notes[1]))
    NULL
  }, groups, out), "msa_design(): errors, warnings and messages")
  ok <- vapply(out, function(r) !acc_m4p_is_error(r$res$value), NA)
  if (any(ok)) {
    acc_m4p_4_report(Map(function(g, r) {
      if (!identical(acc_m4p_columns_of(r$res$value, acc_m4p_design_keys), acc_m4p_columns_of(r$plan, acc_m4p_design_keys))) {
        "plan columns differ from v0.2.0"
      }
    }, groups[ok], out[ok]), "msa_design(): plan columns against v0.2.0")
    for (ref in c("plan", "render")) {
      acc_m4p_4_report(Map(function(g, r) {
        want <- if (ref == "plan") r$plan$prompt else r$render
        d <- acc_m4p_byte_diff(r$res$value$prompt, want)
        if (length(d)) acc_m4p_4_show_row(g, r, d[1], r$res$value$prompt, want)
      }, groups[ok], out[ok]), sprintf("prompts byte-equal to %s", c(plan = "msa_design() of v0.2.0",
                                                                     render = "render_prompt() of v0.2.0")[[ref]]))
    }
  }
})

test_that("K-M4p-4: a string {column} inside a field value stands unchanged in the prompt: prompts equal the single-pass mini-reference, without message (Nr. 4.4)", {
  groups <- acc_m4p_design_groups(TRUE)
  values <- acc_m4p_4_values(groups)
  columns <- unique(unlist(lapply(groups, function(g) names(g$items))))
  expect_true(any(vapply(columns, function(cl) any(grepl(paste0("{", cl, "}"), values, fixed = TRUE)), NA)),
              label = "generator: field values holding {column}")
  v020 <- acc_m4p_v020()
  out <- lapply(groups, acc_m4p_4_group, v020 = v020, mini = TRUE)
  changed <- sum(vapply(out, function(r) length(acc_m4p_byte_diff(r$plan$prompt, r$mini)), 0L))
  expect_true(changed > 0L, label = "generator: prompts where v0.2.0 replaced inserted text a second time")
  acc_m4p_4_report(Map(function(g, r) {
    if (acc_m4p_is_error(r$res$value)) return(conditionMessage(r$res$value))
    if (length(r$res$notes)) return(paste("condition:", r$res$notes[1]))
    d <- acc_m4p_byte_diff(r$res$value$prompt, r$mini)
    if (length(d)) return(acc_m4p_4_show_row(g, r, d[1], r$res$value$prompt, r$mini))
    if (!identical(acc_m4p_columns_of(r$res$value, acc_m4p_design_keys), acc_m4p_columns_of(r$plan, acc_m4p_design_keys))) {
      return("plan columns differ from v0.2.0")
    }
    NULL
  }, groups, out), "field values with braces: prompts, plan columns and conditions")
})

test_that("K-M4p-4: the fixed template of Nr. 4.2 (two column placeholders and a literal JSON object) gives in every stage a prompt byte-equal to v0.2.0, without message (ankerRef: ANK-69, ANK-35)", {
  anchor <- acc_anchor("ANK-69")$value
  template <- anchor$templates$json
  example <- anchor$main_plan_variant_text$example
  parts <- strsplit(example, " ", fixed = TRUE)[[1]]
  expect_identical(length(parts), 2L)
  expect_identical(acc_m4p_placeholders(template), c("gene", "hgvs"))
  expect_true(grepl("{\"classification\": \"<tier>\"}", template, fixed = TRUE))
  items <- data.frame(item_id = "v1", text = example, gene = parts[1], hgvs = parts[2], stringsAsFactors = FALSE)
  prompts <- c(json = template)
  v020 <- acc_m4p_v020()
  plan <- v020$msa_design(items, prompts, models = c(m = "model"), reps = 1, order = "fixed")
  direct <- sub("{gene} {hgvs}", example, template, fixed = TRUE)
  expect_identical(acc_m4p_bytes(plan$prompt), acc_m4p_bytes(direct))
  expect_identical(acc_m4p_bytes(v020$render_prompt(template, as.list(items))), acc_m4p_bytes(direct))
  expect_identical(acc_m4p_bytes(acc_m4p_render(template, as.list(items))), acc_m4p_bytes(direct))
  for (stage in list("warn", "error", "keep", NULL)) {
    args <- list(items, prompts, models = c(m = "model"), reps = 1, order = "fixed")
    if (!is.null(stage)) args$placeholders <- stage
    res <- acc_m3a_conditions(do.call(msa_design, args))
    label <- sprintf("placeholders %s", if (is.null(stage)) "not passed" else paste0("= \"", stage, "\""))
    expect_false(acc_m4p_is_error(res$value),
                 label = sprintf("%s: a plan (%s)", label, if (acc_m4p_is_error(res$value)) conditionMessage(res$value) else "ok"))
    expect_identical(res$notes, character(), label = sprintf("%s: conditions", label))
    if (!acc_m4p_is_error(res$value)) {
      expect_identical(acc_m4p_bytes(res$value$prompt), acc_m4p_bytes(plan$prompt), label = sprintf("%s: prompt bytes", label))
    }
  }
})

test_that("K-M4p-4: a field value holding {column} of a later or earlier column stays as it is (Nr. 4.4)", {
  template <- c(T = "{text} / {gene} / {item_id}")
  v020 <- acc_m4p_v020()
  orders <- list(text_first = c("item_id", "text", "gene"), gene_first = c("item_id", "gene", "text"))
  changed <- 0L
  for (o in names(orders)) {
    items <- data.frame(item_id = "a{text}", text = "see {gene} and {item_id}", gene = "BRCA1 {text}",
                        stringsAsFactors = FALSE)[, orders[[o]]]
    expected <- acc_m4p_render(template[[1]], as.list(items))
    expect_identical(expected, "see {gene} and {item_id} / BRCA1 {text} / a{text}")
    changed <- changed + !identical(v020$msa_design(items, template, models = "m", reps = 1, order = "fixed")$prompt, expected)
    res <- acc_m3a_conditions(msa_design(items, template, models = "m", reps = 1, order = "fixed"))
    expect_false(acc_m4p_is_error(res$value), label = sprintf("columns %s: a plan", o))
    expect_identical(res$notes, character(), label = sprintf("columns %s: conditions", o))
    if (!acc_m4p_is_error(res$value)) {
      expect_identical(as.character(res$value$prompt), expected, label = sprintf("columns %s: prompt", o))
    }
  }
  expect_true(changed > 0L, label = "inputs where v0.2.0 replaced inserted text")
})
