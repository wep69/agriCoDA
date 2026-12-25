# Rank candidate ALR denominators

Rank candidate ALR denominators.

## Usage

``` r
coda_select_alr(x)
```

## Arguments

- x:

  Strictly positive compositions with at least three rows and
  nonconstant geometry.

## Value

Best denominator and ranking.

## Details

Minimizes rescaled distance stress against ordinary Aitchison geometry;
ties use Procrustes and denominator log variance. In-sample descriptive
selection only.

## Examples

``` r
# coda_select_alr-01: Rank references for soil profiles
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_select_alr(x)$ranking)
})
#>   denominator    stress procrustes log_variance
#> 1           A 0.1637637  0.9692264    0.2807912
#> 2           B 0.1847344  0.9645607    0.2968693
#> 3           C 0.1898966  0.9664152    0.3281676

# coda_select_alr-02: Rank references for four-component profiles
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_select_alr(x4)$ranking)
})
#>   denominator    stress procrustes log_variance
#> 1           B 0.2001310  0.9479362    0.2666742
#> 2           A 0.2029092  0.9457709    0.3421723
#> 3           D 0.2078413  0.9479885    0.2297525
#> 4           C 0.2237496  0.9433828    0.3484721

# coda_select_alr-03: Assess stability under row rescaling
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_select_alr(x*seq_len(nrow(x)))$ranking)
})
#>   denominator    stress procrustes log_variance
#> 1           A 0.1637637  0.9692264    0.2807912
#> 2           B 0.1847344  0.9645607    0.2968693
#> 3           C 0.1898966  0.9664152    0.3281676
```
