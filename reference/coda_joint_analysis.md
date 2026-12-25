# Descriptive multiblock RV association

Descriptive multiblock RV association.

## Usage

``` r
coda_joint_analysis(x)
```

## Arguments

- x:

  Numeric matrix/data frame of named parts (rows are observations), or
  fitted series/block object where required. Positive parts for ILR;
  complete Hellinger and mixture methods admit zeros.

## Value

Symmetric RV matrix.

## Details

RV coefficient of centered block Gram matrices, no permutation inference
or causal interpretation.

## Examples

``` r
# coda_joint_analysis-01: Describe association of two aligned blocks
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_joint_analysis(coda_multiblock(blocks))$RV)
})
#>             soil      plant
#> soil  1.00000000 0.08405854
#> plant 0.08405854 1.00000000

# coda_joint_analysis-02: Check identical blocks as a positive control
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_joint_analysis(coda_multiblock(list(one = x, two = x)))$RV)
})
#>     one two
#> one   1   1
#> two   1   1

# coda_joint_analysis-03: Compare a deliberately shuffled block alignment as a negative-control
# simulation
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_joint_analysis(coda_multiblock(list(one = x, two = x[sample(nrow(x)), ])))$RV)
})
#>            one        two
#> one 1.00000000 0.01229334
#> two 0.01229334 1.00000000
```
