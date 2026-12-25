# Compare learning strategies on shared outer folds

Compare learning strategies on shared outer folds.

## Usage

``` r
coda_highdim_benchmark(x,
  y,
  strategies,
  family=c("gaussian","binomial"),
  group=NULL,
  outer_k=5L,
  inner_k=4L,
  seed=123L)
```

## Arguments

- x:

  Numeric matrix or data frame, rows as samples and named columns as
  parts. Supply raw finite nonnegative observations to learning
  workflows; direct logratio methods require positive data.

- y:

  Aligned numeric outcome vector. Binary training outcomes must be coded
  0/1 and contain both classes; otherwise continuous.

- strategies:

  Named list of candidate grids for comparison on common outer folds.

- family:

  Gaussian continuous outcome or binomial binary outcome.

- group:

  Row-aligned independent group identifiers; NULL means individual rows
  for resampling. For differential analysis, two group labels.

- outer_k:

  Number of outer folds.

- inner_k:

  Number of inner folds, also used for final tuning.

- seed:

  Integer seed, or NULL to use current RNG state.

## Value

Table of metrics/status and complete nested evaluations.

## Details

Each strategy supplies its own candidate grid; common outer folds.
Descriptive comparison only, selecting a winner from these outer scores
requires fresh evaluation. Failures retained.

## Examples

``` r
# \donttest{
# coda_highdim_benchmark-01: Compare strategies on shared independent folds
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_highdim_benchmark(x4, y, strategies, outer_k = 3, inner_k = 3)$table)
})
#>   strategy metric     value status
#> 1    ridge   rmse 0.6195815     ok
#> 2    ridge    mae 0.4780476     ok
#> 3    ridge     r2 0.7140319     ok
#> 4   sparse   rmse 0.6017421     ok
#> 5   sparse    mae 0.4637712     ok
#> 6   sparse     r2 0.7302624     ok
# }
# \donttest{
# coda_highdim_benchmark-02: Compare strategies on new groups
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_highdim_benchmark(x4, y, strategies, group = d$block, outer_k = 3, inner_k = 3)$table)
})
#>   strategy metric     value status
#> 1    ridge   rmse 0.6435917     ok
#> 2    ridge    mae 0.5058612     ok
#> 3    ridge     r2 0.6914387     ok
#> 4   sparse   rmse 0.6267956     ok
#> 5   sparse    mae 0.4909472     ok
#> 6   sparse     r2 0.7073338     ok
# }
# \donttest{
# coda_highdim_benchmark-03: Compare binary ridge representations
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  s <- list(ilr = list(a = list(method = "ridge")), clr = list(a = list(method = "ridge",
    transform = "clr")))
  print(coda_highdim_benchmark(x4, binary, s, family = "binomial", outer_k = 3, inner_k = 3)$table)
})
#>   strategy   metric     value status
#> 1      ilr  logloss 0.7323928     ok
#> 2      ilr    brier 0.2693052     ok
#> 3      ilr accuracy 0.4500000     ok
#> 4      ilr      auc 0.3766667     ok
#> 5      clr  logloss 0.7323933     ok
#> 6      clr    brier 0.2693054     ok
#> 7      clr accuracy 0.4500000     ok
#> 8      clr      auc 0.3766667     ok
# }
```
