# Exploratory compositional summaries

Exploratory compositional summaries.

## Usage

``` r
coda_eda(x, total = 1)
```

## Arguments

- x:

  Positive numeric input with at least two observations.

- total:

  Closure constant for reported center.

## Value

S3 agri_coda_eda list with audit, center, variation matrix, total
variation, ILR coordinates and distances.

## Details

Provides descriptive statistics only. Distance matrix uses quadratic
memory in sample size.

## Examples

``` r
# coda_eda-01: Summarize soil fractions
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_eda(x,total=100)$center)
})
#>        A        B        C 
#> 38.70818 28.10845 33.18337 

# coda_eda-02: Examine dispersion of a two-part allocation
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_eda(two)$variation)
})
#>          A        B
#> A 0.000000 7.687932
#> B 7.687932 0.000000

# coda_eda-03: Compare four-part total variability
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_eda(x4)$total_variation)
})
#> [1] 1.130239
```
