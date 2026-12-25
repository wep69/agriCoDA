# Parametric compositional bootstrap

Parametric compositional bootstrap with explicit assumptions and
reproducibility metadata.

## Usage

``` r
coda_parametric_bootstrap(object, x = NULL, statistic = .unc_default, B = 999L,
  seed = NULL, min_success = 1)
```

## Arguments

- object:

  Compatible fitted model or bootstrap result, as described below.

- x:

  Composition matrix or supported data object; in relevance, paired
  positive draw matrix or three-dimensional array. For sensitivity, raw
  matrix may contain missing values requiring explicit handling.

- statistic:

  Function(x, data, index) returning a finite fixed-length named numeric
  vector for bootstrap; for propagation, function(draw). index contains
  source row and resampled group IDs.

- B:

  Number of bootstrap or Monte Carlo repetitions, at least two.

- seed:

  Optional local integer random seed; previous RNG state restored.

- min_success:

  Minimum successful replicate fraction in (0,1\]; default requires all
  successes.

## Details

Supports fitted compositional distributions or independent Gaussian ILR
regression. For distributions, supply original fitting rows, which
cannot be independently verified from the fit; closure is to one.
Regression preserves fixed covariates and the model total. Refitting
within callback is required for estimator uncertainty.

## Value

Bootstrap object with observed statistic, replicate matrix, failure
status, warnings, seed and optionally indices.

## Examples

``` r
# \donttest{
# coda_parametric_bootstrap-01: Resample a fitted logistic-normal distribution
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_parametric_bootstrap(coda_logistic_normal(x),x,B=30,seed=12)$estimate)
})
#>         ilr1         ilr2 
#>  0.226260419 -0.004889223 
# }

# \donttest{
# coda_parametric_bootstrap-02: Resample a fitted Dirichlet distribution
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_parametric_bootstrap(coda_dirichlet(gamma_x),gamma_x,B=30,seed=12)$estimate)
})
#>       ilr1       ilr2 
#> -0.6065283 -0.7354426 
# }

# \donttest{
# coda_parametric_bootstrap-03: Simulate joint responses conditional on fixed covariates
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_parametric_bootstrap(coda_logistic_regression(x,d,~trt),B=30,seed=12)$estimate)
})
#>         ilr1         ilr2 
#>  0.226260419 -0.004889223 
# }
```
