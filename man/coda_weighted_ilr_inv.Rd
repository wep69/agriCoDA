\name{coda_weighted_ilr_inv}
\alias{coda_weighted_ilr_inv}
\title{Inverse weighted ILR}
\description{Inverse weighted ILR.}
\usage{
coda_weighted_ilr_inv(z, weights = attr(z,"weights"),
  basis = attr(z,"weighted_basis"), total = 1)
}
\arguments{
  \item{z}{Named weighted ILR coordinates.}
  \item{weights}{Fitted part weights.}
  \item{basis}{Fitted weighted basis.}
  \item{total}{Closure constant.}
}
\value{Composition matrix.}
\details{Retain weights and basis from the forward transformation.}
\examples{
# coda_weighted_ilr_inv-01: Reconstruct from unequal weights
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(head(coda_weighted_ilr_inv(coda_weighted_ilr(x, w))))
})

# coda_weighted_ilr_inv-02: Return equal-weight coordinates to percentages
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(head(coda_weighted_ilr_inv(coda_weighted_ilr(x, c(A = 1, B = 1, C = 1)), total = 100)))
})

# coda_weighted_ilr_inv-03: Check round-trip in four parts
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  z <- coda_weighted_ilr(x4, c(A = 1, B = 2, C = 3, D = 4))
  print(max(abs(coda_weighted_ilr_inv(z) - coda_close(x4))))
})
}
