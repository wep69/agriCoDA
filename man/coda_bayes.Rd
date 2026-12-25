\name{coda_bayes}
\alias{coda_bayes}
\title{Conjugate Bayesian compositional center model}
\description{Conjugate Bayesian compositional center model with explicit assumptions and reproducibility metadata.}
\usage{
coda_bayes(y, basis = NULL, total = 1, prior = list(), draws = 1000L,
  chains = 4L, seed = NULL)
}
\arguments{
\item{y}{Positive compositional responses aligned with metadata; for relevance, paired draws matched to x.}
\item{basis}{Optional named orthonormal ILR basis.}
\item{total}{Positive closure total for predictions.}
\item{prior}{Named list of M0 (p by q), V0 (p by p SPD), S0 (q by q SPD), nu0 (integer at least q+2), and for mixed models T0 and eta0 (same constraints as S0 and nu0).}
\item{draws}{Retained draws per chain for Bayesian fits; numeric draw matrix/array or supported result for uncertainty summaries.}
\item{chains}{Number of chains or independent direct-draw batches.}
\item{seed}{Optional local integer random seed; previous RNG state restored.}
}
\details{Intercept-only joint Gaussian ILR model using direct posterior draws. Inverse ILR of mean coordinates is a compositional center, not the arithmetic expectation.}
\value{Bayesian fit with frozen design, prior, transform and posterior arrays.}
\examples{
\donttest{
# coda_bayes-01: Estimate a population center with conjugate draws
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_posterior(coda_bayes(x, draws = 40, chains = 2, seed = 12))$summary)
})
}
\donttest{
# coda_bayes-02: Use an explicitly tighter prior on intercept
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_posterior(coda_bayes(x, prior = list(V0 = matrix(.5, 1, 1)), draws = 40, chains = 2,
    seed = 12))$summary)
})
}
\donttest{
# coda_bayes-03: Fit a two-part population model
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_posterior(coda_bayes(two, draws = 40, chains = 2, seed = 12))$summary)
})
}
}
