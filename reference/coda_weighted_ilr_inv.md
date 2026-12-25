# Inverse weighted ILR

Inverse weighted ILR.

## Usage

``` r
coda_weighted_ilr_inv(z, weights = attr(z,"weights"),
  basis = attr(z,"weighted_basis"), total = 1)
```

## Arguments

- z:

  Named weighted ILR coordinates.

- weights:

  Fitted part weights.

- basis:

  Fitted weighted basis.

- total:

  Closure constant.

## Value

Composition matrix.

## Details

Retain weights and basis from the forward transformation.

## Examples

``` r
# coda_weighted_ilr_inv-01: Reconstruct from unequal weights
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(head(coda_weighted_ilr_inv(coda_weighted_ilr(x, w))))
})
#>              A         B         C
#> [1,] 0.3820298 0.3595064 0.2584637
#> [2,] 0.3106182 0.2668159 0.4225659
#> [3,] 0.4012836 0.3201032 0.2786132
#> [4,] 0.3772461 0.2539572 0.3687967
#> [5,] 0.4518978 0.3930403 0.1550620
#> [6,] 0.2048071 0.2034049 0.5917880

# coda_weighted_ilr_inv-02: Return equal-weight coordinates to percentages
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(head(coda_weighted_ilr_inv(coda_weighted_ilr(x, c(A = 1, B = 1, C = 1)), total = 100)))
})
#>             A        B        C
#> [1,] 38.20298 35.95064 25.84637
#> [2,] 31.06182 26.68159 42.25659
#> [3,] 40.12836 32.01032 27.86132
#> [4,] 37.72461 25.39572 36.87967
#> [5,] 45.18978 39.30403 15.50620
#> [6,] 20.48071 20.34049 59.17880

# coda_weighted_ilr_inv-03: Check round-trip in four parts
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  z <- coda_weighted_ilr(x4, c(A = 1, B = 2, C = 3, D = 4))
  print(max(abs(coda_weighted_ilr_inv(z) - coda_close(x4))))
})
#> [1] 2.220446e-16
```
