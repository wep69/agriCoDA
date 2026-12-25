\name{coda_bayes_mixed}
\alias{coda_bayes_mixed}
\title{Bayesian multivariate random-intercept model}
\description{Bayesian multivariate random-intercept model with explicit assumptions and reproducibility metadata.}
\usage{
coda_bayes_mixed(y, data, group, rhs = ~1, basis = NULL, total = 1,
  prior = list(), draws = 1000L, chains = 4L, warmup = 1000L, seed = NULL)
}
\arguments{
\item{y}{Positive compositional responses aligned with metadata; for relevance, paired draws matched to x.}
\item{data}{Complete aligned metadata data frame, or NULL when not needed.}
\item{group}{Name of one grouping column, or NULL for independent model.}
\item{rhs}{Explicit one-sided model formula referencing metadata columns.}
\item{basis}{Optional named orthonormal ILR basis.}
\item{total}{Positive closure total for predictions.}
\item{prior}{Named list of M0 (p by q), V0 (p by p SPD), S0 (q by q SPD), nu0 (integer at least q+2), and for mixed models T0 and eta0 (same constraints as S0 and nu0).}
\item{draws}{Retained draws per chain for Bayesian fits; numeric draw matrix/array or supported result for uncertainty summaries.}
\item{chains}{Number of chains or independent direct-draw batches.}
\item{warmup}{Discarded Gibbs iterations per chain.}
\item{seed}{Optional local integer random seed; previous RNG state restored.}
}
\details{One grouping level, joint Gaussian ILR random intercepts and residual covariance. Gibbs sampling with proper conjugate priors and separate inverse-Wishart scale T0 and df eta0 for group covariance. No crossed or nested effects, slopes, AR1, non-Gaussian likelihoods, or prediction conditional on existing group effects. At least three groups, each with two or more rows, are required. This minimum is not a sample-size recommendation.}
\value{Bayesian fit with posterior fixed coefficients, residual and group covariance arrays.}
\examples{
\donttest{
# coda_bayes_mixed-01: Estimate multivariate block intercepts
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_posterior(coda_bayes_mixed(xb, d, "block", ~trt, draws = 40, chains = 2, warmup = 50,
    seed = 12))$summary)
})
}
\donttest{
# coda_bayes_mixed-02: Estimate a continuous dose effect with grouped dependence
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_posterior(coda_bayes_mixed(xb, d, "block", ~dose, draws = 40, chains = 2, warmup = 50,
    seed = 12))$summary)
})
}
\donttest{
# coda_bayes_mixed-03: Predict new grouped observations
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  f <- coda_bayes_mixed(xb, d, "block", ~trt, draws = 40, chains = 2, warmup = 50, seed = 12)
  print(dim(coda_posterior_predict(f, d[1:3, ], type = "predictive", new_group = c("new1", "new1",
    "new2"), seed = 12)))
})
}
}
