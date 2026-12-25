# Inverse alpha transformation

Inverse alpha transformation.

## Usage

``` r
coda_alpha_inv(z, alpha, basis, total = 1)
```

## Arguments

- z:

  Named coordinate matrix.

- alpha:

  Power used in forward transform.

- basis:

  Original named orthonormal basis.

- total:

  Positive closure constant.

## Value

Composition matrix.

## Details

Rejects coordinates outside the inverse domain rather than projecting
predictions onto the simplex. Tiny roundoff at boundary is tolerated.

## Examples

``` r
# coda_alpha_inv-01: Invert a positive alpha transform of positive data
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  z <- coda_alpha(x,.5); print(head(coda_alpha_inv(z,.5,attr(z,"basis"))))
})
#>              A         B         C
#> [1,] 0.3820298 0.3595064 0.2584637
#> [2,] 0.3106182 0.2668159 0.4225659
#> [3,] 0.4012836 0.3201032 0.2786132
#> [4,] 0.3772461 0.2539572 0.3687967
#> [5,] 0.4518978 0.3930403 0.1550620
#> [6,] 0.2048071 0.2034049 0.5917880

# coda_alpha_inv-02: Recover boundary observations
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  z <- coda_alpha(xz,.5); print(head(coda_alpha_inv(z,.5,attr(z,"basis"),100)))
})
#>             A            B        C
#> [1,] 59.64616 0.000000e+00 40.35384
#> [2,] 31.06182 2.668159e+01 42.25659
#> [3,] 40.12836 3.201032e+01 27.86132
#> [4,] 50.56628 2.739013e-31 49.43372
#> [5,] 45.18978 3.930403e+01 15.50620
#> [6,] 20.48071 2.034049e+01 59.17880

# coda_alpha_inv-03: Invert the ILR limiting case
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  z <- coda_alpha(x,0); print(head(coda_alpha_inv(z,0,attr(z,"basis"))))
})
#>              A         B         C
#> [1,] 0.3820298 0.3595064 0.2584637
#> [2,] 0.3106182 0.2668159 0.4225659
#> [3,] 0.4012836 0.3201032 0.2786132
#> [4,] 0.3772461 0.2539572 0.3687967
#> [5,] 0.4518978 0.3930403 0.1550620
#> [6,] 0.2048071 0.2034049 0.5917880
```
