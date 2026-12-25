# Generalized log-contrast regression

Generalized log-contrast regression.

## Usage

``` r
coda_glm(x, y, family = stats::binomial(), data = NULL, rhs = ~1, basis = NULL)
```

## Arguments

- x:

  Positive named composition rows, except where the fitted function
  explicitly allows zeros.

- y:

  Response aligned to rows: numeric scalar for lm/glm, positive
  compositions for logistic-normal/Dirichlet, integer count matrix for
  multinomial; for effect sizes the comparison composition.

- family:

  R family object for a supported scalar response.

- data:

  Complete ordinary metadata data frame aligned by row position. No
  implicit joins or deletion.

- rhs:

  Explicit one-sided formula using columns of data; no dot or offsets.

- basis:

  Named orthonormal ILR basis, or NULL for default Helmert basis.

## Value

Fitted agri_coda_reg with glm backend and coefficients on the link
scale.

## Details

Independent scalar responses; binary, Poisson, Gaussian, Gamma and quasi
families. Binary response is 0/1; no grouped trials, offsets or weights.
Check separation and overdispersion.

## Examples

``` r
# coda_glm-01: Model binary disease occurrence
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_glm(x,binary)$part_coefficients)
})
#>           A           B           C 
#> -0.14315469 -0.09084754  0.23400223 

# coda_glm-02: Model counts with a Poisson link
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_glm(x,counts[,1],family=poisson())$part_coefficients)
})
#>           A           B           C 
#> -0.04838650  0.02923164  0.01915486 

# coda_glm-03: Model positive mass with Gamma log link
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_glm(x,exp(y/3),family=Gamma(link="log"))$part_coefficients)
})
#>           A           B           C 
#>  0.36106517 -0.39497734  0.03391217 
```
