# Fit a reusable ChiPower transformation

Fit a reusable ChiPower transformation.

## Usage

``` r
coda_chipower(x, power = 0.5)
```

## Arguments

- x:

  Nonnegative composition matrix, each part observed in training.

- power:

  Positive power at least 1e-7.

## Value

agri_coda_transform object with coordinates, column masses and
translation.

## Details

Power closure, chi-square column scaling and CLR-limit translation.
Freeze masses and translation for prediction. No guarantee of exact
isometry at nonzero power.

## Examples

``` r
# coda_chipower-01: Represent zeros without logratio replacement
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_chipower(xz,.5)$coordinates))
})
#>                A           B          C
#> [1,]  1.23461431 -2.12922107  0.7007848
#> [2,] -0.05243226 -0.20725192  0.2599647
#> [3,]  0.19592106 -0.02791059 -0.1643267
#> [4,]  0.97276558 -2.12922107  0.9730867
#> [5,]  0.36890807  0.24617088 -0.5979480
#> [6,] -0.35370184 -0.39986058  0.7515670

# coda_chipower-02: Compare a unit power representation
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_chipower(x,1)$coordinates))
})
#>                A           B          C
#> [1,]  0.14111440  0.09226070 -0.2242271
#> [2,] -0.05866667 -0.20993978  0.2672491
#> [3,]  0.19497861 -0.03620624 -0.1638805
#> [4,]  0.12773138 -0.25186293  0.1062134
#> [5,]  0.33657693  0.20159158 -0.5339092
#> [6,] -0.35468377 -0.41667965  0.7740592

# coda_chipower-03: Explore the logratio limiting behavior on positive data
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(max(abs(coda_chipower(x,1e-5)$coordinates-coda_clr(x))))
})
#> [1] 6.884746e-06
```
