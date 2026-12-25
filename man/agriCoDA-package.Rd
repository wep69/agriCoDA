\name{agriCoDA-package}
\alias{agriCoDA-package}
\alias{agriCoDA}
\docType{package}
\title{Compositional Data Analysis for Agricultural and Environmental Sciences}
\description{Integrated infrastructure for compositional data preparation, exploratory analysis, inference, prediction and reproducible reporting.}
\details{The package preserves original totals when available, requires explicit zero handling for logratio methods, and separates compositional effects from absolute quantities. Start with \code{\link{coda_data}}, \code{\link{coda_audit}} and \code{\link{coda_methods}}. Consult function documentation for assumptions, backend requirements and limitations. Each exported function has three contrasting examples. The installed reference manual can be opened with \code{utils::browseURL(system.file("examples", "contrastive", "manual.html", package = "agriCoDA"))}. Version 1.0.0 was validated with R 4.6.2 on Windows: R CMD check reports no errors or warnings, and the test scripts, contrasting examples and vignettes execute successfully. Nutrient diagnostic engines for DRIS and CND are intentionally outside scope.}
\seealso{\code{\link{coda_eda}}, \code{\link{coda_design}}, \code{\link{coda_nested_cv}}, \code{\link{coda_report}}}
