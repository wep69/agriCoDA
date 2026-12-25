# Log-contrast regression

Log-contrast regression.

## Usage

``` r
coda_logcontrast(x, y, data = NULL, rhs = ~1, basis = NULL)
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

## Value

Same object as coda_lm.

## Details

Alias for ordinary linear log-contrast regression. Coefficients sum to
zero and are invariant to common positive rescaling.

## Examples

``` r
# coda_logcontrast-01: Estimate a zero-sum coefficient vector
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_logcontrast(x,y)$part_coefficients)
})
#>          A          B          C 
#>  1.0754901 -1.1734030  0.0979129 

# coda_logcontrast-02: Include an ordinary covariate
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_logcontrast(x,y,d,~dose)$part_coefficients)
})
#>           A           B           C 
#>  1.08892400 -1.18249215  0.09356815 

# coda_logcontrast-03: Predict a two-part allocation response
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  f<-coda_logcontrast(two,seq_len(nrow(two))+two[,1]); print(predict(f,two))
})
#>         1         2         3         4         5         6 
#>  2.101251  4.808404  6.065589 29.232083 26.524929 25.267744 
```
