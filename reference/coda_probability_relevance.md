# Paired-draw compositional relevance

Paired-draw compositional relevance with explicit assumptions and
reproducibility metadata.

## Usage

``` r
coda_probability_relevance(x, y, threshold, source = c("posterior", "bootstrap",
  "simulation"), iid = FALSE)
```

## Arguments

- x:

  Composition matrix or supported data object; in relevance, paired
  positive draw matrix or three-dimensional array. For sensitivity, raw
  matrix may contain missing values requiring explicit handling.

- y:

  Positive compositional responses aligned with metadata; for relevance,
  paired draws matched to x.

- threshold:

  Positive pre-specified Aitchison distance threshold.

- source:

  Explicit draw provenance: posterior, bootstrap or simulation.

- iid:

  Compute binomial Monte Carlo standard error only if independent draws.

## Details

Computes fraction of paired Aitchison distances at or above threshold.
Source must be explicitly supplied. Bootstrap fraction is not posterior
probability or frequentist p-value. IID Monte Carlo SE is meaningful
only for independent draws, not autocorrelated MCMC.

## Value

List with comparison table, paired distance draws, provenance and
interpretation.

## Examples

``` r
# \donttest{
# coda_probability_relevance-01: Compare paired simulated profiles
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_probability_relevance(x, coda_perturb(x, c(A = 2, B = 1, C = 1)), .3,
    source = "simulation")$table)
})
#>    comparison fraction_exceeds fraction_below median_distance mcse_iid
#> 1 comparison1                1              0       0.5659523       NA
# }
# \donttest{
# coda_probability_relevance-02: Compare paired conjugate posterior centers
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  f <- coda_bayes_regression(x, d, ~trt, draws = 40, chains = 2, seed = 12)
  p <- coda_posterior_predict(f, d[1:2, ])
  a <- matrix(p[, 1, ], ncol = 3, dimnames = list(NULL, colnames(x)))
  b <- matrix(p[, 2, ], ncol = 3, dimnames = list(NULL, colnames(x)))
  print(coda_probability_relevance(a, b, .3, source = "posterior", iid = TRUE)$table)
})
#>    comparison fraction_exceeds fraction_below median_distance  mcse_iid
#> 1 comparison1            0.325          0.675       0.2366531 0.0523659
# }
# \donttest{
# coda_probability_relevance-03: Distinguish bootstrap exceedance from posterior probability
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  b <- coda_bootstrap(x, statistic = function(x, data, index) setNames(as.numeric(coda_center(x)),
    colnames(x)), B = 30, seed = 12)
  ref <- matrix(rep(coda_center(x), each = nrow(b$draws)), ncol = 3, dimnames = list(NULL,
    colnames(x)))
  print(coda_probability_relevance(b$draws, ref, .2, source = "bootstrap")$table)
})
#>    comparison fraction_exceeds fraction_below median_distance mcse_iid
#> 1 comparison1              0.1            0.9      0.09539993       NA
# }
```
