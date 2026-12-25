# Joint compositional forecasts

Joint compositional forecasts.

## Usage

``` r
coda_forecast(object, h = 1, B = 0, level = 0.95, seed = NULL)
```

## Arguments

- object:

  Fitted object of the corresponding class.

- h:

  Forecast horizon in observation steps.

- B:

  Number of simulation draws (zero disables forecast simulation).

- level:

  Marginal prediction interval probability between zero and one.

- seed:

  Optional random seed (sets R random state).

## Value

List with centers, ILR, times and optional draws and marginal intervals.

## Details

Recursive VAR forecasting; center is inverse ILR of conditional mean.
Simulated marginal intervals incorporate Gaussian innovation uncertainty
only, not coefficient uncertainty.

## Examples

``` r
# \donttest{
# coda_forecast-01: Generate one-step center forecasts
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  ts1 <- coda_ts(xt, 1:32)
  print(coda_forecast(coda_dynamic(ts1, lambda = 1), h = 1)$center)
})
#>              A         B         C
#> [1,] 0.3573804 0.2985173 0.3441022
# }
# \donttest{
# coda_forecast-02: Simulate multi-step predictive uncertainty
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  ts1 <- coda_ts(xt, 1:32)
  print(coda_forecast(coda_dynamic(ts1, lambda = 1), h = 4, B = 50, seed = 12)$lower)
})
#>              A         B          C
#> [1,] 0.1315007 0.1158487 0.15331312
#> [2,] 0.1097948 0.1094366 0.17047787
#> [3,] 0.1111368 0.1142190 0.08221664
#> [4,] 0.1190537 0.1417668 0.08248977
# }
# \donttest{
# coda_forecast-03: Verify closure of simulated percentage paths
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  f <- coda_dynamic(coda_ts(xt, 1:32, total = 100), lambda = 1)
  a <- coda_forecast(f, h = 3, B = 30, seed = 12)
  print(range(apply(a$draws, c(1, 2), sum)))
})
#> [1] 100 100
# }
```
