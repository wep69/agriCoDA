\name{coda_clustered_bootstrap}
\alias{coda_clustered_bootstrap}
\title{Whole-cluster compositional bootstrap}
\description{Whole-cluster compositional bootstrap with explicit assumptions and reproducibility metadata.}
\usage{
coda_clustered_bootstrap(x, cluster, statistic = .unc_default, data = NULL, B = 999L,
  strata = NULL, seed = NULL, min_success = 1, keep_indices = FALSE)
}
\arguments{
\item{x}{Composition matrix or supported data object; in relevance, paired positive draw matrix or three-dimensional array. For sensitivity, raw matrix may contain missing values requiring explicit handling.}
\item{cluster}{Cluster identifier per row; independent clusters are sampled with replacement.}
\item{statistic}{Function(x, data, index) returning a finite fixed-length named numeric vector for bootstrap; for propagation, function(draw). index contains source row and resampled group IDs.}
\item{data}{Complete aligned metadata data frame, or NULL when not needed.}
\item{B}{Number of bootstrap or Monte Carlo repetitions, at least two.}
\item{strata}{Optional stratum label per original row. Clusters cannot span strata.}
\item{seed}{Optional local integer random seed; previous RNG state restored.}
\item{min_success}{Minimum successful replicate fraction in (0,1]; default requires all successes.}
\item{keep_indices}{Retain source and resampling group identifiers for each successful replicate.}
}
\details{Samples independent clusters within strata, preserving all rows in each sampled cluster. Duplicate copies have distinct index$group IDs. A refit callback must use these IDs rather than merge repeated original cluster labels. Default row-weighted estimand may be inappropriate for informative cluster size.}
\value{Bootstrap object with observed statistic, replicate matrix, failure status, warnings, seed and optionally indices.}
\examples{
\donttest{
# coda_clustered_bootstrap-01: Resample complete experimental blocks
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_clustered_bootstrap(x, d$block, B = 30, seed = 12)$estimate)
})
}
\donttest{
# coda_clustered_bootstrap-02: Retain copies of sampled cluster IDs
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  b <- coda_clustered_bootstrap(x, d$block, B = 10, seed = 12, keep_indices = TRUE)
  print(b$indices[[1]])
})
}
\donttest{
# coda_clustered_bootstrap-03: Resample independent clusters within site strata
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  s <- ifelse(as.integer(d$block) <= 10, "north", "south")
  print(coda_clustered_bootstrap(x, d$block, strata = s, B = 30, seed = 12)$estimate)
})
}
}
