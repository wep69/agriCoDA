# Audit compositional input

Audit compositional input.

## Usage

``` r
coda_audit(x)
```

## Arguments

- x:

  Numeric matrix, vector, numeric data frame or compositional object.

## Value

A list with counts of missing, infinite, negative and zero values,
original totals and logratio readiness.

## Details

Inspects observed data, not closed values, for a compositional object.
Does not infer the mechanism of zeros or verify scientific suitability.

## Examples

``` r
# coda_audit-01: Audit positive input before logratios
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_audit(x))
})
#> $n
#> [1] 60
#> 
#> $D
#> [1] 3
#> 
#> $parts
#> [1] "A" "B" "C"
#> 
#> $missing
#> A B C 
#> 0 0 0 
#> 
#> $nonfinite
#> A B C 
#> 0 0 0 
#> 
#> $negatives
#> A B C 
#> 0 0 0 
#> 
#> $zeros
#> A B C 
#> 0 0 0 
#> 
#> $zero_rows
#> integer(0)
#> 
#> $totals
#>  [1] 2.394921 2.961020 4.251300 4.632851 6.182790 5.404129 2.956959 5.274944
#>  [9] 4.058902 2.541052 5.199280 5.048343 1.994167 3.099465 4.493233 3.341383
#> [17] 5.582331 5.959565 3.341592 5.150687 3.308091 4.243529 5.685411 2.340747
#> [25] 3.212667 3.900924 2.973075 3.217811 3.295806 3.865194 4.258639 3.839248
#> [33] 5.667443 8.959253 4.528224 2.808389 2.447483 3.281962 2.369280 1.968114
#> [41] 5.651839 3.383050 4.777407 2.709749 3.964236 3.859110 4.832208 3.192632
#> [49] 3.297964 3.326749 4.021630 3.201046 4.724501 5.980170 3.408303 4.772087
#> [57] 3.361135 4.481579 3.848842 3.987404
#> 
#> $logratio_ready
#> [1] TRUE
#> 
#> $current_logratio_ready
#> [1] TRUE
#> 
#> $preprocessing
#> [1] "none"
#> 
#> $zero_mechanism
#> [1] "not inferred"
#> 

# coda_audit-02: Detect missing measurements
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_audit(xm))
})
#> $n
#> [1] 60
#> 
#> $D
#> [1] 3
#> 
#> $parts
#> [1] "A" "B" "C"
#> 
#> $missing
#> A B C 
#> 0 3 0 
#> 
#> $nonfinite
#> A B C 
#> 0 0 0 
#> 
#> $negatives
#> A B C 
#> 0 0 0 
#> 
#> $zeros
#> A B C 
#> 0 0 0 
#> 
#> $zero_rows
#> integer(0)
#> 
#> $totals
#>  [1]       NA 2.961020 4.251300       NA 6.182790 5.404129       NA 5.274944
#>  [9] 4.058902 2.541052 5.199280 5.048343 1.994167 3.099465 4.493233 3.341383
#> [17] 5.582331 5.959565 3.341592 5.150687 3.308091 4.243529 5.685411 2.340747
#> [25] 3.212667 3.900924 2.973075 3.217811 3.295806 3.865194 4.258639 3.839248
#> [33] 5.667443 8.959253 4.528224 2.808389 2.447483 3.281962 2.369280 1.968114
#> [41] 5.651839 3.383050 4.777407 2.709749 3.964236 3.859110 4.832208 3.192632
#> [49] 3.297964 3.326749 4.021630 3.201046 4.724501 5.980170 3.408303 4.772087
#> [57] 3.361135 4.481579 3.848842 3.987404
#> 
#> $logratio_ready
#> [1] FALSE
#> 
#> $current_logratio_ready
#> [1] FALSE
#> 
#> $preprocessing
#> [1] "none"
#> 
#> $zero_mechanism
#> [1] "not inferred"
#> 

# coda_audit-03: Compare original and current readiness after explicit replacement
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_audit(coda_zero_replace(xz, .005, "rounded")))
})
#> $n
#> [1] 60
#> 
#> $D
#> [1] 3
#> 
#> $parts
#> [1] "A" "B" "C"
#> 
#> $missing
#> A B C 
#> 0 0 0 
#> 
#> $nonfinite
#> A B C 
#> 0 0 0 
#> 
#> $negatives
#> A B C 
#> 0 0 0 
#> 
#> $zeros
#> A B C 
#> 0 3 0 
#> 
#> $zero_rows
#> integer(0)
#> 
#> $totals
#>  [1] 1.533931 2.961020 4.251300 3.456305 6.182790 5.404129 2.503807 5.274944
#>  [9] 4.058902 2.541052 5.199280 5.048343 1.994167 3.099465 4.493233 3.341383
#> [17] 5.582331 5.959565 3.341592 5.150687 3.308091 4.243529 5.685411 2.340747
#> [25] 3.212667 3.900924 2.973075 3.217811 3.295806 3.865194 4.258639 3.839248
#> [33] 5.667443 8.959253 4.528224 2.808389 2.447483 3.281962 2.369280 1.968114
#> [41] 5.651839 3.383050 4.777407 2.709749 3.964236 3.859110 4.832208 3.192632
#> [49] 3.297964 3.326749 4.021630 3.201046 4.724501 5.980170 3.408303 4.772087
#> [57] 3.361135 4.481579 3.848842 3.987404
#> 
#> $logratio_ready
#> [1] FALSE
#> 
#> $current_logratio_ready
#> [1] TRUE
#> 
#> $preprocessing
#> [1] "multiplicative"
#> 
#> $zero_mechanism
#> [1] "not inferred"
#> 
```
