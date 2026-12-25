# Joint logistic-normal linear regression

Joint logistic-normal linear regression.

## Usage

``` r
coda_logistic_regression(y, data, rhs = ~1, basis = NULL, total = 1)
# S3 method for class 'agri_coda_response'
predict(object, newdata, type = NULL, ...)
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

- basis:

  Named orthonormal ILR basis, or NULL for default Helmert basis.

- total:

  Positive closure total for returned compositions.

- object:

  Fitted object of the class required by this function.

- newdata:

  New positive compositions or metadata, depending on fitted class.

- type:

  Design type or prediction scale, depending on method.

- ...:

  Arguments for the fitted predict method.

## Value

agri_coda_response with lm/mlm backend, ILR coefficients, residual
covariance and frozen transform.

## Details

Assumes independent Gaussian ILR errors with common covariance. Requires
full rank and nonsingular residual covariance. Inverse mean in ILR gives
the compositional center, not the arithmetic mean. Two parts reduce to
ordinary linear regression.

## Examples

``` r
# coda_logistic_regression-01: Model compositional response by treatment
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_logistic_regression(x,d,~trt)$coefficients)
})
#>                    ilr1        ilr2
#> (Intercept)  0.13081169 -0.05169572
#> trtb        -0.08239247  0.05516155
#> trtc         0.36873866  0.08525795

# coda_logistic_regression-02: Estimate a continuous dose association
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_logistic_regression(x,d,~dose)$coefficients)
})
#>                   ilr1        ilr2
#> (Intercept)  0.3542484  0.05283891
#> dose        -0.2597955 -0.11717910

# coda_logistic_regression-03: Adjust treatment for blocks and report percentages
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  f<-coda_logistic_regression(x,d,~block+trt,total=100); print(head(predict(f,d)))
})
#>          A        B        C
#> 1 33.73104 33.35266 32.91631
#> 2 32.49083 36.09656 31.41260
#> 3 44.16361 25.92337 29.91302
#> 4 32.50427 31.05131 36.44443
#> 5 31.40508 33.70883 34.88610
#> 6 42.63787 24.18027 33.18186
```
