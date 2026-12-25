\name{coda_dispersion}
\alias{coda_dispersion}
\title{Multivariate group dispersion}
\description{Multivariate group dispersion.}
\usage{
coda_dispersion(x, group, permutations = 999L, basis = NULL,
  seed = NULL, type = c("median", "centroid"), bias_adjust = TRUE)
}
\arguments{
  \item{x}{Positive numeric matrix, data frame or compositional object. Rows are observations; named columns are parts. Zeros must be handled explicitly.}
  \item{group}{Group labels aligned with rows; missing labels are not permitted.}
  \item{permutations}{Positive integer for random permutations, or a matrix with one complete permutation of observation indices per row. Scientific exchangeability must be justified.}
  \item{basis}{Named orthonormal ILR basis, or NULL for the default Helmert basis.}
  \item{seed}{Optional integer seed; a supplied seed preserves the caller RNG state.}
  \item{type}{Spatial median or centroid.}
  \item{bias_adjust}{Apply the backend small-sample adjustment.}
}
\value{Distances to group centers, permutation test, table, backend and permutation matrix.}
\details{Requires vegan. Uses betadisper and residual permutation test. No automatic block adjustment; supplied permutation schemes require scientific justification.}
\examples{
\donttest{
# coda_dispersion-01: Compare distances to group medians
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("vegan", quietly = TRUE)) print(coda_dispersion(x, d$trt, permutations = 49,
    seed = 12)) else message("Optional dependency unavailable: vegan")
})
}
\donttest{
# coda_dispersion-02: Use group centroids instead
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("vegan", quietly = TRUE)) print(coda_dispersion(x, d$trt, type = "centroid",
    permutations = 49, seed = 12)) else message("Optional dependency unavailable: vegan")
})
}
\donttest{
# coda_dispersion-03: Examine four-part profiles with unequal sample sizes
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("vegan", quietly = TRUE)) print(coda_dispersion(x4, rep(c("a", "b"), c(20,
    40)), permutations = 49, seed = 12,
      bias_adjust = TRUE)) else message("Optional dependency unavailable: vegan")
})
}
}
