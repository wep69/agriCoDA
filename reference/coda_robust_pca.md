# MCD covariance principal component analysis

MCD covariance principal component analysis.

## Usage

``` r
coda_robust_pca(x, ncomp = 2L, basis = NULL, alpha = 0.75,
  seed = NULL)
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

- alpha:

  Fraction used to set the MCD subset size; must satisfy the full-rank
  MCD feasibility constraints.

- seed:

  Optional integer seed; a supplied seed preserves the caller RNG state.

## Value

A fitted agri_coda_pca object with MCD center, rotation, scores, robust
eigenvalues and backend fit.

## Details

Requires MASS. This is PCA of the MCD covariance, not ROBPCA. For low to
moderate dimensions with full rank. Variance fractions refer to the
robust covariance. No observations are deleted from the returned scores.

## Examples

``` r
# \donttest{
# coda_robust_pca-01: Use MCD scatter for positive profiles
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("MASS", quietly = TRUE)) print(coda_robust_pca(x,
    seed = 12)$variance_fraction) else message("Optional dependency unavailable: MASS")
})
#> [1] 0.5895817 0.4104183
# }
# \donttest{
# coda_robust_pca-02: Assess a synthetic outlying observation
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("MASS", quietly = TRUE)) print(coda_robust_pca(rbind(x, c(A = 1000, B = 1,
    C = 1)), seed = 12)$variance_fraction) else message("Optional dependency unavailable: MASS")
})
#> [1] 0.5895817 0.4104183
# }
# \donttest{
# coda_robust_pca-03: Retain one axis and increase MCD subset fraction
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("MASS", quietly = TRUE)) print(coda_robust_pca(x4, ncomp = 1, alpha = .85,
    seed = 12)$scores[1:4, ]) else message("Optional dependency unavailable: MASS")
})
#> [1] -0.2385768  0.3669412 -0.1356088  0.1342942
# }
```
