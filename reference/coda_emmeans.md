# Adjusted compositional centers on an explicit reference grid

Adjusted compositional centers on an explicit reference grid.

## Usage

``` r
coda_emmeans(object, grid, group = NULL, weights = NULL, level = 0.95)
```

## Arguments

- object:

  Fitted object of the class required by this function.

- grid:

  Explicit metadata reference grid with valid factor levels.

- group:

  Group labels for averaging grid rows, or NULL for a single center.

- weights:

  Nonnegative weights per reference row, normalized within group.

- level:

  Pointwise confidence level between zero and one.

## Value

agri_coda_emmeans with centers, ILR means, contrast design rows and
covariance/pointwise ILR intervals.

## Details

Only for joint independent Gaussian ILR model. Grid and scientific
weights must be supplied; equal weights within group by default. Inverse
averaged linear predictor is not arithmetic mean. Intervals are
coordinate-wise, not simultaneous simplex regions.

## Examples

``` r
# coda_emmeans-01: Estimate centers for each treatment
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  f <- coda_logistic_regression(x, d, ~trt)
  print(coda_emmeans(f, d, d$trt)$centers)
})
#>           A         B         C
#> a 0.3568439 0.2965758 0.3465803
#> b 0.3452961 0.3224432 0.3322607
#> c 0.4613596 0.2276267 0.3110138

# coda_emmeans-02: Average over blocks explicitly
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  f <- coda_logistic_regression(x, d, ~ block + trt)
  print(coda_emmeans(f, d, d$trt)$centers)
})
#>           A         B         C
#> a 0.3568439 0.2965758 0.3465803
#> b 0.3452961 0.3224432 0.3322607
#> c 0.4613596 0.2276267 0.3110138

# coda_emmeans-03: Weight a dose reference grid
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  f <- coda_logistic_regression(x, d, ~dose)
  g <- data.frame(dose = c(.2, .8))
  print(coda_emmeans(f, g, weights = c(3, 1))$centers)
})
#>             A         B         C
#> all 0.3988418 0.2748359 0.3263223
```
