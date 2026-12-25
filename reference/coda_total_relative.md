# Separate total magnitude from relative composition

Separate total magnitude from relative composition.

## Usage

``` r
coda_total_relative(x, measured_total = NULL, total = 1)
```

## Arguments

- x:

  Numeric matrix/data frame of named parts (rows are observations), or
  fitted series/block object where required. Positive parts for ILR;
  complete Hellinger and mixture methods admit zeros.

- measured_total:

  Optional positive measured total for each observation.

- total:

  Positive closure total.

## Value

Composition, observed sum, total, log total, reconstructed amounts and
provenance.

## Details

Measured total is optional. Sum of supplied parts is not automatically a
physical absolute total. Absolute reconstructed quantities require a
total corresponding to the same measured whole.

## Examples

``` r
# coda_total_relative-01: Retain observed row totals and relative shares
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_total_relative(x)$absolute))
})
#>              A         B         C
#> [1,] 0.9149312 0.8609894 0.6190002
#> [2,] 0.9197468 0.7900471 1.2512262
#> [3,] 1.7059769 1.3608548 1.1844685
#> [4,] 1.7477249 1.1765461 1.7085801
#> [5,] 2.7939891 2.4300853 0.9587155
#> [6,] 1.1068041 1.0992262 3.1980992

# coda_total_relative-02: Use an independently measured physical total
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_total_relative(x,measured_total=rep(100,nrow(x)))$absolute))
})
#>             A        B        C
#> [1,] 38.20298 35.95064 25.84637
#> [2,] 31.06182 26.68159 42.25659
#> [3,] 40.12836 32.01032 27.86132
#> [4,] 37.72461 25.39572 36.87967
#> [5,] 45.18978 39.30403 15.50620
#> [6,] 20.48071 20.34049 59.17880

# coda_total_relative-03: Contrast equal shares at different absolute mass
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_total_relative(rbind(c(A=2,B=3,C=5),c(A=4,B=6,C=10))))
})
#> $composition
#>        A   B   C
#> [1,] 0.2 0.3 0.5
#> [2,] 0.2 0.3 0.5
#> 
#> $observed_sum
#> [1] 10 20
#> 
#> $measured_total
#> [1] 10 20
#> 
#> $log_total
#> [1] 2.302585 2.995732
#> 
#> $absolute
#>      A B  C
#> [1,] 2 3  5
#> [2,] 4 6 10
#> 
#> $source
#> [1] "sum of supplied parts; not necessarily physical absolute amount"
#> 
```
