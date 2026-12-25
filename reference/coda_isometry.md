# Compare coordinate distance geometry

Compare coordinate distance geometry.

## Usage

``` r
coda_isometry(reference, candidate)
```

## Arguments

- reference:

  Finite reference coordinates with at least three rows.

- candidate:

  Matched candidate coordinates.

## Value

Scale, rescaled stress, unscaled error, maximum absolute error, Pearson
distance correlation and Procrustes correlation.

## Details

Zero rescaled stress only indicates equality up to scale. Unscaled error
is needed to assess exact isometry.

## Examples

``` r
# coda_isometry-01: Check CLR and ILR distance agreement
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_isometry(coda_ilr(x),coda_clr(x)))
})
#> $scale
#> [1] 1
#> 
#> $stress
#> [1] 2.375552e-16
#> 
#> $unscaled_error
#> [1] 1.338763e-16
#> 
#> $max_absolute_error
#> [1] 8.881784e-16
#> 
#> $distance_correlation
#> [1] 1
#> 
#> $procrustes
#> [1] 1
#> 

# coda_isometry-02: Distinguish scale-adjusted stress from unscaled error
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_isometry(coda_ilr(x),2*coda_ilr(x)))
})
#> $scale
#> [1] 0.5
#> 
#> $stress
#> [1] 0
#> 
#> $unscaled_error
#> [1] 1
#> 
#> $max_absolute_error
#> [1] 3.891588
#> 
#> $distance_correlation
#> [1] 1
#> 
#> $procrustes
#> [1] 1
#> 

# coda_isometry-03: Assess alternative ALR distortion
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_isometry(coda_ilr(x),coda_alr(x,"B")))
})
#> $scale
#> [1] 0.7180756
#> 
#> $stress
#> [1] 0.1847344
#> 
#> $unscaled_error
#> [1] 0.4277965
#> 
#> $max_absolute_error
#> [1] 2.266393
#> 
#> $distance_correlation
#> [1] 0.9290272
#> 
#> $procrustes
#> [1] 0.9645607
#> 
```
