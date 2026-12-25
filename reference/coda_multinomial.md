# Multinomial regression for compositional counts

Multinomial regression for compositional counts.

## Usage

``` r
coda_multinomial(y, data, rhs = ~1, total = 1, maxit = 200L)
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

- maxit:

  Maximum multinomial optimization iterations.

## Value

agri_coda_response with nnet multinom backend.

## Details

Nonnegative integer counts with positive row totals; sampling zeros
allowed. All categories observed in training. Conditional multinomial
likelihood, not Dirichlet-multinomial or zero-inflated.

## Examples

``` r
# \donttest{
# coda_multinomial-01: Model original category counts by treatment
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("nnet", quietly = TRUE)) {
    f <- coda_multinomial(counts, d, ~trt)
    print(head(predict(f, d)))
  } else {
    message("Optional dependency unavailable: nnet")
  }
})
#>           A         B         C
#> 1 0.3038497 0.3587217 0.3374286
#> 2 0.3311424 0.3311423 0.3377153
#> 3 0.3373492 0.3285141 0.3341367
#> 4 0.3038497 0.3587217 0.3374286
#> 5 0.3311424 0.3311423 0.3377153
#> 6 0.3373492 0.3285141 0.3341367
# }
# \donttest{
# coda_multinomial-02: Model category probabilities across doses
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("nnet", quietly = TRUE)) {
    f <- coda_multinomial(counts, d, ~dose, total = 100)
    print(head(predict(f, d)))
  } else {
    message("Optional dependency unavailable: nnet")
  }
})
#>          A        B        C
#> 1 32.27065 34.16511 33.56424
#> 2 31.92786 34.69197 33.38017
#> 3 32.75599 33.42432 33.81969
#> 4 32.73086 33.46253 33.80661
#> 5 32.75479 33.42615 33.81906
#> 6 32.46865 33.86216 33.66919
# }
# \donttest{
# coda_multinomial-03: Retain sampling zeros in count responses
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("nnet", quietly = TRUE)) {
    a <- counts
    a[1:5, 1] <- 0
    f <- coda_multinomial(a, d, ~1)
    print(head(predict(f, d)))
  } else {
    message("Optional dependency unavailable: nnet")
  }
})
#>           A         B         C
#> 1 0.3066852 0.3481894 0.3451254
#> 2 0.3066852 0.3481894 0.3451254
#> 3 0.3066852 0.3481894 0.3451254
#> 4 0.3066852 0.3481894 0.3451254
#> 5 0.3066852 0.3481894 0.3451254
#> 6 0.3066852 0.3481894 0.3451254
# }
```
