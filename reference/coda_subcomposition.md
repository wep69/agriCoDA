# Extract a subcomposition

Extract a subcomposition.

## Usage

``` r
coda_subcomposition(x, parts, total = 1)
```

## Arguments

- x:

  Nonnegative finite numeric input or compositional object.

- parts:

  At least two distinct observed part names, in desired order.

- total:

  Positive closure constant.

## Value

Closed numeric matrix of selected parts.

## Details

Subcomposition uses selected parts only. All-zero selected rows are
rejected.

## Examples

``` r
# coda_subcomposition-01: Focus on two soil fractions and reclose
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_subcomposition(x,c("A","C"),100)))
})
#>             A        C
#> [1,] 59.64616 40.35384
#> [2,] 42.36565 57.63435
#> [3,] 59.02125 40.97875
#> [4,] 50.56628 49.43372
#> [5,] 74.45268 25.54732
#> [6,] 25.71031 74.28969

# coda_subcomposition-02: Choose three parts of a four-part profile
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_subcomposition(x4,c("A","B","D"))))
})
#>              A         B         D
#> [1,] 0.4020718 0.3783668 0.2195614
#> [2,] 0.4333543 0.3722441 0.1944016
#> [3,] 0.4847382 0.3866748 0.1285871
#> [4,] 0.4283680 0.2883718 0.2832602
#> [5,] 0.4300296 0.3740203 0.1959501
#> [6,] 0.3729469 0.3703934 0.2566597

# coda_subcomposition-03: Check the retained ratio before and after closure
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  s <- coda_subcomposition(x,c("A","B")); print(max(abs(log(s[,1]/s[,2])-log(x[,1]/x[,2]))))
})
#> [1] 4.440892e-16
```
