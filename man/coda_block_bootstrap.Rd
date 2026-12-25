\name{coda_block_bootstrap}
\alias{coda_block_bootstrap}
\title{Circular moving-block bootstrap}
\description{Circular moving-block bootstrap with explicit assumptions and reproducibility metadata.}
\usage{
coda_block_bootstrap(x, block_length, statistic = .unc_default, data = NULL,
  B = 999L, seed = NULL, min_success = 1, keep_indices = FALSE)
}
\arguments{
\item{x}{Composition matrix or supported data object; in relevance, paired positive draw matrix or three-dimensional array. For sensitivity, raw matrix may contain missing values requiring explicit handling.}
\item{block_length}{Integer block length, less than number of ordered rows.}
\item{statistic}{Function(x, data, index) returning a finite fixed-length named numeric vector for bootstrap; for propagation, function(draw). index contains source row and resampled group IDs.}
\item{data}{Complete aligned metadata data frame, or NULL when not needed.}
\item{B}{Number of bootstrap or Monte Carlo repetitions, at least two.}
\item{seed}{Optional local integer random seed; previous RNG state restored.}
\item{min_success}{Minimum successful replicate fraction in (0,1]; default requires all successes.}
\item{keep_indices}{Retain source and resampling group identifiers for each successful replicate.}
}
\details{For a single stationary ordered series, circular blocks are sampled and concatenated, truncating the last block. Not the same as resampling agricultural experimental blocks. Use whole-cluster bootstrap for independent experimental blocks. No automatic block length selection.}
\value{Bootstrap object with observed statistic, replicate matrix, failure status, warnings, seed and optionally indices.}
\examples{
\donttest{
# coda_block_bootstrap-01: Resample three successive times
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_block_bootstrap(xt, 3, B = 30, seed = 12)$estimate)
})
}
\donttest{
# coda_block_bootstrap-02: Inspect blocks of length eight
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  b <- coda_block_bootstrap(xt, 8, B = 10, seed = 12, keep_indices = TRUE)
  print(b$indices[[1]])
})
}
\donttest{
# coda_block_bootstrap-03: Estimate uncertainty for a specified temporal logratio
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  s <- function(x, data, index) c(ratio = mean(log(x[, 1] / x[, 2])))
  print(coda_block_bootstrap(xt, 4, statistic = s, B = 30, seed = 12)$draws[1:5, ])
})
}
}
