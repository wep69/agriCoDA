# Bayesian sampling diagnostics

Bayesian sampling diagnostics with explicit assumptions and
reproducibility metadata.

## Usage

``` r
coda_bayes_diagnostics(object)
```

## Arguments

- object:

  Compatible fitted model or bootstrap result, as described below.

## Details

For Gibbs sampling, optional posterior package computes rank-normalized
split Rhat, bulk/tail ESS and MCSE for stored parameters. Thresholds are
screening only. Direct independent conjugate draws do not require MCMC
convergence diagnostics. No automatic model adequacy or posterior
predictive checks.

## Value

List containing estimates, draws or scenario results and audit metadata.

## Examples

``` r
# \donttest{
# coda_bayes_diagnostics-01: Recognize direct independent posterior draws
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_bayes_diagnostics(coda_bayes(x, draws = 40, chains = 2, seed = 12)))
})
#> $method
#> [1] "independent_conjugate"
#> 
#> $draws
#> [1] 80
#> 
#> $note
#> [1] "Independent direct draws; MCMC convergence diagnostics not applicable. Monte Carlo error still exists."
#> 
# }
# \donttest{
# coda_bayes_diagnostics-02: Inspect a short hierarchical chain diagnostic demonstration
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("posterior",
    quietly = TRUE)) print(coda_bayes_diagnostics(coda_bayes_mixed(xb, d, "block", ~trt,
    draws = 100, chains = 2, warmup = 100,
      seed = 12))) else message("Optional dependency unavailable: posterior")
})
#> $table
#>                          rhat  ess_bulk ess_tail   mcse_mean
#> B[(Intercept),ilr1] 1.0106925  87.12312 134.1230 0.018357820
#> B[trtb,ilr1]        1.0089338 163.57307 156.3825 0.014874881
#> B[trtc,ilr1]        0.9987464 164.75595 179.8549 0.016003738
#> B[(Intercept),ilr2] 0.9958372  88.98207 163.5879 0.018267507
#> B[trtb,ilr2]        1.0060694 237.03079 230.1659 0.013471612
#> B[trtc,ilr2]        1.0062502 226.12901 184.2368 0.013750552
#> Sigma[1,1]          1.0022635 110.13104 182.7040 0.008630392
#> Sigma[2,1]          1.0026208 143.04432 156.9759 0.005417492
#> Sigma[2,2]          0.9943702 137.81503 155.7969 0.006378665
#> Psi[1,1]            1.0465382  89.74114 143.8035 0.010662907
#> Psi[2,1]            1.0096894 118.94492 151.6860 0.005620881
#> Psi[2,2]            1.0172601  48.01216 115.4868 0.010261029
#> 
#> $flag
#> B[(Intercept),ilr1]        B[trtb,ilr1]        B[trtc,ilr1] B[(Intercept),ilr2] 
#>                TRUE                TRUE                TRUE                TRUE 
#>        B[trtb,ilr2]        B[trtc,ilr2]          Sigma[1,1]          Sigma[2,1] 
#>                TRUE                TRUE                TRUE                TRUE 
#>          Sigma[2,2]            Psi[1,1]            Psi[2,1]            Psi[2,2] 
#>                TRUE                TRUE                TRUE                TRUE 
#> 
#> $note
#> [1] "Screening thresholds, not proof of convergence; inspect chains, prior and predictive checks. Random effects are integrated in prediction, not stored for diagnostics."
#> 
# }
# \donttest{
# coda_bayes_diagnostics-03: Inspect diagnostics with four chains and a different model
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("posterior",
    quietly = TRUE)) print(coda_bayes_diagnostics(coda_bayes_mixed(xb, d, "block", ~dose,
    draws = 100, chains = 4, warmup = 100,
      seed = 12))) else message("Optional dependency unavailable: posterior")
})
#> $table
#>                         rhat  ess_bulk ess_tail   mcse_mean
#> B[(Intercept),ilr1] 1.028961 154.44923 285.5471 0.017615609
#> B[dose,ilr1]        1.021458 231.50608 313.6099 0.022773223
#> B[(Intercept),ilr2] 1.018965 124.93468 164.8106 0.018188171
#> B[dose,ilr2]        1.012852 234.21995 361.1625 0.020758866
#> Sigma[1,1]          1.009596 217.31951 288.6612 0.007217450
#> Sigma[2,1]          1.018334 236.64237 312.5936 0.004562161
#> Sigma[2,2]          1.013525 321.42449 346.7539 0.004603736
#> Psi[1,1]            1.030457 136.31476 158.2922 0.011127007
#> Psi[2,1]            1.071301  74.98573 217.0260 0.009231816
#> Psi[2,2]            1.032283 146.03335 176.8310 0.007472015
#> 
#> $flag
#> B[(Intercept),ilr1]        B[dose,ilr1] B[(Intercept),ilr2]        B[dose,ilr2] 
#>                TRUE                TRUE                TRUE                TRUE 
#>          Sigma[1,1]          Sigma[2,1]          Sigma[2,2]            Psi[1,1] 
#>                TRUE                TRUE                TRUE                TRUE 
#>            Psi[2,1]            Psi[2,2] 
#>                TRUE                TRUE 
#> 
#> $note
#> [1] "Screening thresholds, not proof of convergence; inspect chains, prior and predictive checks. Random effects are integrated in prediction, not stored for diagnostics."
#> 
# }
```
