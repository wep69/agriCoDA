# Weighted centered logratios

Weighted centered logratios.

## Usage

``` r
coda_weighted_clr(x, weights)
```

## Arguments

- x:

  Positive compositions.

- weights:

  Positive named weights in part order; normalized to sum D.

## Value

Weighted centered logratio matrix with weights attribute.

## Details

Subtracts weighted mean log abundance. For weighted Euclidean distance
multiply columns by square roots of weights. Equal weights recover CLR.

## Examples

``` r
# coda_weighted_clr-01: Emphasize B in the geometry
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_weighted_clr(x,w)))
})
#>                A            B          C
#> [1,]  0.14636476  0.085598069 -0.2443785
#> [2,] -0.00107692 -0.153082753  0.3067040
#> [3,]  0.23339815  0.007373253 -0.1314456
#> [4,]  0.23260454 -0.163127278  0.2099523
#> [5,]  0.38534837  0.245804362 -0.6842829
#> [6,] -0.29923990 -0.306110073  0.7618401

# coda_weighted_clr-02: Use equal weights to recover ordinary CLR
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(max(abs(coda_weighted_clr(x,c(A=1,B=1,C=1))-coda_clr(x))))
})
#> [1] 2.220446e-16

# coda_weighted_clr-03: Check weighted centering for four parts
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  z<-coda_weighted_clr(x4,c(A=1,B=2,C=3,D=4)); print(range(z%*%attr(z,"weights")))
})
#> [1] -3.330669e-16  4.024558e-16
```
