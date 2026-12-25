# Descriptive compositional association network

Descriptive compositional association network.

## Usage

``` r
coda_network(x,
  method=c("rho","variation"),
  threshold=0.8,
  max_parts=1000L)
```

## Arguments

- x:

  Numeric matrix or data frame, rows as samples and named columns as
  parts. Supply raw finite nonnegative observations to learning
  workflows; direct logratio methods require positive data.

- method:

  Method from the stated choices; unsupervised clustering accepts ward,
  kmeans, pam, complete or average.

- threshold:

  Selection frequency cutoff, network absolute rho minimum or logratio
  variance maximum, as appropriate.

- max_parts:

  Optional maximum retained parts, ranked by CLR variance within the
  prevalence-filtered training data.

## Value

Node and edge tables and full association matrix.

## Details

Dense pairwise rho or logratio variance; rho depends on the CLR
reference. Thresholding is descriptive, not statistical or causal
network inference.

## Examples

``` r
# \donttest{
# coda_network-01: Inspect CLR proportionality associations
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_network(x4,"rho",threshold=.5)$edges)
})
#> [1] from   to     weight
#> <0 rows> (or 0-length row.names)
# }

# \donttest{
# coda_network-02: Use small logratio variance as an edge criterion
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_network(x4,"variation",threshold=1)$edges)
})
#>   from to    weight
#> 1    A  B 0.8622199
#> 2    A  C 0.9476383
#> 3    B  C 0.7130987
#> 4    A  D 0.8377651
#> 5    B  D 0.4484368
#> 6    C  D 0.7117967
# }

# \donttest{
# coda_network-03: Find an exact ratio association in constructed data
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  a<-cbind(A=x[,1],B=2*x[,1],C=x[,3]); print(coda_network(a,"variation",threshold=.01)$edges)
})
#>   from to weight
#> 1    A  B      0
# }
```
