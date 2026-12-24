\name{coda_uncertainty}
\alias{coda_uncertainty}
\title{Summarize uncertainty draws}
\description{Summarize uncertainty draws with explicit assumptions and reproducibility metadata.}
\usage{
coda_uncertainty(draws, level = 0.95)
}
\arguments{
\item{draws}{Retained draws per chain for Bayesian fits; numeric draw matrix/array or supported result for uncertainty summaries.}
\item{level}{Marginal confidence or credible level strictly between zero and one.}
}
\details{Summarizes numeric draw matrices or draw x row x part arrays. Bootstrap objects return bootstrap intervals; Bayesian fits return credible intervals. Raw quantiles are descriptive unless provenance establishes inference.}
\value{Marginal summary matrix or data frame, according to input class.}
\examples{
\donttest{
# coda_uncertainty-01: Summarize simulated quantities
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_uncertainty(cbind(logratio=log(x[,1]/x[,2]),mass=y)))
})
}

\donttest{
# coda_uncertainty-02: Summarize a bootstrap object as confidence intervals
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_uncertainty(coda_bootstrap(x,B=30,seed=12)))
})
}

\donttest{
# coda_uncertainty-03: Summarize posterior draws as credibility intervals
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_uncertainty(coda_bayes(x,draws=40,chains=2,seed=12)))
})
}
}
