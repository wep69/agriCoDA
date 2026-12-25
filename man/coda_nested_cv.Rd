\name{coda_nested_cv}
\alias{coda_nested_cv}
\title{Nested group-aware evaluation and final refit}
\description{Nested group-aware evaluation and final refit.}
\usage{
coda_nested_cv(x,
  y,
  candidates,
  family=c("gaussian","binomial"),
  group=NULL,
  outer_k=5L,
  inner_k=4L,
  outer_folds=NULL,
  seed=123L,
  refit=TRUE)
}
\arguments{
  \item{x}{Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data.}
  \item{y}{Aligned numeric outcome vector. Binary training outcomes must be coded 0/1 and contain both classes; otherwise continuous.}
  \item{candidates}{Named list of prespecified balances (numerator and denominator character vectors), or named model configurations for nested CV, as appropriate.}
  \item{family}{Gaussian continuous outcome or binomial binary outcome.}
  \item{group}{Row-aligned independent group identifiers; NULL means individual rows for resampling. For differential analysis, two group labels.}
  \item{outer_k}{Number of outer folds.}
  \item{inner_k}{Number of inner folds, also used for final tuning.}
  \item{outer_folds}{Optional outer train/test partition (each row tested once).}
  \item{seed}{Integer seed, or NULL to use current RNG state.}
  \item{refit}{Whether to tune and fit a final model on all supplied observations, after outer evaluation.}
}
\value{Out-of-fold predictions, pooled metrics, history, models and optional final refit.}
\details{Each inner/outer training fit learns screening and transforms from training rows. Failed inner candidates are ineligible; no outer failures are silently discarded. Final tuning is separate from outer evaluation. Metrics weight rows equally. Groups must encode independent sampling units.}
\examples{
\donttest{
# coda_nested_cv-01: Compare continuous ridge and logcontrast
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_nested_cv(x, y, candidates, outer_k = 3, inner_k = 3, refit = FALSE)$metrics)
})
}
\donttest{
# coda_nested_cv-02: Estimate generalization to new groups
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_nested_cv(x, y, candidates, group = d$block, outer_k = 3, inner_k = 3,
    refit = FALSE)$metrics)
})
}
\donttest{
# coda_nested_cv-03: Tune binary ridge with nested folds
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_nested_cv(x, binary, bincandidates, family = "binomial", outer_k = 3, inner_k = 3,
    refit = FALSE)$metrics)
})
}
}
