# Logratio variation or symmetric proportionality

Logratio variation or symmetric proportionality.

## Usage

``` r
coda_proportionality(x, method = c("rho", "variation"))
```

## Arguments

- x:

  Positive numeric matrix, data frame or compositional object. Rows are
  observations; named columns are parts. Zeros must be handled
  explicitly.

- method:

  CLR-based symmetric rho or variance of pairwise logratios.

## Value

Symmetric matrix named by parts; undefined rho entries are NA.

## Details

Rho is twice CLR covariance divided by sum of CLR variances. It is
reference-dependent; variation of logratios is subcompositionally
coherent. Neither implies biological interaction or causation.

## Examples

``` r
# coda_proportionality-01: Inspect CLR rho
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_proportionality(x,"rho"))
})
#>            A          B          C
#> A  1.0000000 -0.5187009 -0.5894425
#> B -0.5187009  1.0000000 -0.3765637
#> C -0.5894425 -0.3765637  1.0000000

# coda_proportionality-02: Inspect logratio variance instead
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_proportionality(x,"variation"))
})
#>           A         B         C
#> A 0.0000000 0.8622199 0.9476383
#> B 0.8622199 0.0000000 0.7130987
#> C 0.9476383 0.7130987 0.0000000

# coda_proportionality-03: Check a pair with exact constant ratio
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  a<-cbind(A=x[,1],B=2*x[,1],C=x[,3]); print(coda_proportionality(a,"variation"))
})
#>           A         B         C
#> A 0.0000000 0.0000000 0.9476383
#> B 0.0000000 0.0000000 0.9476383
#> C 0.9476383 0.9476383 0.0000000
```
