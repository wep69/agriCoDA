\name{coda_bayes_diagnostics}
\alias{coda_bayes_diagnostics}
\title{Bayesian sampling diagnostics}
\description{Bayesian sampling diagnostics with explicit assumptions and reproducibility metadata.}
\usage{
coda_bayes_diagnostics(object)
}
\arguments{
\item{object}{Compatible fitted model or bootstrap result, as described below.}
}
\details{For Gibbs sampling, optional posterior package computes rank-normalized split Rhat, bulk/tail ESS and MCSE for stored parameters. Thresholds are screening only. Direct independent conjugate draws do not require MCMC convergence diagnostics. No automatic model adequacy or posterior predictive checks.}
\value{List containing estimates, draws or scenario results and audit metadata.}
\examples{
\donttest{
# coda_bayes_diagnostics-01: Recognize direct independent posterior draws
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_bayes_diagnostics(coda_bayes(x, draws = 40, chains = 2, seed = 12)))
})
}
\donttest{
# coda_bayes_diagnostics-02: Inspect a short hierarchical chain diagnostic demonstration
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("posterior",
    quietly = TRUE)) print(coda_bayes_diagnostics(coda_bayes_mixed(xb, d, "block", ~trt,
    draws = 100, chains = 2, warmup = 100,
      seed = 12))) else message("Optional dependency unavailable: posterior")
})
}
\donttest{
# coda_bayes_diagnostics-03: Inspect diagnostics with four chains and a different model
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("posterior",
    quietly = TRUE)) print(coda_bayes_diagnostics(coda_bayes_mixed(xb, d, "block", ~dose,
    draws = 100, chains = 4, warmup = 100,
      seed = 12))) else message("Optional dependency unavailable: posterior")
})
}
}
