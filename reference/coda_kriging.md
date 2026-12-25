# Separable compositional ordinary kriging

Separable compositional ordinary kriging.

## Usage

``` r
coda_kriging(x, coords, range, nugget = 0.05, shrinkage = 0, basis = NULL, total = 1)
# S3 method for class 'agri_coda_spatial'
predict(object, newdata, target = c("latent", "observation"),
  joint = FALSE, ...)
```

## Arguments

- x:

  Numeric matrix/data frame of named parts (rows are observations), or
  fitted series/block object where required. Positive parts for ILR;
  complete Hellinger and mixture methods admit zeros.

- coords:

  Two-column matrix of projected coordinates in a common distance unit;
  rows aligned to x.

- range:

  Positive exponential e-folding distance, in coordinate units.

- nugget:

  Nonnegative independent nugget-to-spatial variance ratio.

- shrinkage:

  Isotropic covariance shrinkage fraction between zero and one.

- basis:

  Named orthonormal ILR basis or NULL for default Helmert.

- total:

  Positive closure total.

- object:

  Fitted object of the corresponding class.

- newdata:

  New projected coordinates, aligned blocks, positive sizes or mixture
  proportions, as appropriate.

- target:

  Latent field or independent new observation including nugget.

- joint:

  Whether to compute full cross-site prediction covariance.

- ...:

  Additional graphics or prediction arguments.

## Value

Spatial fit; predict returns center, ILR, variance factor, covariance
and weights.

## Details

Exponential correlation exp(-h/range) and independent nugget ratio;
range and nugget fixed by the user. GLS constant mean and plug-in
coordinate covariance, isotropic shrinkage optional. Prediction targets
latent field or new observation. Projected coordinates only; no
anisotropy or automatic variogram fitting.

## Examples

``` r
# coda_kriging-01: Predict latent soil composition at new sites
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  f <- coda_kriging(xt, xy, range = 5)
  print(predict(f, newxy)$center)
})
#>              A         B         C
#> [1,] 0.3887781 0.2935276 0.3176943
#> [2,] 0.4136846 0.2739970 0.3123184
#> [3,] 0.3890943 0.3740706 0.2368351

# coda_kriging-02: Check exact interpolation without nugget
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  f <- coda_kriging(xt, xy, range = 5, nugget = 0)
  print(max(abs(predict(f, xy)$center - coda_close(xt))))
})
#> [1] 8.326673e-16

# coda_kriging-03: Predict new observations with nugget and joint covariance
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  f <- coda_kriging(xt, xy, range = 5, nugget = .1)
  print(predict(f, newxy, target = "observation", joint = TRUE)$variance_factor)
})
#> [1] 0.2758378 0.3101133 0.3380053
```
