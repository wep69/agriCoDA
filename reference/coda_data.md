# Construct a compositional data object

Construct a compositional data object.

## Usage

``` r
coda_data(data, parts = NULL, units = NULL, total = 1)
```

## Arguments

- data:

  Numeric matrix, named numeric vector or data frame.

- parts:

  Character vector of selected part columns; other columns are retained
  as metadata.

- units:

  Optional common physical unit; no conversion is performed.

- total:

  Positive closure constant.

## Value

An S3 agri_coda_data list containing original measurements, original
totals, closed composition, part names, metadata and audit information.

## Details

Preserves the measured scale before closure. Nonnegative finite values
and at least two parts are required. Missing values and all-zero rows
are rejected. Zeros are retained, not imputed. Units and scientific
relevance of ratios must be established by the user.

## Examples

``` r
# coda_data-01: Preserve soil sample identifiers and original masses
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_data(data.frame(id=1:nrow(x), x), colnames(x), units="g", total=100))
})
#> agriCoDA composition: 60 rows x 3 parts
#> Closure: 100 | Zeros: 0 
#>             A        B        C
#> [1,] 38.20298 35.95064 25.84637
#> [2,] 31.06182 26.68159 42.25659
#> [3,] 40.12836 32.01032 27.86132
#> [4,] 37.72461 25.39572 36.87967
#> [5,] 45.18978 39.30403 15.50620
#> [6,] 20.48071 20.34049 59.17880

# coda_data-02: Represent a two-part allocation
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_data(two, units="g"))
})
#> agriCoDA composition: 6 rows x 2 parts
#> Closure: 1 | Zeros: 0 
#>               A          B
#> [1,] 0.04761905 0.95238095
#> [2,] 0.08333333 0.91666667
#> [3,] 0.10714286 0.89285714
#> [4,] 0.95238095 0.04761905
#> [5,] 0.91666667 0.08333333
#> [6,] 0.89285714 0.10714286

# coda_data-03: Retain observed rounded zeros without replacing them
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_data(xz)$raw[1:3, ])
})
#>              A         B         C
#> [1,] 0.9149312 0.0000000 0.6190002
#> [2,] 0.9197468 0.7900471 1.2512262
#> [3,] 1.7059769 1.3608548 1.1844685
```
