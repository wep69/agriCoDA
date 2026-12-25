\name{coda_highdim_benchmark}
\alias{coda_highdim_benchmark}
\title{Compare learning strategies on shared outer folds}
\description{Compare learning strategies on shared outer folds.}
\usage{
coda_highdim_benchmark(x,
  y,
  strategies,
  family=c("gaussian","binomial"),
  group=NULL,
  outer_k=5L,
  inner_k=4L,
  seed=123L)
}
\arguments{
  \item{x}{Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data.}
  \item{y}{Aligned numeric outcome vector. Binary training outcomes must be coded 0/1 and contain both classes; otherwise continuous.}
  \item{strategies}{Named list of candidate grids for comparison on common outer folds.}
  \item{family}{Gaussian continuous outcome or binomial binary outcome.}
  \item{group}{Row-aligned independent group identifiers; NULL means individual rows for resampling. For differential analysis, two group labels.}
  \item{outer_k}{Number of outer folds.}
  \item{inner_k}{Number of inner folds, also used for final tuning.}
  \item{seed}{Integer seed, or NULL to use current RNG state.}
}
\value{Table of metrics/status and complete nested evaluations.}
\details{Each strategy supplies its own candidate grid; common outer folds. Descriptive comparison only, selecting a winner from these outer scores requires fresh evaluation. Failures retained.}
\examples{
\donttest{
# coda_highdim_benchmark-01: Compare strategies on shared independent folds
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_highdim_benchmark(x4, y, strategies, outer_k = 3, inner_k = 3)$table)
})
}
\donttest{
# coda_highdim_benchmark-02: Compare strategies on new groups
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_highdim_benchmark(x4, y, strategies, group = d$block, outer_k = 3, inner_k = 3)$table)
})
}
\donttest{
# coda_highdim_benchmark-03: Compare binary ridge representations
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  s <- list(ilr = list(a = list(method = "ridge")), clr = list(a = list(method = "ridge",
    transform = "clr")))
  print(coda_highdim_benchmark(x4, binary, s, family = "binomial", outer_k = 3, inner_k = 3)$table)
})
}
}
