# Release inventory and portable plain-text reporting. No implicit model fitting.
coda_methods <- function(module = NULL) {
  path <- system.file("extdata", "methods_090.csv", package = "agriCoDA")
  if (!nzchar(path)) stop("Installed method registry not found.", call. = FALSE)
  tab <- utils::read.csv(path, stringsAsFactors = FALSE, check.names = FALSE)
  if (!is.null(module)) {
    if (!is.character(module) || anyNA(module) || !all(module %in% tab$module))
      stop("Unknown module; inspect coda_methods() first.", call. = FALSE)
    tab <- tab[tab$module %in% module, , drop = FALSE]
  }
  rownames(tab) <- NULL
  tab
}
.report_escape <- function(x) {
  x <- gsub("&", "&amp;", x, fixed = TRUE)
  x <- gsub("<", "&lt;", x, fixed = TRUE)
  gsub(">", "&gt;", x, fixed = TRUE)
}
coda_report <- function(sections, file, title = "agriCoDA analysis report",
                        format = c("html", "md"), overwrite = FALSE,
                        include_session = TRUE) {
  format <- match.arg(format)
  if (!is.list(sections) || !length(sections) || is.null(names(sections)))
    stop("Supply a nonempty named list of explicitly selected results.", call. = FALSE)
  .check_names(names(sections), "Section names")
  if (!is.character(title) || length(title) != 1L || is.na(title) || !nzchar(title) ||
      !is.character(file) || length(file) != 1L || is.na(file) || !nzchar(file))
    stop("Supply a title and a file path.", call. = FALSE)
  if (!is.logical(overwrite) || length(overwrite) != 1L || is.na(overwrite) ||
      !is.logical(include_session) || length(include_session) != 1L || is.na(include_session))
    stop("Flags must be TRUE or FALSE.", call. = FALSE)
  if (dir.exists(file) || (!overwrite && file.exists(file))) stop("Output exists; use overwrite=TRUE only for files.", call. = FALSE)
  if (!dir.exists(dirname(file))) stop("Output directory must exist.", call. = FALSE)
  if (tolower(tools::file_ext(file)) != format) stop("File extension must match format.", call. = FALSE)
  sections <- lapply(sections, function(v) {
    if (is.function(v) || is.environment(v)) stop("Supply printable results, not functions or environments.", call. = FALSE)
    if (is.character(v) && is.null(dim(v))) v else utils::capture.output(print(v))
  })
  meta <- c(paste("agriCoDA", utils::packageVersion("agriCoDA")),
            "User-selected results; no automatic validation, causal interpretation or inference.",
            "Review selected content for confidential information before sharing.")
  if (include_session) meta <- c(meta, utils::capture.output(utils::sessionInfo()))
  blocks <- c(list(Provenance = meta), sections)
  if (format == "html") {
    lines <- c("<!doctype html>", '<html lang="en"><head><meta charset="utf-8">',
      '<meta name="viewport" content="width=device-width,initial-scale=1">',
      paste0("<title>", .report_escape(title), "</title>"),
      "<style>body{font:16px/1.6 system-ui,sans-serif;max-width:960px;margin:40px auto;padding:0 20px;color:#163047;background:#fff}h1,h2{line-height:1.2}pre{overflow:auto;background:#f1f5f7;padding:16px;border-radius:6px;white-space:pre-wrap;overflow-wrap:anywhere}section{border-top:1px solid #ccd6df;margin-top:28px}</style></head><body>",
      paste0("<h1>", .report_escape(title), "</h1>"))
    for (i in seq_along(blocks)) lines <- c(lines, paste0("<section><h2>", .report_escape(names(blocks)[i]), "</h2><pre>"), .report_escape(blocks[[i]]), "</pre></section>")
    lines <- c(lines, "</body></html>")
  } else {
    # All content is indented code, preventing embedded markup execution.
    lines <- c("# agriCoDA report", "", paste0("    ", strsplit(title, "\n", fixed=TRUE)[[1]]), "")
    for (i in seq_along(blocks)) lines <- c(lines, paste0("## Section ", i), "", paste0("    ", strsplit(names(blocks)[i], "\n", fixed=TRUE)[[1]]), "", paste0("    ", unlist(strsplit(blocks[[i]], "\n", fixed=TRUE))), "")
  }
  writeLines(enc2utf8(lines), file, useBytes = TRUE)
  invisible(normalizePath(file, mustWork = TRUE))
}
