# Training-only part screening

Training-only part screening.

## Usage

``` r
coda_select_parts(x,
  min_prevalence=0,
  min_mean=0,
  max_parts=NULL,
  delta=NULL,
  mechanism=NULL)
```

## Arguments

- x:

  Numeric matrix or data frame, rows as samples and named columns as
  parts. Supply raw finite nonnegative observations to learning
  workflows; direct logratio methods require positive data.

- min_prevalence:

  Minimum fraction of rows in which a part is positive (0 to 1).
  All-zero parts are excluded.

- min_mean:

  Minimum arithmetic mean relative abundance in the original closed
  composition (0 to 1).

- max_parts:

  Optional maximum retained parts, ranked by CLR variance within the
  prevalence-filtered training data.

- delta:

  Optional fixed positive replacement fraction on unit closure. Required
  with explicit mechanism if using logratios on zeros.

- mechanism:

  Explicit zero mechanism: rounded or sampling. Structural zeros are not
  supported by replacement.

## Value

A list with retained names, selection table and criteria.

## Details

Prevalence and mean relative abundance are measured before
subcomposition. Optional ranking uses CLR variance after explicit zero
treatment. No supervised inference.

## Examples

``` r
# \donttest{
# coda_select_parts-01: Screen low-prevalence components
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_select_parts(xz,min_prevalence=.98)$table)
})
#>   part prevalence mean_relative clr_variance selected
#> 1    A       1.00     0.3904636           NA     TRUE
#> 2    B       0.95     0.2694507           NA    FALSE
#> 3    C       1.00     0.3400858           NA     TRUE
# }

# \donttest{
# coda_select_parts-02: Rank four-part profiles and retain three
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_select_parts(x4,max_parts=3)$table)
})
#>   part prevalence mean_relative clr_variance selected
#> 1    A          1     0.3073603    0.3793461     TRUE
#> 2    B          1     0.2184724    0.2233791     TRUE
#> 3    C          1     0.2651536    0.3105737     TRUE
#> 4    D          1     0.2090136    0.2169399    FALSE
# }

# \donttest{
# coda_select_parts-03: Apply relative abundance screening
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_select_parts(x4,min_mean=.1)$table)
})
#>   part prevalence mean_relative clr_variance selected
#> 1    A          1     0.3073603           NA     TRUE
#> 2    B          1     0.2184724           NA     TRUE
#> 3    C          1     0.2651536           NA     TRUE
#> 4    D          1     0.2090136           NA     TRUE
# }
```
