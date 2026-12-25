\name{coda_feature_importance}
\alias{coda_feature_importance}
\title{Held-out pivot logratio permutation importance}
\description{Held-out pivot logratio permutation importance.}
\usage{
coda_feature_importance(object,
  x,
  y,
  B=30L,
  seed=123L)
}
\arguments{
  \item{object}{Fitted agriCoDA model or omics object appropriate to the function.}
  \item{x}{Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data.}
  \item{y}{Aligned numeric outcome vector. Binary training outcomes must be coded 0/1 and contain both classes; otherwise continuous.}
  \item{B}{Number of repeated resamples or permutations (at least two).}
  \item{seed}{Integer seed, or NULL to use current RNG state.}
}
\value{Table of loss increases and permutation draws.}
\details{Positive raw holdout data only, row exchangeability required. Permutes one normalized pivot direction, preserving the orthogonal logratio complement. Does not isolate an absolute part effect or establish causality. Binary evaluation requires both classes.}
\examples{
\donttest{
# coda_feature_importance-01: Measure held-out pivot importance for continuous ridge
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  f <- coda_ml(x[1:40, ], y[1:40])
  print(coda_feature_importance(f, x[41:60, ], y[41:60], B = 10))
})
}
\donttest{
# coda_feature_importance-02: Measure held-out pivot importance for binary ridge
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  f <- coda_ml(x[1:40, ], binary[1:40], family = "binomial")
  print(coda_feature_importance(f, x[41:60, ], binary[41:60], B = 10))
})
}
\donttest{
# coda_feature_importance-03: Evaluate a four-part regularized signature
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  f <- coda_ml(x4[1:40, ], y[1:40], method = "logcontrast")
  print(coda_feature_importance(f, x4[41:60, ], y[41:60], B = 10))
})
}
}
