# Scheffe linear and quadratic mixture regression

Scheffe linear and quadratic mixture regression.

## Usage

``` r
coda_mixture_regression(x, y, degree = 2)
# S3 method for class 'agri_coda_mixture_reg'
predict(object, newdata, ...)
```

## Arguments

- x:

  Numeric matrix/data frame of named parts (rows are observations), or
  fitted series/block object where required. Positive parts for ILR;
  complete Hellinger and mixture methods admit zeros.

- y:

  Finite continuous response vector aligned to the rows.

- degree:

  Positive lattice degree; regression supports degree one or two.

- object:

  Fitted object of the corresponding class.

- newdata:

  New projected coordinates, aligned blocks, positive sizes or mixture
  proportions, as appropriate.

- ...:

  Additional graphics or prediction arguments.

## Value

Fitted regression with coefficients, residuals and predict method.

## Details

No intercept; linear parts and optional pairwise products. Requires
proportions summing to one and full rank. Saturated designs have no
residual variance estimate.

## Examples

``` r
# coda_mixture_regression-01: Fit a linear Scheffe response
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_mixture_regression(mix,drop(mix%*%c(2,3,4)),degree=1)$coefficients)
})
#> linear:A linear:B linear:C 
#>        2        3        4 

# coda_mixture_regression-02: Estimate pairwise mixing interaction
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_mixture_regression(mix,mix_y,degree=2)$coefficients)
})
#>      linear:A      linear:B      linear:C      pair:1:2      pair:1:3 
#>  2.000000e+00  3.000000e+00  4.000000e+00  8.000000e+00 -3.851029e-15 
#>      pair:2:3 
#> -3.310963e-15 

# coda_mixture_regression-03: Predict candidate formulations on a finer lattice
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  f<-coda_mixture_regression(mix,mix_y,degree=2);
    print(head(predict(f,coda_mixture_design(colnames(mix),degree=10))))
})
#> [1] 4.0 3.9 3.8 3.7 3.6 3.5
```
