# Evaluate fitted compositional density

Evaluate fitted compositional density.

## Usage

``` r
coda_density(object, x, log = FALSE)
```

## Arguments

- object:

  Fitted logistic-normal or Dirichlet distribution.

- x:

  Positive compositions in fitted part order.

- log:

  Logical; return log density when TRUE.

## Value

Numeric vector of densities or log densities.

## Details

Input is closed to one. Density is with respect to Lebesgue measure in
first D-1 proportions; logistic-normal includes Jacobian 1/(sqrt(D)
times product of proportions).

## Examples

``` r
# coda_density-01: Evaluate logistic-normal log density
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_density(coda_logistic_normal(x),x,log=TRUE)))
})
#> [1] 1.671126 1.737598 1.772165 1.821620 1.180833 1.278096

# coda_density-02: Evaluate Dirichlet density
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_density(coda_dirichlet(gamma_x),gamma_x)))
})
#> [1]  9.737649  8.168276 10.821273  3.296526  9.783165 11.411860

# coda_density-03: Compare density at two candidate profiles
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  f<-coda_logistic_normal(x); print(coda_density(f,rbind(c(A=1,B=1,C=1),c(A=8,B=1,C=1)),log=TRUE))
})
#> [1] 1.742788 0.959967
```
