\name{coda_spatial_simulate}
\alias{coda_spatial_simulate}
\title{Joint conditional spatial simulation}
\description{Joint conditional spatial simulation.}
\usage{
coda_spatial_simulate(object, newdata, B = 100, target = c("latent", "observation"),
  seed = NULL)
}
\arguments{
  \item{object}{Fitted object of the corresponding class.}
  \item{newdata}{New projected coordinates, aligned blocks, positive sizes or mixture proportions, as appropriate.}
  \item{B}{Number of simulation draws (zero disables forecast simulation).}
  \item{target}{Latent field or independent new observation including nugget.}
  \item{seed}{Optional random seed (sets R random state).}
}
\value{Array B by prediction site by part.}
\details{Joint Gaussian prediction-error draws using separable site and coordinate covariance with unknown constant mean correction. Fixed fitted parameters; not a posterior over covariance parameters.}
\examples{
\donttest{
# coda_spatial_simulate-01: Simulate latent profiles jointly at new sites
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  f <- coda_kriging(xt, xy, range = 5)
  print(dim(coda_spatial_simulate(f, newxy, B = 30, seed = 12)))
})
}
\donttest{
# coda_spatial_simulate-02: Simulate new observations including nugget
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  f <- coda_kriging(xt, xy, range = 5, nugget = .2)
  a <- coda_spatial_simulate(f, newxy, B = 30, target = "observation", seed = 12)
  print(apply(a, c(2, 3), sd))
})
}
\donttest{
# coda_spatial_simulate-03: Check closure for percent-scale spatial draws
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  f <- coda_kriging(xt, xy, range = 5, total = 100)
  a <- coda_spatial_simulate(f, newxy, B = 20, seed = 12)
  print(range(apply(a, c(1, 2), sum)))
})
}
}
