\name{coda_methods}
\alias{coda_methods}
\title{Inspect the agriCoDA method registry}
\description{Return the versioned inventory of exported functions and their structural audit status.}
\usage{coda_methods(module = NULL)}
\arguments{\item{module}{Character vector of source module names, or NULL for all.}}
\value{A data frame of function names, source modules,
  documentation titles and audit information.}
\details{A static inventory is not certification of numerical or statistical correctness. Runtime validation is recorded separately.}
\examples{
# coda_methods-01: Inspect complete installed function registry
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_methods()))
})

# coda_methods-02: Filter spatial functions
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_methods("spatial"))
})

# coda_methods-03: Find functions in two modules
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_methods(c("geometry","weights")))
})
}
