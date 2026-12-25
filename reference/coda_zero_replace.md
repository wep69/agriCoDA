# Explicit multiplicative zero replacement

Explicit multiplicative zero replacement.

## Usage

``` r
coda_zero_replace(x, delta, mechanism, total = .total_of(x))
```

## Arguments

- x:

  Nonnegative numeric composition or compositional object.

- delta:

  Positive fraction of unit closure assigned to each zero; sum in each
  row must be less than one.

- mechanism:

  Explicitly choose "rounded" or "sampling". Structural zeros are not
  supported.

- total:

  Positive output closure constant.

## Value

Preprocessing object with raw data, composition, settings and changed
zero positions.

## Details

Positive parts are proportionally rescaled, preserving their pairwise
ratios. This is deterministic sensitivity preprocessing, not a model of
count zeros.

## Examples

``` r
# coda_zero_replace-01: Use a stated rounded-zero mechanism
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(head(coda_zero_replace(xz, .005, "rounded")$composition))
})
#>              A         B         C
#> [1,] 0.5934793 0.0050000 0.4015207
#> [2,] 0.3106182 0.2668159 0.4225659
#> [3,] 0.4012836 0.3201032 0.2786132
#> [4,] 0.5031345 0.0050000 0.4918655
#> [5,] 0.4518978 0.3930403 0.1550620
#> [6,] 0.2048071 0.2034049 0.5917880

# coda_zero_replace-02: Use a sampling-zero scenario with smaller replacement
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(head(coda_zero_replace(xz, .001, "sampling")$composition))
})
#>              A         B         C
#> [1,] 0.5958652 0.0010000 0.4031348
#> [2,] 0.3106182 0.2668159 0.4225659
#> [3,] 0.4012836 0.3201032 0.2786132
#> [4,] 0.5051572 0.0010000 0.4938428
#> [5,] 0.4518978 0.3930403 0.1550620
#> [6,] 0.2048071 0.2034049 0.5917880

# coda_zero_replace-03: Verify preservation of positive ratios
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  p <- coda_zero_replace(xz, .01, "rounded", total = 100)
  print(p$composition[1, 1] / p$composition[1, 3])
  print(xz[1, 1] / xz[1, 3])
})
#>        A 
#> 1.478079 
#>        A 
#> 1.478079 
```
