# Local qualification of the 441 documented examples.
# Install the matching source package first. No dependency is installed here.
run_contrastive_examples <- function(function_names = NULL, output_dir = NULL) {
  if (!requireNamespace("agriCoDA", quietly = TRUE))
    stop("Install the updated agriCoDA source package first.", call. = FALSE)
  suppressPackageStartupMessages(library(agriCoDA))
  location <- system.file("examples", "contrastive", package = "agriCoDA")
  if (!nzchar(location) || !file.exists(file.path(location, "cases.csv")))
    stop("The installed package does not contain the contrastive example collection.")
  cases <- utils::read.csv(file.path(location, "cases.csv"), stringsAsFactors = FALSE,
                           colClasses = "character", na.strings = character())
  stopifnot(nrow(cases) == 441L, length(unique(cases$function_name)) == 147L,
            !anyDuplicated(cases$case_id), all(table(cases$function_name) == 3L),
            all(cases$function_name %in% getNamespaceExports("agriCoDA")))
  if (length(function_names)) {
    if (!all(function_names %in% cases$function_name)) stop("Unknown function name.")
    cases <- cases[cases$function_name %in% function_names, , drop = FALSE]
  }
  if (is.null(output_dir)) {
    output_dir <- tempfile(pattern = paste0("examples-", format(Sys.time(), "%Y%m%d-%H%M%S"), "-"),
                           tmpdir = getwd())
  }
  if (file.exists(output_dir)) stop("Choose a new output directory.")
  dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
  output_dir <- normalizePath(output_dir, mustWork = TRUE)
  utils::capture.output(utils::sessionInfo(), file = file.path(output_dir, "session.txt"))
  # Each case has its own environment and plot file. This is not a process sandbox.
  run_case <- function(row) {
    id <- row$case_id
    start <- proc.time()[[3L]]
    warning_text <- message_text <- character()
    error_text <- ""
    status <- "PASS"
    dep <- trimws(strsplit(row$optional_dependency, ";", fixed = TRUE)[[1L]])
    dep <- dep[nzchar(dep)]
    missing <- dep[!vapply(dep, requireNamespace, logical(1), quietly = TRUE)]
    pdf_file <- file.path(output_dir, paste0(id, ".pdf"))
    output <- if (length(missing)) {
      status <- "SKIP_DEPENDENCY"
      paste("Missing:", paste(missing, collapse = ", "))
    } else {
      utils::capture.output({
        tryCatch(withCallingHandlers({
          env <- new.env(parent = globalenv())
          grDevices::pdf(pdf_file, width = 8, height = 6, onefile = TRUE)
          device <- grDevices::dev.cur()
          tryCatch({
            source(file.path(location, "fixture.R"), local = env)
            eval(parse(text = row$code, keep.source = TRUE), envir = env)
          }, finally = {
            if (device %in% grDevices::dev.list()) grDevices::dev.off(device)
          })
        }, warning = function(w) {
          warning_text <<- c(warning_text, conditionMessage(w))
          invokeRestart("muffleWarning")
        }, message = function(m) {
          message_text <<- c(message_text, conditionMessage(m))
          invokeRestart("muffleMessage")
        }), error = function(e) {
          error_text <<- conditionMessage(e)
          status <<- "FAIL"
        })
      })
    }
    if (status == "PASS" && length(warning_text)) status <- "WARNING"
    log <- c(paste("Case:", id), paste("Scenario:", row$scenario), paste("Status:", status),
             "", "Code:", row$code, "", "Output:", output,
             "", "Messages:", message_text, "", "Warnings:", warning_text, "", "Error:", error_text)
    writeLines(log, file.path(output_dir, paste0(id, ".log")), useBytes = TRUE)
    data.frame(function_name = row$function_name, case_id = id, scenario = row$scenario,
               status = status, optional_dependency = row$optional_dependency,
               missing_dependency = paste(missing, collapse = ";"),
               elapsed_seconds = proc.time()[[3L]] - start,
               warnings = paste(warning_text, collapse = " | "), error = error_text,
               stringsAsFactors = FALSE)
  }
  results <- vector("list", nrow(cases))
  for (i in seq_len(nrow(cases))) {
    results[[i]] <- run_case(cases[i, , drop = FALSE])
    cat(sprintf("[%d/%d] %s: %s\n", i, nrow(cases), results[[i]]$case_id, results[[i]]$status))
    # Checkpoint after every case so interrupted runs retain completed evidence.
    utils::write.csv(do.call(rbind, results[seq_len(i)]), file.path(output_dir, "results.csv"), row.names = FALSE)
  }
  tab <- do.call(rbind, results)
  summary <- do.call(rbind, lapply(split(tab, tab$function_name), function(a) {
    data.frame(function_name = a$function_name[1L], cases = nrow(a),
               passed = sum(a$status == "PASS"), warnings = sum(a$status == "WARNING"),
               failed = sum(a$status == "FAIL"), skipped = sum(a$status == "SKIP_DEPENDENCY"),
               status = if (all(a$status == "PASS")) "EXECUTED_WITHOUT_CAUGHT_ERROR_OR_WARNING" else "REVIEW_REQUIRED")
  }))
  utils::write.csv(summary, file.path(output_dir, "summary_by_function.csv"), row.names = FALSE)
  print(table(tab$status))
  cat("Logs:", output_dir, "\n")
  cat("PASS means execution without caught error or warning; review scientific outputs and diagnostics separately.\n")
  invisible(list(results = tab, summary = summary, output_dir = output_dir))
}
if (sys.nframe() == 0L) {
  result <- run_contrastive_examples(commandArgs(trailingOnly = TRUE))
  quit(save = "no", status = if (any(result$results$status == "FAIL")) 1L else
         if (any(result$results$status != "PASS")) 2L else 0L)
} else {
  run_contrastive_examples()
}
