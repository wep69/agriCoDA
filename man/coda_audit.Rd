\name{coda_audit}
\alias{coda_audit}
\title{Audit compositional input}
\description{Audit compositional input.}
\usage{
coda_audit(x)
}
\arguments{
  \item{x}{Numeric matrix, vector, numeric data frame or compositional object.}
}
\value{A list with counts of missing, infinite, negative and zero values, original totals and logratio readiness.}
\details{Inspects observed data, not closed values, for a compositional object. Does not infer the mechanism of zeros or verify scientific suitability.}
\examples{
# coda_audit-01: Audit positive input before logratios
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_audit(x))
})

# coda_audit-02: Detect missing measurements
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_audit(xm))
})

# coda_audit-03: Compare original and current readiness after explicit replacement
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_audit(coda_zero_replace(xz, .005, "rounded")))
})
}
