\name{coda_bootstrap_ci}
\alias{coda_bootstrap_ci}
\title{Pointwise bootstrap confidence intervals}
\description{Pointwise bootstrap confidence intervals with explicit assumptions and reproducibility metadata.}
\usage{
coda_bootstrap_ci(object, level = 0.95, method = c("percentile", "basic", "normal"))
}
\arguments{
\item{object}{Compatible fitted model or bootstrap result, as described below.}
\item{level}{Marginal confidence or credible level strictly between zero and one.}
\item{method}{Interval method.}
}
\details{Quantile, basic or bias-corrected normal approximation, based on successful replicates. No BCa, studentized, simultaneous or compositional confidence region. Inverse-transforming marginal bounds does not construct a joint interval.}
\value{Data frame with point estimates, bias, standard errors and pointwise interval endpoints.}
\examples{
\donttest{
# coda_bootstrap_ci-01: Construct percentile intervals for the default statistic
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_bootstrap_ci(coda_bootstrap(x, B = 50, seed = 12)))
})
}
\donttest{
# coda_bootstrap_ci-02: Construct basic intervals for an explicitly selected ratio
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  s <- function(x, data, index) c(ratio = mean(log(x[, 1] / x[, 2])))
  print(coda_bootstrap_ci(coda_bootstrap(x, s, B = 50, seed = 12), method = "basic"))
})
}
\donttest{
# coda_bootstrap_ci-03: Use normal intervals after cluster reallocation
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_bootstrap_ci(coda_clustered_bootstrap(x, d$block, B = 50, seed = 12),
    method = "normal", level = .9))
})
}
}
