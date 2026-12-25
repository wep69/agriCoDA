# Locate zeros without replacement

Locate zeros without replacement.

## Usage

``` r
coda_zero_audit(x)
```

## Arguments

- x:

  Numeric input or compositional object.

## Value

A list with counts by part and row, positions and explicit unknown
mechanism.

## Details

Zeros are not replaced. Distinguishing structural absence, sampling and
censoring requires scientific metadata.

## Examples

``` r
# coda_zero_audit-01: Confirm the absence of zeros
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_zero_audit(x)$by_part)
})
#> A B C 
#> 0 0 0 

# coda_zero_audit-02: Locate individual nondetects
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_zero_audit(xz)$positions)
})
#>      row col
#> [1,]   1   2
#> [2,]   4   2
#> [3,]   7   2

# coda_zero_audit-03: Retain evidence of replacement
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_zero_audit(coda_zero_replace(xz, .005, "rounded")))
})
#> $by_part
#> A B C 
#> 0 3 0 
#> 
#> $by_row
#>  [1] 1 0 0 1 0 0 1 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0
#> [39] 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0
#> 
#> $positions
#>      row col
#> [1,]   1   2
#> [2,]   4   2
#> [3,]   7   2
#> 
#> $mechanism
#> [1] "unknown; require scientific classification"
#> 
#> $replacement
#> [1] "multiplicative"
#> 
```
