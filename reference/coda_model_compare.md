# Compare nested compositional linear models

Compare nested compositional linear models.

## Usage

``` r
coda_model_compare(reduced, full, test = c("Pillai", "Wilks", "Hotelling-Lawley", "Roy"))
```

## Arguments

- reduced:

  Reduced fitted logistic-normal linear model.

- full:

  Full fitted logistic-normal linear model.

- test:

  Multivariate test statistic; Pillai by default.

## Value

List with nested F or multivariate test.

## Details

Only joint Gaussian ILR fixed models with identical data, response and
basis. Reduced design must be strictly nested. No cross-family AIC or
REML comparison.

## Examples

``` r
# coda_model_compare-01: Test addition of treatment to blocks
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  r <- coda_logistic_regression(x, d, ~block)
  f <- coda_logistic_regression(x, d, ~ block + trt)
  print(coda_model_compare(r, f)$table)
})
#> Analysis of Variance Table
#> 
#> Model 1: .ac_y ~ block
#> Model 2: .ac_y ~ block + trt
#>   Res.Df Df Gen.var.  Pillai approx F num Df den Df Pr(>F)
#> 1     40     0.43399                                      
#> 2     38 -2  0.42604 0.13058   1.3271      4     76 0.2676

# coda_model_compare-02: Test a continuous predictor versus intercept
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  r <- coda_logistic_regression(x, d, ~1)
  f <- coda_logistic_regression(x, d, ~dose)
  print(coda_model_compare(r, f, "Wilks")$table)
})
#> Analysis of Variance Table
#> 
#> Model 1: .ac_y ~ 1
#> Model 2: .ac_y ~ dose
#>   Res.Df Df Gen.var.   Wilks approx F num Df den Df Pr(>F)
#> 1     59     0.41487                                      
#> 2     58 -1  0.41880 0.98478  0.44058      2     57 0.6458

# coda_model_compare-03: Test factorial interaction against additive effects
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  r <- coda_logistic_regression(x, dfact, ~ a + b)
  f <- coda_logistic_regression(x, dfact, ~ a * b)
  print(coda_model_compare(r, f)$table)
})
#> Analysis of Variance Table
#> 
#> Model 1: .ac_y ~ a + b
#> Model 2: .ac_y ~ a * b
#>   Res.Df Df Gen.var.  Pillai approx F num Df den Df  Pr(>F)  
#> 1     57     0.40567                                         
#> 2     56 -1  0.38732 0.12011   3.7539      2     55 0.02963 *
#> ---
#> Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1
```
