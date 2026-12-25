# Whole-cluster compositional bootstrap

Whole-cluster compositional bootstrap with explicit assumptions and
reproducibility metadata.

## Usage

``` r
coda_clustered_bootstrap(x, cluster, statistic = .unc_default, data = NULL, B = 999L,
  strata = NULL, seed = NULL, min_success = 1, keep_indices = FALSE)
```

## Arguments

- x:

  Composition matrix or supported data object; in relevance, paired
  positive draw matrix or three-dimensional array. For sensitivity, raw
  matrix may contain missing values requiring explicit handling.

- cluster:

  Cluster identifier per row; independent clusters are sampled with
  replacement.

- statistic:

  Function(x, data, index) returning a finite fixed-length named numeric
  vector for bootstrap; for propagation, function(draw). index contains
  source row and resampled group IDs.

- data:

  Complete aligned metadata data frame, or NULL when not needed.

- B:

  Number of bootstrap or Monte Carlo repetitions, at least two.

- strata:

  Optional stratum label per original row. Clusters cannot span strata.

- seed:

  Optional local integer random seed; previous RNG state restored.

- min_success:

  Minimum successful replicate fraction in (0,1\]; default requires all
  successes.

- keep_indices:

  Retain source and resampling group identifiers for each successful
  replicate.

## Details

Samples independent clusters within strata, preserving all rows in each
sampled cluster. Duplicate copies have distinct index\$group IDs. A
refit callback must use these IDs rather than merge repeated original
cluster labels. Default row-weighted estimand may be inappropriate for
informative cluster size.

## Value

Bootstrap object with observed statistic, replicate matrix, failure
status, warnings, seed and optionally indices.

## Examples

``` r
# \donttest{
# coda_clustered_bootstrap-01: Resample complete experimental blocks
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_clustered_bootstrap(x, d$block, B = 30, seed = 12)$estimate)
})
#>         ilr1         ilr2 
#>  0.226260419 -0.004889223 
# }
# \donttest{
# coda_clustered_bootstrap-02: Retain copies of sampled cluster IDs
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  b <- coda_clustered_bootstrap(x, d$block, B = 10, seed = 12, keep_indices = TRUE)
  print(b$indices[[1]])
})
#>    source group
#> 1      28     1
#> 2      29     1
#> 3      30     1
#> 4      13     2
#> 5      14     2
#> 6      15     2
#> 7       7     3
#> 8       8     3
#> 9       9     3
#> 10     37     4
#> 11     38     4
#> 12     39     4
#> 13     37     5
#> 14     38     5
#> 15     39     5
#> 16     28     6
#> 17     29     6
#> 18     30     6
#> 19     46     7
#> 20     47     7
#> 21     48     7
#> 22     19     8
#> 23     20     8
#> 24     21     8
#> 25     19     9
#> 26     20     9
#> 27     21     9
#> 28     40    10
#> 29     41    10
#> 30     42    10
#> 31      4    11
#> 32      5    11
#> 33      6    11
#> 34     52    12
#> 35     53    12
#> 36     54    12
#> 37     43    13
#> 38     44    13
#> 39     45    13
#> 40     13    14
#> 41     14    14
#> 42     15    14
#> 43     58    15
#> 44     59    15
#> 45     60    15
#> 46     34    16
#> 47     35    16
#> 48     36    16
#> 49     46    17
#> 50     47    17
#> 51     48    17
#> 52     55    18
#> 53     56    18
#> 54     57    18
#> 55      7    19
#> 56      8    19
#> 57      9    19
#> 58     43    20
#> 59     44    20
#> 60     45    20
# }
# \donttest{
# coda_clustered_bootstrap-03: Resample independent clusters within site strata
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  s <- ifelse(as.integer(d$block) <= 10, "north", "south")
  print(coda_clustered_bootstrap(x, d$block, strata = s, B = 30, seed = 12)$estimate)
})
#>         ilr1         ilr2 
#>  0.226260419 -0.004889223 
# }
```
