# Regular compositional time series

Regular compositional time series.

## Usage

``` r
coda_ts(x, time, basis = NULL, total = 1)
```

## Arguments

- x:

  Numeric matrix/data frame of named parts (rows are observations), or
  fitted series/block object where required. Positive parts for ILR;
  complete Hellinger and mixture methods admit zeros.

- time:

  Strictly increasing regularly spaced numeric times or Date/POSIX
  times.

- basis:

  Named orthonormal ILR basis or NULL for default Helmert.

- total:

  Positive closure total.

## Value

Series object containing ILR, time and basis.

## Details

Requires strictly increasing equally spaced observations. Does not fill
missing dates; numeric time, Date or POSIX time supported.

## Examples

``` r
# coda_ts-01: Represent regularly spaced daily allocations
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_ts(xt,1:32)$step)
})
#> [1] 1

# coda_ts-02: Represent weekly indices with a fixed step
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_ts(xt,seq(0,by=7,length.out=32),total=100)$step)
})
#> [1] 7

# coda_ts-03: Represent a series in a custom balance basis
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_ts(xt,1:32,basis=coda_sbp(sbp))$z))
})
#>           first      second
#> [1,]  0.2942327 0.042968537
#> [2,] -0.3133582 0.107484356
#> [3,]  0.2056194 0.159823734
#> [4,] -0.1430614 0.279824651
#> [5,]  0.8163817 0.098672513
#> [6,] -0.8691729 0.004857944
```
