# Compute a logratio balance

Compute a logratio balance.

## Usage

``` r
coda_balance(x, numerator, denominator)
```

## Arguments

- x:

  Strictly positive numeric input.

- numerator:

  Nonempty character vector of numerator parts.

- denominator:

  Nonempty character vector of disjoint denominator parts.

## Value

Numeric vector of balances, one per observation.

## Details

Uses sqrt(r\*s/(r+s)) times the difference of mean log parts of the two
groups. A single balance does not itself define a full basis.

## Examples

``` r
# coda_balance-01: Compare A against B
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_balance(x,"A","B")))
})
#> [1] 0.042968537 0.107484356 0.159823734 0.279824651 0.098672513 0.004857944

# coda_balance-02: Contrast two fractions against the third
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_balance(x,c("A","B"),"C")))
})
#> [1]  0.2942327 -0.3133582  0.2056194 -0.1430614  0.8163817 -0.8691729

# coda_balance-03: Compare two disjoint groups of two parts
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_balance(x4,c("A","B"),c("C","D"))))
})
#> [1]  0.46748756  0.17092128  0.73291078  0.02026863  0.85804063 -0.34713267
```
