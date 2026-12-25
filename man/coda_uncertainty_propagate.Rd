\name{coda_uncertainty_propagate}
\alias{coda_uncertainty_propagate}
\title{Monte Carlo propagation of input uncertainty}
\description{Monte Carlo propagation of input uncertainty with explicit assumptions and reproducibility metadata.}
\usage{
coda_uncertainty_propagate(generator, statistic, B = 1000L, seed = NULL, level = 0.95)
}
\arguments{
\item{generator}{Function with no arguments generating one joint uncertainty realization.}
\item{statistic}{Function(x, data, index) returning a finite fixed-length named numeric vector for bootstrap; for propagation, function(draw). index contains source row and resampled group IDs.}
\item{B}{Number of bootstrap or Monte Carlo repetitions, at least two.}
\item{seed}{Optional local integer random seed; previous RNG state restored.}
\item{level}{Marginal confidence or credible level strictly between zero and one.}
}
\details{The generator must encode all scientifically required dependence and measurement uncertainty. Callback output is a fixed named numeric vector. Errors are not silently discarded.}
\value{List containing estimates, draws or scenario results and audit metadata.}
\examples{
\donttest{
# coda_uncertainty_propagate-01: Propagate uncertain positive measurements to a ratio
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_uncertainty_propagate(function() exp(rnorm(3)),
    function(a) c(ratio = log(a[1] / a[2])), B = 50, seed = 12)$summary)
})
}
\donttest{
# coda_uncertainty_propagate-02: Propagate a shared measurement factor to a composition
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  g <- function() {
    s <- exp(rnorm(1))
    setNames(s * c(2, 3, 5), c("A", "B", "C"))
  }
  print(coda_uncertainty_propagate(g, function(a) c(A = coda_close(a)[1, 1]), B = 50,
    seed = 12)$summary)
})
}
\donttest{
# coda_uncertainty_propagate-03: Propagate uncertainty in a rounded-zero replacement amount
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  g <- function() runif(1, .001, .01)
  print(coda_uncertainty_propagate(g,
    function(a) c(dispersion = coda_total_variation(coda_zero_replace(xz, a,
    "rounded"))), B = 50, seed = 12)$summary)
})
}
}
