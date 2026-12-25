# Spatial hold-group-out validation

Spatial hold-group-out validation.

## Usage

``` r
coda_spatial_cv(x, coords, group, range, nugget = 0.05, shrinkage = 0, basis = NULL,
  total = 1)
```

## Arguments

- x:

  Numeric matrix/data frame of named parts (rows are observations), or
  fitted series/block object where required. Positive parts for ILR;
  complete Hellinger and mixture methods admit zeros.

- coords:

  Two-column matrix of projected coordinates in a common distance unit;
  rows aligned to x.

- group:

  Spatial group label per row; groups are held out whole.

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

## Value

Predictions, Aitchison errors and RMSE.

## Details

Groups must be defined independently of response. All sites of each
group held out. Range, nugget and shrinkage fixed in advance; no
buffered or nested tuning.

## Examples

``` r
# coda_spatial_cv-01: Hold out contiguous groups of locations
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_spatial_cv(xt,xy,rep(1:4,each=8),range=5)$rmse)
})
#> [1] 0.9843246

# coda_spatial_cv-02: Assess a different assumed spatial range
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_spatial_cv(xt,xy,rep(1:4,each=8),range=15)$rmse)
})
#> [1] 1.005997

# coda_spatial_cv-03: Compare interleaved holdouts to contiguous groups descriptively
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_spatial_cv(xt,xy,rep(1:4,8),range=5)$rmse)
})
#> [1] 1.16199
```
