# Apply a transformation to new data

Apply a transformation to new data.

## Usage

``` r
coda_transform_apply(object, newdata)
```

## Arguments

- object:

  Fitted agri_coda_transform object.

- newdata:

  Numeric input with identical part names and order; zeros allowed only
  for supported positive powers.

## Value

Numeric coordinate matrix.

## Details

Reuses all fitted parameters, including ChiPower masses and translation,
and weighted bases; does not refit anything.

## Examples

``` r
# coda_transform_apply-01: Apply frozen ILR to held-out profiles
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  t <- coda_transform(x[1:40, ])
  print(head(coda_transform_apply(t, x[41:60, ])))
})
#>            ilr1        ilr2
#> [1,] -0.2769629  0.75836288
#> [2,]  0.6175551  0.03628687
#> [3,] -0.2720587 -1.48449198
#> [4,]  0.4775290  0.54626015
#> [5,]  0.9348151 -0.85709508
#> [6,]  0.3775239 -0.73432045

# coda_transform_apply-02: Keep a training ALR reference fixed
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  t <- coda_transform(x[1:40, ], "alr", denominator = "B")
  print(head(coda_transform_apply(t, x[41:60, ])))
})
#>               A          C
#> [1,] -0.3916847 -1.1246434
#> [2,]  0.8733548  0.3922352
#> [3,] -0.3847492  1.6257494
#> [4,]  0.6753280 -0.3313653
#> [5,]  1.3220283  1.7107369
#> [6,]  0.5338994  1.1663049

# coda_transform_apply-03: Reuse training ChiPower masses on new observations
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  t <- coda_transform(x[1:40, ], "chipower", power = .5)
  print(head(coda_transform_apply(t, x[41:60, ])))
})
#>                A          B           C
#> [1,]  0.06198376  0.5177324 -0.57630619
#> [2,]  0.45593149 -0.4124928 -0.06110414
#> [3,] -0.76460834 -0.5377667  1.32978837
#> [4,]  0.57452069 -0.1553347 -0.43958443
#> [5,]  0.19336462 -0.8799776  0.67568335
#> [6,] -0.08402403 -0.5444401  0.63022663
```
