\name{coda_multiblock_pca}
\alias{coda_multiblock_pca}
\alias{predict.agri_coda_mb_pca}
\title{Weighted concatenated multiblock PCA}
\description{Weighted concatenated multiblock PCA.}
\usage{
coda_multiblock_pca(x, ncomp = 2)
\method{predict}{agri_coda_mb_pca}(object, newdata, ...)
}
\arguments{
  \item{x}{Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros.}
  \item{ncomp}{Positive integer number of components.}
  \item{object}{Fitted object of the corresponding class.}
  \item{newdata}{New projected coordinates, aligned blocks, positive sizes or mixture proportions, as appropriate.}
  \item{...}{Additional graphics or prediction arguments.}
}
\value{Scores, rotation, explained fraction and block contributions; predict supports aligned new blocks.}
\details{PCA on weighted concatenated ILR coordinates. Block contribution is sum of squared global loadings within each block. First-singular weighting is MFA-style, not a complete MFA implementation.}
\examples{
# coda_multiblock_pca-01: Ordinate equal-inertia blocks
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_multiblock_pca(coda_multiblock(blocks), ncomp = 2)$block_contribution)
})

# coda_multiblock_pca-02: Retain one component after first-singular weighting
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_multiblock_pca(coda_multiblock(blocks, weighting = "first_singular"),
    ncomp = 1)$variance_fraction)
})

# coda_multiblock_pca-03: Project held-out aligned blocks
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  b <- lapply(blocks, function(a) a[1:40, ])
  f <- coda_multiblock_pca(coda_multiblock(b), ncomp = 2)
  print(head(predict(f, lapply(blocks, function(a) a[41:60, ]))))
})
}
