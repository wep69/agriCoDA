# Collocated separable compositional cokriging

Collocated separable compositional cokriging.

## Usage

``` r
coda_cokriging(x, coords, range, nugget = 0.05, shrinkage = 0, basis = NULL, total = 1)
```

## Arguments

- x:

  Numeric matrix/data frame of named parts (rows are observations), or
  fitted series/block object where required. Positive parts for ILR;
  complete Hellinger and mixture methods admit zeros.

- coords:

  Two-column matrix of projected coordinates in a common distance unit;
  rows aligned to x.

- range:

  Positive exponential e-folding distance, in coordinate units.

- nugget:

  Nonnegative independent nugget-to-spatial variance ratio.

- shrinkage:

  Isotropic covariance shrinkage fraction between zero and one.

- basis:

  Named orthonormal ILR basis or NULL for default Helmert.

- total:

  Positive closure total.

## Value

Spatial fit with common-weight cokriging label.

## Details

Special case of joint prediction with all coordinates observed at all
sites and separable covariance. The common weights coincide with
ordinary kriging. Not a general linear model of coregionalization.

## Examples

``` r
# coda_cokriging-01: Predict a colocalized multivariate spatial profile
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  f<-coda_cokriging(xt,xy,range=5); print(predict(f,newxy)$center)
})
#>              A         B         C
#> [1,] 0.3887781 0.2935276 0.3176943
#> [2,] 0.4136846 0.2739970 0.3123184
#> [3,] 0.3890943 0.3740706 0.2368351

# coda_cokriging-02: Use an alternative orthonormal basis
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  f<-coda_cokriging(xt,xy,range=5,basis=coda_sbp(sbp)); print(predict(f,newxy)$center)
})
#>              A         B         C
#> [1,] 0.3887781 0.2935276 0.3176943
#> [2,] 0.4136846 0.2739970 0.3123184
#> [3,] 0.3890943 0.3740706 0.2368351

# coda_cokriging-03: Inspect joint variance with covariance shrinkage
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  f<-coda_cokriging(xt,xy,range=5,shrinkage=.2); print(predict(f,newxy,joint=TRUE)$site_covariance)
})
#>               [,1]          [,2]          [,3]
#> [1,]  1.573950e-01 -0.0021222555 -1.010276e-05
#> [2,] -2.122255e-03  0.1958329561  1.232291e-04
#> [3,] -1.010276e-05  0.0001232291  2.272434e-01
```
