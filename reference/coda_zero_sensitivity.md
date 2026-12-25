# Sensitivity to multiplicative zero replacement

Sensitivity to multiplicative zero replacement.

## Usage

``` r
coda_zero_sensitivity(x, deltas, mechanism)
```

## Arguments

- x:

  Nonnegative compositions.

- deltas:

  At least two distinct replacement fractions. First is baseline.

- mechanism:

  Explicit rounded or sampling mechanism.

## Value

List of summary and preprocessing results.

## Details

Reports Aitchison shift relative to the first replacement and sample
total variation. Does not select a scientifically correct delta.

## Examples

``` r
# coda_zero_sensitivity-01: Inspect three rounded-zero replacement magnitudes
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_zero_sensitivity(xz,c(.001,.005,.01),"rounded")$summary)
})
#>   delta mean_shift max_shift total_variation
#> 1 0.001 0.00000000  0.000000        1.980567
#> 2 0.005 0.06586882  1.317376        1.443926
#> 3 0.010 0.09437210  1.887442        1.263681

# coda_zero_sensitivity-02: Assess sampling-zero replacement
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_zero_sensitivity(xz,c(.0001,.001,.005),"sampling")$summary)
})
#>   delta mean_shift max_shift total_variation
#> 1 1e-04 0.00000000  0.000000        3.037277
#> 2 1e-03 0.09403941  1.880788        1.980567
#> 3 5e-03 0.15990822  3.198164        1.443926

# coda_zero_sensitivity-03: Check a no-zero control scenario
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_zero_sensitivity(x,c(.001,.01),"rounded")$summary)
})
#>   delta mean_shift max_shift total_variation
#> 1 0.001          0         0       0.8409856
#> 2 0.010          0         0       0.8409856
```
