# Weighted isometric logratio coordinates

Weighted isometric logratio coordinates.

## Usage

``` r
coda_weighted_ilr(x, weights)
```

## Arguments

- x:

  Positive compositions.

- weights:

  Positive named part weights in part order.

## Value

Coordinates with normalized weights and weighted_basis attributes.

## Details

Orthonormal coordinates for the weighted metric with weights summing to
D; distinct from observation weights.

## Examples

``` r
# coda_weighted_ilr-01: Use a declared unequal weighting
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_weighted_ilr(x,w)))
})
#>            wilr1      wilr2
#> [1,] -0.01192861 -0.2697939
#> [2,]  0.14655982  0.3151555
#> [3,]  0.10503685 -0.1649740
#> [4,]  0.26846723  0.1857794
#> [5,] -0.05104582 -0.7523047
#> [6,]  0.15035085  0.8209088

# coda_weighted_ilr-02: Compare equal-weight distances to ordinary Aitchison distances
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(max(abs(as.matrix(dist(coda_weighted_ilr(x,c(A=1,B=1,C=1))))-as.matrix(coda_dist(x)))))
})
#> [1] 1.332268e-15

# coda_weighted_ilr-03: Represent four parts in three weighted coordinates
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(dim(coda_weighted_ilr(x4,c(A=1,B=2,C=3,D=4))))
})
#> [1] 60  3
```
