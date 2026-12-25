# Apply fitted ChiPower transformation

Apply fitted ChiPower transformation.

## Usage

``` r
coda_chipower_apply(object, newdata)
```

## Arguments

- object:

  Fitted ChiPower transformation.

- newdata:

  Nonnegative compositions with identical part order.

## Value

Coordinate matrix.

## Details

Uses training masses and translation; never recalculates from new
observations.

## Examples

``` r
# coda_chipower_apply-01: Transform a held-out sample with training masses
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  f<-coda_chipower(x[1:40,],.5); print(head(coda_chipower_apply(f,x[41:60,])))
})
#>                A          B           C
#> [1,]  0.06198376  0.5177324 -0.57630619
#> [2,]  0.45593149 -0.4124928 -0.06110414
#> [3,] -0.76460834 -0.5377667  1.32978837
#> [4,]  0.57452069 -0.1553347 -0.43958443
#> [5,]  0.19336462 -0.8799776  0.67568335
#> [6,] -0.08402403 -0.5444401  0.63022663

# coda_chipower_apply-02: Apply a zero-compatible transformation to boundary samples
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  f<-coda_chipower(x,.5); print(head(coda_chipower_apply(f,xz)))
})
#>                A           B          C
#> [1,]  1.24577904 -2.08322545  0.7077182
#> [2,] -0.05490584 -0.20737657  0.2624002
#> [3,]  0.19607918 -0.03233878 -0.1662205
#> [4,]  0.98115561 -2.08322545  0.9827986
#> [5,]  0.37089927  0.23516573 -0.6042663
#> [6,] -0.35936786 -0.39536332  0.7590186

# coda_chipower_apply-03: Check the frozen mapping reproduces training coordinates
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  f<-coda_chipower(x,1); print(max(abs(coda_chipower_apply(f,x)-f$coordinates)))
})
#> [1] 0
```
