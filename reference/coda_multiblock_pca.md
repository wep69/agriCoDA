# Weighted concatenated multiblock PCA

Weighted concatenated multiblock PCA.

## Usage

``` r
coda_multiblock_pca(x, ncomp = 2)
# S3 method for class 'agri_coda_mb_pca'
predict(object, newdata, ...)
```

## Arguments

- x:

  Numeric matrix/data frame of named parts (rows are observations), or
  fitted series/block object where required. Positive parts for ILR;
  complete Hellinger and mixture methods admit zeros.

- ncomp:

  Positive integer number of components.

- object:

  Fitted object of the corresponding class.

- newdata:

  New projected coordinates, aligned blocks, positive sizes or mixture
  proportions, as appropriate.

- ...:

  Additional graphics or prediction arguments.

## Value

Scores, rotation, explained fraction and block contributions; predict
supports aligned new blocks.

## Details

PCA on weighted concatenated ILR coordinates. Block contribution is sum
of squared global loadings within each block. First-singular weighting
is MFA-style, not a complete MFA implementation.

## Examples

``` r
# coda_multiblock_pca-01: Ordinate equal-inertia blocks
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_multiblock_pca(coda_multiblock(blocks), ncomp = 2)$block_contribution)
})
#>             PC1       PC2
#> soil  0.5715364 0.3046359
#> plant 0.4284636 0.6953641

# coda_multiblock_pca-02: Retain one component after first-singular weighting
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_multiblock_pca(coda_multiblock(blocks, weighting = "first_singular"),
    ncomp = 1)$variance_fraction)
})
#> [1] 0.3621124

# coda_multiblock_pca-03: Project held-out aligned blocks
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  b <- lapply(blocks, function(a) a[1:40, ])
  f <- coda_multiblock_pca(coda_multiblock(b), ncomp = 2)
  print(head(predict(f, lapply(blocks, function(a) a[41:60, ]))))
})
#>               PC1         PC2
#> [1,]  0.333268004 -1.07192866
#> [2,]  0.144778436  0.10069287
#> [3,] -0.978469430 -0.08419755
#> [4,]  0.206465411  0.29257416
#> [5,]  0.225366185 -0.54122188
#> [6,]  0.004967683  1.29682356
```
