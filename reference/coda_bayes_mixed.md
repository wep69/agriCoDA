# Bayesian multivariate random-intercept model

Bayesian multivariate random-intercept model with explicit assumptions
and reproducibility metadata.

## Usage

``` r
coda_bayes_mixed(y, data, group, rhs = ~1, basis = NULL, total = 1,
  prior = list(), draws = 1000L, chains = 4L, warmup = 1000L, seed = NULL)
```

## Arguments

- y:

  Positive compositional responses aligned with metadata; for relevance,
  paired draws matched to x.

- data:

  Complete aligned metadata data frame, or NULL when not needed.

- group:

  Name of one grouping column, or NULL for independent model.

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

- warmup:

  Discarded Gibbs iterations per chain.

- seed:

  Optional local integer random seed; previous RNG state restored.

## Details

One grouping level, joint Gaussian ILR random intercepts and residual
covariance. Gibbs sampling with proper conjugate priors and separate
inverse-Wishart scale T0 and df eta0 for group covariance. No crossed or
nested effects, slopes, AR1, non-Gaussian likelihoods, or prediction
conditional on existing group effects. At least three groups, each with
two or more rows, are required. This minimum is not a sample-size
recommendation.

## Value

Bayesian fit with posterior fixed coefficients, residual and group
covariance arrays.

## Examples

``` r
# \donttest{
# coda_bayes_mixed-01: Estimate multivariate block intercepts
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_posterior(coda_bayes_mixed(xb, d, "block", ~trt, draws = 40, chains = 2, warmup = 50,
    seed = 12))$summary)
})
#>                            mean         sd       median       lower     upper
#> B[(Intercept),ilr1]  0.12689022 0.21553095  0.122801271 -0.25626738 0.5137779
#> B[trtb,ilr1]        -0.09242125 0.17408717 -0.098409605 -0.43477391 0.1887273
#> B[trtc,ilr1]         0.39375584 0.20603439  0.408090675 -0.02235049 0.7626583
#> B[(Intercept),ilr2] -0.07599444 0.17981142 -0.082815353 -0.41450621 0.3031848
#> B[trtb,ilr2]         0.04748905 0.21465590  0.050928462 -0.37493376 0.4441535
#> B[trtc,ilr2]         0.07330293 0.21437908  0.075401871 -0.25830668 0.4696198
#> Sigma[1,1]           0.40751384 0.09156589  0.393212659  0.26389787 0.6065896
#> Sigma[2,1]           0.10362355 0.06864536  0.101165896 -0.01138580 0.2333138
#> Sigma[2,2]           0.43464894 0.08048751  0.422038657  0.30722581 0.6102204
#> Psi[1,1]             0.34052910 0.13450071  0.328231893  0.15112390 0.5880579
#> Psi[2,1]             0.01082682 0.08442482  0.009721331 -0.14151738 0.1621140
#> Psi[2,2]             0.15448616 0.08689895  0.128076406  0.05336793 0.3918973
# }
# \donttest{
# coda_bayes_mixed-02: Estimate a continuous dose effect with grouped dependence
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_posterior(coda_bayes_mixed(xb, d, "block", ~dose, draws = 40, chains = 2, warmup = 50,
    seed = 12))$summary)
})
#>                            mean         sd       median        lower     upper
#> B[(Intercept),ilr1]  0.23083626 0.25026162  0.225542763 -0.232948107 0.6991026
#> B[dose,ilr1]        -0.15282010 0.32956865 -0.203712190 -0.693546060 0.6177572
#> B[(Intercept),ilr2]  0.19314247 0.28802814  0.161572141 -0.272103919 0.8676896
#> B[dose,ilr2]        -0.35351887 0.32913058 -0.358662614 -0.882951017 0.2428887
#> Sigma[1,1]           0.44690868 0.10220884  0.435470939  0.283401515 0.6620101
#> Sigma[2,1]           0.10679105 0.06816177  0.103464378 -0.001954788 0.2530538
#> Sigma[2,2]           0.41001995 0.08686254  0.403018513  0.272162726 0.6232118
#> Psi[1,1]             0.30413762 0.12867838  0.279054236  0.119254917 0.6240217
#> Psi[2,1]            -0.02163447 0.11009536 -0.008566986 -0.306254099 0.1558136
#> Psi[2,2]             0.26566898 0.19683411  0.196800641  0.088115135 0.7733475
# }
# \donttest{
# coda_bayes_mixed-03: Predict new grouped observations
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  f <- coda_bayes_mixed(xb, d, "block", ~trt, draws = 40, chains = 2, warmup = 50, seed = 12)
  print(dim(coda_posterior_predict(f, d[1:3, ], type = "predictive", new_group = c("new1", "new1",
    "new2"), seed = 12)))
})
#> [1] 80  3  3
# }
```
