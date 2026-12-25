# Construct a basis from a signed partition matrix

Construct a basis from a signed partition matrix.

## Usage

``` r
coda_sbp(partition)
```

## Arguments

- partition:

  Numeric matrix with named rows and entries -1, 0 or 1; columns
  describe balance groups.

## Value

An orthonormal D by (D-1) basis matrix.

## Details

Checks group presence, orthogonality and centering. Rejects incompatible
partitions. Does not infer a hierarchical tree.

## Examples

``` r
# coda_sbp-01: Build a balance contrasting A and B against C
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_sbp(sbp))
})
#>        first     second
#> A  0.4082483  0.7071068
#> B  0.4082483 -0.7071068
#> C -0.8164966  0.0000000

# coda_sbp-02: Build an alternative first partition
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  p <- cbind(first = c(1, -1, -1), second = c(0, 1, -1))
  rownames(p) <- colnames(x)
  print(coda_sbp(p))
})
#>        first     second
#> A  0.8164966  0.0000000
#> B -0.4082483  0.7071068
#> C -0.4082483 -0.7071068

# coda_sbp-03: Verify a balanced four-part partition
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  p <- cbind(first = c(1, 1, -1, -1), second = c(1, -1, 0, 0), third = c(0, 0, 1, -1))
  rownames(p) <- colnames(x4)
  print(crossprod(coda_sbp(p)))
})
#>        first second third
#> first      1      0     0
#> second     0      1     0
#> third      0      0     1
```
