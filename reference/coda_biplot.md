# Compositional covariance biplot

Compositional covariance biplot.

## Usage

``` r
coda_biplot(object, axes = c(1L, 2L), scaling = 0.5,
  group = NULL, labels = TRUE)
```

## Arguments

- object:

  Fitted object returned by the indicated fitting function.

- axes:

  Two distinct retained principal axes.

- scaling:

  Singular value allocation to row scores in \[0,1\].

- group:

  Group labels aligned with rows; missing labels are not permitted.

- labels:

  Logical; draw part names.

## Value

Invisibly, the plotted scores and part vectors.

## Details

Classical PCA only. Row and part coordinates reconstruct the rank-two
centered CLR matrix; differences between part vectors describe logratio
contrasts. Equal aspect ratio, no arbitrary arrow magnification. Colors
identify supplied groups in factor order.

## Examples

``` r
# coda_biplot-01: Use symmetric scaling
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  coda_biplot(coda_pca(x),scaling=.5)
})


# coda_biplot-02: Emphasize row scores and display treatment labels
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  coda_biplot(coda_pca(x),scaling=1,group=d$trt,labels=FALSE)
})


# coda_biplot-03: Inspect a different pair of axes in four parts
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  coda_biplot(coda_pca(x4),axes=c(2,3),scaling=0)
})
```
