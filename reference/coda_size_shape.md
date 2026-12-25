# Geometric mean size and logratio shape

Geometric mean size and logratio shape.

## Usage

``` r
coda_size_shape(x, basis = NULL, total = 1)
```

## Arguments

- x:

  Numeric matrix/data frame of named parts (rows are observations), or
  fitted series/block object where required. Positive parts for ILR;
  complete Hellinger and mixture methods admit zeros.

- basis:

  Named orthonormal ILR basis or NULL for default Helmert.

- total:

  Positive closure total.

## Value

Size, log size, shape, ILR and basis.

## Details

Positive commensurable linear measurements. Geometric mean size and
relative shape separated; not landmark-based shape analysis.

## Examples

``` r
# coda_size_shape-01: Separate geometric size from relative morphology
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_size_shape(x)$size))
})
#> [1] 0.7870923 0.9687663 1.4009936 1.5202177 1.8671477 1.5728353

# coda_size_shape-02: Analyze real Iris linear measurements
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  a<-as.matrix(datasets::iris[,1:4]); print(head(coda_size_shape(a)$size))
})
#> [1] 1.495199 1.424357 1.406227 1.438170 1.498331 1.945323

# coda_size_shape-03: Check size changes while shape remains invariant
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  a<-coda_size_shape(x); b<-coda_size_shape(2*x); print(b$size/a$size)
})
#>  [1] 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2
#> [39] 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2
```
