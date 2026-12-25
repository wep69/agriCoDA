# Centered logratio coordinates

Centered logratio coordinates.

## Usage

``` r
coda_clr(x)
```

## Arguments

- x:

  Strictly positive finite numeric input or compositional object.

## Value

Matrix of CLR coordinates.

## Details

Subtracts each row mean of log parts. The coordinate sum is zero; the
covariance is singular.

## Examples

``` r
# coda_clr-01: Interpret relative deviations from a geometric mean
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_clr(c(A=50,B=30,C=20)))
})
#>              A           B          C
#> [1,] 0.4757055 -0.03512017 -0.4405853

# coda_clr-02: Check a two-part logratio representation
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_clr(two))
})
#>              A         B
#> [1,] -1.497866  1.497866
#> [2,] -1.198948  1.198948
#> [3,] -1.060132  1.060132
#> [4,]  1.497866 -1.497866
#> [5,]  1.198948 -1.198948
#> [6,]  1.060132 -1.060132

# coda_clr-03: Verify zero sum on a four-part profile
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(range(rowSums(coda_clr(x4))))
})
#> [1] -2.220446e-16  2.220446e-16
```
