# Fit a logistic-normal composition distribution

Fit a logistic-normal composition distribution.

## Usage

``` r
coda_logistic_normal(x, shrinkage = 0)
```

## Arguments

- x:

  Strictly positive compositions.

- shrinkage:

  Fixed covariance shrinkage toward scalar identity in \[0,1\].

## Value

agri_coda_distribution object with fitted ILR mean and covariance.

## Details

Uses maximum-likelihood covariance divided by n, then optional
shrinkage. Singular fits fail unless regularization makes the covariance
positive definite.

## Examples

``` r
# coda_logistic_normal-01: Fit positive soil composition distribution
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_logistic_normal(x))
})
#> $family
#> [1] "logistic_normal"
#> 
#> $parts
#> [1] "A" "B" "C"
#> 
#> $mean
#>         ilr1         ilr2 
#>  0.226260419 -0.004889223 
#> 
#> $covariance
#>            ilr1       ilr2
#> ilr1 0.42392478 0.06657732
#> ilr2 0.06657732 0.40304440
#> 
#> $chol
#>           ilr1      ilr2
#> ilr1 0.6510951 0.1022544
#> ilr2 0.0000000 0.6265688
#> 
#> $basis
#>         ilr1       ilr2
#> A  0.7071068  0.4082483
#> B -0.7071068  0.4082483
#> C  0.0000000 -0.8164966
#> 
#> $shrinkage
#> [1] 0
#> 
#> $n
#> [1] 60
#> 
#> attr(,"class")
#> [1] "agri_coda_distribution"

# coda_logistic_normal-02: Fit a two-part distribution
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_logistic_normal(two))
})
#> $family
#> [1] "logistic_normal"
#> 
#> $parts
#> [1] "A" "B"
#> 
#> $mean
#> ilr1 
#>    0 
#> 
#> $covariance
#>          ilr1
#> ilr1 3.203305
#> 
#> $chol
#>          ilr1
#> ilr1 1.789778
#> 
#> $basis
#>         ilr1
#> A  0.7071068
#> B -0.7071068
#> 
#> $shrinkage
#> [1] 0
#> 
#> $n
#> [1] 6
#> 
#> attr(,"class")
#> [1] "agri_coda_distribution"

# coda_logistic_normal-03: Use covariance shrinkage in four parts
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_logistic_normal(x4,shrinkage=.2))
})
#> $family
#> [1] "logistic_normal"
#> 
#> $parts
#> [1] "A" "B" "C" "D"
#> 
#> $mean
#>         ilr1         ilr2         ilr3 
#>  0.226260419 -0.004889223  0.174927730 
#> 
#> $covariance
#>            ilr1        ilr2        ilr3
#> ilr1 0.41323326  0.05326186  0.07494523
#> ilr2 0.05326186  0.39652896 -0.02205919
#> ilr3 0.07494523 -0.02205919  0.30163934
#> 
#> $chol
#>           ilr1       ilr2        ilr3
#> ilr1 0.6428322 0.08285499  0.11658599
#> ilr2 0.0000000 0.62423073 -0.05081282
#> ilr3 0.0000000 0.00000000  0.53428934
#> 
#> $basis
#>         ilr1       ilr2       ilr3
#> A  0.7071068  0.4082483  0.2886751
#> B -0.7071068  0.4082483  0.2886751
#> C  0.0000000 -0.8164966  0.2886751
#> D  0.0000000  0.0000000 -0.8660254
#> 
#> $shrinkage
#> [1] 0.2
#> 
#> $n
#> [1] 60
#> 
#> attr(,"class")
#> [1] "agri_coda_distribution"
```
