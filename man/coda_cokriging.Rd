\name{coda_cokriging}
\alias{coda_cokriging}
\title{Collocated separable compositional cokriging}
\description{Collocated separable compositional cokriging.}
\usage{
coda_cokriging(x, coords, range, nugget = 0.05, shrinkage = 0, basis = NULL, total = 1)
}
\arguments{
  \item{x}{Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros.}
  \item{coords}{Two-column matrix of projected coordinates in a common distance unit; rows aligned to x.}
  \item{range}{Positive exponential e-folding distance, in coordinate units.}
  \item{nugget}{Nonnegative independent nugget-to-spatial variance ratio.}
  \item{shrinkage}{Isotropic covariance shrinkage fraction between zero and one.}
  \item{basis}{Named orthonormal ILR basis or NULL for default Helmert.}
  \item{total}{Positive closure total.}
}
\value{Spatial fit with common-weight cokriging label.}
\details{Special case of joint prediction with all coordinates observed at all sites and separable covariance. The common weights coincide with ordinary kriging. Not a general linear model of coregionalization.}
\examples{
# coda_cokriging-01: Predict a colocalized multivariate spatial profile
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  f<-coda_cokriging(xt,xy,range=5); print(predict(f,newxy)$center)
})

# coda_cokriging-02: Use an alternative orthonormal basis
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  f<-coda_cokriging(xt,xy,range=5,basis=coda_sbp(sbp)); print(predict(f,newxy)$center)
})

# coda_cokriging-03: Inspect joint variance with covariance shrinkage
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  f<-coda_cokriging(xt,xy,range=5,shrinkage=.2); print(predict(f,newxy,joint=TRUE)$site_covariance)
})
}
