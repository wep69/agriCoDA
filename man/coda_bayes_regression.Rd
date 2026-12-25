\name{coda_bayes_regression}
\alias{coda_bayes_regression}
\title{Conjugate Bayesian joint logistic-normal regression}
\description{Conjugate Bayesian joint logistic-normal regression with explicit assumptions and reproducibility metadata.}
\usage{
coda_bayes_regression(y, data = NULL, rhs = ~1, basis = NULL, total = 1,
  prior = list(), draws = 1000L, chains = 4L, seed = NULL)
}
\arguments{
\item{y}{Positive compositional responses aligned with metadata; for relevance, paired draws matched to x.}
\item{data}{Complete aligned metadata data frame, or NULL when not needed.}
\item{rhs}{Explicit one-sided model formula referencing metadata columns.}
\item{basis}{Optional named orthonormal ILR basis.}
\item{total}{Positive closure total for predictions.}
\item{prior}{Named list of M0 (p by q), V0 (p by p SPD), S0 (q by q SPD), nu0 (integer at least q+2), and for mixed models T0 and eta0 (same constraints as S0 and nu0).}
\item{draws}{Retained draws per chain for Bayesian fits; numeric draw matrix/array or supported result for uncertainty summaries.}
\item{chains}{Number of chains or independent direct-draw batches.}
\item{seed}{Optional local integer random seed; previous RNG state restored.}
}
\details{Gaussian multivariate regression in fixed ILR coordinates. Matrix-normal inverse-Wishart conjugate prior, independent direct posterior draws (not MCMC). Defaults M0=0, V0=10 I, S0=I, nu0=q+2. Priors are on the ILR scale and must be justified; for custom priors rotation requires consistent transformation. Full rank design required.}
\value{Bayesian fit with frozen design, exact posterior parameters and posterior arrays.}
\examples{
\donttest{
# coda_bayes_regression-01: Estimate group effects jointly
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_posterior(coda_bayes_regression(x, d, ~trt, draws = 40, chains = 2,
    seed = 12))$summary)
})
}
\donttest{
# coda_bayes_regression-02: Model a continuous dose
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_posterior(coda_bayes_regression(x, d, ~dose, draws = 40, chains = 2,
    seed = 12))$summary)
})
}
\donttest{
# coda_bayes_regression-03: Compare adjusted centers conditional on blocks
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  f <- coda_bayes_regression(x, d, ~ block + trt, draws = 40, chains = 2, seed = 12)
  print(dim(coda_posterior_predict(f, d[1:3, ])))
})
}
}
