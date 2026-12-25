# Joint compositional contrasts

Joint compositional contrasts.

## Usage

``` r
coda_contrasts(object, contrasts = NULL, adjust = "holm", level = 0.95)
```

## Arguments

- object:

  Fitted object of the class required by this function.

- contrasts:

  Numeric contrast matrix with named columns matching groups and
  zero-sum rows, or NULL for all pairs.

- adjust:

  Method passed to p.adjust for global contrast tests.

- level:

  Pointwise confidence level between zero and one.

## Value

List with global F tests, adjusted p-values, Aitchison distances, CLR
differences, perturbation compositions and pointwise ILR intervals.

## Details

Uses rank-one multivariate general linear hypotheses (Hotelling-type F).
Independent Gaussian errors and full covariance assumed. Pairwise
contrasts default; custom named zero-sum rows accepted. Multiplicity
adjustment applies to global p-values, not intervals.

## Examples

``` r
# coda_contrasts-01: Compare all treatment pairs with Holm adjustment
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  m <- coda_emmeans(coda_logistic_regression(x, d, ~trt), d, d$trt)
  print(coda_contrasts(m)$table)
})
#>         distance        T2         F df1 df2          p p_adjusted
#> a - b 0.09915299 0.2808602 0.1379664   2  56 0.87142312  0.8714231
#> a - c 0.37846680 3.3673715 1.6541474   2  56 0.20046220  0.4009244
#> b - c 0.45213393 5.0599723 2.4856004   2  56 0.09242124  0.2772637

# coda_contrasts-02: Test a planned treatment versus average of others
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  m <- coda_emmeans(coda_logistic_regression(x, d, ~ block + trt), d, d$trt)
  L <- matrix(c(1, -.5, -.5), 1, dimnames = list("planned", rownames(m$L)))
  print(coda_contrasts(m, L)$table)
})
#>          distance        T2         F df1 df2         p p_adjusted
#> planned 0.1594614 0.6757484 0.3289828   2  37 0.7217389  0.7217389

# coda_contrasts-03: Compare raw and multiplicity-adjusted contrasts
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  m <- coda_emmeans(coda_logistic_regression(x, d, ~trt), d, d$trt)
  print(coda_contrasts(m, adjust = "BH")$table)
})
#>         distance        T2         F df1 df2          p p_adjusted
#> a - b 0.09915299 0.2808602 0.1379664   2  56 0.87142312  0.8714231
#> a - c 0.37846680 3.3673715 1.6541474   2  56 0.20046220  0.3006933
#> b - c 0.45213393 5.0599723 2.4856004   2  56 0.09242124  0.2772637
```
