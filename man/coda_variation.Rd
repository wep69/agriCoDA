\name{coda_variation}
\alias{coda_variation}
\title{Logratio variation matrix}
\description{Logratio variation matrix.}
\usage{
coda_variation(x)
}
\arguments{
  \item{x}{Strictly positive numeric input with at least two observations.}
}
\value{Symmetric matrix of sample variances of pairwise logratios.}
\details{The diagonal is zero. Sample variances use n-1.}
\examples{
# coda_variation-01: Identify comparatively stable ratios
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_variation(x))
})

# coda_variation-02: Measure the variability of a two-part ratio
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_variation(two))
})

# coda_variation-03: Check invariance to row-specific mass changes
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  stopifnot(isTRUE(all.equal(coda_variation(x4), coda_variation(x4*seq_len(nrow(x4))))))
})
}
