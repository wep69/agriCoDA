\name{coda_permanova}
\alias{coda_permanova}
\title{Permutational multivariate analysis of variance}
\description{Permutational multivariate analysis of variance.}
\usage{
coda_permanova(x, group, permutations = 999L, basis = NULL,
  seed = NULL, block = NULL)
}
\arguments{
  \item{x}{Positive numeric matrix, data frame or compositional object. Rows are observations; named columns are parts. Zeros must be handled explicitly.}
  \item{group}{Group labels aligned with rows; missing labels are not permitted.}
  \item{permutations}{Positive integer for random permutations, or a matrix with one complete permutation of observation indices per row. Scientific exchangeability must be justified.}
  \item{basis}{Named orthonormal ILR basis, or NULL for the default Helmert basis.}
  \item{seed}{Optional integer seed; a supplied seed preserves the caller RNG state.}
  \item{block}{Optional complete randomized block labels, exactly one observation per treatment per block.}
}
\value{Permutation test table, scheme, permutation matrix, transform and seed.}
\details{Requires vegan. One-way test for independent exchangeable units; complete randomized blocks use a marginal treatment test adjusting for block with within-block permutations. Block p-values are not returned. Arbitrary repeated or split-plot designs are unsupported. Check differences in group dispersion.}
\examples{
\donttest{
# coda_permanova-01: Test independent group differences in distances
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("vegan", quietly = TRUE)) print(coda_permanova(x, d$trt, permutations = 49,
    seed = 12)) else message("Optional dependency unavailable: vegan")
})
}
\donttest{
# coda_permanova-02: Respect complete-block exchangeability
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("vegan", quietly = TRUE)) print(coda_permanova(x, d$trt, block = d$block,
    permutations = 49, seed = 12)) else message("Optional dependency unavailable: vegan")
})
}
\donttest{
# coda_permanova-03: Use a two-part independent example
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("vegan", quietly = TRUE)) print(coda_permanova(two, rep(c("a", "b"),
    each = 3), permutations = 19, seed = 12)) else message("Optional dependency unavailable: vegan")
})
}
}
