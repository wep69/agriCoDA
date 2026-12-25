# Isometric logratio coordinates

Isometric logratio coordinates.

## Usage

``` r
coda_ilr(x, basis = NULL)
```

## Arguments

- x:

  Strictly positive numeric input.

- basis:

  Optional named orthonormal contrast basis; defaults to coda_basis.

## Value

Coordinate matrix with basis attribute.

## Details

Projects CLR coordinates on an orthonormal basis of the zero-sum
hyperplane.

## Examples

``` r
# coda_ilr-01: Use the default orthonormal basis
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_ilr(x)))
})
#>             ilr1       ilr2
#> [1,] 0.042968537  0.2942327
#> [2,] 0.107484356 -0.3133582
#> [3,] 0.159823734  0.2056194
#> [4,] 0.279824651 -0.1430614
#> [5,] 0.098672513  0.8163817
#> [6,] 0.004857944 -0.8691729

# coda_ilr-02: Use a scientifically defined partition
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_ilr(x,coda_sbp(sbp))))
})
#>           first      second
#> [1,]  0.2942327 0.042968537
#> [2,] -0.3133582 0.107484356
#> [3,]  0.2056194 0.159823734
#> [4,] -0.1430614 0.279824651
#> [5,]  0.8163817 0.098672513
#> [6,] -0.8691729 0.004857944

# coda_ilr-03: Verify preservation of Aitchison distances
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(max(abs(as.matrix(dist(coda_ilr(x4)))-as.matrix(coda_dist(x4)))))
})
#> [1] 8.881784e-16
```
