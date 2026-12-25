# Rank prespecified balances using selection CV

Rank prespecified balances using selection CV.

## Usage

``` r
coda_select_balances(x,
  y,
  candidates,
  folds=NULL,
  k=5L,
  group=NULL,
  complexity=0,
  penalties=NULL,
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

- candidates:

  Named list of prespecified balances (numerator and denominator
  character vectors), or named model configurations for nested CV, as
  appropriate.

- folds:

  Optional exhaustive, disjoint test-fold partition, each with train and
  test indices.

- k:

  Number of folds or clusters, depending on function.

- group:

  Row-aligned independent group identifiers; NULL means individual rows
  for resampling. For differential analysis, two group labels.

- complexity:

  Nonnegative penalty per included part in the balance objective, in
  squared outcome units.

- penalties:

  Nonnegative additive costs aligned to prespecified candidates, in
  squared outcome units.

- seed:

  Integer seed, or NULL to use current RNG state.

## Value

A balance-learning object with ranking, chosen balance, fitted line and
folds.

## Details

Gaussian response only. Objective is pooled CV MSE plus complexity times
size plus prespecified penalty. Candidate CV is for selection, not
independent performance. Candidates must be prespecified before seeing
outcomes.

## Examples

``` r
# \donttest{
# coda_select_balances-01: Compare prespecified ratios using independent folds
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_select_balances(x,y,balances,k=3)$ranking)
})
#>   candidate       mse size penalty objective
#> 1        ab 0.3094081    2       0 0.3094081
#> 2        ac 1.0555523    2       0 1.0555523
#> 3      ab_c 1.3504020    3       0 1.3504020
# }

# \donttest{
# coda_select_balances-02: Preserve complete groups during selection
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_select_balances(x,y,balances,k=3,group=d$block)$ranking)
})
#>   candidate       mse size penalty objective
#> 1        ab 0.3007524    2       0 0.3007524
#> 2        ac 1.1962066    2       0 1.1962066
#> 3      ab_c 1.6696537    3       0 1.6696537
# }

# \donttest{
# coda_select_balances-03: Penalize larger balances and a prespecified scientific constraint
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_select_balances(x,y,balances,k=3,complexity=.1,penalties=c(0,.1,.2))$ranking)
})
#>   candidate       mse size penalty objective
#> 1        ab 0.3094081    2     0.0 0.5094081
#> 2        ac 1.0555523    2     0.1 1.3555523
#> 3      ab_c 1.3504020    3     0.2 1.8504020
# }
```
