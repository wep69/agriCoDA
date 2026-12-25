\name{coda_multiblock_pls}
\alias{coda_multiblock_pls}
\alias{predict.agri_coda_mb_pls}
\title{Weighted multiblock PLS1}
\description{Weighted multiblock PLS1.}
\usage{
coda_multiblock_pls(x, y, ncomp = 2)
\method{predict}{agri_coda_mb_pls}(object, newdata, ...)
}
\arguments{
  \item{x}{Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros.}
  \item{y}{Finite continuous response vector aligned to the rows.}
  \item{ncomp}{Positive integer number of components.}
  \item{object}{Fitted object of the corresponding class.}
  \item{newdata}{New projected coordinates, aligned blocks, positive sizes or mixture proportions, as appropriate.}
  \item{...}{Additional graphics or prediction arguments.}
}
\value{Fitted model with coefficients and predict method.}
\details{Optional pls SIMPLS engine on concatenated block coordinates for continuous response. No automatic tuning or block-specific latent model. Fit recipe inside training folds.}
\examples{
\donttest{
# coda_multiblock_pls-01: Predict yield from two weighted blocks
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("pls", quietly = TRUE)) print(coda_multiblock_pls(coda_multiblock(blocks), y,
    ncomp = 1)) else message("Optional dependency unavailable: pls")
})
}
\donttest{
# coda_multiblock_pls-02: Use equal rather than equal-inertia weights
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("pls", quietly = TRUE)) print(coda_multiblock_pls(coda_multiblock(blocks,
    weighting = "equal"), y, ncomp = 2)) else message("Optional dependency unavailable: pls")
})
}
\donttest{
# coda_multiblock_pls-03: Predict held-out aligned blocks
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("pls", quietly = TRUE)) {
    f <- coda_multiblock_pls(coda_multiblock(lapply(blocks, function(a) a[1:40, ])), y[1:40],
      ncomp = 1)
    print(predict(f, lapply(blocks, function(a) a[41:60, ])))
  } else {
    message("Optional dependency unavailable: pls")
  }
})
}
}
