# Joint conditional spatial simulation

Joint conditional spatial simulation.

## Usage

``` r
coda_spatial_simulate(object, newdata, B = 100, target = c("latent", "observation"),
  seed = NULL)
```

## Arguments

- object:

  Fitted object of the corresponding class.

- newdata:

  New projected coordinates, aligned blocks, positive sizes or mixture
  proportions, as appropriate.

- B:

  Number of simulation draws (zero disables forecast simulation).

- target:

  Latent field or independent new observation including nugget.

- seed:

  Optional random seed (sets R random state).

## Value

Array B by prediction site by part.

## Details

Joint Gaussian prediction-error draws using separable site and
coordinate covariance with unknown constant mean correction. Fixed
fitted parameters; not a posterior over covariance parameters.

## Examples

``` r
# \donttest{
# coda_spatial_simulate-01: Simulate latent profiles jointly at new sites
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  f <- coda_kriging(xt, xy, range = 5)
  print(dim(coda_spatial_simulate(f, newxy, B = 30, seed = 12)))
})
#> [1] 30  3  3
# }
# \donttest{
# coda_spatial_simulate-02: Simulate new observations including nugget
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  f <- coda_kriging(xt, xy, range = 5, nugget = .2)
  a <- coda_spatial_simulate(f, newxy, B = 30, target = "observation", seed = 12)
  print(apply(a, c(2, 3), sd))
})
#>              A          B         C
#> [1,] 0.1432126 0.08525373 0.1428393
#> [2,] 0.2109712 0.14782818 0.1645304
#> [3,] 0.1843244 0.11973233 0.1256971
# }
# \donttest{
# coda_spatial_simulate-03: Check closure for percent-scale spatial draws
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  f <- coda_kriging(xt, xy, range = 5, total = 100)
  a <- coda_spatial_simulate(f, newxy, B = 20, seed = 12)
  print(range(apply(a, c(1, 2), sum)))
})
#> [1] 100 100
# }
```
