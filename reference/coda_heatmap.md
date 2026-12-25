# Heatmap of compositional variation or coordinates

Heatmap of compositional variation or coordinates.

## Usage

``` r
coda_heatmap(x, method = c("variation", "rho", "clr"),
  cluster = TRUE, ...)
```

## Arguments

- x:

  Positive numeric matrix, data frame or compositional object. Rows are
  observations; named columns are parts. Zeros must be handled
  explicitly.

- method:

  Variation matrix, CLR-based rho or CLR data.

- cluster:

  Logical; reorder by hierarchical clustering of matrix profiles.

- ...:

  Additional arguments passed to the graphics or backend method.

## Value

Invisibly, the plotted matrix or matrix and ordering.

## Details

No automatic scaling. Symmetric matrices share one row and column order.
Undefined rho entries are rejected. Matrix-profile clustering is
descriptive, not a test of association.

## Examples

``` r
# coda_heatmap-01: Display logratio variation
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  coda_heatmap(x,method="variation")
})


# coda_heatmap-02: Display CLR proportionality without reordering
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  coda_heatmap(x4,method="rho",cluster=FALSE)
})


# coda_heatmap-03: Inspect CLR covariance
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  coda_heatmap(x4,method="clr")
})
```
