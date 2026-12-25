# Relative multiplicative prediction scenarios

Relative multiplicative prediction scenarios.

## Usage

``` r
coda_model_explain(object,
  x,
  part,
  factors=c(.5,1,2))
```

## Arguments

- object:

  Fitted agriCoDA model or omics object appropriate to the function.

- x:

  Numeric matrix or data frame, rows as samples and named columns as
  parts. Supply raw finite nonnegative observations to learning
  workflows; direct logratio methods require positive data.

- part:

  Name of one retained part.

- factors:

  Positive multiplicative perturbation factors.

## Value

A table of predictions and changes for each observation and factor.

## Details

Positive raw compositions only. Multiplies the chosen part and recloses;
all other ratios among remaining parts stay unchanged. Not causal or a
recommendation.

## Examples

``` r
# \donttest{
# coda_model_explain-01: Perturb a predictor relative to remaining parts
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  f <- coda_ml(x, y)
  print(coda_model_explain(f, x[1:3, ], "A"))
})
#> $table
#>   row part factor prediction        change
#> 1   1    A    0.5   4.673478 -6.110778e-01
#> 2   2    A    0.5   4.789261 -6.110778e-01
#> 3   3    A    0.5   4.827725 -6.110778e-01
#> 4   1    A    1.0   5.284556  0.000000e+00
#> 5   2    A    1.0   5.400339  0.000000e+00
#> 6   3    A    1.0   5.438803 -8.881784e-16
#> 7   1    A    2.0   5.895634  6.110778e-01
#> 8   2    A    2.0   6.011417  6.110778e-01
#> 9   3    A    2.0   6.049881  6.110778e-01
#> 
#> $interpretation
#> [1] "Relative perturbation with closure; observational model scenario, not causal or feasible intervention claim."
#> 
# }
# \donttest{
# coda_model_explain-02: Inspect changes in binary probabilities
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  f <- coda_ml(x, binary, family = "binomial")
  print(coda_model_explain(f, x[1:3, ], "B", factors = c(.5, 1, 1.5)))
})
#> $table
#>   row part factor prediction       change
#> 1   1    B    0.5  0.4970925  0.006431509
#> 2   2    B    0.5  0.5183614  0.006426569
#> 3   3    B    0.5  0.4993836  0.006432096
#> 4   1    B    1.0  0.4906609  0.000000000
#> 5   2    B    1.0  0.5119349  0.000000000
#> 6   3    B    1.0  0.4929515  0.000000000
#> 7   1    B    1.5  0.4869000 -0.003760895
#> 8   2    B    1.5  0.5081736 -0.003761269
#> 9   3    B    1.5  0.4891899 -0.003761590
#> 
#> $interpretation
#> [1] "Relative perturbation with closure; observational model scenario, not causal or feasible intervention claim."
#> 
# }
# \donttest{
# coda_model_explain-03: Explain sparse-model changes in a four-part profile
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  f <- coda_ml(x4, y, method = "logcontrast")
  print(coda_model_explain(f, x4[1:3, ], "D"))
})
#> $table
#>   row part factor prediction change
#> 1   1    D    0.5   5.308402      0
#> 2   2    D    0.5   5.388258      0
#> 3   3    D    0.5   5.453042      0
#> 4   1    D    1.0   5.308402      0
#> 5   2    D    1.0   5.388258      0
#> 6   3    D    1.0   5.453042      0
#> 7   1    D    2.0   5.308402      0
#> 8   2    D    2.0   5.388258      0
#> 9   3    D    2.0   5.453042      0
#> 
#> $interpretation
#> [1] "Relative perturbation with closure; observational model scenario, not causal or feasible intervention claim."
#> 
# }
```
