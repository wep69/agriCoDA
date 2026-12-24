\name{coda_zero_sensitivity}
\alias{coda_zero_sensitivity}
\title{Sensitivity to multiplicative zero replacement}
\description{Sensitivity to multiplicative zero replacement.}
\usage{
coda_zero_sensitivity(x, deltas, mechanism)
}
\arguments{
  \item{x}{Nonnegative compositions.}
  \item{deltas}{At least two distinct replacement fractions. First is baseline.}
  \item{mechanism}{Explicit rounded or sampling mechanism.}
}
\value{List of summary and preprocessing results.}
\details{Reports Aitchison shift relative to the first replacement and sample total variation. Does not select a scientifically correct delta.}
\examples{
# coda_zero_sensitivity-01: Inspect three rounded-zero replacement magnitudes
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_zero_sensitivity(xz,c(.001,.005,.01),"rounded")$summary)
})

# coda_zero_sensitivity-02: Assess sampling-zero replacement
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_zero_sensitivity(xz,c(.0001,.001,.005),"sampling")$summary)
})

# coda_zero_sensitivity-03: Check a no-zero control scenario
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_zero_sensitivity(x,c(.001,.01),"rounded")$summary)
})
}
