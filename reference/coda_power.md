# Aitchison powering

Aitchison powering.

## Usage

``` r
coda_power(x, alpha, total = 1)
```

## Arguments

- x:

  Strictly positive numeric input.

- alpha:

  Finite real scalar exponent.

- total:

  Positive closure constant.

## Value

Closed matrix of component powers.

## Details

Computed using scaled CLR coordinates, with stabilized inversion.

## Examples

``` r
# coda_power-01: Shrink relative contrasts toward the center of the simplex
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_power(x,.5)))
})
#>              A         B         C
#> [1,] 0.3580889 0.3473726 0.2945385
#> [2,] 0.3232922 0.2996316 0.3770761
#> [3,] 0.3667855 0.3275906 0.3056239
#> [4,] 0.3559710 0.2920670 0.3519620
#> [5,] 0.3970801 0.3703194 0.2326005
#> [6,] 0.2705320 0.2696043 0.4598638

# coda_power-02: Reverse relative contrasts
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_power(x,-1)))
})
#>              A         B         C
#> [1,] 0.2824276 0.3001220 0.4174504
#> [2,] 0.3449176 0.4015417 0.2535408
#> [3,] 0.2707169 0.3393726 0.3899105
#> [4,] 0.2850317 0.4234063 0.2915620
#> [5,] 0.1974702 0.2270413 0.5754885
#> [6,] 0.4249938 0.4279236 0.1470826

# coda_power-03: Check the zero-power identity composition
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_power(two,0))
})
#>        A   B
#> [1,] 0.5 0.5
#> [2,] 0.5 0.5
#> [3,] 0.5 0.5
#> [4,] 0.5 0.5
#> [5,] 0.5 0.5
#> [6,] 0.5 0.5
```
