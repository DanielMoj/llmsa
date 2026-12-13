# Internal formatters return a title and ordered paragraph/table blocks.
# Dispatch stays inside this namespace; each result class owns its formatter.
msa_report_sections <- function(sections) {
  if (is.null(sections)) return(list())
  if (!is.list(sections)) {
    stop("`sections` must be NULL or a list of supported results; invalid element at position 1.", call. = FALSE)
  }
  namespace <- environment(msa_report_sections)
  lapply(seq_along(sections), function(i) {
    fail <- function(message) stop("`sections` element at position ", i, ": ", message, call. = FALSE)
    formatter <- NULL
    for (class in class(sections[[i]])) {
      formatter <- get0(paste0("msa_report_section_", class), envir = namespace,
                         mode = "function", inherits = FALSE)
      if (!is.null(formatter)) break
    }
    if (is.null(formatter)) fail("no report section is available for this class.")
    section <- tryCatch(formatter(sections[[i]]), error = function(e) fail(conditionMessage(e)))
    if (!is.list(section)) fail("the formatter did not return a report section.")
    title <- section$title
    if (!is.character(title) || length(title) != 1L || is.na(title) || !nzchar(title) ||
        grepl("^(Precision|Agreement|Bias|Robustness|Conclusion)|Westgard|control chart|system suitability",
              title, ignore.case = TRUE)) {
      fail("the report section has an invalid or reserved title.")
    }
    section
  })
}

msa_report_section_count <- function(x) {
  formatC(x, format = "d", big.mark = "", decimal.mark = ".")
}

msa_report_section_percent <- function(x) {
  out <- formatC(100 * x, digits = 1, format = "f", big.mark = "", decimal.mark = ".")
  out[!is.na(x)] <- paste0(out[!is.na(x)], " %")
  out[is.na(x)] <- "NA"
  out
}

msa_report_section_text <- function(x) {
  x <- as.character(x)
  x[is.na(x)] <- "NA"
  x <- gsub("&", "&amp;", x, fixed = TRUE)
  marks <- c("\\" = "&#92;", "`" = "&#96;", "*" = "&#42;", "_" = "&#95;",
             "[" = "&#91;", "]" = "&#93;")
  for (mark in names(marks)) x <- gsub(mark, marks[[mark]], x, fixed = TRUE)
  x <- gsub("<", "&lt;", x, fixed = TRUE)
  x <- gsub(">", "&gt;", x, fixed = TRUE)
  gsub("|", "&#124;", x, fixed = TRUE)
}

msa_report_section_table <- function(data, caption) {
  data[] <- lapply(data, msa_report_section_text)
  list(type = "table", data = data, caption = msa_report_section_text(caption))
}
