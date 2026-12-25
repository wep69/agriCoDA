# Summarize uncertainty draws

Summarize uncertainty draws with explicit assumptions and
reproducibility metadata.

## Usage

``` r
coda_uncertainty(draws, level = 0.95)
```

## Arguments

- draws:

  Retained draws per chain for Bayesian fits; numeric draw matrix/array
  or supported result for uncertainty summaries.

- level:

  Marginal confidence or credible level strictly between zero and one.

## Details

Summarizes numeric draw matrices or draw x row x part arrays. Bootstrap
objects return bootstrap intervals; Bayesian fits return credible
intervals. Raw quantiles are descriptive unless provenance establishes
inference.

## Value

Marginal summary matrix or data frame, according to input class.

## Examples

``` r
# \donttest{
# coda_uncertainty-01: Summarize simulated quantities
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_uncertainty(cbind(logratio=log(x[,1]/x[,2]),mass=y)))
})
#>               mean       sd    median     lower    upper
#> logratio 0.3199806 0.928558 0.2612313 -1.536505 2.244783
#> mass     5.5352755 1.168394 5.5039726  3.233147 7.341181
# }

# \donttest{
# coda_uncertainty-02: Summarize a bootstrap object as confidence intervals
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_uncertainty(coda_bootstrap(x,B=30,seed=12)))
})
#>   statistic     estimate        bias         se       lower     upper level
#> 1      ilr1  0.226260419 0.009421821 0.08047951  0.08994284 0.3878606  0.95
#> 2      ilr2 -0.004889223 0.024308079 0.09146312 -0.11599127 0.1849062  0.95
#>       method successful
#> 1 percentile         30
#> 2 percentile         30
# }

# \donttest{
# coda_uncertainty-03: Summarize posterior draws as credibility intervals
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_uncertainty(coda_bayes(x,draws=40,chains=2,seed=12)))
})
#>                            mean         sd      median       lower     upper
#> B[(Intercept),ilr1]  0.21568900 0.08876248  0.21184938  0.05267046 0.3994212
#> B[(Intercept),ilr2] -0.02026228 0.08033794 -0.01211542 -0.14980138 0.1386776
#> Sigma[1,1]           0.44062387 0.08064654  0.42628653  0.32774507 0.5918104
#> Sigma[2,1]           0.07008575 0.05370951  0.06399366 -0.02792821 0.1809286
#> Sigma[2,2]           0.41937131 0.07815087  0.41267408  0.30343492 0.6154954
# }
```
