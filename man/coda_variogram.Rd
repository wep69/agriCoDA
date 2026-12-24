\name{coda_variogram}
\alias{coda_variogram}
\title{Empirical ILR cross-variograms}
\description{Empirical ILR cross-variograms.}
\usage{
coda_variogram(x, coords, breaks, basis = NULL)
}
\arguments{
  \item{x}{Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros.}
  \item{coords}{Two-column matrix of projected coordinates in a common distance unit; rows aligned to x.}
  \item{breaks}{Strictly increasing nonnegative distance-bin boundaries.}
  \item{basis}{Named orthonormal ILR basis or NULL for default Helmert.}
}
\value{List with table, cross_variogram array and basis.}
\details{Matrix-valued empirical semivariograms by projected distance bin; trace is half the mean squared Aitchison increment. Empty bins return NA.}
\examples{
# coda_variogram-01: Compute total semivariation in distance bins
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_variogram(xt,xy,c(0,5,15,40))$table)
})

# coda_variogram-02: Inspect cross-variograms in a balance basis
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_variogram(xt,xy,c(0,5,15,40),basis=coda_sbp(sbp))$cross_variogram)
})

# coda_variogram-03: Use wider bins to assess pair support
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_variogram(xt,xy,c(0,10,20,40))$table)
})
}
