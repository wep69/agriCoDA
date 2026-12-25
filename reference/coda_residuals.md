# Extract model residuals

Extract model residuals.

## Usage

``` r
coda_residuals(object)
```

## Arguments

- object:

  Fitted object of the class required by this function.

## Value

Numeric vector or matrix of model residuals.

## Details

Raw ILR residuals for joint Gaussian model, normalized coordinate
residuals for nlme, backend default for scalar lm/glm. Dirichlet/count
residuals not standardized here.

## Examples

``` r
# coda_residuals-01: Inspect scalar regression residuals
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(head(coda_residuals(coda_lm(x, y))))
})
#>          1          2          3          4          5          6 
#> -0.5431921  0.1374773 -1.4910707 -0.8966688 -0.6314173 -0.8173025 

# coda_residuals-02: Inspect joint ILR residuals
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(head(coda_residuals(coda_logistic_regression(x, d, ~trt))))
})
#>             ilr1        ilr2
#> [1,] -0.08784315  0.34592837
#> [2,]  0.05906514 -0.31682399
#> [3,] -0.33972662  0.17205715
#> [4,]  0.14901296 -0.09136563
#> [5,]  0.05025330  0.81291585
#> [6,] -0.49469241 -0.90273516

# \donttest{
# coda_residuals-03: Inspect normalized mixed-model residuals
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("nlme", quietly = TRUE)) print(head(coda_residuals(coda_mixed(xb, d, ~trt,
    ~ 1 | block)))) else message("Optional dependency unavailable: nlme")
})
#>          ilr1        ilr2
#> 1  0.04969552 -0.21627311
#> 1  0.27536912 -1.19410398
#> 1 -0.33723601 -0.47280430
#> 2  0.46624317 -0.06795639
#> 2  0.31453321  1.26622873
#> 2 -0.52258674 -1.26505837
# }
```
