# Reference logratio imputation of missing parts

Reference logratio imputation of missing parts.

## Usage

``` r
coda_impute(x, reference, total = .total_of(x))
```

## Arguments

- x:

  Numeric matrix with NA, no zeros, at least one positive observed part
  per row.

- reference:

  Single positive composition with identical part names and order;
  estimate using training data only.

- total:

  Positive output closure constant.

## Value

Preprocessing object with imputed composition and missing positions.

## Details

Aligns reference logratios to geometric mean of observed parts.
Preserves observed ratios. Deterministic baseline; does not represent
imputation uncertainty or MNAR mechanism.

## Examples

``` r
# coda_impute-01: Impute one missing part using a declared reference
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(head(coda_impute(xm, c(A = 2, B = 3, C = 5))$composition))
})
#>              A         B         C
#> [1,] 0.4070214 0.3176067 0.2753719
#> [2,] 0.3106182 0.2668159 0.4225659
#> [3,] 0.4012836 0.3201032 0.2786132
#> [4,] 0.3429824 0.3217172 0.3353004
#> [5,] 0.4518978 0.3930403 0.1550620
#> [6,] 0.2048071 0.2034049 0.5917880

# coda_impute-02: Use a distinct reference to assess dependence on its ratios
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(head(coda_impute(xm, c(A = 4, B = 3, C = 3))$composition))
})
#>              A         B         C
#> [1,] 0.4186054 0.2981856 0.2832091
#> [2,] 0.3106182 0.2668159 0.4225659
#> [3,] 0.4012836 0.3201032 0.2786132
#> [4,] 0.3528738 0.3021560 0.3449703
#> [5,] 0.4518978 0.3930403 0.1550620
#> [6,] 0.2048071 0.2034049 0.5917880

# coda_impute-03: Preserve observed ratios after imputing a four-part profile
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  a <- x4
  a[1, 4] <- NA
  p <- coda_impute(a, c(A = 2, B = 3, C = 4, D = 5))
  print(p$composition[1, 1] / p$composition[1, 2])
  print(a[1, 1] / a[1, 2])
})
#>        A 
#> 1.062651 
#>        A 
#> 1.062651 
```
