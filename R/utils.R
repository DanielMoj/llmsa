#' @keywords internal
"_PACKAGE"

# Internal helpers ---------------------------------------------------------

hash_text <- function(x) {
  f <- tempfile()
  on.exit(unlink(f), add = TRUE)
  bytes <- c(charToRaw(enc2utf8(paste(x, collapse = "\n"))), as.raw(0x0aL))
  writeBin(bytes, f)
  unname(tools::md5sum(f))
}

`%||%` <- function(a, b) if (is.null(a)) b else a

stop_if_missing_cols <- function(x, cols, what = "data") {
  miss <- setdiff(cols, names(x))
  if (length(miss)) {
    stop(sprintf("%s is missing required column(s): %s", what,
                 paste(miss, collapse = ", ")), call. = FALSE)
  }
  invisible(TRUE)
}

fmt_num <- function(x, digits = 4) {
  ifelse(is.na(x), "NA", formatC(x, digits = digits, format = "f"))
}

fmt_pct <- function(x, digits = 1) {
  ifelse(is.na(x), "NA", paste0(formatC(x, digits = digits, format = "f"), " %"))
}

# Diagnose only the original template, never inserted field values.
unknown_placeholders <- function(template, columns) {
  if (is.na(template)) return(character())
  template <- enc2utf8(template)
  m <- gregexpr("\\{\\p{L}[\\p{L}0-9._]*\\}", template, perl = TRUE)
  tokens <- regmatches(template, m)[[1L]]
  setdiff(substr(tokens, 2L, nchar(tokens) - 1L), enc2utf8(columns))
}

# Match all literal {column} sites, including names outside the diagnostic
# grammar. Assemble original segments once; inserted text is never scanned.
render_prompt <- function(template, fields) {
  if (is.na(template)) return(NA_character_)
  template <- enc2utf8(template)
  m <- gregexpr("\\{([^{}]*)\\}", template, perl = TRUE)[[1L]]
  if (m[1L] == -1L) return(template)
  tokens <- regmatches(template, list(m))[[1L]]
  column <- match(substr(tokens, 2L, nchar(tokens) - 1L), enc2utf8(names(fields)))
  used <- which(!is.na(column))
  if (!length(used)) return(template)
  values <- vapply(column[used], function(i) as.character(fields[[i]]), character(1))
  if (anyNA(values)) return(NA_character_)
  start <- m[used]
  end <- start + attr(m, "match.length")[used] - 1L
  parts <- character(2L * length(used) + 1L)
  pos <- 1L
  for (i in seq_along(used)) {
    parts[2L * i - 1L] <- substr(template, pos, start[i] - 1L)
    parts[2L * i] <- values[i]
    pos <- end[i] + 1L
  }
  parts[length(parts)] <- substr(template, pos, nchar(template))
  paste0(parts, collapse = "")
}

# Coerce items to a canonical data.frame with item_id and text.
as_items <- function(items) {
  if (is.character(items)) {
    ids <- names(items) %||% sprintf("I%03d", seq_along(items))
    ids[ids == ""] <- sprintf("I%03d", which(ids == ""))
    items <- data.frame(item_id = ids, text = unname(items),
                        stringsAsFactors = FALSE)
  }
  if (!is.data.frame(items)) {
    stop("`items` must be a character vector or a data.frame with columns ",
         "`item_id` and `text`.", call. = FALSE)
  }
  if (!"item_id" %in% names(items)) items$item_id <- sprintf("I%03d", seq_len(nrow(items)))
  if (!"text" %in% names(items)) {
    stop("`items` needs a `text` column (the content inserted into the prompt).",
         call. = FALSE)
  }
  items$item_id <- as.character(items$item_id)
  if (anyDuplicated(items$item_id)) stop("`item_id` must be unique.", call. = FALSE)
  items
}

# Coerce a vector of prompts / models into a named character vector.
as_named <- function(x, prefix, default = c("index", "value")) {
  default <- match.arg(default)
  if (!is.character(x) || !length(x)) {
    stop(sprintf("`%s` must be a non-empty character vector.", prefix),
         call. = FALSE)
  }
  nm <- names(x)
  if (is.null(nm)) nm <- rep("", length(x))
  fill <- if (default == "index") paste0(toupper(substr(prefix, 1, 1)), seq_along(x)) else unname(x)
  nm[nm == ""] <- fill[nm == ""]
  if (anyDuplicated(nm)) stop(sprintf("names of `%s` must be unique.", prefix), call. = FALSE)
  stats::setNames(unname(x), nm)
}
