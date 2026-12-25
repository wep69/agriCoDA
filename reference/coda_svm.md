# Optional compositional support vector machine

Optional compositional support vector machine.

## Usage

``` r
coda_svm(x,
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

Wrapper using e1071; scale=FALSE. Binary probabilities are backend
estimates, not externally calibrated.

## Examples

``` r
# \donttest{
# coda_svm-01: Fit continuous nonlinear prediction
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("e1071", quietly = TRUE)) {
    f <- coda_svm(x, y)
    print(head(predict(f, x)))
  } else {
    message("Optional dependency unavailable: e1071")
  }
})
#> [1] 5.098789 5.391919 5.291541 5.601483 5.262740 5.377925
# }
# \donttest{
# coda_svm-02: Fit binary probability prediction
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("e1071", quietly = TRUE)) {
    f <- coda_svm(x, binary, family = "binomial")
    print(head(predict(f, x)))
  } else {
    message("Optional dependency unavailable: e1071")
  }
})
#> [1] 0.6087661 0.3517292 0.5678327 0.4159234 0.7233034 0.2600305
# }
# \donttest{
# coda_svm-03: Compare a linear kernel in CLR coordinates
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("e1071", quietly = TRUE)) {
    f <- coda_svm(x4, y, transform = "clr", params = list(kernel = "linear"))
    print(head(predict(f, x4)))
  } else {
    message("Optional dependency unavailable: e1071")
  }
})
#> [1] 5.236683 5.373381 5.413589 5.624693 5.284273 5.259095
# }
```
