# Constrained Gaussian LASSO

Constrained Gaussian LASSO.

## Usage

``` r
coda_lasso(x,
  y,
  lambda=0.1,
  tol=1e-7,
  maxit=10000L)
```

## Arguments

- x:

  Numeric matrix or data frame, rows as samples and named columns as
  parts. Supply raw finite nonnegative observations to learning
  workflows; direct logratio methods require positive data.

- y:

  Aligned numeric outcome vector. Binary training outcomes must be coded
  0/1 and contain both classes; otherwise continuous.

- lambda:

  Strictly positive regularization parameter, on the mean-loss scale.

- tol:

  Positive proximal-gradient convergence tolerance.

- maxit:

  Maximum optimization iterations.

## Value

A fitted penalized logcontrast object.

## Details

Wrapper with alpha=1. Penalizes original part coefficients, not ILR
coordinates.

## Examples

``` r
# \donttest{
# coda_lasso-01: Fit sparse logcontrast to yield
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_lasso(x4,y,lambda=.1)$coefficients)
})
#>          A          B          C          D 
#>  0.8752386 -0.8752386  0.0000000  0.0000000 
# }

# \donttest{
# coda_lasso-02: Compare stronger regularization for a sparse signature
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_lasso(x4,y,lambda=.5)$coefficients)
})
#>            A            B            C            D 
#> 2.220446e-16 0.000000e+00 0.000000e+00 0.000000e+00 
# }

# \donttest{
# coda_lasso-03: Predict held-out responses using fixed coefficients
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  f<-coda_lasso(x[1:40,],y[1:40],lambda=.1); print(predict(f,x[41:60,]))
})
#>  [1] 4.791262 5.886264 4.797265 5.714855 6.274630 5.592436 5.961143 6.326656
#>  [9] 5.705475 6.035910 5.263173 5.557337 6.509519 7.456740 5.083985 6.418475
#> [17] 5.152134 5.211888 4.775949 5.644108
# }
```
