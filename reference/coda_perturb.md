# Aitchison perturbation

Aitchison perturbation.

## Usage

``` r
coda_perturb(x, y, total = 1)
```

## Arguments

- x:

  Strictly positive numeric input.

- y:

  Positive input with identical part names and order; one row or
  matching rows.

- total:

  Positive closure constant.

## Value

Closed matrix of elementwise products.

## Details

Computed in log space. A single row of y may be applied to all rows of
x; multirow inputs require matching row names.

## Examples

``` r
# coda_perturb-01: Simulate a doubling of part A relative to the rest
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_perturb(x, c(A=2,B=1,C=1))))
})
#>              A         B         C
#> [1,] 0.5528532 0.2601293 0.1870175
#> [2,] 0.4740026 0.2035802 0.3224172
#> [3,] 0.5727371 0.2284357 0.1988272
#> [4,] 0.5478267 0.1843950 0.2677783
#> [5,] 0.6224926 0.2707079 0.1067995
#> [6,] 0.3399832 0.1688277 0.4911890

# coda_perturb-02: Apply a common inverse perturbation
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_perturb(x, c(A=.5,B=1,C=1), total=100)))
})
#>             A        B        C
#> [1,] 23.61167 44.43919 31.94914
#> [2,] 18.38650 31.58740 50.02610
#> [3,] 25.10036 40.04502 34.85462
#> [4,] 23.24728 31.29954 45.45319
#> [5,] 29.19044 50.77704 20.03252
#> [6,] 11.40864 22.66106 65.93030

# coda_perturb-03: Verify the neutral composition
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  stopifnot(isTRUE(all.equal(coda_perturb(x,c(A=1,B=1,C=1)),coda_close(x))))
})
```
