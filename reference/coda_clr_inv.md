# Inverse centered logratio

Inverse centered logratio.

## Usage

``` r
coda_clr_inv(z, total = 1, tol = 1e-8)
```

## Arguments

- z:

  Numeric CLR matrix or vector with zero-sum rows.

- total:

  Positive closure constant.

- tol:

  Relative tolerance for zero-sum constraint.

## Value

Positive closed matrix.

## Details

Uses a stabilized exponential normalization. Invalid coordinates and
unrepresentable numerical ranges are rejected.

## Examples

``` r
# coda_clr_inv-01: Recover the original proportions
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_clr_inv(coda_clr(x))))
})
#>              A         B         C
#> [1,] 0.3820298 0.3595064 0.2584637
#> [2,] 0.3106182 0.2668159 0.4225659
#> [3,] 0.4012836 0.3201032 0.2786132
#> [4,] 0.3772461 0.2539572 0.3687967
#> [5,] 0.4518978 0.3930403 0.1550620
#> [6,] 0.2048071 0.2034049 0.5917880

# coda_clr_inv-02: Reconstruct percentages from centered log coordinates
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_clr_inv(c(A=.4,B=.1,C=-.5), total=100))
})
#>             A        B        C
#> [1,] 46.56821 34.49858 18.93322

# coda_clr_inv-03: Recover two-part data at a different closure
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_clr_inv(coda_clr(two), total=10))
})
#>              A         B
#> [1,] 0.4761905 9.5238095
#> [2,] 0.8333333 9.1666667
#> [3,] 1.0714286 8.9285714
#> [4,] 9.5238095 0.4761905
#> [5,] 9.1666667 0.8333333
#> [6,] 8.9285714 1.0714286
```
