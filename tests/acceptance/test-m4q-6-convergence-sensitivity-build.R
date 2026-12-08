# K-M4q-6 (docs/05-ausbau-stufe1-2.md, §M4q Nr. 6 and 7): without
# inst/validation/sim/ordinal_recovery_replicates.csv, m1d_convergence_sensitivity()
# returns the tables of the convergence sensitivity from the two result files
# of Nr. 6.1; their values agree with a recomputation from the replicate file
# in the repository that is independent of the product
# (acc_m4q_convergence_reference(), Nr. 6.5) within ANK-TOL.arithmetic; and
# vignettes/validation.Rmd, rendered against the package installed from the
# tarball of Nr. 7.1 (acc_m4q_build(), acc_m4q_installed()), shows these tables
# and names the result files as their source. Column names and labels of
# today's return come from findings.R of done/M4p (ANK-36). The file name ends
# in -build: MUT_TEST_EXCLUDE leaves it out of the mutation run (Nr. 7.4).

test_that("K-M4q-6: the result files in the repository hold today's columns, the SHA-256 of the replicate file and its recomputed tables", {
  ref <- acc_m4q_convergence_reference()
  today <- acc_m4q_today()
  expect_identical(names(ref$tables), setdiff(today$table_columns, "status"),
                   label = "columns of the mini-reference as today's tables without the label column status")
  expect_identical(names(ref$diagnostics), today$diagnostic_columns, label = "columns of the mini-reference as today's diagnostics")
  parts <- list(tables = list(columns = today$table_columns, keys = acc_m4q_table_keys, ref = ref$tables,
                              labels = list(status = today$status)),
                diagnostics = list(columns = today$diagnostic_columns, keys = "scenario", ref = ref$diagnostics, labels = NULL))
  for (part in names(parts)) {
    p <- parts[[part]]
    path <- acc_m4q_sim_file(acc_m4q_result_names[[part]])
    expect_true(file.exists(path), label = sprintf("result file %s exists in the repository", acc_m4q_result_names[[part]]))
    if (!file.exists(path)) next
    d <- acc_m4q_read_result(path)
    want <- c(p$columns, "replicates_sha256")
    expect_true(length(names(d)) == length(want) && setequal(names(d), want),
                label = sprintf("%s: columns %s (has: %s)", acc_m4q_result_names[[part]], paste(want, collapse = ", "),
                                paste(names(d), collapse = ", ")))
    expect_identical(unique(as.character(d$replicates_sha256)), ref$sha256,
                     label = sprintf("%s: replicates_sha256 is the SHA-256 of the replicate file in the repository", acc_m4q_result_names[[part]]))
    acc_m4q_expect_reference_table(d, p$ref, p$keys, acc_m4q_numeric_columns(p$columns),
                                   sprintf("result file %s", acc_m4q_result_names[[part]]), labels = p$labels)
  }
})

test_that("K-M4q-6: the tarball and the installed package hold both result files but no replicate file", {
  b <- acc_m4q_build()
  if (!acc_m4q_build_ok(b)) return(invisible())
  for (name in acc_m4q_result_names) {
    expect_true(acc_m4q_tarball_path(name) %in% b$listing, label = sprintf("%s in the tarball (Nr. 6.4)", name))
  }
  r <- acc_m4q_installed()
  if (!acc_m4q_installed_ok(r)) return(invisible())
  expect_identical(r$replicates, "", label = "system.file() of ordinal_recovery_replicates.csv in the installed package")
  repo <- vapply(acc_m4q_result_names, function(n) {
    p <- acc_m4q_sim_file(n)
    if (file.exists(p)) acc_sha256(p) else NA_character_
  }, "")
  expect_identical(unname(r$result_sha256), unname(repo),
                   label = "SHA-256 of the installed result files equals that of the files in the repository")
})

test_that("K-M4q-6: without the replicate file m1d_convergence_sensitivity() returns the tables from the result files", {
  r <- acc_m4q_installed()
  if (!acc_m4q_installed_ok(r)) return(invisible())
  s <- r$sensitivity
  expect_false(inherits(s, "error"), label = sprintf("m1d_convergence_sensitivity() of the installed package (%s)",
                                                     if (inherits(s, "error")) conditionMessage(s) else "ok"))
  if (inherits(s, "error")) return(invisible())
  expect_true(isTRUE(s$available), label = sprintf("the tables are available (reason given: %s)", format(s$reason)))
  ref <- acc_m4q_convergence_reference()
  today <- acc_m4q_today()
  acc_m4q_expect_reference_table(s$tables, ref$tables, acc_m4q_table_keys, acc_m4q_numeric_columns(today$table_columns),
                                 "tables of the installed package", labels = list(status = today$status))
  acc_m4q_expect_reference_table(s$diagnostics, ref$diagnostics, "scenario", acc_m4q_numeric_columns(today$diagnostic_columns),
                                 "diagnostics of the installed package")
})

test_that("K-M4q-6: validation.Rmd rendered against the installed package shows the tables and names the result files", {
  r <- acc_m4q_installed()
  if (!acc_m4q_installed_ok(r)) return(invisible())
  expect_null(r$knit_error)
  section <- acc_m1a_section(r$md, "Ordinal convergence sensitivity")
  expect_false(is.null(section), label = "the knitted vignette has the section \"Ordinal convergence sensitivity\"")
  if (is.null(section)) return(invisible())
  text <- acc_m1d_norm(section[!grepl("^[[:space:]]*\\|", section)])
  for (name in acc_m4q_result_names) {
    expect_true(grepl(name, text, fixed = TRUE), label = sprintf("the section names the result file %s", name))
  }
  ref <- acc_m4q_convergence_reference()
  today <- acc_m4q_today()
  scenarios <- sort(unique(ref$tables$scenario))
  tables <- acc_m4q_section_tables(section, scenarios)
  perf_cols <- acc_m4q_numeric_columns(today$table_columns)
  rows <- list()
  for (t in tables) {
    tab <- t$table
    if (!all(c("estimand", "selection", perf_cols, "status") %in% names(tab))) next
    scen <- if ("scenario" %in% names(tab)) tab$scenario else rep(t$context, nrow(tab))
    for (i in seq_len(nrow(tab))) rows[[length(rows) + 1L]] <- c(list(scenario = scen[i]), as.list(tab[i, , drop = FALSE]))
  }
  shown_keys <- vapply(rows, function(x) paste(x$scenario, x$estimand, x$selection, sep = "\r"), "")
  ref_keys <- acc_m4q_key(ref$tables, acc_m4q_table_keys)
  bad <- character()
  for (k in seq_along(ref_keys)) {
    hit <- which(shown_keys == ref_keys[k])
    if (length(hit) != 1L) {
      bad <- c(bad, sprintf("%s shown %d times", gsub("\r", "/", ref_keys[k]), length(hit)))
      next
    }
    x <- rows[[hit]]
    wrong <- perf_cols[!vapply(perf_cols, function(col) acc_m4q_shows(x[[col]], ref$tables[[col]][k]), NA)]
    if (!identical(trimws(x$status), unname(today$status[ref_keys[k]]))) wrong <- c(wrong, "status")
    if (length(wrong)) bad <- c(bad, sprintf("%s: %s", gsub("\r", "/", ref_keys[k]), paste(wrong, collapse = ", ")))
  }
  expect_identical(utils::head(bad, 5L), character(),
                   label = sprintf("rows of the convergence tables not shown as in the mini-reference (%d of %d)", length(bad), length(ref_keys)))
  diag_cols <- acc_m4q_numeric_columns(today$diagnostic_columns)
  diag <- Filter(function(t) all(c("scenario", diag_cols) %in% names(t$table)), tables)
  expect_length(diag, 1L)
  if (length(diag) != 1L) return(invisible())
  d <- diag[[1]]$table
  bad <- character()
  for (k in seq_len(nrow(ref$diagnostics))) {
    hit <- which(trimws(d$scenario) == ref$diagnostics$scenario[k])
    if (length(hit) != 1L) {
      bad <- c(bad, sprintf("%s shown %d times", ref$diagnostics$scenario[k], length(hit)))
      next
    }
    wrong <- diag_cols[!vapply(diag_cols, function(col) acc_m4q_shows(d[[col]][hit], ref$diagnostics[[col]][k]), NA)]
    if (length(wrong)) bad <- c(bad, sprintf("%s: %s", ref$diagnostics$scenario[k], paste(wrong, collapse = ", ")))
  }
  expect_identical(bad, character(), label = "rows of the diagnostics not shown as in the mini-reference")
})
