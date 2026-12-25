\name{coda_multiverse}
\alias{coda_multiverse}
\title{Compositional multiverse analysis}
\description{Compositional multiverse analysis with explicit assumptions and reproducibility metadata.}
\usage{
coda_multiverse(x, scenarios, analysis, data = NULL, baseline = NULL, seed = NULL)
}
\arguments{
\item{x}{Composition matrix or supported data object; in relevance, paired positive draw matrix or three-dimensional array. For sensitivity, raw matrix may contain missing values requiring explicit handling.}
\item{scenarios}{At least two named scientifically admissible scenario specifications.}
\item{analysis}{Function(x, data, spec) returning a common finite named numeric vector.}
\item{data}{Complete aligned metadata data frame, or NULL when not needed.}
\item{baseline}{Name of reference scenario; defaults to first.}
\item{seed}{Optional local integer random seed; previous RNG state restored.}
}
\details{Alias for explicit sensitivity scenarios. Predefine scientifically admissible alternatives and compare common estimands, preferably on frozen data splits.}
\value{List containing estimates, draws or scenario results and audit metadata.}
\examples{
\donttest{
# coda_multiverse-01: Compare replacement assumptions without choosing by p value
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  s <- function(x, data, spec) c(total = coda_total_variation(coda_zero_replace(x, spec,
    "rounded")))
  print(coda_multiverse(xz, list(a = .001, b = .005, c = .01), s)$estimates)
})
}
\donttest{
# coda_multiverse-02: Compare alternative power geometries using the same distortion metric
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  s <- function(x, data, spec) c(stress = coda_isometry(coda_ilr(x), coda_alpha(x, spec))$stress)
  print(coda_multiverse(x, list(a = .25, b = .5, c = 1), s)$estimates)
})
}
\donttest{
# coda_multiverse-03: Compare candidate models on a fixed held-out set
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  s <- function(x, data, spec) {
    f <- coda_lasso(x[1:40, ], data$y[1:40], lambda = spec)
    c(mse = mean((predict(f, x[41:60, ]) - data$y[41:60])^2))
  }
  print(coda_multiverse(x, list(a = .05, b = .1, c = .2), s, data = data.frame(y = y))$estimates)
})
}
}
