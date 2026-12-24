\name{coda_dynamic}
\alias{coda_dynamic}
\title{Vector autoregression in ILR}
\description{Vector autoregression in ILR.}
\usage{
coda_dynamic(x, lag = 1, lambda = 0, shrinkage = 0)
}
\arguments{
  \item{x}{Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros.}
  \item{lag}{Positive integer VAR order.}
  \item{lambda}{Nonnegative ridge penalty on lag coefficients (unscaled sum of squares).}
  \item{shrinkage}{Isotropic covariance shrinkage fraction between zero and one.}
}
\value{Dynamic model with coefficients, Sigma, residuals and spectral radius.}
\details{Joint VAR with common lags, unpenalized intercept and optional ridge. Gaussian innovation covariance estimated by residual ML-style divisor and optional isotropic shrinkage. Warns for spectral radius at least one; no automatic stationarity correction.}
\examples{
# coda_dynamic-01: Fit a first-order VAR
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  ts1 <- coda_ts(xt, 1:32); print(coda_dynamic(ts1,lag=1)$spectral_radius)
})

# coda_dynamic-02: Regularize a second-order VAR
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  ts1 <- coda_ts(xt, 1:32); print(coda_dynamic(ts1,lag=2,lambda=1)$spectral_radius)
})

# coda_dynamic-03: Use isotropic innovation covariance shrinkage
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  ts1 <- coda_ts(xt, 1:32); print(coda_dynamic(ts1,lag=1,lambda=.2,shrinkage=.2))
})
}
