# Close a composition

Close a composition.

## Usage

``` r
coda_close(x, total = 1)
```

## Arguments

- x:

  Nonnegative finite numeric input or compositional object.

- total:

  Positive closure constant.

## Value

Matrix with rows summing to total, up to floating point rounding.

## Details

Rows are scaled by their maxima before normalization. All-zero rows and
unrepresentable underflow are rejected.

## Examples

``` r
# coda_close-01: Close raw masses to percentages
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_close(x, 100)))
})
#>             A        B        C
#> [1,] 38.20298 35.95064 25.84637
#> [2,] 31.06182 26.68159 42.25659
#> [3,] 40.12836 32.01032 27.86132
#> [4,] 37.72461 25.39572 36.87967
#> [5,] 45.18978 39.30403 15.50620
#> [6,] 20.48071 20.34049 59.17880

# coda_close-02: Convert two-part amounts to fractions
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_close(two))
})
#>               A          B
#> [1,] 0.04761905 0.95238095
#> [2,] 0.08333333 0.91666667
#> [3,] 0.10714286 0.89285714
#> [4,] 0.95238095 0.04761905
#> [5,] 0.91666667 0.08333333
#> [6,] 0.89285714 0.10714286

# coda_close-03: Check scale invariance of closure
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  stopifnot(isTRUE(all.equal(coda_close(x), coda_close(x * seq_len(nrow(x))))))
})
```
