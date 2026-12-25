# Conjugate Bayesian joint logistic-normal regression

Conjugate Bayesian joint logistic-normal regression with explicit
assumptions and reproducibility metadata.

## Usage

``` r
coda_bayes_regression(y, data = NULL, rhs = ~1, basis = NULL, total = 1,
  prior = list(), draws = 1000L, chains = 4L, seed = NULL)
```

## Arguments

- y:

  Positive compositional responses aligned with metadata; for relevance,
  paired draws matched to x.

- data:

  Complete aligned metadata data frame, or NULL when not needed.

- rhs:

  Explicit one-sided model formula referencing metadata columns.

- basis:

  Optional named orthonormal ILR basis.

- total:

  Positive closure total for predictions.

- prior:

  Named list of M0 (p by q), V0 (p by p SPD), S0 (q by q SPD), nu0
  (integer at least q+2), and for mixed models T0 and eta0 (same
  constraints as S0 and nu0).

- draws:

  Retained draws per chain for Bayesian fits; numeric draw matrix/array
  or supported result for uncertainty summaries.

- chains:

  Number of chains or independent direct-draw batches.

- seed:

  Optional local integer random seed; previous RNG state restored.

## Details

Gaussian multivariate regression in fixed ILR coordinates. Matrix-normal
inverse-Wishart conjugate prior, independent direct posterior draws (not
MCMC). Defaults M0=0, V0=10 I, S0=I, nu0=q+2. Priors are on the ILR
scale and must be justified; for custom priors rotation requires
consistent transformation. Full rank design required.

## Value

Bayesian fit with frozen design, exact posterior parameters and
posterior arrays.

## Examples

``` r
# \donttest{
# coda_bayes_regression-01: Estimate group effects jointly
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_posterior(coda_bayes_regression(x, d, ~trt, draws = 40, chains = 2,
    seed = 12))$summary)
})
#>                            mean         sd      median       lower     upper
#> B[(Intercept),ilr1]  0.11527485 0.14773610  0.12964455 -0.15408957 0.3616317
#> B[trtb,ilr1]        -0.08261490 0.18955810 -0.09508720 -0.40404691 0.3163641
#> B[trtc,ilr1]         0.39268439 0.20487921  0.39098265 -0.07198107 0.7697470
#> B[(Intercept),ilr2] -0.02205136 0.13750690 -0.03444524 -0.25026632 0.2087696
#> B[trtb,ilr2]         0.02124859 0.19423669  0.03990447 -0.34894153 0.3662062
#> B[trtc,ilr2]         0.02816863 0.19525934  0.04593634 -0.37757512 0.3195673
#> Sigma[1,1]           0.40367185 0.07310510  0.40100575  0.29347847 0.5648614
#> Sigma[2,1]           0.06399831 0.05457449  0.05684046 -0.02136275 0.1701841
#> Sigma[2,2]           0.42377633 0.07895197  0.41562203  0.29254876 0.6032064
# }
# \donttest{
# coda_bayes_regression-02: Model a continuous dose
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_posterior(coda_bayes_regression(x, d, ~dose, draws = 40, chains = 2,
    seed = 12))$summary)
})
#>                            mean         sd      median        lower     upper
#> B[(Intercept),ilr1]  0.32793773 0.15093817  0.32337139  0.056698853 0.6135201
#> B[dose,ilr1]        -0.22113616 0.26754005 -0.22224738 -0.847560148 0.2627000
#> B[(Intercept),ilr2]  0.05079535 0.13314619  0.04591794 -0.206333749 0.3087245
#> B[dose,ilr2]        -0.12608925 0.24524920 -0.12118397 -0.583551018 0.2855311
#> Sigma[1,1]           0.42918779 0.08226062  0.42202003  0.312995150 0.5857880
#> Sigma[2,1]           0.06799746 0.04731053  0.06230884 -0.006809049 0.1575933
#> Sigma[2,2]           0.40097651 0.06907530  0.38704441  0.280880526 0.5394245
# }
# \donttest{
# coda_bayes_regression-03: Compare adjusted centers conditional on blocks
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  f <- coda_bayes_regression(x, d, ~ block + trt, draws = 40, chains = 2, seed = 12)
  print(dim(coda_posterior_predict(f, d[1:3, ])))
})
#> [1] 80  3  3
# }
```
