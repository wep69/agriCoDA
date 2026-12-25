\name{coda_forecast}
\alias{coda_forecast}
\title{Joint compositional forecasts}
\description{Joint compositional forecasts.}
\usage{
coda_forecast(object, h = 1, B = 0, level = 0.95, seed = NULL)
}
\arguments{
  \item{object}{Fitted object of the corresponding class.}
  \item{h}{Forecast horizon in observation steps.}
  \item{B}{Number of simulation draws (zero disables forecast simulation).}
  \item{level}{Marginal prediction interval probability between zero and one.}
  \item{seed}{Optional random seed (sets R random state).}
}
\value{List with centers, ILR, times and optional draws and marginal intervals.}
\details{Recursive VAR forecasting; center is inverse ILR of conditional mean. Simulated marginal intervals incorporate Gaussian innovation uncertainty only, not coefficient uncertainty.}
\examples{
\donttest{
# coda_forecast-01: Generate one-step center forecasts
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  ts1 <- coda_ts(xt, 1:32)
  print(coda_forecast(coda_dynamic(ts1, lambda = 1), h = 1)$center)
})
}
\donttest{
# coda_forecast-02: Simulate multi-step predictive uncertainty
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  ts1 <- coda_ts(xt, 1:32)
  print(coda_forecast(coda_dynamic(ts1, lambda = 1), h = 4, B = 50, seed = 12)$lower)
})
}
\donttest{
# coda_forecast-03: Verify closure of simulated percentage paths
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  f <- coda_dynamic(coda_ts(xt, 1:32, total = 100), lambda = 1)
  a <- coda_forecast(f, h = 3, B = 30, seed = 12)
  print(range(apply(a$draws, c(1, 2), sum)))
})
}
}
