# Monte Carlo propagation of input uncertainty

Monte Carlo propagation of input uncertainty with explicit assumptions
and reproducibility metadata.

## Usage

``` r
coda_uncertainty_propagate(generator, statistic, B = 1000L, seed = NULL, level = 0.95)
```

## Arguments

- generator:

  Function with no arguments generating one joint uncertainty
  realization.

- statistic:

  Function(x, data, index) returning a finite fixed-length named numeric
  vector for bootstrap; for propagation, function(draw). index contains
  source row and resampled group IDs.

- B:

  Number of bootstrap or Monte Carlo repetitions, at least two.

- seed:

  Optional local integer random seed; previous RNG state restored.

- level:

  Marginal confidence or credible level strictly between zero and one.

## Details

The generator must encode all scientifically required dependence and
measurement uncertainty. Callback output is a fixed named numeric
vector. Errors are not silently discarded.

## Value

List containing estimates, draws or scenario results and audit metadata.

## Examples

``` r
# \donttest{
# coda_uncertainty_propagate-01: Propagate uncertain positive measurements to a ratio
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_uncertainty_propagate(function() exp(rnorm(3)),
    function(a) c(ratio = log(a[1] / a[2])), B = 50, seed = 12)$summary)
})
#>             mean       sd     median     lower    upper
#> ratio -0.1494246 1.477394 -0.2967005 -2.878553 2.311882
# }
# \donttest{
# coda_uncertainty_propagate-02: Propagate a shared measurement factor to a composition
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  g <- function() {
    s <- exp(rnorm(1))
    setNames(s * c(2, 3, 5), c("A", "B", "C"))
  }
  print(coda_uncertainty_propagate(g, function(a) c(A = coda_close(a)[1, 1]), B = 50,
    seed = 12)$summary)
})
#>     mean           sd median lower upper
#> A.A  0.2 1.315069e-17    0.2   0.2   0.2
# }
# \donttest{
# coda_uncertainty_propagate-03: Propagate uncertainty in a rounded-zero replacement amount
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  g <- function() runif(1, .001, .01)
  print(coda_uncertainty_propagate(g,
    function(a) c(dispersion = coda_total_variation(coda_zero_replace(xz, a,
    "rounded"))), B = 50, seed = 12)$summary)
})
#>                mean        sd   median    lower    upper
#> dispersion 1.495086 0.1881292 1.459171 1.276471 1.903033
# }
```
