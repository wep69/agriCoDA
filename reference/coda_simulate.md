# Generate compositions from a fitted distribution

Generate compositions from a fitted distribution.

## Usage

``` r
coda_simulate(object, n = 100L, total = 1)
```

## Arguments

- object:

  Fitted distribution.

- n:

  Positive integer number of samples.

- total:

  Closure constant.

## Value

Simulated composition matrix.

## Details

Uses current R RNG state; set.seed explicitly for reproducibility. Fails
on unrepresentable values rather than adding pseudocounts.

## Examples

``` r
# coda_simulate-01: Generate new logistic-normal soil profiles
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_simulate(coda_logistic_normal(x),5))
})
#>              A         B          C
#> [1,] 0.7584788 0.1746628 0.06685836
#> [2,] 0.2351333 0.3178509 0.44701577
#> [3,] 0.3306951 0.2714039 0.39790104
#> [4,] 0.1516600 0.3624563 0.48588373
#> [5,] 0.3478234 0.1992400 0.45293666

# coda_simulate-02: Generate Dirichlet percentages
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_simulate(coda_dirichlet(gamma_x),5,total=100))
})
#>              A        B        C
#> [1,] 37.901022 27.86545 34.23353
#> [2,]  7.155924 31.59749 61.24659
#> [3,] 15.013361 42.15379 42.83285
#> [4,] 14.431711 42.68394 42.88435
#> [5,] 32.072947 13.03402 54.89303

# coda_simulate-03: Check closure of simulated two-part profiles
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(rowSums(coda_simulate(coda_logistic_normal(two),10)))
})
#>  [1] 1 1 1 1 1 1 1 1 1 1
```
