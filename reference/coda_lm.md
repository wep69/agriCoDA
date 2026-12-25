# Linear log-contrast regression

Linear log-contrast regression.

## Usage

``` r
coda_lm(x, y, data = NULL, rhs = ~1, basis = NULL)
# S3 method for class 'agri_coda_reg'
predict(object, newdata, data = NULL, type = c("response",
  "link"), ...)
```

## Arguments

- x:

  Positive named composition rows, except where the fitted function
  explicitly allows zeros.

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

- object:

  Fitted object of the class required by this function.

- newdata:

  New positive compositions or metadata, depending on fitted class.

- type:

  Design type or prediction scale, depending on method.

- ...:

  Arguments for the fitted predict method.

## Value

Fitted S3 agri_coda_reg with an lm backend, frozen ILR transform,
zero-sum part coefficients and covariance.

## Details

Fits independent Gaussian errors with a complete unscaled ILR block and
additive ordinary covariates. No imputation or variable selection.

## Examples

``` r
# coda_lm-01: Predict yield from relative soil profiles
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_lm(x,y)$part_coefficients)
})
#>          A          B          C 
#>  1.0754901 -1.1734030  0.0979129 

# coda_lm-02: Adjust for a measured dose
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_lm(x,y,d,~dose)$part_coefficients)
})
#>           A           B           C 
#>  1.08892400 -1.18249215  0.09356815 

# coda_lm-03: Check basis-invariant coefficients
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_lm(x,y,basis=coda_sbp(sbp))$part_coefficients)
})
#>          A          B          C 
#>  1.0754901 -1.1734030  0.0979129 
```
