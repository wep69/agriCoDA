# Summarize Bayesian parameter draws

Summarize Bayesian parameter draws with explicit assumptions and
reproducibility metadata.

## Usage

``` r
coda_posterior(object, level = 0.95, keep_draws = FALSE)
```

## Arguments

- object:

  Compatible fitted model or bootstrap result, as described below.

- level:

  Marginal confidence or credible level strictly between zero and one.

- keep_draws:

  Return raw parameter draws in addition to summaries.

## Details

Marginal equal-tail credible intervals, chain and iteration IDs.
Includes fixed effects and lower triangles of residual and (if present)
group covariance. Random intercepts are not retained.

## Value

List with summary, optional draws, chain and iteration identifiers.

## Examples

``` r
# \donttest{
# coda_posterior-01: Summarize direct conjugate draws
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
# coda_posterior-02: Keep coefficient draws for further calculations
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  f <- coda_bayes_regression(x, d, ~dose, draws = 40, chains = 2, seed = 12)
  str(coda_posterior(f, keep_draws = TRUE), max.level = 1)
})
#> List of 6
#>  $ summary  : num [1:7, 1:5] 0.3279 -0.2211 0.0508 -0.1261 0.4292 ...
#>   ..- attr(*, "dimnames")=List of 2
#>  $ draws    : num [1:80, 1:7] -0.0265 0.2177 0.3076 0.2734 0.4653 ...
#>   ..- attr(*, "dimnames")=List of 2
#>  $ chain    : int [1:80] 1 1 1 1 1 1 1 1 1 1 ...
#>  $ iteration: int [1:80] 1 2 3 4 5 6 7 8 9 10 ...
#>  $ level    : num 0.95
#>  $ method   : chr "independent_conjugate"
# }
# \donttest{
# coda_posterior-03: Summarize a hierarchical model at a different credibility level
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  f <- coda_bayes_mixed(xb, d, "block", ~trt, draws = 40, chains = 2, warmup = 50, seed = 12)
  print(coda_posterior(f, level = .9)$summary)
})
#>                            mean         sd       median        lower     upper
#> B[(Intercept),ilr1]  0.12689022 0.21553095  0.122801271 -0.222962016 0.4449781
#> B[trtb,ilr1]        -0.09242125 0.17408717 -0.098409605 -0.393418004 0.1753060
#> B[trtc,ilr1]         0.39375584 0.20603439  0.408090675 -0.004327102 0.6880651
#> B[(Intercept),ilr2] -0.07599444 0.17981142 -0.082815353 -0.332606964 0.2143288
#> B[trtb,ilr2]         0.04748905 0.21465590  0.050928462 -0.338061190 0.3786716
#> B[trtc,ilr2]         0.07330293 0.21437908  0.075401871 -0.229925566 0.3913813
#> Sigma[1,1]           0.40751384 0.09156589  0.393212659  0.274546309 0.5871798
#> Sigma[2,1]           0.10362355 0.06864536  0.101165896  0.005626571 0.2058472
#> Sigma[2,2]           0.43464894 0.08048751  0.422038657  0.313753914 0.5979846
#> Psi[1,1]             0.34052910 0.13450071  0.328231893  0.152582276 0.5494925
#> Psi[2,1]             0.01082682 0.08442482  0.009721331 -0.120558332 0.1403850
#> Psi[2,2]             0.15448616 0.08689895  0.128076406  0.059931426 0.3437080
# }
```
