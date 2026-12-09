# Offline readers and presentation for M1d. No simulation or fitting code.
# ADEMP formulas: the project's formula collection, section 9.

m1d_resource_ids <- c("ANK-06", sprintf("ANK-%02d", 40:47), "ANK-63", "ANK-TOL")

m1d_resources <- function(directory = system.file("validation", "m1d", package = "llmsa", mustWork = TRUE)) {
  read_json <- function(path) {
    if (!file.exists(path)) stop("M1d validation input is missing: ", path, call. = FALSE)
    tryCatch(jsonlite::fromJSON(path, simplifyVector = FALSE),
      error = function(e) stop("Cannot read M1d validation JSON: ", path, ": ", conditionMessage(e), call. = FALSE))
  }
  manifest <- read_json(file.path(directory, "SOURCES.json"))
  if (!identical(manifest$schema, 1L) ||
      !identical(manifest$generator, "data-raw/make_validation_m1d.R") ||
      !setequal(names(manifest$anchors), m1d_resource_ids)) {
    stop("M1d validation manifest is incomplete.", call. = FALSE)
  }
  if (!setequal(list.files(file.path(directory, "anchors"), all.files = TRUE, no.. = TRUE),
                paste0(m1d_resource_ids, ".json"))) stop("M1d anchor directory differs from the manifest.", call. = FALSE)
  out <- stats::setNames(vector("list", length(m1d_resource_ids)), m1d_resource_ids)
  for (id in m1d_resource_ids) {
    name <- paste0(id, ".json")
    path <- file.path(directory, "anchors", name)
    meta <- manifest$anchors[[id]]
    hash <- digest::digest(file = path, algo = "sha256", serialize = FALSE)
    if (!identical(meta$original, paste0("reference/anchors/", name)) ||
        !identical(meta$copied, paste0("inst/validation/m1d/anchors/", name)) ||
        !identical(hash, meta$original_sha256) || !identical(hash, meta$copied_sha256)) {
      stop("M1d anchor SHA-256/provenance mismatch: ", id, call. = FALSE)
    }
    a <- read_json(path)
    required <- c("id", "value", "unit", "tolerance", "source_url", "quote", "retrieved")
    if (!identical(a$id, id) || !all(required %in% names(a))) stop("Invalid M1d anchor: ", id, call. = FALSE)
    out[[id]] <- a
  }
  out
}

m1d_display <- function(d, digits = 4L) {
  for (name in names(d)) if (is.numeric(d[[name]])) {
    d[[name]] <- vapply(d[[name]], format, "", digits = digits, trim = TRUE)
  }
  d
}

m1d_numeric_leaves <- function(x, prefix = "") {
  if (is.numeric(x)) return(data.frame(quantity = prefix, value = x, stringsAsFactors = FALSE))
  if (!is.list(x)) return(data.frame(quantity = character(), value = numeric()))
  do.call(rbind, lapply(names(x), function(name) {
    m1d_numeric_leaves(x[[name]], if (nzchar(prefix)) paste(prefix, name, sep = ".") else name)
  }))
}

m1d_literature_table <- function(anchor) {
  rows <- m1d_numeric_leaves(anchor$value)
  rows$unit <- ifelse(grepl("pct", rows$quantity), "percent", "count")
  rows$unit[grepl("(^|\\.)(k_)?alpha($|_)", rows$quantity)] <- "dimensionless alpha"
  rows$unit[grepl("pct_above$", rows$quantity)] <- "percent, strictly above this bound"
  rows$unit[grepl("min_pct$", rows$quantity)] <- "percent, minimum rule"
  rows$quantity <- gsub("_", " ", rows$quantity, fixed = TRUE)
  rows
}

# Nominal coverage is the study contract (docs/02 M1c: 95% intervals), not an
# estimate from the full results or a data-dependent acceptance threshold.
m1d_findings <- function(study, results, anchors, nominal = 95 / 100) {
  fields <- c("scenario", "estimand", "measure", "value", "mcse")
  if (!all(fields %in% names(results)) || anyNA(results[fields]) ||
      any(!is.finite(results$value)) || any(!is.finite(results$mcse)) || any(results$mcse < 0) ||
      anyDuplicated(results[c("scenario", "estimand", "measure")])) {
    stop("Invalid M1d findings input.", call. = FALSE)
  }
  tolerance <- anchors[["ANK-TOL"]]$value
  if (study %in% c("ordinal_recovery", "binary_recovery")) {
    rows <- results[results$measure == "rel_bias" &
      !results$estimand %in% c("Residual", "residual", "grr_pct_study_var", "icc_items"), fields, drop = FALSE]
    rows <- rows[abs(rows$value) > pmax(tolerance$bias_report$rel_bias,
      tolerance$bias_report$mcse_multiple * rows$mcse), , drop = FALSE]
    direction <- ifelse(rows$value > 0, "overestimation", "underestimation")
  } else if (study == "two_level") {
    rows <- results[results$measure == "bias" & results$estimand == "model", fields, drop = FALSE]
    if (!setequal(rows$scenario, unique(results$scenario))) stop("Missing two-level model bias.", call. = FALSE)
    direction <- ifelse(abs(rows$value) > tolerance$mc_factor$report * rows$mcse,
      ifelse(rows$value > 0, "overestimation", "underestimation"), "no direction resolved at the report threshold")
  } else if (study == "boot_coverage") {
    if (length(nominal) != 1L || !is.finite(nominal) || nominal <= 0 || nominal >= 1) {
      stop("Invalid nominal coverage.", call. = FALSE)
    }
    intervals <- c("grr_pct_study_var", "grr_pct_contribution", "ndc", "icc_items")
    rows <- results[results$measure == "coverage" & results$estimand %in% intervals, fields, drop = FALSE]
    rows <- rows[abs(rows$value - nominal) > tolerance$mc_factor$report * rows$mcse, , drop = FALSE]
    direction <- ifelse(rows$value > nominal, "overcoverage", "undercoverage")
  } else stop("Unknown M1d study: ", study, call. = FALSE)
  rows$direction <- direction
  rownames(rows) <- NULL
  rows
}

m1d_performance <- function(x, truth) {
  if (length(truth) != 1L || !is.finite(truth) || truth == 0) {
    stop("M1d sensitivity requires one finite nonzero truth.", call. = FALSE)
  }
  x <- x[is.finite(x)]
  n <- length(x)
  bias <- if (n) mean(x) - truth else NA_real_
  empse <- if (n > 1L) stats::sd(x) else NA_real_
  mcse <- if (n > 1L) empse / sqrt(n) else NA_real_
  data.frame(n = n, bias = bias, bias_mcse = mcse, rel_bias = bias / truth,
    rel_bias_mcse = mcse / abs(truth), empse = empse,
    empse_mcse = if (n > 1L) empse / sqrt(2 * (n - 1L)) else NA_real_,
    status = if (n > 1L) "available" else "fewer than two finite estimates", stringsAsFactors = FALSE)
}

m1d_convergence_sensitivity <- function(path = system.file("validation", "sim", "ordinal_recovery_replicates.csv",
                                                          package = "llmsa")) {
  if (!nzchar(path) || !file.exists(path)) {
    directory <- if (nzchar(path)) dirname(path) else system.file("validation", "sim", package = "llmsa")
    return(m1d_read_convergence_results(directory))
  }
  d <- tryCatch(utils::read.csv(path, stringsAsFactors = FALSE, check.names = FALSE),
    error = function(e) stop("Cannot read ordinal convergence-sensitivity replicates: ", path, ": ",
                             conditionMessage(e), call. = FALSE))
  required <- c("scenario", "rep", "estimand", "estimate", "true", "converged", "singular")
  if (!all(required %in% names(d)) || !nrow(d) || anyNA(d[c("scenario", "rep", "estimand", "true")]) ||
      !is.numeric(d$estimate) || !is.numeric(d$true) || !is.logical(d$converged) || !is.logical(d$singular) ||
      anyDuplicated(d[c("scenario", "rep", "estimand")])) {
    stop("Invalid ordinal convergence-sensitivity replicates.", call. = FALSE)
  }
  groups <- split(d, list(d$scenario, d$estimand), drop = TRUE)
  tables <- lapply(groups, function(g) {
    truth <- unique(g$true)
    # Each denominator is computed from these replicate rows, never from a
    # separately read results table. Singularity is not an exclusion rule.
    all <- m1d_performance(g$estimate, truth)
    converged <- m1d_performance(g$estimate[g$converged %in% TRUE], truth)
    data.frame(scenario = g$scenario[1L], estimand = g$estimand[1L],
      selection = c("all finite estimates", "converged finite estimates"), rbind(all, converged))
  })
  flags <- unique(d[c("scenario", "rep", "converged", "singular")])
  if (anyDuplicated(flags[c("scenario", "rep")])) stop("Conflicting replicate diagnostics.", call. = FALSE)
  diagnostics <- lapply(split(flags, flags$scenario), function(g) {
    n <- nrow(g)
    nonconverged <- mean(g$converged %in% FALSE)
    singular <- mean(g$singular %in% TRUE)
    data.frame(scenario = g$scenario[1L], n = n, nonconverged = sum(g$converged %in% FALSE),
      convergence_unknown = sum(is.na(g$converged)), nonconverged_share = nonconverged,
      nonconverged_mcse = sqrt(nonconverged * (1 - nonconverged) / n),
      singular = sum(g$singular %in% TRUE), singular_unknown = sum(is.na(g$singular)),
      singular_share = singular, singular_mcse = sqrt(singular * (1 - singular) / n))
  })
  list(available = TRUE, tables = do.call(rbind, tables), diagnostics = do.call(rbind, diagnostics),
       source = "replicates", source_files = path)
}

# The result files retain the table schema, with provenance kept out of the
# displayed tables. Integer counts must not depend on CSV type inference.
m1d_convergence_files <- c(tables = "ordinal_recovery_convergence.csv",
                          diagnostics = "ordinal_recovery_convergence_diagnostics.csv")
m1d_convergence_schema <- list(
  tables = c(scenario = "character", estimand = "character", selection = "character", n = "integer",
             bias = "numeric", bias_mcse = "numeric", rel_bias = "numeric", rel_bias_mcse = "numeric",
             empse = "numeric", empse_mcse = "numeric", status = "character"),
  diagnostics = c(scenario = "character", n = "integer", nonconverged = "integer",
                  convergence_unknown = "integer", nonconverged_share = "numeric", nonconverged_mcse = "numeric",
                  singular = "integer", singular_unknown = "integer", singular_share = "numeric",
                  singular_mcse = "numeric"))

m1d_read_convergence_results <- function(directory) {
  paths <- file.path(directory, m1d_convergence_files)
  names(paths) <- names(m1d_convergence_files)
  present <- nzchar(directory) & file.exists(paths)
  if (!all(present)) {
    return(list(available = FALSE, reason = paste0(
      "not available: ordinal_recovery_replicates.csv is missing. ",
      "Full-run files are in the repository and the package's Zenodo archive ",
      "(Concept DOI 10.5281/zenodo.24143758), not in the installed package. ",
      "Missing convergence result file(s): ", paste(m1d_convergence_files[!present], collapse = ", "))))
  }
  read_part <- function(part) {
    path <- paths[[part]]
    schema <- c(m1d_convergence_schema[[part]], replicates_sha256 = "character")
    read <- function(...) tryCatch(
      utils::read.csv(path, check.names = FALSE, stringsAsFactors = FALSE, ...),
      error = function(e) stop("Cannot read ordinal convergence-sensitivity results: ", basename(path), ": ",
                               conditionMessage(e), call. = FALSE),
      warning = function(w) stop("Cannot read ordinal convergence-sensitivity results: ", basename(path), ": ",
                                 conditionMessage(w), call. = FALSE))
    header <- names(read(nrows = 0L))
    if (anyDuplicated(header) || !setequal(header, names(schema))) {
      stop("Invalid ordinal convergence-sensitivity result columns: ", basename(path), call. = FALSE)
    }
    d <- read(colClasses = schema)[, names(schema), drop = FALSE]
    keys <- if (part == "tables") c("scenario", "estimand", "selection") else "scenario"
    counts <- names(schema)[schema == "integer"]
    if (!nrow(d) || anyNA(d[keys]) || any(!nzchar(as.matrix(d[keys]))) || anyDuplicated(d[keys]) ||
        anyNA(d[counts]) || any(as.matrix(d[counts]) < 0L)) {
      stop("Invalid ordinal convergence-sensitivity result rows: ", basename(path), call. = FALSE)
    }
    d
  }
  parts <- lapply(names(paths), read_part)
  names(parts) <- names(paths)
  hashes <- unlist(lapply(parts, `[[`, "replicates_sha256"), use.names = FALSE)
  if (anyNA(hashes) || any(!grepl("^[0-9a-f]{64}$", hashes)) || length(unique(hashes)) != 1L) {
    stop("Invalid or conflicting replicates_sha256 in ", paste(m1d_convergence_files, collapse = " and "),
         ".", call. = FALSE)
  }
  list(available = TRUE,
       tables = parts$tables[, names(m1d_convergence_schema$tables), drop = FALSE],
       diagnostics = parts$diagnostics[, names(m1d_convergence_schema$diagnostics), drop = FALSE],
       source = "results", source_files = paths, replicates_sha256 = hashes[[1L]])
}

# Re-evaluate recorded replicates only: no random draws, fitting or full runs.
m1d_write_convergence_sensitivity <- function(path, out_dir) {
  if (!is.character(path) || length(path) != 1L || is.na(path) || !nzchar(path) || !file.exists(path)) {
    stop("Ordinal convergence-sensitivity replicate file is missing: ", path, call. = FALSE)
  }
  if (!is.character(out_dir) || length(out_dir) != 1L || is.na(out_dir) || !dir.exists(out_dir)) {
    stop("Convergence-sensitivity output directory does not exist: ", out_dir, call. = FALSE)
  }
  if (!requireNamespace("digest", quietly = TRUE)) {
    stop("Writing convergence-sensitivity results requires package `digest`.", call. = FALSE)
  }
  sensitivity <- m1d_convergence_sensitivity(path)
  hash <- digest::digest(file = path, algo = "sha256", serialize = FALSE)
  tables <- sensitivity$tables
  diagnostics <- sensitivity$diagnostics
  parts <- list(
    tables = tables[order(tables$scenario, tables$estimand, tables$selection, method = "radix"), , drop = FALSE],
    diagnostics = diagnostics[order(diagnostics$scenario, method = "radix"), , drop = FALSE])
  paths <- stats::setNames(file.path(out_dir, m1d_convergence_files), names(parts))
  old <- options(scipen = 0)
  on.exit(options(old), add = TRUE)
  for (part in names(parts)) {
    d <- parts[[part]]
    d$replicates_sha256 <- hash
    utils::write.csv(d, paths[[part]], row.names = FALSE, fileEncoding = "UTF-8")
  }
  written <- m1d_read_convergence_results(out_dir)
  format_cells <- function(x) if (is.numeric(x)) vapply(x, format, character(1), digits = 15L) else as.character(x)
  for (part in names(parts)) {
    for (column in names(parts[[part]])) {
      if (!identical(format_cells(written[[part]][[column]]), format_cells(parts[[part]][[column]]))) {
        stop("Writing convergence-sensitivity results changed a cell: ", basename(paths[[part]]), ": ",
             column, call. = FALSE)
      }
    }
  }
  invisible(paths)
}
