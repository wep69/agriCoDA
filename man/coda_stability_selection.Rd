\name{coda_stability_selection}
\alias{coda_stability_selection}
\title{Descriptive stability of selected logcontrast parts}
\description{Descriptive stability of selected logcontrast parts.}
\usage{
coda_stability_selection(x,
  y,
  lambda=0.1,
  alpha=1,
  B=100L,
  fraction=0.5,
  group=NULL,
  threshold=0.8,
  coefficient_tol=1e-6,
  seed=123L)
}
\arguments{
  \item{x}{Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data.}
  \item{y}{Aligned numeric outcome vector. Binary training outcomes must be coded 0/1 and contain both classes; otherwise continuous.}
  \item{lambda}{Strictly positive regularization parameter, on the mean-loss scale.}
  \item{alpha}{Elastic-net mixing parameter between zero (ridge) and one (LASSO).}
  \item{B}{Number of repeated resamples or permutations (at least two).}
  \item{fraction}{Fraction of independent units drawn without replacement, strictly between zero and one.}
  \item{group}{Row-aligned independent group identifiers; NULL means individual rows for resampling. For differential analysis, two group labels.}
  \item{threshold}{Selection frequency cutoff, network absolute rho minimum or logratio variance maximum, as appropriate.}
  \item{coefficient_tol}{Positive absolute coefficient tolerance used to count selections.}
  \item{seed}{Integer seed, or NULL to use current RNG state.}
}
\value{A table of frequencies, coefficient draws, success count and errors.}
\details{Subsamples independent groups without replacement. Frequencies are descriptive, conditional on chosen lambda and alpha; no formal error-control claim.}
\examples{
\donttest{
# coda_stability_selection-01: Estimate selection frequencies from independent rows
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_stability_selection(x4,y,B=20,seed=12))
})
}

\donttest{
# coda_stability_selection-02: Subsample independent groups
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_stability_selection(x4,y,B=20,group=d$block,seed=12))
})
}

\donttest{
# coda_stability_selection-03: Compare a stronger regularization scenario
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_stability_selection(x4,y,lambda=.3,alpha=.5,B=20,seed=12))
})
}
}
