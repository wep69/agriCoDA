# Invert a fitted transformation

Invert a fitted transformation.

## Usage

``` r
coda_inverse(object, z = object$coordinates, total = object$total)
```

## Arguments

- object:

  Fitted agri_coda_transform object.

- z:

  Coordinates with exactly matching names and order.

- total:

  Positive closure constant, default from specification.

## Value

Closed composition matrix.

## Details

Supports CLR, ALR, ILR, weighted CLR and ILR, alpha and ChiPower.
Rejects coordinates outside supported inverse domains. PLR inversion is
intentionally unavailable.

## Examples

``` r
# coda_inverse-01: Reconstruct ILR coordinates as percentages
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_inverse(coda_transform(x),total=100)))
})
#>             A        B        C
#> [1,] 38.20298 35.95064 25.84637
#> [2,] 31.06182 26.68159 42.25659
#> [3,] 40.12836 32.01032 27.86132
#> [4,] 37.72461 25.39572 36.87967
#> [5,] 45.18978 39.30403 15.50620
#> [6,] 20.48071 20.34049 59.17880

# coda_inverse-02: Recover a positive alpha profile with observed zeros
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_inverse(coda_transform(xz,"alpha",power=.5))))
})
#>              A            B         C
#> [1,] 0.5964616 0.000000e+00 0.4035384
#> [2,] 0.3106182 2.668159e-01 0.4225659
#> [3,] 0.4012836 3.201032e-01 0.2786132
#> [4,] 0.5056628 2.739013e-33 0.4943372
#> [5,] 0.4518978 3.930403e-01 0.1550620
#> [6,] 0.2048071 2.034049e-01 0.5917880

# coda_inverse-03: Recover a weighted geometry profile
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_inverse(coda_transform(x,"weighted_ilr",weights=w))))
})
#>              A         B         C
#> [1,] 0.3820298 0.3595064 0.2584637
#> [2,] 0.3106182 0.2668159 0.4225659
#> [3,] 0.4012836 0.3201032 0.2786132
#> [4,] 0.3772461 0.2539572 0.3687967
#> [5,] 0.4518978 0.3930403 0.1550620
#> [6,] 0.2048071 0.2034049 0.5917880
```
