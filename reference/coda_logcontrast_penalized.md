# Constrained Gaussian elastic-net logcontrast

Constrained Gaussian elastic-net logcontrast.

## Usage

``` r
coda_logcontrast_penalized(x,
  y,
  lambda=0.1,
  alpha=1,
  tol=1e-7,
  maxit=10000L)
# S3 method for class 'agri_coda_penalized'
predict(object, newdata, ...)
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

- alpha:

  Elastic-net mixing parameter between zero (ridge) and one (LASSO).

- tol:

  Positive proximal-gradient convergence tolerance.

- maxit:

  Maximum optimization iterations.

- object:

  Fitted agriCoDA model or omics object appropriate to the function.

- newdata:

  New raw observations with the original part names and order.

- ...:

  Arguments passed to coda_ml for wrappers; predict methods use no
  additional arguments.

## Value

A fitted penalized object with coefficients, intercept, objective and
convergence residual.

## Details

Minimizes mean squared residual loss divided by two plus elastic-net
penalty on original part coefficients subject to sum zero. Accelerated
proximal gradient with bisection. No scaling by coordinate. Fails if
convergence criterion is not met.

## Examples

``` r
# \donttest{
# coda_logcontrast_penalized-01: Inspect zero-sum LASSO estimates
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  f<-coda_logcontrast_penalized(x4,y,lambda=.1,alpha=1); print(sum(f$coefficients))
})
#> [1] 4.440892e-16
# }

# \donttest{
# coda_logcontrast_penalized-02: Inspect optimization residual under Elastic Net
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  f<-coda_logcontrast_penalized(x4,y,lambda=.2,alpha=.5); print(f$proximal_residual)
})
#> [1] 9.45594e-08
# }

# \donttest{
# coda_logcontrast_penalized-03: Compare ridge coefficients on four parts
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_logcontrast_penalized(x4,y,lambda=.2,alpha=0)$coefficients)
})
#>           A           B           C           D 
#>  0.76472155 -0.72972498  0.03875587 -0.07375244 
# }
```
