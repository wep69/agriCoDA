# Row and stratified compositional bootstrap

Row and stratified compositional bootstrap with explicit assumptions and
reproducibility metadata.

## Usage

``` r
coda_bootstrap(x, statistic = .unc_default, data = NULL, B = 999L,
  strata = NULL, seed = NULL, min_success = 1, keep_indices = FALSE)
```

## Arguments

- x:

  Composition matrix or supported data object; in relevance, paired
  positive draw matrix or three-dimensional array. For sensitivity, raw
  matrix may contain missing values requiring explicit handling.

- statistic:

  Function(x, data, index) returning a finite fixed-length named numeric
  vector for bootstrap; for propagation, function(draw). index contains
  source row and resampled group IDs.

- data:

  Complete aligned metadata data frame, or NULL when not needed.

- B:

  Number of bootstrap or Monte Carlo repetitions, at least two.

- strata:

  Optional stratum label per original row. Clusters cannot span strata.

- seed:

  Optional local integer random seed; previous RNG state restored.

- min_success:

  Minimum successful replicate fraction in (0,1\]; default requires all
  successes.

- keep_indices:

  Retain source and resampling group identifiers for each successful
  replicate.

## Details

Row resampling is appropriate only for independent units within strata.
The default statistic is the mean ILR vector, not the arithmetic mean of
parts.

## Value

Bootstrap object with observed statistic, replicate matrix, failure
status, warnings, seed and optionally indices.

## Examples

``` r
# \donttest{
# coda_bootstrap-01: Resample independent rows for a compositional center
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_bootstrap(x, B = 30, seed = 12)$estimate)
})
#>         ilr1         ilr2 
#>  0.226260419 -0.004889223 
# }
# \donttest{
# coda_bootstrap-02: Preserve treatment strata in an independent-unit example
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_bootstrap(x, B = 30, strata = d$trt, seed = 12)$estimate)
})
#>         ilr1         ilr2 
#>  0.226260419 -0.004889223 
# }
# \donttest{
# coda_bootstrap-03: Estimate uncertainty in a specified logratio
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  s <- function(x, data, index) c(ratio = mean(log(x[, 1] / x[, 2])))
  print(coda_bootstrap(x, statistic = s, B = 30, seed = 12)$draws[1:5, ])
})
#> [1] 0.3453867 0.2208560 0.4198890 0.3181300 0.3723427
# }
```
