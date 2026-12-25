# Dirichlet regression

Dirichlet regression.

## Usage

``` r
coda_dirichlet_regression(y, data, rhs = ~1, total = 1)
```

## Arguments

- y:

  Response aligned to rows: numeric scalar for lm/glm, positive
  compositions for logistic-normal/Dirichlet, integer count matrix for
  multinomial; for effect sizes the comparison composition.

- data:

  Complete ordinary metadata data frame aligned by row position. No
  implicit joins or deletion.

- rhs:

  Explicit one-sided formula using columns of data; no dot or offsets.

- total:

  Positive closure total for returned compositions.

## Value

agri_coda_response with DirichletReg backend.

## Details

Strictly positive response, closed to one. Alternative mean/precision
parametrization with constant precision. No automatic zero replacement,
random effects, or dispersion formula. Inspect backend fit.

## Examples

``` r
# \donttest{
# coda_dirichlet_regression-01: Estimate a treatment-specific mean composition
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("DirichletReg", quietly = TRUE)) {
    f <- coda_dirichlet_regression(x, d, ~trt)
    print(head(predict(f, d)))
  } else {
    message("Optional dependency unavailable: DirichletReg")
  }
})
#>              A         B         C
#> [1,] 0.3531923 0.3022783 0.3445295
#> [2,] 0.3434353 0.3241359 0.3324288
#> [3,] 0.4414693 0.2439216 0.3146090
#> [4,] 0.3531923 0.3022783 0.3445295
#> [5,] 0.3434353 0.3241359 0.3324288
#> [6,] 0.4414693 0.2439216 0.3146090
# }
# \donttest{
# coda_dirichlet_regression-02: Fit a continuous dose effect
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("DirichletReg", quietly = TRUE)) {
    f <- coda_dirichlet_regression(x, d, ~dose, total = 100)
    print(head(predict(f, d)))
  } else {
    message("Optional dependency unavailable: DirichletReg")
  }
})
#>             A        B        C
#> [1,] 37.08207 29.36131 33.55662
#> [2,] 35.34519 30.31039 34.34442
#> [3,] 39.60204 28.00192 32.39603
#> [4,] 39.46995 28.07269 32.45736
#> [5,] 39.59573 28.00531 32.39897
#> [6,] 38.10200 28.80869 33.08931
# }
# \donttest{
# coda_dirichlet_regression-03: Fit an intercept-only reference distribution
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("DirichletReg", quietly = TRUE)) {
    f <- coda_dirichlet_regression(x, d, ~1)
    print(head(predict(f, d)))
  } else {
    message("Optional dependency unavailable: DirichletReg")
  }
})
#>              A         B         C
#> [1,] 0.3783201 0.2895705 0.3321094
#> [2,] 0.3783201 0.2895705 0.3321094
#> [3,] 0.3783201 0.2895705 0.3321094
#> [4,] 0.3783201 0.2895705 0.3321094
#> [5,] 0.3783201 0.2895705 0.3321094
#> [6,] 0.3783201 0.2895705 0.3321094
# }
```
