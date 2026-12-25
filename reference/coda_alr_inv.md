# Inverse additive logratio

Inverse additive logratio.

## Usage

``` r
coda_alr_inv(z, denominator = attr(z, "denominator"),
  parts = attr(z, "parts"), total = 1)
```

## Arguments

- z:

  Named ALR coordinate matrix or named vector.

- denominator:

  Reference part name, default from attributes.

- parts:

  Original ordered part names, default from attributes.

- total:

  Positive closure constant.

## Value

Closed positive numeric matrix.

## Details

Explicit reference and coordinate names prevent ambiguous inversions;
provide metadata if attributes are lost.

## Examples

``` r
# coda_alr_inv-01: Recover proportions from C-referenced coordinates
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_alr_inv(coda_alr(x,"C"))))
})
#>              A         B         C
#> [1,] 0.3820298 0.3595064 0.2584637
#> [2,] 0.3106182 0.2668159 0.4225659
#> [3,] 0.4012836 0.3201032 0.2786132
#> [4,] 0.3772461 0.2539572 0.3687967
#> [5,] 0.4518978 0.3930403 0.1550620
#> [6,] 0.2048071 0.2034049 0.5917880

# coda_alr_inv-02: Recover percentages from an A-referenced representation
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_alr_inv(coda_alr(x,"A"), total=100)))
})
#>             A        B        C
#> [1,] 38.20298 35.95064 25.84637
#> [2,] 31.06182 26.68159 42.25659
#> [3,] 40.12836 32.01032 27.86132
#> [4,] 37.72461 25.39572 36.87967
#> [5,] 45.18978 39.30403 15.50620
#> [6,] 20.48071 20.34049 59.17880

# coda_alr_inv-03: Decode a single supplied logratio
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_alr_inv(c(A=log(3/7)),"B",c("A","B")))
})
#>        A   B
#> [1,] 0.3 0.7
```
