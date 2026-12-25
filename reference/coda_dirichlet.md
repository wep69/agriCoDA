# Fit a Dirichlet distribution by maximum likelihood

Fit a Dirichlet distribution by maximum likelihood.

## Usage

``` r
coda_dirichlet(x, maxit = 1000L)
```

## Arguments

- x:

  Strictly positive nonconstant compositions.

- maxit:

  Positive integer maximum optimizer iterations.

## Value

agri_coda_distribution object with concentration parameters, mean and
log likelihood.

## Details

Optimizes log concentrations with numerical bounds and verifies
convergence and score. No zeros or covariates; no confidence intervals
in this release.

## Examples

``` r
# coda_dirichlet-01: Estimate concentrations on simulated gamma-normalized input
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_dirichlet(gamma_x)$alpha)
})
#>        A        B        C 
#> 1.824373 3.678804 5.608079 

# coda_dirichlet-02: Fit two-part beta-equivalent concentrations
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_dirichlet(gamma_x[,1:2])$alpha)
})
#>        A        B 
#> 1.804218 3.632027 

# coda_dirichlet-03: Compare a more concentrated synthetic sample
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_dirichlet(gamma_tight)$alpha)
})
#>        A        B        C 
#> 10.24279 19.98307 29.61788 
```
