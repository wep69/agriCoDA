# Logratio variation matrix

Logratio variation matrix.

## Usage

``` r
coda_variation(x)
```

## Arguments

- x:

  Strictly positive numeric input with at least two observations.

## Value

Symmetric matrix of sample variances of pairwise logratios.

## Details

The diagonal is zero. Sample variances use n-1.

## Examples

``` r
# coda_variation-01: Identify comparatively stable ratios
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_variation(x))
})
#>           A         B         C
#> A 0.0000000 0.8622199 0.9476383
#> B 0.8622199 0.0000000 0.7130987
#> C 0.9476383 0.7130987 0.0000000

# coda_variation-02: Measure the variability of a two-part ratio
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_variation(two))
})
#>          A        B
#> A 0.000000 7.687932
#> B 7.687932 0.000000

# coda_variation-03: Check invariance to row-specific mass changes
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  stopifnot(isTRUE(all.equal(coda_variation(x4), coda_variation(x4*seq_len(nrow(x4))))))
})
```
