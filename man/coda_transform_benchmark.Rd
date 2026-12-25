\name{coda_transform_benchmark}
\alias{coda_transform_benchmark}
\title{Compare candidate compositional transformations}
\description{Compare candidate compositional transformations.}
\usage{
coda_transform_benchmark(x, methods = c("ilr","clr","alr","alpha","chipower"),
  powers = c(0.25,0.5,1), weights = NULL, reference = NULL, denominator = NULL)
}
\arguments{
  \item{x}{Compositions, possibly containing zeros.}
  \item{methods}{Unique supported method names.}
  \item{powers}{Distinct candidate powers for alpha and ChiPower.}
  \item{weights}{Named positive part weights for weighted methods.}
  \item{reference}{Matched positive reference; mandatory if x contains zeros.}
  \item{denominator}{ALR reference name; selected on positive inputs if NULL.}
}
\value{Ranking with per-candidate status, fitted transforms, and reference description.}
\details{In-sample descriptive comparison. Errors are retained; no silent imputation or predictive selection. Weighted CLR uses the weighted metric.}
\examples{
# coda_transform_benchmark-01: Compare positive logratio and power geometries
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_transform_benchmark(x)$ranking)
})

# coda_transform_benchmark-02: Compare alpha powers under a frozen reference
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_transform_benchmark(x, methods = c("alpha", "ilr"), powers = c(.1, .5, 1))$ranking)
})

# coda_transform_benchmark-03: Use a declared replacement reference for boundary input
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  p <- coda_zero_replace(xz, .005, "rounded")
  print(coda_transform_benchmark(xz, methods = c("alpha", "chipower", "ilr"),
    reference = p)$ranking)
})
}
