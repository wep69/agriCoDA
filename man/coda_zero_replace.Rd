\name{coda_zero_replace}
\alias{coda_zero_replace}
\title{Explicit multiplicative zero replacement}
\description{Explicit multiplicative zero replacement.}
\usage{
coda_zero_replace(x, delta, mechanism, total = .total_of(x))
}
\arguments{
  \item{x}{Nonnegative numeric composition or compositional object.}
  \item{delta}{Positive fraction of unit closure assigned to each zero; sum in each row must be less than one.}
  \item{mechanism}{Explicitly choose "rounded" or "sampling". Structural zeros are not supported.}
  \item{total}{Positive output closure constant.}
}
\value{Preprocessing object with raw data, composition, settings and changed zero positions.}
\details{Positive parts are proportionally rescaled, preserving their pairwise ratios. This is deterministic sensitivity preprocessing, not a model of count zeros.}
\examples{
# coda_zero_replace-01: Use a stated rounded-zero mechanism
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(head(coda_zero_replace(xz, .005, "rounded")$composition))
})

# coda_zero_replace-02: Use a sampling-zero scenario with smaller replacement
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(head(coda_zero_replace(xz, .001, "sampling")$composition))
})

# coda_zero_replace-03: Verify preservation of positive ratios
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  p <- coda_zero_replace(xz, .01, "rounded", total = 100)
  print(p$composition[1, 1] / p$composition[1, 3])
  print(xz[1, 1] / xz[1, 3])
})
}
