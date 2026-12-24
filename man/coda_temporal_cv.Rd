\name{coda_temporal_cv}
\alias{coda_temporal_cv}
\title{Expanding-window compositional validation}
\description{Expanding-window compositional validation.}
\usage{
coda_temporal_cv(x, initial, h = 1, step = 1, lag = 1, lambda = 0, shrinkage = 0)
}
\arguments{
  \item{x}{Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros.}
  \item{initial}{Initial training length.}
  \item{h}{Forecast horizon in observation steps.}
  \item{step}{Spacing between forecast origins, in rows.}
  \item{lag}{Positive integer VAR order.}
  \item{lambda}{Nonnegative ridge penalty on lag coefficients (unscaled sum of squares).}
  \item{shrinkage}{Isotropic covariance shrinkage fraction between zero and one.}
}
\value{Aitchison errors by origin and horizon, horizon-specific RMSE.}
\details{Fixed model settings; refit at each origin using only earlier data. Overlapping horizons are not independent.}
\examples{
# coda_temporal_cv-01: Evaluate one-step prospective prediction
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  ts1 <- coda_ts(xt, 1:32); print(coda_temporal_cv(ts1,initial=20,h=1,lambda=1)$rmse)
})

# coda_temporal_cv-02: Evaluate performance by multi-step horizon
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  ts1 <- coda_ts(xt, 1:32); print(coda_temporal_cv(ts1,initial=20,h=3,lambda=1)$rmse)
})

# coda_temporal_cv-03: Evaluate a second-order model using spaced origins
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  ts1 <- coda_ts(xt, 1:32); print(coda_temporal_cv(ts1,initial=20,h=2,step=2,lag=2,lambda=1)$rmse)
})
}
