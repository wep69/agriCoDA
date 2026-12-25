# Circular moving-block bootstrap

Circular moving-block bootstrap with explicit assumptions and
reproducibility metadata.

## Usage

``` r
coda_block_bootstrap(x, block_length, statistic = .unc_default, data = NULL,
  B = 999L, seed = NULL, min_success = 1, keep_indices = FALSE)
```

## Arguments

- x:

  Composition matrix or supported data object; in relevance, paired
  positive draw matrix or three-dimensional array. For sensitivity, raw
  matrix may contain missing values requiring explicit handling.

- block_length:

  Integer block length, less than number of ordered rows.

- statistic:

  Function(x, data, index) returning a finite fixed-length named numeric
  vector for bootstrap; for propagation, function(draw). index contains
  source row and resampled group IDs.

- data:

  Complete aligned metadata data frame, or NULL when not needed.

- B:

  Number of bootstrap or Monte Carlo repetitions, at least two.

- seed:

  Optional local integer random seed; previous RNG state restored.

- min_success:

  Minimum successful replicate fraction in (0,1\]; default requires all
  successes.

- keep_indices:

  Retain source and resampling group identifiers for each successful
  replicate.

## Details

For a single stationary ordered series, circular blocks are sampled and
concatenated, truncating the last block. Not the same as resampling
agricultural experimental blocks. Use whole-cluster bootstrap for
independent experimental blocks. No automatic block length selection.

## Value

Bootstrap object with observed statistic, replicate matrix, failure
status, warnings, seed and optionally indices.

## Examples

``` r
# \donttest{
# coda_block_bootstrap-01: Resample three successive times
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_block_bootstrap(xt, 3, B = 30, seed = 12)$estimate)
})
#>       ilr1       ilr2 
#> 0.03279185 0.07585988 
# }
# \donttest{
# coda_block_bootstrap-02: Inspect blocks of length eight
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  b <- coda_block_bootstrap(xt, 8, B = 10, seed = 12, keep_indices = TRUE)
  print(b$indices[[1]])
})
#>    source group
#> 1       2     1
#> 2       3     1
#> 3       4     1
#> 4       5     1
#> 5       6     1
#> 6       7     1
#> 7       8     1
#> 8       9     1
#> 9      26     2
#> 10     27     2
#> 11     28     2
#> 12     29     2
#> 13     30     2
#> 14     31     2
#> 15     32     2
#> 16      1     2
#> 17     16     3
#> 18     17     3
#> 19     18     3
#> 20     19     3
#> 21     20     3
#> 22     21     3
#> 23     22     3
#> 24     23     3
#> 25     23     4
#> 26     24     4
#> 27     25     4
#> 28     26     4
#> 29     27     4
#> 30     28     4
#> 31     29     4
#> 32     30     4
# }
# \donttest{
# coda_block_bootstrap-03: Estimate uncertainty for a specified temporal logratio
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  s <- function(x, data, index) c(ratio = mean(log(x[, 1] / x[, 2])))
  print(coda_block_bootstrap(xt, 4, statistic = s, B = 30, seed = 12)$draws[1:5, ])
})
#> [1] -0.02149894  0.11204527  0.10321878 -0.09105690  0.33237899
# }
```
