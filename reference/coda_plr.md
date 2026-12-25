# Pairwise logratios

Pairwise logratios.

## Usage

``` r
coda_plr(x)
```

## Arguments

- x:

  Strictly positive numeric input.

## Value

Matrix with D(D-1)/2 columns and a pairs attribute.

## Details

Computes all logratios for unordered part pairs with fixed orientation.
Quadratic growth; redundant coordinates; no inversion in this release.

## Examples

``` r
# coda_plr-01: Inspect pairwise ratios among three parts
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_plr(x)))
})
#>             A/B         A/C        B/C
#> [1,] 0.06076669  0.39074327  0.3299766
#> [2,] 0.15200583 -0.30778089 -0.4597867
#> [3,] 0.22602489  0.36484373  0.1388188
#> [4,] 0.39573182  0.02265225 -0.3730796
#> [5,] 0.13954401  1.06963128  0.9300873
#> [6,] 0.00687017 -1.06108000 -1.0679502

# coda_plr-02: Use one independent ratio in a two-part example
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_plr(two))
})
#>            A/B
#> [1,] -2.995732
#> [2,] -2.397895
#> [3,] -2.120264
#> [4,]  2.995732
#> [5,]  2.397895
#> [6,]  2.120264
#> attr(,"pairs")
#>             [,1]
#> numerator   "A" 
#> denominator "B" 

# coda_plr-03: Show redundancy as dimension increases
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(dim(coda_plr(x4)))
})
#> [1] 60  6
```
