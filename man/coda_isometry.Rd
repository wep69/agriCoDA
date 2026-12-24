\name{coda_isometry}
\alias{coda_isometry}
\title{Compare coordinate distance geometry}
\description{Compare coordinate distance geometry.}
\usage{
coda_isometry(reference, candidate)
}
\arguments{
  \item{reference}{Finite reference coordinates with at least three rows.}
  \item{candidate}{Matched candidate coordinates.}
}
\value{Scale, rescaled stress, unscaled error, maximum absolute error, Pearson distance correlation and Procrustes correlation.}
\details{Zero rescaled stress only indicates equality up to scale. Unscaled error is needed to assess exact isometry.}
\examples{
# coda_isometry-01: Check CLR and ILR distance agreement
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_isometry(coda_ilr(x),coda_clr(x)))
})

# coda_isometry-02: Distinguish scale-adjusted stress from unscaled error
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_isometry(coda_ilr(x),2*coda_ilr(x)))
})

# coda_isometry-03: Assess alternative ALR distortion
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_isometry(coda_ilr(x),coda_alr(x,"B")))
})
}
