# Alpha power transformation

Alpha power transformation.

## Usage

``` r
coda_alpha(x, alpha = 1, basis = NULL)
```

## Arguments

- x:

  Nonnegative compositions for positive alpha; strictly positive
  otherwise.

- alpha:

  Finite real power; zero is the ILR limit.

- basis:

  Optional named orthonormal CLR basis.

## Value

Coordinate matrix with basis attribute.

## Details

Uses (D times closed powered composition minus one) divided by alpha,
projected onto basis. Not generally Aitchison-isometric.

## Examples

``` r
# coda_alpha-01: Apply a positive power to boundary data
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_alpha(xz,.5)))
})
#>             ilr1       ilr2
#> [1,] 2.327886622 -0.8669616
#> [2,] 0.100383537 -0.3214427
#> [3,] 0.166289723  0.2036219
#> [4,] 2.133333385 -1.2039377
#> [5,] 0.113535802  0.7402322
#> [6,] 0.003935923 -0.9298050

# coda_alpha-02: Recover the ILR limit at alpha zero
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(max(abs(coda_alpha(x,0)-coda_ilr(x))))
})
#> [1] 0

# coda_alpha-03: Use a negative power on strictly positive input
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_alpha(x,-.5)))
})
#>             ilr1       ilr2
#> [1,] 0.040313987  0.3023001
#> [2,] 0.114095824 -0.3038441
#> [3,] 0.152906679  0.2070369
#> [4,] 0.287377984 -0.1486426
#> [5,] 0.081121094  0.8697745
#> [6,] 0.005632879 -0.7814867
```
