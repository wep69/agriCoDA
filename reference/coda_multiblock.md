# Aligned compositional multiblock preprocessing

Aligned compositional multiblock preprocessing.

## Usage

``` r
coda_multiblock(blocks, weighting = c("equal_inertia", "equal", "first_singular"),
  weights = NULL)
```

## Arguments

- blocks:

  Named list of at least two aligned positive compositional matrices.

- weighting:

  Rule for scaling centered blocks.

- weights:

  Optional positive named block multipliers, in block order.

## Value

Fitted block recipe and weighted coordinates.

## Details

Each block independently transformed to ILR and centered. Weights
optionally equalize inertia or first singular value; numeric weights
fixed by user. Assumes row correspondence when row names absent.

## Examples

``` r
# coda_multiblock-01: Equalize total inertia between two simplexes
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_multiblock(blocks,weighting="equal_inertia")$weights)
})
#>      soil     plant 
#> 1.0904499 0.7251979 

# coda_multiblock-02: Use unscaled blocks
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_multiblock(blocks,weighting="equal")$weights)
})
#>  soil plant 
#>     1     1 

# coda_multiblock-03: Use declared external weights
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_multiblock(blocks,weights=c(soil=1,plant=2))$weights)
})
#>  soil plant 
#>     1     2 
```
