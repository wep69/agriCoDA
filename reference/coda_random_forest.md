# Optional compositional random forest

Optional compositional random forest.

## Usage

``` r
coda_random_forest(x,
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

Wrapper using ranger, with single-thread training and probability
forests for binary outcomes.

## Examples

``` r
# \donttest{
# coda_random_forest-01: Fit continuous forest with fixed training observations
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("ranger", quietly = TRUE)) {
    f <- coda_random_forest(x[1:40, ], y[1:40], params = list(num.trees = 100))
    print(predict(f, x[41:60, ]))
  } else {
    message("Optional dependency unavailable: ranger")
  }
})
#>  [1] 4.715232 5.986008 5.021285 5.855556 6.404715 6.183895 6.340244 6.443853
#>  [9] 5.932108 6.414986 5.330110 5.709763 6.500710 6.448188 4.772592 6.495080
#> [17] 4.736943 5.057087 4.736070 5.609295
# }
# \donttest{
# coda_random_forest-02: Fit binary probabilities
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("ranger", quietly = TRUE)) {
    f <- coda_random_forest(x, binary, family = "binomial", params = list(num.trees = 100))
    print(head(predict(f, x)))
  } else {
    message("Optional dependency unavailable: ranger")
  }
})
#> [1] 0.13611905 0.51449206 0.09422619 0.86432937 0.30780952 0.62181746
# }
# \donttest{
# coda_random_forest-03: Use declared zero-compatible alpha geometry
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("ranger", quietly = TRUE)) {
    f <- coda_random_forest(xz, y, transform = "alpha", params = list(num.trees = 100))
    print(head(predict(f, xz)))
  } else {
    message("Optional dependency unavailable: ranger")
  }
})
#> [1] 5.110964 5.499864 4.516975 5.240244 4.843604 4.892071
# }
```
