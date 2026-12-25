# Exploratory compositional outlier flags

Exploratory compositional outlier flags.

## Usage

``` r
coda_outliers(x, probability = 0.975, shrinkage = 0,
  method = c("classical","mcd"))
```

## Arguments

- x:

  Positive compositions.

- probability:

  Chi-square reference probability strictly between zero and one.

- shrinkage:

  Fixed covariance shrinkage for classical method only.

- method:

  Classical or optional MASS MCD.

## Value

Squared distances, flags, cutoff, degrees of freedom and interpretation.

## Details

Exploratory in-sample flags, not calibrated hypothesis tests. MCD
requires optional MASS. No observations removed.

## Examples

``` r
# coda_outliers-01: Flag unusual relative profiles without deleting them
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(which(coda_outliers(x)$flag))
})
#> [1] 23 54

# coda_outliers-02: Evaluate a deliberately unusual synthetic profile
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  a <- rbind(x, c(A = 1000, B = 1, C = 1))
  print(which(coda_outliers(a, probability = .99)$flag))
})
#> [1] 61

# \donttest{
# coda_outliers-03: Use optional MCD location and scatter
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("MASS", quietly = TRUE)) print(which(coda_outliers(x,
    method = "mcd")$flag)) else message("Optional dependency unavailable: MASS")
})
#> [1] 11 12 19 23 24 33 34 43 54
# }
```
