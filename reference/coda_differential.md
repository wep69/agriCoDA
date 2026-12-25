# Two-group relative differential logratio tests

Two-group relative differential logratio tests.

## Usage

``` r
coda_differential(x,
  group,
  reference,
  parts=NULL,
  delta=NULL,
  mechanism=NULL,
  adjust="BH",
  level=0.95)
```

## Arguments

- x:

  Numeric matrix or data frame, rows as samples and named columns as
  parts. Supply raw finite nonnegative observations to learning
  workflows; direct logratio methods require positive data.

- group:

  Row-aligned independent group identifiers; NULL means individual rows
  for resampling. For differential analysis, two group labels.

- reference:

  Prespecified character vector of reference parts, disjoint from
  targets.

- parts:

  Optional prespecified target parts, excluding reference parts.

- delta:

  Optional fixed positive replacement fraction on unit closure. Required
  with explicit mechanism if using logratios on zeros.

- mechanism:

  Explicit zero mechanism: rounded or sampling. Structural zeros are not
  supported by replacement.

- adjust:

  Multiplicity adjustment accepted by stats::p.adjust.

- level:

  Marginal confidence level strictly between zero and one.

## Value

Table with logratio differences, ratios of geometric ratios, marginal
intervals, p-values, adjusted p-values and status.

## Details

Welch tests comparing the second factor level to the first. Prespecify
stable reference and targets independently of outcomes. Independent rows
only; no absolute abundance claim. Not ANCOM-BC or ALDEx2.

## Examples

``` r
# \donttest{
# coda_differential-01: Compare independent groups relative to C
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_differential(x,g2,reference="C")$table)
})
#>   part logratio_difference ratio_of_geometric_ratios      lower       upper
#> 1    A           0.1032869                 1.1088095 -0.4035662  0.61013994
#> 2    B          -0.4826658                 0.6171361 -0.9042181 -0.06111346
#>            p status p_adjusted
#> 1 0.68478088     ok 0.68478088
#> 2 0.02556205     ok 0.05112409
# }

# \donttest{
# coda_differential-02: Use a multi-part reference with four-component input
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_differential(x4,g2,reference=c("C","D"),adjust="holm")$table)
})
#>   part logratio_difference ratio_of_geometric_ratios      lower      upper
#> 1    A          0.05601731                  1.057616 -0.3847321  0.4967668
#> 2    B         -0.52993534                  0.588643 -0.8300414 -0.2298293
#>              p status  p_adjusted
#> 1 0.7999775603     ok 0.799977560
#> 2 0.0008099838     ok 0.001619968
# }

# \donttest{
# coda_differential-03: Use explicitly rounded-zero input
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_differential(xz,g2,reference="C",delta=.005,mechanism="rounded")$table)
})
#>   part logratio_difference ratio_of_geometric_ratios      lower     upper
#> 1    A          0.10328688                 1.1088095 -0.4035662 0.6101399
#> 2    B         -0.06548412                 0.9366139 -0.7295284 0.5985602
#>           p status p_adjusted
#> 1 0.6847809     ok  0.8433737
#> 2 0.8433737     ok  0.8433737
# }
```
