\name{coda_prior_sensitivity}
\alias{coda_prior_sensitivity}
\title{Compare Bayesian prior specifications}
\description{Compare Bayesian prior specifications with explicit assumptions and reproducibility metadata.}
\usage{
coda_prior_sensitivity(y, data = NULL, rhs = ~1, priors, group = NULL, basis = NULL,
  total = 1, draws = 1000L, chains = 4L, warmup = 1000L,
  seed = NULL, level = 0.95)
}
\arguments{
\item{y}{Positive compositional responses aligned with metadata; for relevance, paired draws matched to x.}
\item{data}{Complete aligned metadata data frame, or NULL when not needed.}
\item{rhs}{Explicit one-sided model formula referencing metadata columns.}
\item{priors}{Named list of at least two prior specifications.}
\item{group}{Name of one grouping column, or NULL for independent model.}
\item{basis}{Optional named orthonormal ILR basis.}
\item{total}{Positive closure total for predictions.}
\item{draws}{Retained draws per chain for Bayesian fits; numeric draw matrix/array or supported result for uncertainty summaries.}
\item{chains}{Number of chains or independent direct-draw batches.}
\item{warmup}{Discarded Gibbs iterations per chain.}
\item{seed}{Optional local integer random seed; previous RNG state restored.}
\item{level}{Marginal confidence or credible level strictly between zero and one.}
}
\details{Fits each named prior, with no automatic selection, averaging or evidence ranking. For hierarchical fits inspect diagnostics for every scenario. Errors stop the comparison.}
\value{List containing estimates, draws or scenario results and audit metadata.}
\examples{
\donttest{
# coda_prior_sensitivity-01: Contrast two intercept prior scales
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_prior_sensitivity(x, priors = list(wide = list(), tight = list(V0 = matrix(.5, 1, 1))),
    draws = 40, chains = 2, seed = 12)$summaries)
})
}
\donttest{
# coda_prior_sensitivity-02: Contrast prior scales for a slope model
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_prior_sensitivity(x, d, ~dose, priors = list(wide = list(V0 = diag(10, 2)),
    tight = list(V0 = diag(1, 2))), draws = 40, chains = 2, seed = 12)$summaries)
})
}
\donttest{
# coda_prior_sensitivity-03: Compare intercept prior scales in hierarchical regression
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_prior_sensitivity(xb, d, ~1, group = "block", priors = list(wide = list(),
    tight = list(V0 = matrix(.5, 1, 1))), draws = 40, chains = 2, warmup = 50, seed = 12)$summaries)
})
}
}
