\name{coda_grouped_cv}
\alias{coda_grouped_cv}
\title{Construct independent-group cross-validation folds}
\description{Construct independent-group cross-validation folds.}
\usage{
coda_grouped_cv(n,
  group=NULL,
  k=5L,
  seed=123L)
}
\arguments{
  \item{n}{Number of observations.}
  \item{group}{Row-aligned independent group identifiers; NULL means individual rows for resampling. For differential analysis, two group labels.}
  \item{k}{Number of folds or clusters, depending on function.}
  \item{seed}{Integer seed, or NULL to use current RNG state.}
}
\value{List of train/test index pairs.}
\details{Random tie order followed by size-balanced greedy assignment of whole groups. No outcome stratification; binary training folds need both classes.}
\examples{
\donttest{
# coda_grouped_cv-01: Split independent rows into folds
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(lapply(coda_grouped_cv(nrow(x), k = 3), function(f) length(f$test)))
})
}
\donttest{
# coda_grouped_cv-02: Check that no block crosses training and test
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  f <- coda_grouped_cv(nrow(x), d$block, k = 4)
  print(sapply(f, function(i) length(intersect(d$block[i$train], d$block[i$test]))))
})
}
\donttest{
# coda_grouped_cv-03: Balance unequal group sizes
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  g <- rep(1:6, c(2, 3, 4, 5, 6, 7))
  print(lapply(coda_grouped_cv(length(g), g, k = 3), function(f) length(f$test)))
})
}
}
