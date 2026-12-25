# Empirical ILR cross-variograms

Empirical ILR cross-variograms.

## Usage

``` r
coda_variogram(x, coords, breaks, basis = NULL)
```

## Arguments

- x:

  Numeric matrix/data frame of named parts (rows are observations), or
  fitted series/block object where required. Positive parts for ILR;
  complete Hellinger and mixture methods admit zeros.

- coords:

  Two-column matrix of projected coordinates in a common distance unit;
  rows aligned to x.

- breaks:

  Strictly increasing nonnegative distance-bin boundaries.

- basis:

  Named orthonormal ILR basis or NULL for default Helmert.

## Value

List with table, cross_variogram array and basis.

## Details

Matrix-valued empirical semivariograms by projected distance bin; trace
is half the mean squared Aitchison increment. Empty bins return NA.

## Examples

``` r
# coda_variogram-01: Compute total semivariation in distance bins
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_variogram(xt,xy,c(0,5,15,40))$table)
})
#>       bin   n  distance     trace
#> 1   [0,5] 118  2.714031 0.9132161
#> 2  (5,15] 225  9.179003 0.8338399
#> 3 (15,40] 153 20.362895 0.6712656

# coda_variogram-02: Inspect cross-variograms in a balance basis
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_variogram(xt,xy,c(0,5,15,40),basis=coda_sbp(sbp))$cross_variogram)
})
#> , , [0,5]
#> 
#>            first    second
#> first  0.4615026 0.1625363
#> second 0.1625363 0.4517135
#> 
#> , , (5,15]
#> 
#>            first    second
#> first  0.4511947 0.1306686
#> second 0.1306686 0.3826452
#> 
#> , , (15,40]
#> 
#>            first    second
#> first  0.3179874 0.0757044
#> second 0.0757044 0.3532782
#> 

# coda_variogram-03: Use wider bins to assess pair support
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_variogram(xt,xy,c(0,10,20,40))$table)
})
#>       bin   n  distance     trace
#> 1  [0,10] 243  4.904623 0.8918967
#> 2 (10,20] 175 14.065009 0.8058402
#> 3 (20,40]  78 23.690441 0.5169767
```
