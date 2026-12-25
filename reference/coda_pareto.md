# Finite-candidate Pareto nondominance

Finite-candidate Pareto nondominance.

## Usage

``` r
coda_pareto(objectives, directions)
```

## Arguments

- objectives:

  Finite numeric matrix of objective values; rows are candidates.

- directions:

  Character vector of max/min directions, one per objective.

## Value

Indices, logical flags and nondominated objective matrix.

## Details

Retains candidates not weakly dominated with at least one strict
improvement; ties retained. Quadratic search, maximum 10000 candidates.

## Examples

``` r
# coda_pareto-01: Maximize yield while minimizing cost
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_pareto(cbind(yield=mix_y,cost=drop(mix%*%c(6,3,1))),c("max","min")))
})
#> $index
#> [1]  1 12 14
#> 
#> $nondominated
#>  [1]  TRUE FALSE FALSE FALSE FALSE FALSE FALSE FALSE FALSE FALSE FALSE  TRUE
#> [13] FALSE  TRUE FALSE
#> 
#> $objectives
#>      yield cost
#> [1,]  4.00 1.00
#> [2,]  4.50 4.50
#> [3,]  4.25 3.75
#> 
#> $note
#> [1] "Finite candidate nondominance; ties retained; no inferential guarantee."
#> 

# coda_pareto-02: Maximize two competing synthetic goals
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_pareto(cbind(mix[,1],mix[,2]),c("max","max")))
})
#> $index
#> [1]  5  9 12 14 15
#> 
#> $nondominated
#>  [1] FALSE FALSE FALSE FALSE  TRUE FALSE FALSE FALSE  TRUE FALSE FALSE  TRUE
#> [13] FALSE  TRUE  TRUE
#> 
#> $objectives
#>      [,1] [,2]
#> [1,] 1.00 0.00
#> [2,] 0.75 0.25
#> [3,] 0.50 0.50
#> [4,] 0.25 0.75
#> [5,] 0.00 1.00
#> 
#> $note
#> [1] "Finite candidate nondominance; ties retained; no inferential guarantee."
#> 

# coda_pareto-03: Retain ties when minimizing two objectives
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_pareto(rbind(c(1,2),c(1,2),c(2,3),c(2,1)),c("min","min")))
})
#> $index
#> [1] 1 2 4
#> 
#> $nondominated
#> [1]  TRUE  TRUE FALSE  TRUE
#> 
#> $objectives
#>      [,1] [,2]
#> [1,]    1    2
#> [2,]    1    2
#> [3,]    2    1
#> 
#> $note
#> [1] "Finite candidate nondominance; ties retained; no inferential guarantee."
#> 
```
