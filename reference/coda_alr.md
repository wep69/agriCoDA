# Additive logratio coordinates

Additive logratio coordinates.

## Usage

``` r
coda_alr(x, denominator)
```

## Arguments

- x:

  Strictly positive numeric input.

- denominator:

  Name of reference part.

## Value

Numeric matrix with denominator and part-order attributes.

## Details

Log ratios of each nonreference part to the denominator. Not generally
isometric.

## Examples

``` r
# coda_alr-01: Use C as an explicit reference
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_alr(x,"C")))
})
#>                A          B
#> [1,]  0.39074327  0.3299766
#> [2,] -0.30778089 -0.4597867
#> [3,]  0.36484373  0.1388188
#> [4,]  0.02265225 -0.3730796
#> [5,]  1.06963128  0.9300873
#> [6,] -1.06108000 -1.0679502

# coda_alr-02: Choose A to demonstrate reference dependence
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_alr(x,"A")))
})
#>                B           C
#> [1,] -0.06076669 -0.39074327
#> [2,] -0.15200583  0.30778089
#> [3,] -0.22602489 -0.36484373
#> [4,] -0.39573182 -0.02265225
#> [5,] -0.13954401 -1.06963128
#> [6,] -0.00687017  1.06108000

# coda_alr-03: Encode a two-part composition
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_alr(two,"B"))
})
#>              A
#> [1,] -2.995732
#> [2,] -2.397895
#> [3,] -2.120264
#> [4,]  2.995732
#> [5,]  2.397895
#> [6,]  2.120264
#> attr(,"parts")
#> [1] "A" "B"
#> attr(,"denominator")
#> [1] "B"
```
