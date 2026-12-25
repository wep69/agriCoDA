\name{coda_wavelet}
\alias{coda_wavelet}
\title{Multivariate Haar wavelet decomposition}
\description{Multivariate Haar wavelet decomposition.}
\usage{
coda_wavelet(x, levels = NULL)
}
\arguments{
  \item{x}{Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros.}
  \item{levels}{Number of dyadic Haar levels, or NULL for all levels.}
}
\value{Detail matrices, approximation, scale energy and total energy.}
\details{Orthonormal dyadic Haar DWT of ILR coordinates; sum of squared coefficients is energy, invariant to orthonormal ILR rotations. No padding, coherence, significance or continuous Morlet analysis.}
\examples{
# coda_wavelet-01: Decompose all dyadic Haar scales
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  ts1 <- coda_ts(xt, 1:32)
  print(coda_wavelet(ts1)$energy)
})

# coda_wavelet-02: Retain only two levels
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  ts1 <- coda_ts(xt, 1:32)
  print(coda_wavelet(ts1, levels = 2)$energy)
})

# coda_wavelet-03: Check energy conservation and rotation invariance
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  ts1 <- coda_ts(xt, 1:32)
  a <- coda_wavelet(ts1)
  b <- coda_wavelet(coda_ts(xt, 1:32, basis = coda_sbp(sbp)))
  print(sum(a$energy) + a$approximation_energy - a$total_energy)
  print(max(abs(a$energy - b$energy)))
})
}
