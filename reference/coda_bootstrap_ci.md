# Pointwise bootstrap confidence intervals

Pointwise bootstrap confidence intervals with explicit assumptions and
reproducibility metadata.

## Usage

``` r
coda_bootstrap_ci(object, level = 0.95, method = c("percentile", "basic", "normal"))
```

## Arguments

- object:

  Compatible fitted model or bootstrap result, as described below.

- level:

  Marginal confidence or credible level strictly between zero and one.

- method:

  Interval method.

## Details

Quantile, basic or bias-corrected normal approximation, based on
successful replicates. No BCa, studentized, simultaneous or
compositional confidence region. Inverse-transforming marginal bounds
does not construct a joint interval.

## Value

Data frame with point estimates, bias, standard errors and pointwise
interval endpoints.

## Examples

``` r
# \donttest{
# coda_bootstrap_ci-01: Construct percentile intervals for the default statistic
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_bootstrap_ci(coda_bootstrap(x, B = 50, seed = 12)))
})
#>   statistic     estimate          bias         se       lower     upper level
#> 1      ilr1  0.226260419 -0.0025346217 0.08145705  0.08324689 0.3701816  0.95
#> 2      ilr2 -0.004889223  0.0003305736 0.08538733 -0.12258404 0.1651719  0.95
#>       method successful
#> 1 percentile         50
#> 2 percentile         50
# }
# \donttest{
# coda_bootstrap_ci-02: Construct basic intervals for an explicitly selected ratio
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  s <- function(x, data, index) c(ratio = mean(log(x[, 1] / x[, 2])))
  print(coda_bootstrap_ci(coda_bootstrap(x, s, B = 50, seed = 12), method = "basic"))
})
#>   statistic  estimate         bias        se     lower     upper level method
#> 1     ratio 0.3199806 -0.003584496 0.1151977 0.1164453 0.5222322  0.95  basic
#>   successful
#> 1         50
# }
# \donttest{
# coda_bootstrap_ci-03: Use normal intervals after cluster reallocation
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_bootstrap_ci(coda_clustered_bootstrap(x, d$block, B = 50, seed = 12),
    method = "normal", level = .9))
})
#>   statistic     estimate         bias         se      lower     upper level
#> 1      ilr1  0.226260419 -0.003489392 0.08409010  0.0914339 0.3680657   0.9
#> 2      ilr2 -0.004889223 -0.009256831 0.07818362 -0.1242330 0.1329682   0.9
#>   method successful
#> 1 normal         50
#> 2 normal         50
# }
```
