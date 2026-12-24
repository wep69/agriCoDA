\name{coda_dirichlet}
\alias{coda_dirichlet}
\title{Fit a Dirichlet distribution by maximum likelihood}
\description{Fit a Dirichlet distribution by maximum likelihood.}
\usage{
coda_dirichlet(x, maxit = 1000L)
}
\arguments{
  \item{x}{Strictly positive nonconstant compositions.}
  \item{maxit}{Positive integer maximum optimizer iterations.}
}
\value{agri_coda_distribution object with concentration parameters, mean and log likelihood.}
\details{Optimizes log concentrations with numerical bounds and verifies convergence and score. No zeros or covariates; no confidence intervals in this release.}
\examples{
# coda_dirichlet-01: Estimate concentrations on simulated gamma-normalized input
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_dirichlet(gamma_x)$alpha)
})

# coda_dirichlet-02: Fit two-part beta-equivalent concentrations
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_dirichlet(gamma_x[,1:2])$alpha)
})

# coda_dirichlet-03: Compare a more concentrated synthetic sample
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_dirichlet(gamma_tight)$alpha)
})
}
