# Multivariate Haar wavelet decomposition

Multivariate Haar wavelet decomposition.

## Usage

``` r
coda_wavelet(x, levels = NULL)
```

## Arguments

- x:

  Numeric matrix/data frame of named parts (rows are observations), or
  fitted series/block object where required. Positive parts for ILR;
  complete Hellinger and mixture methods admit zeros.

- levels:

  Number of dyadic Haar levels, or NULL for all levels.

## Value

Detail matrices, approximation, scale energy and total energy.

## Details

Orthonormal dyadic Haar DWT of ILR coordinates; sum of squared
coefficients is energy, invariant to orthonormal ILR rotations. No
padding, coherence, significance or continuous Morlet analysis.

## Examples

``` r
# coda_wavelet-01: Decompose all dyadic Haar scales
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  ts1 <- coda_ts(xt, 1:32)
  print(coda_wavelet(ts1)$energy)
})
#> [1] 18.3544039  2.1277292  2.8397172  1.3856877  0.1722817

# coda_wavelet-02: Retain only two levels
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  ts1 <- coda_ts(xt, 1:32)
  print(coda_wavelet(ts1, levels = 2)$energy)
})
#> [1] 18.354404  2.127729

# coda_wavelet-03: Check energy conservation and rotation invariance
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  ts1 <- coda_ts(xt, 1:32)
  a <- coda_wavelet(ts1)
  b <- coda_wavelet(coda_ts(xt, 1:32, basis = coda_sbp(sbp)))
  print(sum(a$energy) + a$approximation_energy - a$total_energy)
  print(max(abs(a$energy - b$energy)))
})
#> [1] -3.552714e-15
#> [1] 2.220446e-16
```
