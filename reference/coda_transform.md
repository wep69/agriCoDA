# Create a reusable transformation specification

Create a reusable transformation specification.

## Usage

``` r
coda_transform(x, method = c("ilr", "clr", "alr", "plr", "alpha", "chipower",
    "weighted_ilr", "weighted_clr"),
  basis = NULL, denominator = NULL, power = NULL, weights = NULL)
```

## Arguments

- x:

  Numeric input or compositional object; zeros only for positive power
  alternatives.

- method:

  Transformation name.

- basis:

  Optional ILR or alpha basis.

- denominator:

  Required ALR reference part; NULL otherwise.

- power:

  Alpha or ChiPower parameter; NULL for other methods.

- weights:

  Positive named weights for weighted methods; NULL otherwise.

## Value

S3 agri_coda_transform list containing coordinates, part order, basis or
reference and closure constant.

## Details

Retain the specification and apply it unchanged to new data. Power,
masses, translation, weights and bases are frozen where applicable.

## Examples

``` r
# coda_transform-01: Freeze an ILR representation
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_transform(x,"ilr")$coordinates))
})
#>             ilr1       ilr2
#> [1,] 0.042968537  0.2942327
#> [2,] 0.107484356 -0.3133582
#> [3,] 0.159823734  0.2056194
#> [4,] 0.279824651 -0.1430614
#> [5,] 0.098672513  0.8163817
#> [6,] 0.004857944 -0.8691729

# coda_transform-02: Freeze an ALR denominator
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_transform(x,"alr",denominator="C")$coordinates))
})
#>                A          B
#> [1,]  0.39074327  0.3299766
#> [2,] -0.30778089 -0.4597867
#> [3,]  0.36484373  0.1388188
#> [4,]  0.02265225 -0.3730796
#> [5,]  1.06963128  0.9300873
#> [6,] -1.06108000 -1.0679502

# coda_transform-03: Fit a zero-compatible positive alpha transformation
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_transform(xz,"alpha",power=.5)$coordinates))
})
#>             ilr1       ilr2
#> [1,] 2.327886622 -0.8669616
#> [2,] 0.100383537 -0.3214427
#> [3,] 0.166289723  0.2036219
#> [4,] 2.133333385 -1.2039377
#> [5,] 0.113535802  0.7402322
#> [6,] 0.003935923 -0.9298050
```
