# Compare candidate compositional transformations

Compare candidate compositional transformations.

## Usage

``` r
coda_transform_benchmark(x, methods = c("ilr","clr","alr","alpha","chipower"),
  powers = c(0.25,0.5,1), weights = NULL, reference = NULL, denominator = NULL)
```

## Arguments

- x:

  Compositions, possibly containing zeros.

- methods:

  Unique supported method names.

- powers:

  Distinct candidate powers for alpha and ChiPower.

- weights:

  Named positive part weights for weighted methods.

- reference:

  Matched positive reference; mandatory if x contains zeros.

- denominator:

  ALR reference name; selected on positive inputs if NULL.

## Value

Ranking with per-candidate status, fitted transforms, and reference
description.

## Details

In-sample descriptive comparison. Errors are retained; no silent
imputation or predictive selection. Weighted CLR uses the weighted
metric.

## Examples

``` r
# coda_transform_benchmark-01: Compare positive logratio and power geometries
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_transform_benchmark(x)$ranking)
})
#>              id   method power       stress unscaled_error procrustes status
#> 1           ilr      ilr    NA 0.000000e+00   0.000000e+00  1.0000000     ok
#> 2           clr      clr    NA 2.375552e-16   1.338763e-16  1.0000000     ok
#> 3 chipower:0.25 chipower  0.25 4.783667e-02   5.078039e-02  0.9976601     ok
#> 4    alpha:0.25    alpha  0.25 5.049092e-02   5.269300e-02  0.9974623     ok
#> 5  chipower:0.5 chipower  0.50 9.210459e-02   1.023865e-01  0.9910606     ok
#> 6     alpha:0.5    alpha  0.50 9.650572e-02   1.048877e-01  0.9904593     ok
#> 7           alr      alr    NA 1.637637e-01   5.076340e-01  0.9692264     ok
#> 8    chipower:1 chipower  1.00 1.648998e-01   2.029686e-01  0.9697314     ok
#> 9       alpha:1    alpha  1.00 1.691141e-01   2.041534e-01  0.9688062     ok
#>   message
#> 1        
#> 2        
#> 3        
#> 4        
#> 5        
#> 6        
#> 7        
#> 8        
#> 9        

# coda_transform_benchmark-02: Compare alpha powers under a frozen reference
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_transform_benchmark(x, methods = c("alpha", "ilr"), powers = c(.1, .5, 1))$ranking)
})
#>          id method power     stress unscaled_error procrustes status message
#> 1       ilr    ilr    NA 0.00000000     0.00000000  1.0000000     ok        
#> 2 alpha:0.1  alpha   0.1 0.02037337     0.02088136  0.9995898     ok        
#> 3 alpha:0.5  alpha   0.5 0.09650572     0.10488767  0.9904593     ok        
#> 4   alpha:1  alpha   1.0 0.16911414     0.20415341  0.9688062     ok        

# coda_transform_benchmark-03: Use a declared replacement reference for boundary input
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  p <- coda_zero_replace(xz, .005, "rounded")
  print(coda_transform_benchmark(xz, methods = c("alpha", "chipower", "ilr"),
    reference = p)$ranking)
})
#>              id   method power    stress unscaled_error procrustes status
#> 1    alpha:0.25    alpha  0.25 0.1481681      0.2116281  0.9877550     ok
#> 2 chipower:0.25 chipower  0.25 0.1593697      0.2312619  0.9859045     ok
#> 3  chipower:0.5 chipower  0.50 0.1788730      0.2295784  0.9785893     ok
#> 4     alpha:0.5    alpha  0.50 0.1943128      0.2431701  0.9748338     ok
#> 5    chipower:1 chipower  1.00 0.3899292      0.4526835  0.8930941     ok
#> 6       alpha:1    alpha  1.00 0.4010980      0.4605746  0.8852533     ok
#> 7           ilr      ilr    NA        NA             NA         NA  error
#>                                                                         message
#> 1                                                                              
#> 2                                                                              
#> 3                                                                              
#> 4                                                                              
#> 5                                                                              
#> 6                                                                              
#> 7 Logratio geometry requires positive parts. Audit and handle zeros explicitly.
```
