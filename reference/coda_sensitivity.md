# Auditable compositional sensitivity analysis

Auditable compositional sensitivity analysis with explicit assumptions
and reproducibility metadata.

## Usage

``` r
coda_sensitivity(x, scenarios, analysis, data = NULL, baseline = NULL, seed = NULL)
```

## Arguments

- x:

  Composition matrix or supported data object; in relevance, paired
  positive draw matrix or three-dimensional array. For sensitivity, raw
  matrix may contain missing values requiring explicit handling.

- scenarios:

  At least two named scientifically admissible scenario specifications.

- analysis:

  Function(x, data, spec) returning a common finite named numeric
  vector.

- data:

  Complete aligned metadata data frame, or NULL when not needed.

- baseline:

  Name of reference scenario; defaults to first.

- seed:

  Optional local integer random seed; previous RNG state restored.

## Details

Runs explicitly named scenarios and retains failures and warnings.
Callback returns a common named finite numeric vector with comparable
estimands and units; baseline failure stops. Not p-value pooling or
automatic model selection.

## Value

List containing estimates, draws or scenario results and audit metadata.

## Examples

``` r
# \donttest{
# coda_sensitivity-01: Assess rounded-zero replacement effects on dispersion
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  s <- function(x, data, spec) c(total = coda_total_variation(coda_zero_replace(x, spec,
    "rounded")))
  print(coda_sensitivity(xz, list(low = .001, high = .01), s)$change)
})
#>           total
#> low   0.0000000
#> high -0.7168866
# }
# \donttest{
# coda_sensitivity-02: Compare equivalent bases using a common estimand
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  s <- function(x, data, spec) c(total = sum(diag(cov(coda_ilr(x, spec)))))
  print(coda_sensitivity(x, list(default = coda_basis(colnames(x)), balance = coda_sbp(sbp)),
    s)$change)
})
#>                total
#> default 0.000000e+00
#> balance 1.110223e-16
# }
# \donttest{
# coda_sensitivity-03: Evaluate reference-dependent ALR coordinate magnitude
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  s <- function(x, data, spec) c(stress = coda_isometry(coda_ilr(x), coda_alr(x, spec))$stress)
  print(coda_sensitivity(x, list(A = "A", C = "C"), s)$estimates)
})
#>      stress
#> A 0.1637637
#> C 0.1898966
# }
```
