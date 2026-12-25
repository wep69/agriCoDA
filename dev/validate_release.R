# Execute from package root: Rscript dev/validate_release.R [full]
# Each execution has a fresh log directory; no result from a previous run is used.
full <- "full" %in% commandArgs(trailingOnly = TRUE)
root <- normalizePath(".", mustWork = TRUE)
stopifnot(file.exists("DESCRIPTION"), dir.exists("tests"))
desc <- read.dcf(file.path(root,"DESCRIPTION"))[1, ]
version <- unname(desc["Version"])
base <- Sys.getenv("AGRICODA_VALIDATION_DIR", "")
if (!nzchar(base)) base <- file.path(root,"validation-local")
dir.create(base, recursive=TRUE, showWarnings=FALSE)
out <- tempfile(paste0("run-",format(Sys.time(),"%Y%m%d-%H%M%S"),"-"),tmpdir=base)
dir.create(out); lib <- file.path(out,"library");dir.create(lib)
Sys.setenv(R_LIBS=paste(c(lib,.libPaths()),collapse=.Platform$path.sep))
Sys.setenv(`_R_CHECK_FORCE_SUGGESTS_`=if(full) "true" else "false")
R <- file.path(R.home("bin"),"R"); RS <- file.path(R.home("bin"),"Rscript")
rows <- list()
record <- function(task,status,exit_code=NA_integer_,seconds=NA_real_,log="",detail="") {
  rows[[length(rows)+1L]] <<- data.frame(task,status,exit_code,seconds,log,detail,stringsAsFactors=FALSE)
}
run <- function(label,exe,args,check_summary=FALSE) {
  log <- file.path(out,paste0(label,".log")); t <- proc.time()[3]
  status <- tryCatch(system2(exe,args,stdout=log,stderr=log),error=function(e){writeLines(conditionMessage(e),log);999L})
  lines <- if(file.exists(log)) readLines(log,warn=FALSE) else character()
  skips <- grep("^SKIP([:[:space:]]|$)",lines,value=TRUE,ignore.case=TRUE)
  detail <- paste(skips,collapse=" | ")
  result <- if(status!=0L) "fail" else if(length(skips)) "partial" else "pass"
  if(check_summary && status==0L) {
    summary <- grep("^Status:",lines,value=TRUE)
    if(!length(summary)) {result <- "review";detail <- "No final Status line; inspect check log."}
    else {detail <- tail(summary,1L); if(!grepl("^Status: OK[[:space:]]*$",detail)) result <- "review"}
  }
  record(label,result,status,unname(proc.time()[3]-t),basename(log),detail)
  status==0L
}
finish <- function() {
  tab <- do.call(rbind,rows)
  utils::write.csv(tab,file.path(out,"status.csv"),row.names=FALSE)
  writeLines(capture.output(sessionInfo()),file.path(out,"session.txt"))
  technical <- all(tab$status=="pass")
  meta <- !grepl("example\\.invalid|provisional|Development Team",desc["Authors@R"],ignore.case=TRUE)
  # Metadata heuristic cannot verify identity/consent; manual gates are always required.
  gate <- if(!technical) "TECHNICAL_REVIEW_REQUIRED" else if(!full) "CORE_ONLY" else if(!meta) "BLOCKED_METADATA" else "TECHNICAL_CHECKS_PASS_MANUAL_REVIEW_REQUIRED"
  writeLines(c(paste("version:",version),paste("mode:",if(full)"full" else "core"),paste("gate:",gate),"Not a certification of scientific validity or permission to publish."),file.path(out,"gate.txt"))
  cat("Validation directory:",out,"\nGate:",gate,"\n")
  quit(status=if(technical) 0L else 1L)
}
# Record installed optional dependencies before launching check. Core permits absence,
# but a full run cannot pass if any declared suggested dependency is missing.
suggests <- if("Suggests" %in% names(desc)) trimws(strsplit(desc["Suggests"],",",fixed=TRUE)[[1]]) else character()
suggests <- sub("[[:space:]]*\\(.*$","",suggests)
suggests <- unique(suggests[nzchar(suggests)])
installed <- vapply(suggests,requireNamespace,logical(1),quietly=TRUE)
versions <- vapply(suggests,function(p) if(requireNamespace(p,quietly=TRUE)) as.character(utils::packageVersion(p)) else NA_character_,character(1))
utils::write.csv(data.frame(package=suggests,available=unname(installed),version=unname(versions)),file.path(out,"dependencies.csv"),row.names=FALSE)
if(full) record("suggested_dependencies",if(all(installed)) "pass" else "fail",detail=paste(suggests[!installed],collapse=", "))
# Parse source, test and documentation separately through R's own parser.
run("parse_sources",RS,c(shQuote(file.path(root,"dev","runtime_audit.R")),shQuote(root)))
setwd(out)
if(!run("build",R,c("CMD","build",if(!full) "--no-build-vignettes",shQuote(root)))) {record("downstream","blocked",detail="Build failed");finish()}
tar <- file.path(out,paste0(desc["Package"],"_",version,".tar.gz"))
if(!file.exists(tar)){record("tarball","fail",detail="Expected R-generated tarball missing");finish()}
run("check",R,c("CMD","check",if(full) "--as-cran" else c("--no-manual","--ignore-vignettes"),shQuote(tar)),check_summary=TRUE)
if(run("install",R,c("CMD","INSTALL",paste0("--library=",shQuote(lib)),shQuote(tar)))) {
  for(f in list.files(file.path(root,"tests"),pattern="[.]R$",full.names=TRUE)) run(paste0("test_",tools::file_path_sans_ext(basename(f))),RS,shQuote(f))
  run("backend_benchmarks",RS,c(shQuote(file.path(root,"benchmarks","compare.R")),shQuote(file.path(out,"backend_results.csv"))))
  bp <- file.path(out,"backend_results.csv")
  if(file.exists(bp)) {b <- utils::read.csv(bp);record("benchmark_results",if(nrow(b)==8L&&all(b$status=="pass"))"pass" else if(any(b$status%in%c("error","fail")))"fail" else "partial",detail=paste(table(b$status),names(table(b$status)),collapse="; "))} else record("benchmark_results","fail",detail="Missing benchmark table")
  run("case_iris",RS,c(shQuote(file.path(root,"case-studies","iris.R")),shQuote(out)))
  run("case_gemas",RS,c(shQuote(file.path(root,"case-studies","gemas.R")),shQuote(out)))
  if(full) run("pkgdown",RS,c("-e",shQuote(sprintf("pkgdown::build_site(pkg=%s, install=FALSE, new_process=FALSE)",encodeString(root,quote='"')))))
} else record("downstream","blocked",detail="Install failed")
finish()
