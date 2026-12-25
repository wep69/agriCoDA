# Principal component analysis in Aitchison geometry

Principal component analysis in Aitchison geometry.

## Usage

``` r
coda_pca(x, ncomp = NULL, basis = NULL)
# S3 method for class 'agri_coda_pca'
predict(object, newdata, ...)
```

## Arguments

- newdata:

  New positive compositions with matching part names and order.

- ...:

  Additional backend arguments, where supported.

- object:

  Fitted object.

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

A fitted agri_coda_pca object with scores, ILR rotation, CLR part
loadings, eigenvalues, variance fractions and fitted transform.

## Details

Covariance PCA of unscaled ILR coordinates. Eigenvalues and fitted
subspaces are invariant to orthonormal basis changes, up to numerical
precision and tied axes. The sign of an axis is arbitrary. Predict on
new compositions with predict(object, newdata).

## Examples

``` r
# coda_pca-01: Summarize compositional variability in soil
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_pca(x)$variance_fraction)
})
#> [1] 0.5814915 0.4185085

# coda_pca-02: Retain one axis in a four-part profile
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_pca(x4,ncomp=1)$scores))
})
#>               PC1
#> [1,]  0.061294694
#> [2,] -0.081156136
#> [3,]  0.287191559
#> [4,] -0.005294768
#> [5,]  0.344530302
#> [6,] -0.470743077

# coda_pca-03: Project held-out samples using frozen axes
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  f<-coda_pca(x[1:40,]); print(head(predict(f,x[41:60,])))
})
#>              PC1        PC2
#> [1,]  0.13987865  0.7912491
#> [2,]  0.39469768 -0.3297431
#> [3,] -1.24579655 -0.9723626
#> [4,]  0.60072717  0.1573215
#> [5,]  0.09025674 -1.2275744
#> [6,] -0.27113704 -0.7859391
```
