# Optional compositional gradient boosting

Optional compositional gradient boosting.

## Usage

``` r
coda_xgboost(x,
  y,
  ...)
```

## Arguments

- x:

  Numeric matrix or data frame, rows as samples and named columns as
  parts. Supply raw finite nonnegative observations to learning
  workflows; direct logratio methods require positive data.

- y:

  Aligned numeric outcome vector. Binary training outcomes must be coded
  0/1 and contain both classes; otherwise continuous.

- ...:

  Arguments passed to coda_ml for wrappers; predict methods use no
  additional arguments.

## Value

An agri_coda_ml model.

## Details

Wrapper using xgboost with explicit objective, single-thread training,
fixed nrounds and no validation-set early stopping.

## Examples

``` r
# \donttest{
# coda_xgboost-01: Fit continuous boosting with fixed iterations
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("xgboost", quietly = TRUE)) {
    f <- coda_xgboost(x, y, params = list(nrounds = 20, max_depth = 2))
    print(head(predict(f, x)))
  } else {
    message("Optional dependency unavailable: xgboost")
  }
})
#> [1] 5.107805 5.175438 5.107805 5.494339 5.107805 5.175438
# }
# \donttest{
# coda_xgboost-02: Fit binary probabilities with logistic loss
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("xgboost", quietly = TRUE)) {
    f <- coda_xgboost(x, binary, family = "binomial", params = list(nrounds = 20))
    print(head(predict(f, x)))
  } else {
    message("Optional dependency unavailable: xgboost")
  }
})
#> [1] 0.1616452 0.3952932 0.1616452 0.8057683 0.3441987 0.6100296
# }
# \donttest{
# coda_xgboost-03: Predict boundary samples after learning power coordinates
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("xgboost", quietly = TRUE)) {
    f <- coda_xgboost(xz, y, transform = "alpha", params = list(nrounds = 20))
    print(head(predict(f, xz)))
  } else {
    message("Optional dependency unavailable: xgboost")
  }
})
#> [1] 5.184466 5.332213 4.949118 5.281865 5.095817 5.176744
# }
```
