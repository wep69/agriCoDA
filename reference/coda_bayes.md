# Conjugate Bayesian compositional center model

Conjugate Bayesian compositional center model with explicit assumptions
and reproducibility metadata.

## Usage

``` r
coda_bayes(y, basis = NULL, total = 1, prior = list(), draws = 1000L,
  chains = 4L, seed = NULL)
```

## Arguments

- y:

  Positive compositional responses aligned with metadata; for relevance,
  paired draws matched to x.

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

Intercept-only joint Gaussian ILR model using direct posterior draws.
Inverse ILR of mean coordinates is a compositional center, not the
arithmetic expectation.

## Value

Bayesian fit with frozen design, prior, transform and posterior arrays.

## Examples

``` r
# \donttest{
# coda_bayes-01: Estimate a population center with conjugate draws
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_posterior(coda_bayes(x, draws = 40, chains = 2, seed = 12))$summary)
})
#>                            mean         sd      median       lower     upper
#> B[(Intercept),ilr1]  0.21568900 0.08876248  0.21184938  0.05267046 0.3994212
#> B[(Intercept),ilr2] -0.02026228 0.08033794 -0.01211542 -0.14980138 0.1386776
#> Sigma[1,1]           0.44062387 0.08064654  0.42628653  0.32774507 0.5918104
#> Sigma[2,1]           0.07008575 0.05370951  0.06399366 -0.02792821 0.1809286
#> Sigma[2,2]           0.41937131 0.07815087  0.41267408  0.30343492 0.6154954
# }
# \donttest{
# coda_bayes-02: Use an explicitly tighter prior on intercept
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_posterior(coda_bayes(x, prior = list(V0 = matrix(.5, 1, 1)), draws = 40, chains = 2,
    seed = 12))$summary)
})
#>                            mean         sd      median       lower     upper
#> B[(Intercept),ilr1]  0.20890634 0.08754713  0.20511874  0.04812163 0.3901230
#> B[(Intercept),ilr2] -0.01987271 0.07909475 -0.01183573 -0.14744166 0.1366167
#> Sigma[1,1]           0.44218730 0.08093089  0.42779215  0.32891674 0.5939069
#> Sigma[2,1]           0.07005847 0.05379494  0.06394725 -0.02814725 0.1810296
#> Sigma[2,2]           0.41937204 0.07815101  0.41267480  0.30343545 0.6154965
# }
# \donttest{
# coda_bayes-03: Fit a two-part population model
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_posterior(coda_bayes(two, draws = 40, chains = 2, seed = 12))$summary)
})
#>                            mean       sd     median     lower    upper
#> B[(Intercept),ilr1] -0.04777834 0.730983 -0.1209736 -1.551748 1.184272
#> Sigma[1,1]           2.96380576 1.342057  2.8673509  1.146489 6.400575
# }
```
