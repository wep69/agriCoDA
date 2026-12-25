# Simplex-lattice mixture candidate design

Simplex-lattice mixture candidate design.

## Usage

``` r
coda_mixture_design(parts, degree = 2, lower = NULL, upper = NULL, max_points = 100000)
```

## Arguments

- parts:

  Unique names for 2 to 50 mixture components.

- degree:

  Positive lattice degree; regression supports degree one or two.

- lower:

  Optional lower proportion bounds, in part order.

- upper:

  Optional upper proportion bounds, in part order.

- max_points:

  Maximum number of unfiltered lattice points (at most one million).

## Value

Matrix of feasible candidate proportions.

## Details

Enumerates integer compositions of degree divided by degree and applies
component bounds. Boundary zeros are allowed. Grid is not a randomized
design or optimal design.

## Examples

``` r
# coda_mixture_design-01: Construct a three-part quadratic lattice
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_mixture_design(c("A","B","C"),degree=2))
})
#>        A   B   C
#> [1,] 0.0 0.0 1.0
#> [2,] 0.0 0.5 0.5
#> [3,] 0.0 1.0 0.0
#> [4,] 0.5 0.0 0.5
#> [5,] 0.5 0.5 0.0
#> [6,] 1.0 0.0 0.0

# coda_mixture_design-02: Construct a finer two-part gradient
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_mixture_design(c("A","B"),degree=5))
})
#>        A   B
#> [1,] 0.0 1.0
#> [2,] 0.2 0.8
#> [3,] 0.4 0.6
#> [4,] 0.6 0.4
#> [5,] 0.8 0.2
#> [6,] 1.0 0.0

# coda_mixture_design-03: Apply a maximum proportion constraint
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_mixture_design(c("A","B","C"),degree=4,upper=c(.75,1,1)))
})
#>          A    B    C
#>  [1,] 0.00 0.00 1.00
#>  [2,] 0.00 0.25 0.75
#>  [3,] 0.00 0.50 0.50
#>  [4,] 0.00 0.75 0.25
#>  [5,] 0.00 1.00 0.00
#>  [6,] 0.25 0.00 0.75
#>  [7,] 0.25 0.25 0.50
#>  [8,] 0.25 0.50 0.25
#>  [9,] 0.25 0.75 0.00
#> [10,] 0.50 0.00 0.50
#> [11,] 0.50 0.25 0.25
#> [12,] 0.50 0.50 0.00
#> [13,] 0.75 0.00 0.25
#> [14,] 0.75 0.25 0.00
```
