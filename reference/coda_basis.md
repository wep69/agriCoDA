# Construct an orthonormal Helmert basis

Construct an orthonormal Helmert basis.

## Usage

``` r
coda_basis(parts)
```

## Arguments

- parts:

  Character vector of at least two unique part names.

## Value

Named D by (D-1) matrix.

## Details

Column k contrasts the first k parts positively against part k+1. Other
orthonormal bases can be supplied to ILR.

## Examples

``` r
# coda_basis-01: Construct a two-part orthonormal basis
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_basis(c("leaf","root")))
})
#>            ilr1
#> leaf  0.7071068
#> root -0.7071068

# coda_basis-02: Construct a three-part basis for soil
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_basis(colnames(x)))
})
#>         ilr1       ilr2
#> A  0.7071068  0.4082483
#> B -0.7071068  0.4082483
#> C  0.0000000 -0.8164966

# coda_basis-03: Verify orthonormality in four dimensions
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  v <- coda_basis(colnames(x4)); print(crossprod(v)); print(colSums(v))
})
#>               ilr1          ilr2          ilr3
#> ilr1  1.000000e+00  2.451427e-17 -8.898096e-18
#> ilr2  2.451427e-17  1.000000e+00 -1.109716e-17
#> ilr3 -8.898096e-18 -1.109716e-17  1.000000e+00
#>         ilr1         ilr2         ilr3 
#> 0.000000e+00 0.000000e+00 5.551115e-17 
```
