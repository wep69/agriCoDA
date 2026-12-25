# Aitchison distance

Aitchison distance.

## Usage

``` r
coda_dist(x)
```

## Arguments

- x:

  Strictly positive numeric input or compositional object.

## Value

An object of class dist.

## Details

Euclidean distances in CLR coordinates equal Aitchison distances.

## Examples

``` r
# coda_dist-01: Compare soil profiles in Aitchison geometry
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_dist(x[1:4, ]))
})
#>           1         2         3
#> 2 0.6110065                    
#> 3 0.1466542 0.5216101          
#> 4 0.4973197 0.2422853 0.3687526

# coda_dist-02: Compare paired allocation profiles with two parts
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_dist(two))
})
#>           1         2         3         4         5
#> 2 0.4227346                                        
#> 3 0.6190499 0.1963153                              
#> 4 4.2366052 3.8138706 3.6175553                    
#> 5 3.8138706 3.3911360 3.1948207 0.4227346          
#> 6 3.6175553 3.1948207 2.9985054 0.6190499 0.1963153

# coda_dist-03: Check independence of row totals
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  stopifnot(isTRUE(all.equal(as.numeric(coda_dist(x)), as.numeric(coda_dist(x*2)))))
})
```
