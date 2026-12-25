# Held-out pivot logratio permutation importance

Held-out pivot logratio permutation importance.

## Usage

``` r
coda_feature_importance(object,
  x,
  y,
  B=30L,
  seed=123L)
```

## Arguments

- object:

  Fitted agriCoDA model or omics object appropriate to the function.

- x:

  Numeric matrix or data frame, rows as samples and named columns as
  parts. Supply raw finite nonnegative observations to learning
  workflows; direct logratio methods require positive data.

- y:

  Aligned numeric outcome vector. Binary training outcomes must be coded
  0/1 and contain both classes; otherwise continuous.

- B:

  Number of repeated resamples or permutations (at least two).

- seed:

  Integer seed, or NULL to use current RNG state.

## Value

Table of loss increases and permutation draws.

## Details

Positive raw holdout data only, row exchangeability required. Permutes
one normalized pivot direction, preserving the orthogonal logratio
complement. Does not isolate an absolute part effect or establish
causality. Binary evaluation requires both classes.

## Examples

``` r
# \donttest{
# coda_feature_importance-01: Measure held-out pivot importance for continuous ridge
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  f <- coda_ml(x[1:40, ], y[1:40])
  print(coda_feature_importance(f, x[41:60, ], y[41:60], B = 10))
})
#> $table
#>   part mean_loss_increase          sd
#> A    A       0.8709399983 0.222536938
#> B    B       1.0486897036 0.211721545
#> C    C       0.0005828988 0.005973861
#> 
#> $draws
#>               A         B             C
#>  [1,] 1.2232954 1.0506282  1.099601e-02
#>  [2,] 0.9167749 1.2529671  4.766643e-03
#>  [3,] 0.8386396 0.9917432 -2.314029e-03
#>  [4,] 1.0408851 1.0884836  4.883623e-03
#>  [5,] 1.1516697 1.0725103 -5.614732e-03
#>  [6,] 0.6889420 0.9315076  1.743703e-03
#>  [7,] 0.6264635 1.4649221 -8.486143e-03
#>  [8,] 0.7983100 0.7148012 -7.432083e-05
#>  [9,] 0.5359181 0.8147625 -4.787449e-03
#> [10,] 0.8885017 1.1045713  4.715683e-03
#> 
#> $baseline_loss
#> [1] 0.3126197
#> 
#> $interpretation
#> [1] "Held-out pivot permutation, descriptive; assumes row exchangeability; not independent part effects or causal attribution."
#> 
# }
# \donttest{
# coda_feature_importance-02: Measure held-out pivot importance for binary ridge
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  f <- coda_ml(x[1:40, ], binary[1:40], family = "binomial")
  print(coda_feature_importance(f, x[41:60, ], binary[41:60], B = 10))
})
#> $table
#>   part mean_loss_increase         sd
#> A    A       -0.017563913 0.01532082
#> B    B       -0.009600817 0.01375003
#> C    C       -0.022525195 0.02789967
#> 
#> $draws
#>                  A            B            C
#>  [1,] -0.030464226 -0.001869281 -0.034859320
#>  [2,] -0.032664507 -0.021338844  0.009487160
#>  [3,] -0.033261929 -0.017404124  0.017820656
#>  [4,] -0.035250200 -0.012561223 -0.045729510
#>  [5,] -0.006962171  0.016134840 -0.054087996
#>  [6,]  0.006610572 -0.005719893 -0.023037444
#>  [7,] -0.016172187 -0.007638108 -0.066641277
#>  [8,] -0.019617064 -0.032665850 -0.003344033
#>  [9,]  0.002554988 -0.016511630 -0.021030462
#> [10,] -0.010412404  0.003565942 -0.003829725
#> 
#> $baseline_loss
#> [1] 0.746358
#> 
#> $interpretation
#> [1] "Held-out pivot permutation, descriptive; assumes row exchangeability; not independent part effects or causal attribution."
#> 
# }
# \donttest{
# coda_feature_importance-03: Evaluate a four-part regularized signature
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  f <- coda_ml(x4[1:40, ], y[1:40], method = "logcontrast")
  print(coda_feature_importance(f, x4[41:60, ], y[41:60], B = 10))
})
#> $table
#>   part mean_loss_increase           sd
#> A    A       8.437985e-01 2.190365e-01
#> B    B       6.383670e-01 1.278870e-01
#> C    C       4.440892e-17 8.599751e-17
#> D    D       9.436896e-17 6.948140e-17
#> 
#> $draws
#>               A         B             C            D
#>  [1,] 1.2541056 0.5758508 -5.551115e-17 5.551115e-17
#>  [2,] 0.8511720 0.7814019  1.110223e-16 1.665335e-16
#>  [3,] 0.7165620 0.5893642  0.000000e+00 0.000000e+00
#>  [4,] 1.0049752 0.6291882  1.665335e-16 0.000000e+00
#>  [5,] 1.0679071 0.6699732  1.110223e-16 1.665335e-16
#>  [6,] 0.6743101 0.6038957  5.551115e-17 1.110223e-16
#>  [7,] 0.6409126 0.9015800 -1.110223e-16 5.551115e-17
#>  [8,] 0.8492555 0.4288278  1.110223e-16 1.665335e-16
#>  [9,] 0.5260008 0.5679358  0.000000e+00 1.665335e-16
#> [10,] 0.8527840 0.6356528  5.551115e-17 5.551115e-17
#> 
#> $baseline_loss
#> [1] 0.3359784
#> 
#> $interpretation
#> [1] "Held-out pivot permutation, descriptive; assumes row exchangeability; not independent part effects or causal attribution."
#> 
# }
```
