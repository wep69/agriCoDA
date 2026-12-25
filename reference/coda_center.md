# Aitchison center

Aitchison center.

## Usage

``` r
coda_center(x, total = 1)
```

## Arguments

- x:

  Strictly positive numeric input or compositional object.

- total:

  Positive closure constant.

## Value

Named numeric vector.

## Details

Closed componentwise geometric means, not arithmetic mean proportions.

## Examples

``` r
# coda_center-01: Summarize a set of soil profiles
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_center(x, total=100))
})
#>        A        B        C 
#> 38.70818 28.10845 33.18337 

# coda_center-02: Compare treatment-specific relative centers
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(lapply(split(seq_len(nrow(x)), d$trt), function(i) coda_center(x[i, ])))
})
#> $a
#>         A         B         C 
#> 0.3568439 0.2965758 0.3465803 
#> 
#> $b
#>         A         B         C 
#> 0.3452961 0.3224432 0.3322607 
#> 
#> $c
#>         A         B         C 
#> 0.4613596 0.2276267 0.3110138 
#> 

# coda_center-03: Contrast center with arithmetic proportions
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(rbind(geometric=coda_center(x4), arithmetic=colMeans(coda_close(x4))))
})
#>                    A         B         C         D
#> geometric  0.3047739 0.2213156 0.2612735 0.2126370
#> arithmetic 0.3073603 0.2184724 0.2651536 0.2090136
```
