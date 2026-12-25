\name{coda_posterior}
\alias{coda_posterior}
\title{Summarize Bayesian parameter draws}
\description{Summarize Bayesian parameter draws with explicit assumptions and reproducibility metadata.}
\usage{
coda_posterior(object, level = 0.95, keep_draws = FALSE)
}
\arguments{
\item{object}{Compatible fitted model or bootstrap result, as described below.}
\item{level}{Marginal confidence or credible level strictly between zero and one.}
\item{keep_draws}{Return raw parameter draws in addition to summaries.}
}
\details{Marginal equal-tail credible intervals, chain and iteration IDs. Includes fixed effects and lower triangles of residual and (if present) group covariance. Random intercepts are not retained.}
\value{List with summary, optional draws, chain and iteration identifiers.}
\examples{
\donttest{
# coda_posterior-01: Summarize direct conjugate draws
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_posterior(coda_bayes(x, draws = 40, chains = 2, seed = 12))$summary)
})
}
\donttest{
# coda_posterior-02: Keep coefficient draws for further calculations
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  f <- coda_bayes_regression(x, d, ~dose, draws = 40, chains = 2, seed = 12)
  str(coda_posterior(f, keep_draws = TRUE), max.level = 1)
})
}
\donttest{
# coda_posterior-03: Summarize a hierarchical model at a different credibility level
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  f <- coda_bayes_mixed(xb, d, "block", ~trt, draws = 40, chains = 2, warmup = 50, seed = 12)
  print(coda_posterior(f, level = .9)$summary)
})
}
}
