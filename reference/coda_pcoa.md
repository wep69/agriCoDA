# Classical principal coordinates analysis

Classical principal coordinates analysis.

## Usage

``` r
coda_pcoa(x, ncomp = NULL, basis = NULL)
```

## Arguments

- x:

  Positive numeric matrix, data frame or compositional object. Rows are
  observations; named columns are parts. Zeros must be handled
  explicitly.

- ncomp:

  Number of retained components; NULL selects the positive numerical
  rank where supported.

- basis:

  Named orthonormal ILR basis, or NULL for the default Helmert basis.

## Value

An agri_coda_pcoa object with points, eigenvalues, distances and
retained variance fractions.

## Details

Classical scaling of Aitchison distances. Requires quadratic memory in
sample size. Positive rank limits the number of axes.

## Examples

``` r
# coda_pcoa-01: Ordinate soil profiles from Aitchison distances
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_pcoa(x)$points))
})
#>            Axis1      Axis2
#> [1,] -0.05515351  0.3464504
#> [2,]  0.29077319 -0.1571999
#> [3,] -0.08635133  0.2031530
#> [4,]  0.04911227 -0.1398165
#> [5,] -0.43689637  0.7070263
#> [6,]  0.73005654 -0.5128575

# coda_pcoa-02: Retain two axes of four-part data
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_pcoa(x4,ncomp=2)$variance_fraction)
})
#> [1] 0.4477778 0.3540117

# coda_pcoa-03: Inspect the one-dimensional two-part geometry
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_pcoa(two,ncomp=1)$points))
})
#>          Axis1
#> [1,] -2.118303
#> [2,] -1.695568
#> [3,] -1.499253
#> [4,]  2.118303
#> [5,]  1.695568
#> [6,]  1.499253
```
