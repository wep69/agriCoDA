# Compositional multiverse analysis

Compositional multiverse analysis with explicit assumptions and
reproducibility metadata.

## Usage

``` r
coda_multiverse(x, scenarios, analysis, data = NULL, baseline = NULL, seed = NULL)
```

## Arguments

- x:

  Composition matrix or supported data object; in relevance, paired
  positive draw matrix or three-dimensional array. For sensitivity, raw
  matrix may contain missing values requiring explicit handling.

- scenarios:

  At least two named scientifically admissible scenario specifications.

- analysis:

  Function(x, data, spec) returning a common finite named numeric
  vector.

- data:

  Complete aligned metadata data frame, or NULL when not needed.

- baseline:

  Name of reference scenario; defaults to first.

- seed:

  Optional local integer random seed; previous RNG state restored.

## Details

Alias for explicit sensitivity scenarios. Predefine scientifically
admissible alternatives and compare common estimands, preferably on
frozen data splits.

## Value

List containing estimates, draws or scenario results and audit metadata.

## Examples

``` r
# \donttest{
# coda_multiverse-01: Compare replacement assumptions without choosing by p value
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  s <- function(x, data, spec) c(total = coda_total_variation(coda_zero_replace(x, spec,
    "rounded")))
  print(coda_multiverse(xz, list(a = .001, b = .005, c = .01), s)$estimates)
})
#>      total
#> a 1.980567
#> b 1.443926
#> c 1.263681
# }
# \donttest{
# coda_multiverse-02: Compare alternative power geometries using the same distortion metric
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  s <- function(x, data, spec) c(stress = coda_isometry(coda_ilr(x), coda_alpha(x, spec))$stress)
  print(coda_multiverse(x, list(a = .25, b = .5, c = 1), s)$estimates)
})
#>       stress
#> a 0.05049092
#> b 0.09650572
#> c 0.16911414
# }
# \donttest{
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
#>         mse
#> a 0.2786826
#> b 0.3359786
#> c 0.5112137
# }
```
