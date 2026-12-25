# Assess point-estimate agronomic relevance

Assess point-estimate agronomic relevance.

## Usage

``` r
coda_relevance(x, y, threshold)
```

## Arguments

- x:

  Positive named composition rows, except where the fitted function
  explicitly allows zeros.

- y:

  Response aligned to rows: numeric scalar for lm/glm, positive
  compositions for logistic-normal/Dirichlet, integer count matrix for
  multinomial; for effect sizes the comparison composition.

- threshold:

  Positive pre-specified Aitchison distance threshold.

## Value

List with distances, supplied threshold and indicators.

## Details

Threshold must be scientifically justified and specified before
analysis. No uncertainty, equivalence claim or causal interpretation.

## Examples

``` r
# coda_relevance-01: Compare treatment centers to a prespecified margin
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_relevance(coda_center(x[d$trt=="a",]),coda_center(x[d$trt=="b",]),.3))
})
#> $distance
#> [1] 0.09915299
#> 
#> $threshold
#> [1] 0.3
#> 
#> $exceeds
#> [1] FALSE
#> 
#> $interpretation
#> [1] "Point estimate comparison only; not equivalence testing or probability of relevance."
#> 

# coda_relevance-02: Examine paired profiles
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_relevance(x[1:3,],x[4:6,],.5))
})
#> $distance
#> [1] 0.4973197 1.1297742 1.0859065
#> 
#> $threshold
#> [1] 0.5
#> 
#> $exceeds
#> [1] FALSE  TRUE  TRUE
#> 
#> $interpretation
#> [1] "Point estimate comparison only; not equivalence testing or probability of relevance."
#> 

# coda_relevance-03: Use proportional profiles as a negative control
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_relevance(x,2*x,.2))
})
#> $distance
#>  [1] 2.775558e-17 9.231598e-17 2.435542e-16 1.570092e-16 0.000000e+00
#>  [6] 1.570092e-16 1.110223e-16 1.110223e-16 1.359740e-16 2.775558e-17
#> [11] 1.241267e-16 4.163336e-17 0.000000e+00 8.355535e-17 1.241267e-16
#> [16] 1.688306e-16 1.110223e-16 1.110223e-16 0.000000e+00 1.110223e-16
#> [21] 1.110223e-16 7.850462e-17 2.220446e-16 2.237726e-16 6.546139e-17
#> [26] 1.118863e-16 1.665335e-16 1.118863e-16 9.412374e-17 1.144392e-16
#> [31] 1.241267e-16 1.359740e-16 5.551115e-17 1.110223e-16 1.755417e-16
#> [36] 5.721958e-17 5.551115e-17 7.972182e-17 0.000000e+00 5.551115e-17
#> [41] 1.110223e-16 1.173986e-16 2.482534e-16 6.206335e-17 5.551115e-17
#> [46] 1.594436e-16 1.241267e-16 5.551115e-17 1.185719e-16 1.241267e-16
#> [51] 1.144392e-16 5.551115e-17 1.387779e-16 2.482534e-16 7.850462e-17
#> [56] 1.241267e-16 6.206335e-17 1.777224e-16 7.850462e-17 6.938894e-17
#> 
#> $threshold
#> [1] 0.2
#> 
#> $exceeds
#>  [1] FALSE FALSE FALSE FALSE FALSE FALSE FALSE FALSE FALSE FALSE FALSE FALSE
#> [13] FALSE FALSE FALSE FALSE FALSE FALSE FALSE FALSE FALSE FALSE FALSE FALSE
#> [25] FALSE FALSE FALSE FALSE FALSE FALSE FALSE FALSE FALSE FALSE FALSE FALSE
#> [37] FALSE FALSE FALSE FALSE FALSE FALSE FALSE FALSE FALSE FALSE FALSE FALSE
#> [49] FALSE FALSE FALSE FALSE FALSE FALSE FALSE FALSE FALSE FALSE FALSE FALSE
#> 
#> $interpretation
#> [1] "Point estimate comparison only; not equivalence testing or probability of relevance."
#> 
```
