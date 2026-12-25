\name{coda_spatial_cv}
\alias{coda_spatial_cv}
\title{Spatial hold-group-out validation}
\description{Spatial hold-group-out validation.}
\usage{
coda_spatial_cv(x, coords, group, range, nugget = 0.05, shrinkage = 0, basis = NULL,
  total = 1)
}
\arguments{
  \item{x}{Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros.}
  \item{coords}{Two-column matrix of projected coordinates in a common distance unit; rows aligned to x.}
  \item{group}{Spatial group label per row; groups are held out whole.}
  \item{range}{Positive exponential e-folding distance, in coordinate units.}
  \item{nugget}{Nonnegative independent nugget-to-spatial variance ratio.}
  \item{shrinkage}{Isotropic covariance shrinkage fraction between zero and one.}
  \item{basis}{Named orthonormal ILR basis or NULL for default Helmert.}
  \item{total}{Positive closure total.}
}
\value{Predictions, Aitchison errors and RMSE.}
\details{Groups must be defined independently of response. All sites of each group held out. Range, nugget and shrinkage fixed in advance; no buffered or nested tuning.}
\examples{
# coda_spatial_cv-01: Hold out contiguous groups of locations
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_spatial_cv(xt,xy,rep(1:4,each=8),range=5)$rmse)
})

# coda_spatial_cv-02: Assess a different assumed spatial range
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_spatial_cv(xt,xy,rep(1:4,each=8),range=15)$rmse)
})

# coda_spatial_cv-03: Compare interleaved holdouts to contiguous groups descriptively
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_spatial_cv(xt,xy,rep(1:4,8),range=5)$rmse)
})
}
