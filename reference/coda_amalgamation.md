# Amalgamate composition parts by summation

Amalgamate composition parts by summation.

## Usage

``` r
coda_amalgamation(x,
  groups,
  total=1)
```

## Arguments

- x:

  Numeric matrix or data frame, rows as samples and named columns as
  parts. Supply raw finite nonnegative observations to learning
  workflows; direct logratio methods require positive data.

- groups:

  Named list of nonempty disjoint groups partitioning all parts exactly
  once.

- total:

  Positive closure total.

## Value

A closed matrix of group sums.

## Details

Amalgamation sums amounts, not geometric means. The groups must cover
all parts. Distances need not preserve Aitchison geometry.

## Examples

``` r
# \donttest{
# coda_amalgamation-01: Combine soil fractions into a named group
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_amalgamation(x,list(AB=c("A","B"),C="C"))))
})
#>             AB         C
#> [1,] 0.7415363 0.2584637
#> [2,] 0.5774341 0.4225659
#> [3,] 0.7213868 0.2786132
#> [4,] 0.6312033 0.3687967
#> [5,] 0.8449380 0.1550620
#> [6,] 0.4082120 0.5917880
# }

# \donttest{
# coda_amalgamation-02: Combine two disjoint groups in four parts
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_amalgamation(x4,list(AB=c("A","B"),CD=c("C","D")),total=100)))
})
#>            AB       CD
#> [1,] 61.35411 38.64589
#> [2,] 50.68134 49.31866
#> [3,] 65.19838 34.80162
#> [4,] 50.51827 49.48173
#> [5,] 70.06615 29.93385
#> [6,] 35.77835 64.22165
# }

# \donttest{
# coda_amalgamation-03: Retain zeros when aggregating parts
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_amalgamation(xz,list(A="A",BC=c("B","C")))))
})
#>              A        BC
#> [1,] 0.5964616 0.4035384
#> [2,] 0.3106182 0.6893818
#> [3,] 0.4012836 0.5987164
#> [4,] 0.5056628 0.4943372
#> [5,] 0.4518978 0.5481022
#> [6,] 0.2048071 0.7951929
# }
```
