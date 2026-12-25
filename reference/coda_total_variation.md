# Total compositional variation

Total compositional variation.

## Usage

``` r
coda_total_variation(x)
```

## Arguments

- x:

  Strictly positive numeric input with at least two observations.

## Value

Scalar total sample variation.

## Details

Equals the trace of the CLR covariance and the sum of the variation
matrix divided by twice the number of parts.

## Examples

``` r
# coda_total_variation-01: Quantify overall relative dispersion
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_total_variation(x))
})
#> [1] 0.8409856

# coda_total_variation-02: Compare two treatment groups on the same parts
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(sapply(split(seq_len(nrow(x)), d$trt), function(i) coda_total_variation(x[i, ])))
})
#>         a         b         c 
#> 0.8164932 0.8204583 0.8490938 

# coda_total_variation-03: Verify equivalence to trace of CLR covariance
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(c(total=coda_total_variation(x4), trace=sum(diag(cov(coda_clr(x4))))))
})
#>    total    trace 
#> 1.130239 1.130239 
```
