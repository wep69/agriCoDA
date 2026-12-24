\name{coda_zero_audit}
\alias{coda_zero_audit}
\title{Locate zeros without replacement}
\description{Locate zeros without replacement.}
\usage{
coda_zero_audit(x)
}
\arguments{
  \item{x}{Numeric input or compositional object.}
}
\value{A list with counts by part and row, positions and explicit unknown mechanism.}
\details{Zeros are not replaced. Distinguishing structural absence, sampling and censoring requires scientific metadata.}
\examples{
# coda_zero_audit-01: Confirm the absence of zeros
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_zero_audit(x)$by_part)
})

# coda_zero_audit-02: Locate individual nondetects
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_zero_audit(xz)$positions)
})

# coda_zero_audit-03: Retain evidence of replacement
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_zero_audit(coda_zero_replace(xz, .005, "rounded")))
})
}
