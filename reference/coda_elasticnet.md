# Constrained Gaussian elastic net

Constrained Gaussian elastic net.

## Usage

``` r
coda_elasticnet(x,
  y,
  lambda=0.1,
  alpha=0.5,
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

- alpha:

  Elastic-net mixing parameter between zero (ridge) and one (LASSO).

- tol:

  Positive proximal-gradient convergence tolerance.

- maxit:

  Maximum optimization iterations.

## Value

A fitted penalized logcontrast object.

## Details

Wrapper for Gaussian constrained regression with configurable mixing
parameter.

## Examples

``` r
# \donttest{
# coda_elasticnet-01: Combine L1 and L2 penalties
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_elasticnet(x4,y,lambda=.1,alpha=.5)$coefficients)
})
#>          A          B          C          D 
#>  0.8884011 -0.8884011  0.0000000  0.0000000 
# }

# \donttest{
# coda_elasticnet-02: Use ridge limit without direct sparsity
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_elasticnet(x4,y,lambda=.1,alpha=0)$coefficients)
})
#>          A          B          C          D 
#>  0.8916139 -0.9020788  0.0566841 -0.0462192 
# }

# \donttest{
# coda_elasticnet-03: Check scale invariance of predictions
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  f<-coda_elasticnet(x,y,lambda=.1,alpha=.8); print(max(abs(predict(f,x)-predict(f,2*x))))
})
#> [1] 8.881784e-16
# }
```
