# Inverse isometric logratio

Inverse isometric logratio.

## Usage

``` r
coda_ilr_inv(z, basis = attr(z, "basis"), total = 1)
```

## Arguments

- z:

  Named ILR coordinate matrix or named vector.

- basis:

  Basis from the original transformation; supplied explicitly if
  attributes are lost.

- total:

  Positive closure constant.

## Value

Closed positive matrix with original part names.

## Details

Requires exact correspondence between coordinate names and basis
columns.

## Examples

``` r
# coda_ilr_inv-01: Recover soil percentages from default coordinates
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(head(coda_ilr_inv(coda_ilr(x), total = 100)))
})
#>             A        B        C
#> [1,] 38.20298 35.95064 25.84637
#> [2,] 31.06182 26.68159 42.25659
#> [3,] 40.12836 32.01032 27.86132
#> [4,] 37.72461 25.39572 36.87967
#> [5,] 45.18978 39.30403 15.50620
#> [6,] 20.48071 20.34049 59.17880

# coda_ilr_inv-02: Decode custom balances
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  v <- coda_sbp(sbp)
  print(head(coda_ilr_inv(coda_ilr(x, v), v)))
})
#>              A         B         C
#> [1,] 0.3820298 0.3595064 0.2584637
#> [2,] 0.3106182 0.2668159 0.4225659
#> [3,] 0.4012836 0.3201032 0.2786132
#> [4,] 0.3772461 0.2539572 0.3687967
#> [5,] 0.4518978 0.3930403 0.1550620
#> [6,] 0.2048071 0.2034049 0.5917880

# coda_ilr_inv-03: Decode zero coordinates as equal allocation
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  v <- coda_basis(colnames(x4))
  print(coda_ilr_inv(matrix(0, 1, 3, dimnames = list(NULL, colnames(v))), v))
})
#>         A    B    C    D
#> [1,] 0.25 0.25 0.25 0.25
```
